-- ============================================================================
-- 0054: Fix RLS Infinite Recursion (42P17) on finance_payments &
--       finance_payment_allocations, and add Participant Delete RPC & Policies
--
-- Root cause of 42P17:
--   Migration 0053 added cross-table inline subqueries between
--   `finance_payments_read` (reads `finance_payment_allocations`) and
--   `finance_payment_allocations_read` (reads `finance_payments`).
--   PostgreSQL evaluates all OR branches during planning, causing immediate
--   `42P17: infinite recursion detected in policy for relation "finance_payments"`
--   on EVERY SELECT or INSERT ... RETURNING on `finance_payments` and
--   `finance_payment_allocations` (blocking participant payment recording,
--   payment history, receipts, and learner tuition views).
--
-- Fix:
--   Follows the exact SECURITY DEFINER `private.*` helper pattern established
--   in migration 0032 (`0032_fix_participant_policy_recursion_and_grants.sql`)
--   so RLS policies never query other RLS-protected finance tables inline.
--   Also adds DELETE RLS policies and an atomic `finance_delete_legacy_participant`
--   RPC so Finance Managers and Super Admins can safely delete legacy
--   participant records along with their linked charges/payments/receipts.
-- ============================================================================

BEGIN;

-- ---------------------------------------------------------------------------
-- 1. Non-recursive SECURITY DEFINER ownership helpers in `private`
-- ---------------------------------------------------------------------------

create or replace function private.owns_finance_charge(target_charge_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1
    from public.finance_participant_charges c
    left join public.enrolments e on e.id = c.enrolment_id
    left join public.finance_legacy_participants lp on lp.id = c.legacy_participant_id
    where c.id = target_charge_id
      and (e.profile_id = auth.uid() or lp.profile_id = auth.uid())
  );
$$;

create or replace function private.owns_finance_payment(target_payment_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1
    from public.finance_payments p
    where p.id = target_payment_id
      and p.payer_profile_id = auth.uid()
  )
  or exists (
    select 1
    from public.finance_payment_allocations a
    join public.finance_participant_charges c on c.id = a.charge_id
    left join public.enrolments e on e.id = c.enrolment_id
    left join public.finance_legacy_participants lp on lp.id = c.legacy_participant_id
    where a.payment_id = target_payment_id
      and (e.profile_id = auth.uid() or lp.profile_id = auth.uid())
  );
$$;

revoke execute on function private.owns_finance_charge(uuid) from public;
revoke execute on function private.owns_finance_payment(uuid) from public;

-- Granted to anon too (matching migration 0032) so unauthenticated reads
-- evaluate to false and return 0 rows instead of raising 42501.
grant execute on function private.owns_finance_charge(uuid) to authenticated, anon;
grant execute on function private.owns_finance_payment(uuid) to authenticated, anon;

-- ---------------------------------------------------------------------------
-- 2. Rebuild finance SELECT policies with zero cross-table RLS recursion
-- ---------------------------------------------------------------------------

drop policy if exists finance_participant_charges_read on public.finance_participant_charges;
create policy finance_participant_charges_read on public.finance_participant_charges
  for select using (
    private.has_permission('finance.charges.read')
    or private.has_permission('finance.participants.read')
    or private.owns_finance_charge(id)
  );

drop policy if exists finance_payments_read on public.finance_payments;
create policy finance_payments_read on public.finance_payments
  for select using (
    private.has_permission('finance.payments.read')
    or payer_profile_id = auth.uid()
    or private.owns_finance_payment(id)
  );

drop policy if exists finance_payment_allocations_read on public.finance_payment_allocations;
create policy finance_payment_allocations_read on public.finance_payment_allocations
  for select using (
    private.has_permission('finance.payments.read')
    or private.has_permission('finance.charges.read')
    or private.owns_finance_payment(payment_id)
    or private.owns_finance_charge(charge_id)
  );

drop policy if exists finance_receipts_read on public.finance_receipts;
create policy finance_receipts_read on public.finance_receipts
  for select using (
    private.has_permission('finance.payments.read')
    or private.owns_finance_payment(payment_id)
  );

-- ---------------------------------------------------------------------------
-- 3. Table/sequence grants + DELETE policies for participant management
-- ---------------------------------------------------------------------------

