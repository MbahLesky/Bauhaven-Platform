<div align="center">

  # Bauhaven Platform
  ### Core Backend Architecture, Migrations & Cloud Functions

  <p align="center">
    <strong>The single source of truth for the Bauhaven Creative Technology cloud infrastructure.</strong><br>
    Centralized PostgreSQL schema, ordered idempotent SQL migrations, privileged Edge Functions, and Row Level Security (RLS) policies.
  </p>

  <p align="center">
    <img src="https://img.shields.io/badge/Security-CONFIDENTIAL%20%7C%20INTERNAL%20ONLY-red?style=for-the-badge" alt="Confidential" />
    <img src="https://img.shields.io/badge/PostgreSQL-15-336791?style=for-the-badge&logo=postgresql&logoColor=white" alt="PostgreSQL" />
    <img src="https://img.shields.io/badge/Supabase-Core%20Platform-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white" alt="Supabase" />
    <img src="https://img.shields.io/badge/Edge%20Functions-Deno%20%2F%20TypeScript-black?style=for-the-badge&logo=deno&logoColor=white" alt="Deno" />
    <img src="https://img.shields.io/badge/Migrations-0001--0053%20Verified-blue?style=for-the-badge" alt="Migrations" />
  </p>
</div>

---

> [!CAUTION]
> **PROPRIETARY & CONFIDENTIAL**: This repository contains internal core infrastructure, security definitions, and privileged serverless functions powering all Bauhaven clients. Access is restricted to authorized platform engineers. **Do not publish or distribute this repository publicly.**

---

## ⚡ System Architecture

All client applications in the Bauhaven ecosystem — **Bauhaven Admin Web**, **Bauhaven Admin Mobile**, **Bauhaven Hub Mobile**, **Bauhaven Academy Web**, **Bauhaven Finance Tracker**, and the **Public Website** — connect to a single unified backend project:

```
                                  ┌───────────────────────────┐
                                  │     bauhaven.com          │
                                  │  (Admissions Intake)      │
                                  └─────────────┬─────────────┘
                                                │ (Public Anon Insert)
                                                ▼
┌──────────────────────────┐      ┌───────────────────────────┐      ┌───────────────────────────┐
│  Bauhaven Admin (Web)    │      │                           │      │  Bauhaven Hub (Mobile)    │
│  & Admin (Mobile)        │◄────►│   BAUHAVEN CLOUD BACKEND  │◄────►│  & Academy (Web)          │
│  Staff Operations Console│      │   (PostgreSQL 15 + RLS)   │      │  Participant Portal       │
└──────────────────────────┘      │                           │      └───────────────────────────┘
                                  └─────────────┬─────────────┘
                                                │
                                                ▼
                                  ┌───────────────────────────┐
                                  │  Bauhaven Finance Tracker │
                                  │  (Mobile Treasury & MoMo) │
                                  └───────────────────────────┘
```

---

## 📂 Repository Layout

```text
Bauhaven-Platform/
├── docs/                         # Platform architecture specifications & ADRs
│   ├── Bauhaven-Database-Schema.md
│   ├── Bauhaven-Admin-Feature-Spec.md
│   ├── Bauhaven-Academy-Feature-Spec.md
│   └── ATTENDANCE_FINANCE_AND_ONBOARDING_UPDATE.md
└── supabase/
    ├── config.toml               # Local CLI & Supabase project settings
    ├── db.sql                    # Full consolidated database reference schema
    ├── functions/                # Privileged Edge Functions (Deno / TypeScript)
    │   ├── accept-admin-invitation/
    │   ├── approve-application/
    │   ├── bootstrap-super-admin/
    │   ├── invite-administrator/
    │   ├── notify-task-assignment/
    │   └── resend-invitation/
    └── migrations/               # Ordered, idempotent migration files (0001 -> 0053)
```

---

## 📜 Migration Directory (`supabase/migrations/`)

Every change to the schema is tracked via strictly ordered, idempotent SQL migration files:

| Sequence | Domain / Focus | Key Tables & Entities Affected |
|:---|:---|:---|
| **`0001`–`0008`** | Core Foundations & Admissions | `profiles`, `roles`, `permissions`, `offerings`, `cohorts`, `applications`, `invitations`, `enrolments`, `audit_logs` |
| **`0009`–`0017`** | Governance v2 & Permissions | `user_role_assignments`, `admin_invitations`, `staff_profiles`, `private.has_permission()` |
| **`0018`–`0019`** | Learning & Project Submissions | `learning_projects`, `tasks`, `task_assignments`, `submissions`, `feedback` |
| **`0020`–`0024`** | Enterprise Finance & Accounts | `finance_payment_accounts`, `finance_income`, `finance_expenses`, `finance_budgets`, `finance_invoices`, `finance_loans`, `finance_petty_cash_entries`, `finance_transaction_events` |
| **`0025`–`0032`** | Participant Platform | `attendance_sessions`, `attendance_records`, `notifications`, `announcements`, `digital_resources` |
| **`0033`–`0037`** | Staff Access & Admin Extensions | Absence requests, issue reports, assets inventory, CMS staff publishing policies, direct account creation RPCs |
| **`0038`–`0047`** | Device Push & User Lifecycles | Push notification device tokens, Super Admin user management RPCs (`admin_delete_user`), avatar storage buckets |
| **`0048`–`0051`** | Learner Onboarding & Codes | User code auto-generation (`BH-YY-XXXX`), invitation activation hardening |
| **`0052`** | Flexible Attendance & Recurrence | Recurring weekly sessions, audience targeting, composite unique constraints (`attendance_records_session_profile_unique`) |
| **`0053`** | User-Linked Finance | Participant fee ledger linking, tuition coverage calculation views (`finance_participant_balances`) |

---

## ⚡ Privileged Edge Functions (`supabase/functions/`)

All operations requiring elevated database access or external transaction dispatch execute within isolated Deno Edge Functions using the server-side `SUPABASE_SERVICE_ROLE_KEY`:

1. **`approve-application`**:
   - Validates admissions authority.
   - Generates an active cohort `enrolment` record.
   - Pre-provisions the participant profile and emails an activation token via Resend.
2. **`invite-administrator`**:
   - Grants scoped administrative roles (`programme_coordinator`, `finance_manager`, etc.) to new or existing staff.
   - Dispatches a secure onboarding invitation email.
3. **`notify-task-assignment`**:
   - Triggered upon publishing an assignment brief to alert all enrolled students.
4. **`resend-invitation`**:
   - Re-issues an unexpired cryptographic onboarding token to an applicant.
5. **`bootstrap-super-admin`**:
   - One-time administrative bootstrap establishing root organization authority.

---

## 🔐 Security Invariants & Compliance

1. **Service-Role Key Containment**: The `SUPABASE_SERVICE_ROLE_KEY` must **NEVER** be committed to this repository, exported to client-side code, or included in client `.env` files. It exists solely in cloud Edge Function secret vaults.
2. **Mandatory Row Level Security (RLS)**: Every single table in the `public` schema has RLS enabled by default. Reads and writes without explicit policy evaluation are denied automatically by PostgreSQL.
3. **Audit Trail Invariance**: Financial events, attendance changes after session closure, and role revocations require mandatory reasons and record the actor's immutable ID.

---

<div align="center">
  <p><sub>Proprietary Cloud Infrastructure of <strong>Bauhaven Creative Technology</strong>.</sub></p>
  <p><sub>Unauthorized duplication or distribution is strictly prohibited.</sub></p>
</div>
