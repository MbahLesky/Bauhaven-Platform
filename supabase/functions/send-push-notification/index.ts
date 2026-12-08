// send-push-notification
//
// Supabase Edge Function to dispatch Firebase Cloud Messaging (FCM) push
// notifications to web and mobile clients using the FCM HTTP v1 API.
//
// Supports:
// 1. Direct recipient delivery via profile IDs (queries fcm_device_tokens)
// 2. Role-based delivery via target_roles (queries active user_role_assignments)
// 3. Broadcast / topic delivery (e.g. "announcements", "admin_requests")
// 4. Safe stale token cleanup (only deletes UNREGISTERED tokens, never on payload errors)
// 5. In-app notifications table logging (public.notifications)
//
// Required Secrets:
// - FIREBASE_SERVICE_ACCOUNT: Full JSON string of Google Firebase Service Account
//   OR individual secrets:
//   FIREBASE_PROJECT_ID, FIREBASE_CLIENT_EMAIL, FIREBASE_PRIVATE_KEY
// - SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY (injected automatically)

import { createClient, type SupabaseClient } from "npm:@supabase/supabase-js@2";

interface PushPayload {
  recipient_ids?: string[];
  target_roles?: string[];
  topic?: string;
  title: string;
  body: string;
  icon?: string;
  badge?: string;
  url?: string;
  data?: Record<string, unknown>;
  type?: string;
  skip_in_app_log?: boolean;
}

interface DeliveryError {
  platform: string;
  code: string;
  message: string;
}

const CORS_HEADERS: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const STAFF_ROLES = new Set([
  "super_admin",
  "organisation_admin",
  "platform_admin",
  "programme_manager",
  "program_manager",
  "internship_coordinator",
  "task_manager",
  "attendance_personnel",
  "application_reviewer",
  "reviewer",
  "mentor_supervisor",
  "mentor",
  "finance_manager",
  "asset_manager",
  "content_manager",
  "auditor",
  "staff",
]);

const ADMIN_REQUEST_ROLES = [
  "super_admin",
  "organisation_admin",
  "platform_admin",
  "programme_manager",
  "program_manager",
  "internship_coordinator",
];

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json",
      ...CORS_HEADERS,
    },
  });
}

function normalizeHttpsUrl(rawUrl: string | undefined, defaultBase: string): string {
  const cleanBase = defaultBase.replace(/\/+$/, "");
  if (!rawUrl || !rawUrl.trim()) {
    return cleanBase;
  }
  const trimmed = rawUrl.trim();
  if (trimmed.startsWith("https://")) {
    return trimmed;
  }
  if (trimmed.startsWith("/")) {
    return `${cleanBase}${trimmed}`;
  }
  return cleanBase;
}

function stringifyDataMap(data?: Record<string, unknown>): Record<string, string> {
  const out: Record<string, string> = {};
  if (!data) return out;
  for (const [k, v] of Object.entries(data)) {
    if (v !== undefined && v !== null) {
      out[k] = typeof v === "string" ? v : String(v);
    }
  }
  return out;
}

function pemToArrayBuffer(pem: string): ArrayBuffer {
  const b64 = pem
    .replace(/-----BEGIN[ A-Z_-]+-----/, "")
    .replace(/-----END[ A-Z_-]+-----/, "")
    .replace(/\s+/g, "");
  const binary = atob(b64);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i);
  }
  return bytes.buffer;
}

async function getGoogleAccessToken(clientEmail: string, privateKeyPem: string): Promise<string> {
  const iat = Math.floor(Date.now() / 1000);
  const exp = iat + 3600;
  const header = { alg: "RS256", typ: "JWT" };
  const claims = {
    iss: clientEmail,
    sub: clientEmail,
    aud: "https://oauth2.googleapis.com/token",
    iat,
    exp,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
  };

  const b64Url = (obj: unknown) =>
    btoa(JSON.stringify(obj))
      .replace(/=/g, "")
      .replace(/\+/g, "-")
      .replace(/\//g, "_");

  const unsignedToken = `${b64Url(header)}.${b64Url(claims)}`;

  const keyBuffer = pemToArrayBuffer(privateKeyPem);
  const cryptoKey = await crypto.subtle.importKey(
    "pkcs8",
    keyBuffer,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"]
  );

  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    cryptoKey,
    new TextEncoder().encode(unsignedToken)
  );

  const b64Signature = btoa(String.fromCharCode(...new Uint8Array(signature)))
    .replace(/=/g, "")
    .replace(/\+/g, "-")
    .replace(/\//g, "_");

  const jwt = `${unsignedToken}.${b64Signature}`;

  const res = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: jwt,
    }),
  });

  const data = await res.json();
  if (!res.ok) {
    throw new Error(`Google token exchange failed: ${JSON.stringify(data)}`);
  }
  return data.access_token;
}

