-- ============================================================================
-- 0057: Terms & Conditions for Bauhaven Admin and Bauhaven Hub
--
-- Enhances `public.policy_documents` and `public.policy_acceptances` (created
-- in 0029) to store full, versioned, audience-scoped Terms & Conditions for:
--   * `admin_terms` (audience = 'admin') -> Bauhaven Admin Web & Mobile
--   * `hub_terms`   (audience = 'hub')   -> Bauhaven Hub Mobile & Academy Web
--
-- Features:
--   * Full Markdown content stored directly in DB (`content_markdown`, `summary`)
--     so all 4 apps render authoritative Terms natively (even offline/cached).
--   * Public read access (`anon` + `authenticated`) so users can read Terms
--     before signing in.
--   * Self-acceptance via upsert or `public.accept_policy_document(...)` RPC
--     with `source_application` expanded to support web & mobile portals.
--   * Admin oversight of acceptances for governance/compliance.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- 1. Extend `public.policy_documents` with audience, summary & markdown body
-- ----------------------------------------------------------------------------

alter table public.policy_documents
  add column if not exists audience text not null default 'all'
    check (audience in ('all', 'admin', 'hub')),
  add column if not exists summary text,
  add column if not exists content_markdown text,
  add column if not exists updated_at timestamptz not null default now();

-- Expand source_application check on policy_acceptances to include web & mobile apps
alter table public.policy_acceptances
  drop constraint if exists policy_acceptances_source_application_check;

alter table public.policy_acceptances
  add constraint policy_acceptances_source_application_check
  check (source_application in ('website', 'admin', 'admin_web', 'admin_mobile', 'hub', 'hub_mobile', 'academy_web'));

create index if not exists policy_documents_audience_idx
  on public.policy_documents (audience, is_required, effective_at desc);

create index if not exists policy_acceptances_profile_idx
  on public.policy_acceptances (profile_id, accepted_at desc);

-- ----------------------------------------------------------------------------
-- 2. RLS & Grants for `policy_documents` and `policy_acceptances`
-- ----------------------------------------------------------------------------

grant select on table public.policy_documents to anon, authenticated;
grant insert, update, delete on table public.policy_documents to authenticated;
grant select, insert, update on table public.policy_acceptances to authenticated;

drop policy if exists policy_documents_select_all on public.policy_documents;
create policy policy_documents_select_all on public.policy_documents
  for select to anon, authenticated
  using (true);

drop policy if exists policy_documents_manage_admins on public.policy_documents;
create policy policy_documents_manage_admins on public.policy_documents
  for all to authenticated
  using (private.has_permission('settings.manage'))
  with check (private.has_permission('settings.manage'));

drop policy if exists policy_acceptances_select_own on public.policy_acceptances;
create policy policy_acceptances_select_own on public.policy_acceptances
  for select to authenticated
  using (
    profile_id = auth.uid()
    or private.has_permission('audit.read')
    or private.has_permission('users.manage')
  );

drop policy if exists policy_acceptances_insert_own on public.policy_acceptances;
create policy policy_acceptances_insert_own on public.policy_acceptances
  for insert to authenticated
  with check (profile_id = auth.uid());

-- Required so ON CONFLICT (profile_id, policy_document_id) DO UPDATE upserts succeed cleanly
drop policy if exists policy_acceptances_update_own on public.policy_acceptances;
create policy policy_acceptances_update_own on public.policy_acceptances
  for update to authenticated
  using (profile_id = auth.uid())
  with check (profile_id = auth.uid());

-- ----------------------------------------------------------------------------
-- 3. Helper RPC to record acceptance cleanly
-- ----------------------------------------------------------------------------