grant select, insert, update, delete on table public.finance_legacy_participants to authenticated;
grant select, insert, update, delete on table public.finance_participant_charges to authenticated;
grant select, insert, update, delete on table public.finance_payments to authenticated;
grant select, insert, update, delete on table public.finance_payment_allocations to authenticated;
grant select, insert, update, delete on table public.finance_receipts to authenticated;
grant usage, select on all sequences in schema public to authenticated;

drop policy if exists finance_legacy_participants_delete on public.finance_legacy_participants;
create policy finance_legacy_participants_delete on public.finance_legacy_participants
  for delete using (private.has_permission('finance.charges.manage'));

drop policy if exists finance_participant_charges_delete on public.finance_participant_charges;
create policy finance_participant_charges_delete on public.finance_participant_charges
  for delete using (private.has_permission('finance.charges.manage'));

-- Additive SELECT policy on public.profiles so Finance Managers & Super Admins
-- can always list/link database users in bauhaven_ft without touching existing policies.
drop policy if exists profiles_select_finance on public.profiles;
create policy profiles_select_finance on public.profiles
  for select using (
    private.has_permission('finance.participants.read')
    or private.has_permission('finance.charges.read')
    or private.has_permission('finance.dashboard.read')
  );

-- ---------------------------------------------------------------------------
-- 4. Atomic SECURITY DEFINER RPC to delete a legacy participant cleanly
--    (unlinks charge_id/legacy_participant_id on income & invoices, removes
--     receipts/allocations/payments/charges for this participant, logs an
--     audit event with the full before_data snapshot, and deletes the row)
-- ---------------------------------------------------------------------------

create or replace function public.finance_delete_legacy_participant(
  p_participant_id uuid
) returns void
language plpgsql
security definer
set search_path = public, private, pg_temp
as $$
declare
  v_participant public.finance_legacy_participants;
  v_charge_ids uuid[];
  v_payment_ids uuid[];
begin
  if not private.has_permission('finance.charges.manage') then
    raise exception 'Permission denied: Only a Finance Manager or Super Admin can delete participants.'
      using errcode = '42501';
  end if;

  select * into v_participant
  from public.finance_legacy_participants
  where id = p_participant_id;

  if v_participant.id is null then
    raise exception 'Participant record not found.'
      using errcode = 'P0002';
  end if;

  select coalesce(array_agg(id), '{}') into v_charge_ids
  from public.finance_participant_charges
  where legacy_participant_id = p_participant_id;

  select coalesce(array_agg(distinct id), '{}') into v_payment_ids
  from public.finance_payments
  where legacy_participant_id = p_participant_id
     or id in (
       select payment_id
       from public.finance_payment_allocations
       where charge_id = any(v_charge_ids)
     );

  -- Detach foreign keys on income & invoices without deleting financial ledger history
  update public.finance_income
  set charge_id = null
  where charge_id = any(v_charge_ids);

  update public.finance_income
  set legacy_participant_id = null
  where legacy_participant_id = p_participant_id;

  update public.finance_invoices
  set charge_id = null
  where charge_id = any(v_charge_ids);

  -- Remove participant-owned receipts, allocations, payments, and charges
  delete from public.finance_receipts
  where payment_id = any(v_payment_ids);

  delete from public.finance_payment_allocations
  where payment_id = any(v_payment_ids)
     or charge_id = any(v_charge_ids);

  delete from public.finance_payments
  where id = any(v_payment_ids);

  delete from public.finance_participant_charges
  where id = any(v_charge_ids);

  delete from public.finance_legacy_participants
  where id = p_participant_id;

  insert into public.finance_transaction_events (
    event_type, entity_type, entity_id, actor_id, before_data, after_data, source_system
  ) values (
    'deleted_participant',
    'finance_legacy_participants',
    p_participant_id,
    auth.uid(),
    to_jsonb(v_participant),
    jsonb_build_object(
      'deleted_charges_count', coalesce(array_length(v_charge_ids, 1), 0),
      'deleted_payments_count', coalesce(array_length(v_payment_ids, 1), 0)
    ),
    'bauhaven_ft'
  );
end;
$$;

grant execute on function public.finance_delete_legacy_participant(uuid) to authenticated;

COMMIT;

-- Force PostgREST to reload schema cache immediately so RPC is callable without PGRST202
notify pgrst, 'reload schema';