function extractFcmError(errData: unknown): { code: string; message: string } {
  const errObj = (errData as { error?: { status?: string; message?: string; details?: Array<{ errorCode?: string }> } })?.error;
  const fcmCode = errObj?.details?.find((d) => typeof d?.errorCode === "string")?.errorCode;
  return {
    code: fcmCode || errObj?.status || "UNKNOWN",
    message: errObj?.message || "Unknown FCM error",
  };
}

async function verifyServiceRoleToken(supabaseUrl: string, token: string, expectedKey: string): Promise<boolean> {
  if (token === expectedKey) return true;
  // Check if token is a legacy/rotated Supabase service_role JWT by decoding claims
  // and verifying directly against Supabase Auth Admin endpoint.
  const parts = token.split(".");
  if (parts.length !== 3) return false;
  try {
    const padded = parts[1].replace(/-/g, "+").replace(/_/g, "/");
    const claims = JSON.parse(atob(padded));
    if (claims?.role !== "service_role") return false;
    const res = await fetch(`${supabaseUrl}/auth/v1/admin/users?page=1&per_page=1`, {
      headers: {
        Authorization: `Bearer ${token}`,
        apikey: token,
      },
    });
    return res.ok;
  } catch {
    return false;
  }
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: CORS_HEADERS });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !serviceRoleKey) {
    return jsonResponse({ error: "Server misconfiguration: missing Supabase credentials." }, 500);
  }

  const authHeader = req.headers.get("Authorization") || "";
  const bearerToken = authHeader.replace(/^Bearer\s+/i, "").trim();
  if (!bearerToken) {
    return jsonResponse({ error: "Missing Authorization header." }, 401);
  }

  const admin: SupabaseClient = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });

  let payload: PushPayload;
  try {
    payload = await req.json();
  } catch {
    return jsonResponse({ error: "Invalid JSON payload." }, 400);
  }

  if (!payload.title || !payload.body) {
    return jsonResponse({ error: "Title and body are required." }, 400);
  }

  // Authenticate & authorize caller
  const isServiceRole = await verifyServiceRoleToken(supabaseUrl, bearerToken, serviceRoleKey);
  let callerId: string | null = null;

  if (!isServiceRole) {
    const callerClient: SupabaseClient = createClient(supabaseUrl, serviceRoleKey, {
      global: { headers: { Authorization: authHeader } },
      auth: { autoRefreshToken: false, persistSession: false },
    });
    const { data: userData, error: userError } = await callerClient.auth.getUser();
    if (userError || !userData?.user) {
      return jsonResponse({ error: "Invalid or expired session." }, 401);
    }
    callerId = userData.user.id;

    const requestedRecipients = Array.isArray(payload.recipient_ids) ? payload.recipient_ids : [];
    const isSelfOnly =
      requestedRecipients.length > 0 &&
      requestedRecipients.every((id) => id === callerId) &&
      !payload.topic &&
      (!payload.target_roles || payload.target_roles.length === 0);

    const isLearnerAdminRequest =
      requestedRecipients.length === 0 &&
      (payload.type === "new_absence_request" || payload.topic === "admin_requests") &&
      (!payload.target_roles ||
        payload.target_roles.every((r) => ADMIN_REQUEST_ROLES.includes(r)));

    if (!isSelfOnly && !isLearnerAdminRequest) {
      // Require an active staff/admin role to push to other users or arbitrary topics
      const { data: roleRows, error: roleError } = await admin
        .from("user_role_assignments")
        .select("roles!inner(code)")
        .eq("user_id", callerId)
        .eq("status", "active")
        .is("revoked_at", null);

      const activeCodes = (roleRows || [])
        .map((row: any) => row.roles?.code as string | undefined)
        .filter((code): code is string => Boolean(code));

      const hasStaffRole = !roleError && activeCodes.some((code) => STAFF_ROLES.has(code));
      if (!hasStaffRole) {
        return jsonResponse({ error: "Forbidden: insufficient role to dispatch push notifications." }, 403);
      }
    }
  }

  // Load Firebase Service Account
  let projectId = Deno.env.get("FIREBASE_PROJECT_ID");
  let clientEmail = Deno.env.get("FIREBASE_CLIENT_EMAIL");
  let privateKey = Deno.env.get("FIREBASE_PRIVATE_KEY");

  const serviceAccountJson = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");
  if (serviceAccountJson) {
    try {
      const parsed = JSON.parse(serviceAccountJson);
      projectId = parsed.project_id || projectId;
      clientEmail = parsed.client_email || clientEmail;
      privateKey = parsed.private_key || privateKey;
    } catch {
      console.warn("Could not parse FIREBASE_SERVICE_ACCOUNT JSON");
    }
  }

  // Fallback: bundled service-account.json if present
  if (!projectId || !clientEmail || !privateKey) {
    try {
      // @ts-ignore dynamic import for optional bundled file
      const localSa = await import("./service-account.json", { with: { type: "json" } });
      const saData = localSa.default || localSa;
      projectId = saData.project_id || projectId;
      clientEmail = saData.client_email || clientEmail;
      privateKey = saData.private_key || privateKey;
    } catch {
      // Ignored if file does not exist
    }
  }

  // Resolve target recipients (direct IDs + role-based lookup)
  const recipientIdSet = new Set<string>(
    (payload.recipient_ids || []).filter((id): id is string => typeof id === "string" && id.trim().length > 0)
  );

  const rolesToResolve = new Set<string>(payload.target_roles || []);
  if (payload.topic === "admin_requests" && rolesToResolve.size === 0) {
    for (const r of ADMIN_REQUEST_ROLES) rolesToResolve.add(r);
  }

  if (rolesToResolve.size > 0) {
    const { data: roleAssignments, error: roleLookupErr } = await admin
      .from("user_role_assignments")
      .select("user_id, roles!inner(code)")
      .eq("status", "active")
      .is("revoked_at", null)
      .in("roles.code", Array.from(rolesToResolve));

    if (roleLookupErr) {
      console.warn("Failed to resolve target_roles:", roleLookupErr.message);
    } else if (roleAssignments) {
      for (const row of roleAssignments as Array<{ user_id?: string }>) {
        if (row.user_id) recipientIdSet.add(row.user_id);
      }
    }
  }

  const recipientIds = Array.from(recipientIdSet);

  // Check if Firebase is configured
  if (!projectId || !clientEmail || !privateKey) {
    console.warn("FCM credentials not configured. Skipping push delivery.");
    if (!payload.skip_in_app_log && recipientIds.length > 0) {
      const inAppNotifications = recipientIds.map((uid) => ({
        recipient_id: uid,
        type: payload.type || "system",
        title: payload.title,
        body: payload.body,
        channel: "in_app",
        status: "delivered",
      }));
      await admin.from("notifications").insert(inAppNotifications);
    }
    return jsonResponse({
      ok: true,
      success_count: 0,
      failure_count: 0,
      token_count: 0,
      warning: "FCM credentials not set in secrets. In-app notifications logged.",
    });
  }

  // Format private key (replace literal \n with real newlines)
  const normalizedKey = privateKey.replace(/\\n/g, "\n");

  let accessToken: string;
  try {
    accessToken = await getGoogleAccessToken(clientEmail, normalizedKey);
  } catch (err) {
    console.error("Failed to obtain Google access token:", err);
    const msg = err instanceof Error ? err.message : String(err);
    return jsonResponse({ error: `Authentication with Google FCM failed: ${msg}` }, 502);
  }

  const hubBaseUrl = Deno.env.get("HUB_PORTAL_URL") || "https://hub.bauhaven.com";
  const adminBaseUrl = Deno.env.get("ADMIN_PORTAL_URL") || "https://admin.bauhaven.com";
  const defaultBaseUrl =
    payload.topic === "admin_requests" || (payload.target_roles && payload.target_roles.length > 0)
      ? adminBaseUrl
      : hubBaseUrl;

  const clickActionUrl = normalizeHttpsUrl(payload.url, defaultBaseUrl);
  const defaultIcon = normalizeHttpsUrl(payload.icon || "/favicon.ico", defaultBaseUrl);
  const defaultBadge = normalizeHttpsUrl(payload.badge || "/favicon.ico", defaultBaseUrl);
  const baseData = {
    ...stringifyDataMap(payload.data),
    url: clickActionUrl,
    type: payload.type || "system",
  };

  let successCount = 0;
  let failureCount = 0;
  let tokenCount = 0;
  const tokensToDelete: string[] = [];
  const deliveryErrors: DeliveryError[] = [];
  const succeededProfileIds = new Set<string>();

  async function sendFcmMessage(
    message: Record<string, unknown>,
    platform: string
  ): Promise<boolean> {
    try {
      const res = await fetch(
        `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
        {
          method: "POST",
          headers: {
            Authorization: `Bearer ${accessToken}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({ message }),
        }
      );

      if (res.ok) {
        return true;
      }

      const errData = await res.json().catch(() => ({}));
      const { code, message: errMessage } = extractFcmError(errData);
      console.warn(`FCM delivery failure [${platform}] (${code}):`, errMessage);
      deliveryErrors.push({ platform, code, message: errMessage });

      // ONLY delete genuinely unregistered tokens — never delete on INVALID_ARGUMENT
      // (which can be caused by payload formatting) or SENDER_ID_MISMATCH.
      if (code === "UNREGISTERED" && typeof message.token === "string") {
        tokensToDelete.push(message.token);
      }
      return false;
    } catch (e) {
      const errMessage = e instanceof Error ? e.message : String(e);
      console.error("FCM dispatch error:", errMessage);
      deliveryErrors.push({ platform, code: "NETWORK_ERROR", message: errMessage });
      return false;
    }
  }

  function buildMessageBase(): Record<string, unknown> {
    const webpush: Record<string, unknown> = {
      notification: {
        icon: defaultIcon,
        badge: defaultBadge,
      },
    };
    if (clickActionUrl.startsWith("https://")) {
      webpush.fcm_options = { link: clickActionUrl };
    }

    return {
      notification: {
        title: payload.title,
        body: payload.body,
      },
      android: {
        priority: "high",
        notification: {
          sound: "default",
          channel_id: "default_channel",
        },
      },
      apns: {
        payload: {
          aps: {
            sound: "default",
            badge: 1,
          },
        },
      },
      webpush,
      data: baseData,
    };
  }

  // 1. Direct / role-resolved recipient delivery
  if (recipientIds.length > 0) {
    const { data: tokens, error: tokensError } = await admin
      .from("fcm_device_tokens")
      .select("token, profile_id, platform")
      .in("profile_id", recipientIds);

    if (tokensError) {
      console.warn("Failed to query fcm_device_tokens:", tokensError.message);
    } else if (tokens && tokens.length > 0) {
      tokenCount = tokens.length;
      const results = await Promise.all(
        tokens.map(async (t) => {
          const message = {
            token: t.token,
            ...buildMessageBase(),
          };
          const sent = await sendFcmMessage(message, t.platform || "unknown");
          return { sent, profileId: t.profile_id as string };
        })
      );

      for (const r of results) {
        if (r.sent) {
          successCount++;
          succeededProfileIds.add(r.profileId);
        } else {
          failureCount++;
        }
      }
    }

    // Log to public.notifications table
    if (!payload.skip_in_app_log) {
      const nowIso = new Date().toISOString();
      const notificationsRows = recipientIds.map((uid) => ({
        recipient_id: uid,
        type: payload.type || "system",
        title: payload.title,
        body: payload.body,
        channel: "push",
        status: succeededProfileIds.has(uid) ? "delivered" : "queued",
        sent_at: nowIso,
      }));
      const { error: notifErr } = await admin.from("notifications").insert(notificationsRows);
      if (notifErr) {
        console.warn("Failed to log notifications rows:", notifErr.message);
      }
    }
  }

  // 2. Topic delivery (only when topic is specified and wasn't already fully replaced,
  //    or for mobile subscribers explicitly subscribed to a broadcast topic)
  if (payload.topic && payload.topic !== "admin_requests") {
    const message = {
      topic: payload.topic,
      ...buildMessageBase(),
    };
    const sent = await sendFcmMessage(message, "topic");
    if (sent) successCount++;
    else failureCount++;
  }

  // Clean up confirmed UNREGISTERED tokens
  if (tokensToDelete.length > 0) {
    await admin.from("fcm_device_tokens").delete().in("token", tokensToDelete);
  }

  return jsonResponse({
    ok: true,
    recipient_count: recipientIds.length,
    token_count: tokenCount,
    success_count: successCount,
    failure_count: failureCount,
    cleaned_tokens_count: tokensToDelete.length,
    ...(deliveryErrors.length > 0 ? { errors: deliveryErrors } : {}),
  });
});