create or replace function public.accept_policy_document(
  p_policy_document_id uuid,
  p_source_application text default 'hub',
  p_metadata           jsonb default '{}'::jsonb
)
returns uuid
language plpgsql
security definer
set search_path = public, private, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_id uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required to accept Terms and Conditions.'
      using errcode = '42501';
  end if;

  if not exists (
    select 1 from public.policy_documents
    where id = p_policy_document_id
  ) then
    raise exception 'Policy document not found.' using errcode = 'P0002';
  end if;

  insert into public.policy_acceptances (
    profile_id,
    policy_document_id,
    accepted_at,
    source_application,
    metadata
  ) values (
    v_user_id,
    p_policy_document_id,
    now(),
    p_source_application,
    coalesce(p_metadata, '{}'::jsonb)
  )
  on conflict (profile_id, policy_document_id) do update
  set accepted_at        = now(),
      source_application = excluded.source_application,
      metadata           = excluded.metadata
  returning id into v_id;

  return v_id;
end;
$$;

grant execute on function public.accept_policy_document(uuid, text, jsonb) to authenticated;

-- ----------------------------------------------------------------------------
-- 4. Seed Initial Versioned Terms & Conditions (Admin + Hub)
-- ----------------------------------------------------------------------------

insert into public.policy_documents (
  policy_key,
  version,
  title,
  audience,
  summary,
  content_url,
  content_markdown,
  effective_at,
  is_required
) values (
  'admin_terms',
  '1.0',
  'Bauhaven Admin & Staff Terms and Conditions',
  'admin',
  'Governs authorized access, data confidentiality, asset stewardship, and operational accountability on Bauhaven Admin (Web & Mobile).',
  'https://admin.bauhaven.com/terms',
  E'# Bauhaven Admin & Staff Terms and Conditions\n\n**Effective Date:** November 30, 2026  \n**Version:** 1.0  \n**Applies To:** Bauhaven Admin Web (`admin.bauhaven.com`) and Bauhaven Admin Mobile\n\n---\n\n## 1. Purpose & Authorized Access\nBauhaven Admin is an internal operations console operated by **Bauhaven Creative Technology ("Bauhaven")** for authorized administrators, programme managers, supervisors, finance officers, auditors, and staff. Access is strictly personal and granted solely according to your assigned Role-Based Access Control (RBAC) permissions. You may not share credentials, delegate your session, or attempt to access modules or records outside your authorized role.\n\n## 2. Confidentiality & Data Protection\nThrough Bauhaven Admin, you may access personal information of applicants, interns, apprentices, mentors, and staff, as well as financial records and internal Bauhaven documents. You agree to:\n- Use personal, academic, and financial records strictly for legitimate Bauhaven operational purposes.\n- Never copy, export, photograph, forward, or disclose confidential data or Bauhaven Asset Documents to unauthorized parties.\n- Respect all document classifications (`Internal`, `Confidential`, `Highly Confidential`) and expiration dates on shared files.\n- Report any suspected unauthorized access, lost device, or data breach to a Super Admin or Organisation Admin immediately.\n\n## 3. Bauhaven Assets, Documents & Intellectual Property\nAll internal documents, templates, brand kits, curricula, equipment registers, and digital assets uploaded to or shared through Bauhaven Admin remain the exclusive property of Bauhaven unless expressly stated otherwise. Access granted to specific folders or files is revocable at any time without prior notice.\n\n## 4. Operational Integrity & Audit Accountability\nActions taken inside Bauhaven Admin—including admissions decisions, attendance corrections, task evaluations, financial entries, user role changes, and document views/downloads—are recorded in immutable audit and activity logs. You agree to enter accurate, truthful, and timely records and never falsify attendance, grades, approvals, or financial ledgers.\n\n## 5. Account Security & Device Hygiene\nYou are responsible for safeguarding your login credentials, enabling biometric or device screen locks on mobile devices running Bauhaven Admin, and signing out on shared computers.\n\n## 6. Suspension, Revocation & Updates\nBauhaven reserves the right to suspend or revoke administrative access immediately upon role change, end of engagement, or breach of these Terms. When Bauhaven publishes an updated version of these Terms, you will be notified and required to review and accept the updated version to continue using Bauhaven Admin.\n\n## 7. Contact\nQuestions regarding these Terms, data privacy, or access permissions may be directed to Bauhaven Administration at **bauhaventc@gmail.com**.',
  '2026-11-30T00:00:00Z'::timestamptz,
  true
)
on conflict (policy_key, version) do update
set title            = excluded.title,
    audience         = excluded.audience,
    summary          = excluded.summary,
    content_url      = excluded.content_url,
    content_markdown = excluded.content_markdown,
    is_required      = excluded.is_required,
    updated_at       = now();

