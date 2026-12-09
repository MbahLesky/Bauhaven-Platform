import { createClient, type SupabaseClient } from 'npm:@supabase/supabase-js@2';

async function sha256Hex(input: string): Promise<string> {
  const data = new TextEncoder().encode(input);
  const digest = await crypto.subtle.digest('SHA-256', data);
  return Array.from(new Uint8Array(digest))
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

type AuthUserSummary = {
  id: string;
  email?: string;
  email_confirmed_at?: string | null;
  last_sign_in_at?: string | null;
};

// Finds an auth user by email across all pages. A bare listUsers() call only
// returns the first page (50 users), so it silently misses accounts once the
// project grows.
async function findAuthUserByEmail(admin: SupabaseClient, email: string): Promise<AuthUserSummary | null> {
  const perPage = 1000;
  for (let page = 1; page <= 100; page++) {
    const { data, error } = await admin.auth.admin.listUsers({ page, perPage });
    if (error) throw error;
    const users = (data?.users ?? []) as AuthUserSummary[];
    const match = users.find((u) => u.email?.toLowerCase() === email);
    if (match) return match;
    if (users.length < perPage) return null;
  }
  return null;
}

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      'Content-Type': 'application/json',
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
    },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', {
      headers: {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
      },
    });
  }

  if (req.method !== 'POST') {
    return jsonResponse({ error: 'Method not allowed' }, 405);
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL');
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  if (!supabaseUrl || !serviceRoleKey) {
    return jsonResponse({ error: 'Server misconfiguration: missing Supabase credentials.' }, 500);
  }

  let body: any;
  try {
    body = await req.json();
  } catch {
    return jsonResponse({ error: 'Invalid JSON body.' }, 400);
  }

  const token = (body?.token ?? '').trim().toUpperCase();
  const password = (body?.password ?? '').toString();

  if (!token) {
    return jsonResponse({ error: 'Admission code is required.' }, 400);
  }
  if (!password || password.length < 8) {
    return jsonResponse({ error: 'Password must be at least 8 characters.' }, 400);
  }

  const admin: SupabaseClient = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });

  const tokenHash = await sha256Hex(token);

  // 1. Look up invitation by its admission code only.
  //
  // Security: this endpoint is unauthenticated, so the admission code is the
  // only proof of identity. Application tracking codes (REF-YYYY-xxxxxx) must
  // NOT be accepted here: they are a guessable, applicant-facing reference
  // number, and accepting them let anyone who knew or guessed one set the
  // password on the applicant's account.
  const { data: invitation, error: invError } = await admin
    .from('invitations')
    .select('*, application:applications(id, applicant_name, full_name, applicant_email, email, applicant_phone, phone, tracking_code, offering_id), enrolment:enrolments(id, cohort_id, assigned_role)')
    .eq('token_hash', tokenHash)
    .order('created_at', { ascending: false })
    .limit(1)
    .maybeSingle();

  if (invError || !invitation) {
    return jsonResponse({ error: 'Invitation not found or invalid.' }, 404);
  }

  if (invitation.status === 'accepted') {
    return jsonResponse({ error: 'This invitation code has already been redeemed. Please sign in.' }, 409);
  }
  if (invitation.status === 'revoked') {
    return jsonResponse({ error: 'This invitation has been revoked.' }, 409);
  }
  if (invitation.expires_at && new Date(invitation.expires_at) < new Date()) {
    return jsonResponse({ error: 'This invitation has expired. Contact admissions for a new code.' }, 410);
  }

  const email = (invitation.email ?? '').trim().toLowerCase();
  if (!email) {
    return jsonResponse({ error: 'Invitation has no valid email address.' }, 422);
  }

  const app = invitation.application as any;
  const applicantName = (app?.applicant_name || app?.full_name || email.split('@')[0]).trim();
  const phone = app?.applicant_phone || app?.phone || null;

  // 2. Auth user: create it, or claim an unused placeholder.
  //
  // Security: this endpoint is unauthenticated, so it must never overwrite the
  // password of an account someone is actually using (for example a staff
  // member who also applied). The only existing account it may set a password
  // on is an unused placeholder: never confirmed and never signed in to, as
  // left behind by resend-invitation's inviteUserByEmail(). Anyone else signs
  // in normally or uses "Forgot password".
  let userId: string;
  const existingUser = await findAuthUserByEmail(admin, email);

  if (existingUser) {
    const isUnusedPlaceholder = !existingUser.email_confirmed_at && !existingUser.last_sign_in_at;
    if (!isUnusedPlaceholder) {
      return jsonResponse(
        {
          error:
            'An account already exists for this email. Please sign in, or use "Forgot password" to reset it.',
        },
        409,
      );
    }
    userId = existingUser.id;
    const { error: updateAuthErr } = await admin.auth.admin.updateUserById(userId, {
      password,
      email_confirm: true,
      user_metadata: { full_name: applicantName },
    });
    if (updateAuthErr) {
      console.error('activate-participant-account: updateUserById failed', updateAuthErr);
      return jsonResponse({ error: 'Could not set up your account. Please try again or contact admissions.' }, 500);
    }
  } else {
    const { data: newUser, error: createAuthErr } = await admin.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: { full_name: applicantName },
    });
    if (createAuthErr || !newUser?.user) {
      console.error('activate-participant-account: createUser failed', createAuthErr);
      return jsonResponse({ error: 'Could not create account. Please try again or contact admissions.' }, 500);
    }
    userId = newUser.user.id;
  }

  // 3. Ensure profiles record exists and is active
  await admin.from('profiles').upsert(
    {
      id: userId,
      email,
      full_name: applicantName,
      phone,
      status: 'active',
      profile_completed_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    },
    { onConflict: 'id' }
  );

  // 4. Activate or create enrolment
  let enrolmentId = invitation.enrolment_id;
  if (enrolmentId) {
    await admin
      .from('enrolments')
      .update({
        profile_id: userId,
        status: 'active',
        activated_at: new Date().toISOString(),
        updated_at: new Date().toISOString(),
      })
      .eq('id', enrolmentId);
  } else {
    const { data: newEnrolment } = await admin
      .from('enrolments')
      .upsert(
        {
          profile_id: userId,
          application_id: app?.id ?? null,
          offering_id: app?.offering_id ?? null,
          cohort_id: invitation.enrolment?.cohort_id ?? null,
          assigned_role: invitation.enrolment?.assigned_role ?? 'Intern',
          status: 'active',
          activated_at: new Date().toISOString(),
        },
        { onConflict: 'application_id' }
      )
      .select('id')
      .single();
    if (newEnrolment?.id) {
      enrolmentId = newEnrolment.id;
    }
  }

  // 5. Grant learner/participant role
  const { data: learnerRole } = await admin
    .from('roles')
    .select('id')
    .eq('code', 'learner')
    .maybeSingle();

  if (learnerRole?.id) {
    const { data: existingRole } = await admin
      .from('user_role_assignments')
      .select('id')
      .eq('user_id', userId)
      .eq('role_id', learnerRole.id)
      .maybeSingle();

    if (!existingRole) {
      await admin.from('user_role_assignments').insert({
        user_id: userId,
        role_id: learnerRole.id,
        scope_type: 'organisation',
        assignment_type: 'permanent',
        status: 'active',
      });
    }
  }

  // 6. Mark invitation accepted
  await admin
    .from('invitations')
    .update({
      enrolment_id: enrolmentId,
      status: 'accepted',
      accepted_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    })
    .eq('id', invitation.id);

  return jsonResponse({
    ok: true,
    email,
    userId,
    enrolmentId,
  });
});