insert into public.policy_documents (
  policy_key,
  version,
  title,
  audience,
  summary,
  content_url,
  content_markdown,
  effective_at,
  is_required
) values (
  'hub_terms',
  '1.0',
  'Bauhaven Hub & Academy Terms and Conditions',
  'hub',
  'Governs learner, intern, and apprentice participation, submissions, attendance, shared materials, and conduct on Bauhaven Hub & Academy.',
  'https://hub.bauhaven.com/terms',
  E'# Bauhaven Hub & Academy Terms and Conditions\n\n**Effective Date:** November 30, 2026  \n**Version:** 1.0  \n**Applies To:** Bauhaven Hub Mobile and Bauhaven Academy Web (`hub.bauhaven.com`)\n\n---\n\n## 1. Acceptance & Programme Eligibility\nWelcome to **Bauhaven Hub**, the participant learning and studio portal operated by **Bauhaven Creative Technology ("Bauhaven")**. By activating your account, signing in, or using Bauhaven Hub or Bauhaven Academy Web, you agree to comply with these Terms and Conditions throughout your enrolment in any Bauhaven internship, apprenticeship, course, bootcamp, or holiday programme.\n\n## 2. Account Responsibility\nYour Bauhaven Hub account is issued personally to you. You agree to provide accurate profile and contact information, keep your password confidential, and promptly notify your Programme Coordinator if you suspect unauthorized access to your account.\n\n## 3. Code of Conduct & Academic Integrity\nAs a Bauhaven participant, you agree to:\n- Treat mentors, supervisors, staff, and fellow participants with respect and professionalism both online and at Bauhaven studio facilities.\n- Submit original work for tasks, projects, and assessments. Plagiarism, fabrication, or submitting another person''s work as your own may lead to disciplinary review or removal from the programme.\n- Attend scheduled sessions punctually and submit absence requests honestly and in advance whenever possible.\n\n## 4. Shared Resources & Bauhaven Documents\nProgramme materials, templates, readings, and any Bauhaven documents specifically shared with you are licensed solely for your personal educational and programme use. You may **not** redistribute, resell, publish publicly, or share private Bauhaven files or download links with non-enrolled individuals without written permission from Bauhaven.\n\n## 5. Submissions, Portfolio & Feedback\nYou retain ownership of original creative and technical work you create during your programme. By submitting work through Bauhaven Hub, you grant Bauhaven a non-exclusive license to review, grade, archive for programme verification, and—with appropriate attribution—feature exemplary projects in Bauhaven showcases unless you opt out in writing.\n\n## 6. Privacy & Platform Records\nBauhaven collects and maintains only the records necessary to run your programme, including your profile, attendance history, task submissions, mentor feedback, and access logs for shared Bauhaven documents. Your personal data is accessible only to you and authorized Bauhaven personnel under strict role-based controls.\n\n## 7. Suspension & Updates to These Terms\nFailure to abide by these Terms or Bauhaven programme policies may result in suspension of portal access or review of your enrolment status. Bauhaven may update these Terms from time to time; when a new version takes effect, you will be prompted to review and accept it to continue accessing Bauhaven Hub.\n\n## 8. Contact & Support\nFor questions about these Terms or your programme, reach out through the **Help & Support** section in Bauhaven Hub or contact **bauhaventc@gmail.com**.',
  '2026-11-30T00:00:00Z'::timestamptz,
  true
)
on conflict (policy_key, version) do update
set title            = excluded.title,
    audience         = excluded.audience,
    summary          = excluded.summary,
    content_url      = excluded.content_url,
    content_markdown = excluded.content_markdown,
    is_required      = excluded.is_required,
    updated_at       = now();

COMMIT;

notify pgrst, 'reload schema';
