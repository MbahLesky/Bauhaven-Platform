-- ============================================================================
-- 0056: Bauhaven Asset Documents, Folders, Versioning, Per-Person Access & Tracking
--
-- Extends the Assets domain with a secure document repository for Bauhaven's
-- internal files and links:
--   * Nested folders (`public.asset_folders`)
--   * Documents: uploaded files OR external links (`public.asset_documents`)
--   * Version history (`public.asset_document_versions` -> `public.storage_objects`)
--   * Granular per-person access grants on individual documents OR folders,
--     with optional expiration dates (`public.asset_document_access`)
--   * Activity & access tracking (`public.asset_document_events`)
--   * Private Storage bucket (`bauhaven-documents`) with RLS-enforced signed URLs
--
-- Security model:
--   * `documents.manage` (Super Admin, Organisation Admin, Asset Manager):
--       Full automatic access to view, upload, version, organize, share,
--       revoke, archive, and audit all Bauhaven documents and folders.
--   * `documents.audit` (Super Admin, Organisation Admin, Asset Manager, Auditor):
--       Read-only oversight of document metadata, grants, and activity logs.
--   * All other Staff roles and Hub/Learner users:
--       Zero default visibility. May ONLY view/download/open documents (or
--       folders) explicitly granted to their `profile_id` with non-expired access.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- 1. Private Storage Bucket for Bauhaven Documents
-- ----------------------------------------------------------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'bauhaven-documents',
  'bauhaven-documents',
  false,
  52428800, -- 50 MB max per file
  null      -- Allow PDFs, Office docs, spreadsheets, archives, images, text, etc.
)
on conflict (id) do update
  set public = false,
      file_size_limit = excluded.file_size_limit;

-- ----------------------------------------------------------------------------
-- 2. Granular RBAC Permissions (`documents.manage`, `documents.audit`)
-- ----------------------------------------------------------------------------

insert into public.permissions (code, domain, name, description, risk_level)
values
  (
    'documents.manage',
    'resources',
    'Manage Bauhaven documents',
    'Create folders, upload and version Bauhaven files/links, and grant or revoke user access.',
    'high'
  ),
  (
    'documents.audit',
    'resources',
    'Audit Bauhaven documents',
    'Read-only oversight of Bauhaven document catalog, access grants, and view/download logs.',
    'medium'
  )
on conflict (code) do nothing;

-- Super Admin, Platform Admin, Organisation Admin, Asset Manager -> manage + audit
insert into public.role_permissions (role_id, permission_id)
select r.id, p.id
from public.roles r
join public.permissions p on p.code in ('documents.manage', 'documents.audit')
where r.code in ('super_admin', 'platform_admin', 'organisation_admin', 'asset_manager')
on conflict do nothing;

-- Auditor -> read-only audit oversight
insert into public.role_permissions (role_id, permission_id)
select r.id, p.id
from public.roles r
join public.permissions p on p.code = 'documents.audit'
where r.code = 'auditor'
on conflict do nothing;

-- ----------------------------------------------------------------------------
-- 3. Core Tables
-- ----------------------------------------------------------------------------

create table if not exists public.asset_folders (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (length(trim(name)) > 0),
  description text,
  parent_id   uuid references public.asset_folders(id) on delete cascade,
  created_by  uuid references public.profiles(id) on delete set null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  deleted_at  timestamptz,
  check (parent_id is null or parent_id <> id)
);

create index if not exists asset_folders_parent_idx
  on public.asset_folders (parent_id, name)
  where deleted_at is null;

create table if not exists public.asset_documents (
  id              uuid primary key default gen_random_uuid(),
  folder_id       uuid references public.asset_folders(id) on delete set null,
  title           text not null check (length(trim(title)) > 0),
  description     text,
  kind            text not null check (kind in ('file', 'link')),
  classification  text not null default 'internal'
                  check (classification in ('public', 'internal', 'confidential', 'highly_confidential')),
  status          text not null default 'active'
                  check (status in ('active', 'archived')),
  current_version integer not null default 1 check (current_version >= 1),
  created_by      uuid references public.profiles(id) on delete set null,
  updated_by      uuid references public.profiles(id) on delete set null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create index if not exists asset_documents_folder_idx
  on public.asset_documents (folder_id, status, title)
  where deleted_at is null;

create table if not exists public.asset_document_versions (
  id                uuid primary key default gen_random_uuid(),
  document_id       uuid not null references public.asset_documents(id) on delete cascade,
  version_number    integer not null check (version_number >= 1),
  storage_object_id uuid references public.storage_objects(id) on delete set null,
  external_url      text,
  change_note       text,
  uploaded_by       uuid references public.profiles(id) on delete set null,
  created_at        timestamptz not null default now(),
  unique (document_id, version_number),
  check (
    (storage_object_id is not null and external_url is null)
    or (storage_object_id is null and external_url is not null and length(trim(external_url)) > 0)
  )
);

create index if not exists asset_document_versions_doc_idx
  on public.asset_document_versions (document_id, version_number desc);

create index if not exists asset_document_versions_storage_idx
  on public.asset_document_versions (storage_object_id)
  where storage_object_id is not null;

create table if not exists public.asset_document_access (
  id          uuid primary key default gen_random_uuid(),
  document_id uuid references public.asset_documents(id) on delete cascade,
  folder_id   uuid references public.asset_folders(id) on delete cascade,
  profile_id  uuid not null references public.profiles(id) on delete cascade,
  granted_by  uuid references public.profiles(id) on delete set null,
  expires_at  timestamptz,
  note        text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  check (
    (document_id is not null and folder_id is null)
    or (document_id is null and folder_id is not null)
  )
);

create unique index if not exists asset_document_access_doc_profile_uidx
  on public.asset_document_access (document_id, profile_id)
  where document_id is not null;

create unique index if not exists asset_document_access_folder_profile_uidx
  on public.asset_document_access (folder_id, profile_id)
  where folder_id is not null;

create index if not exists asset_document_access_profile_idx
  on public.asset_document_access (profile_id, expires_at);

create table if not exists public.asset_document_events (
  id                uuid primary key default gen_random_uuid(),
  document_id       uuid references public.asset_documents(id) on delete cascade,
  folder_id         uuid references public.asset_folders(id) on delete cascade,
  version_number    integer,
  actor_id          uuid references public.profiles(id) on delete set null,
  target_profile_id uuid references public.profiles(id) on delete set null,
  event_type        text not null check (
    event_type in (
      'folder_created',
      'folder_updated',
      'folder_deleted',
      'uploaded',
      'version_added',
      'link_created',
      'link_updated',
      'restored_version',
      'archived',
      'unarchived',
      'deleted',
      'access_granted',
      'access_revoked',
      'viewed',
      'downloaded',
      'link_opened'
    )
  ),
  metadata          jsonb not null default '{}'::jsonb,
  created_at        timestamptz not null default now()
);

create index if not exists asset_document_events_doc_idx
  on public.asset_document_events (document_id, created_at desc);

create index if not exists asset_document_events_actor_idx
  on public.asset_document_events (actor_id, created_at desc);

-- updated_at triggers
do $$
declare
  t text;
begin
  if exists (
    select 1 from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where p.proname = 'set_updated_at' and n.nspname = 'public'
  ) then
    foreach t in array array['asset_folders', 'asset_documents', 'asset_document_access'] loop
      execute format('drop trigger if exists %I_set_updated_at on public.%I', t, t);
      execute format(
        'create trigger %I_set_updated_at before update on public.%I
           for each row execute function public.set_updated_at()', t, t
      );
    end loop;
  end if;
end $$;

-- ----------------------------------------------------------------------------
-- 4. Non-Recursive SECURITY DEFINER Authorization Helpers
-- ----------------------------------------------------------------------------

create or replace function private.can_manage_asset_documents()
returns boolean
language sql
stable
security definer
set search_path = public, private, pg_temp
as $$
  select private.has_permission('documents.manage');
$$;

create or replace function private.can_audit_asset_documents()
returns boolean
language sql
stable
security definer
set search_path = public, private, pg_temp
as $$
  select private.has_permission('documents.manage')
      or private.has_permission('documents.audit');
$$;

-- Checks whether auth.uid() has an active (non-expired) grant on target_folder_id
-- or any of its non-deleted ancestor folders.
create or replace function private.has_asset_folder_grant(target_folder_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, private, pg_temp
as $$
  with recursive ancestors(id, parent_id, depth) as (
    select f.id, f.parent_id, 0
    from public.asset_folders f
    where f.id = target_folder_id
      and f.deleted_at is null
    union all
    select p.id, p.parent_id, a.depth + 1
    from public.asset_folders p
    join ancestors a on p.id = a.parent_id
    where p.deleted_at is null
      and a.depth < 16
  )
  select exists (
    select 1
    from public.asset_document_access g
    join ancestors a on a.id = g.folder_id
    where g.profile_id = auth.uid()
      and (g.expires_at is null or g.expires_at > now())
  );
$$;

-- True when the caller may view/open/download a specific asset document.
create or replace function private.can_view_asset_document(target_document_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, private, pg_temp
as $$
  select
    case
      when auth.uid() is null then false
      when private.can_audit_asset_documents() then true
      else exists (
        select 1
        from public.asset_documents d
        where d.id = target_document_id
          and d.deleted_at is null
          and d.status = 'active'
          and (
            exists (
              select 1
              from public.asset_document_access g
              where g.document_id = d.id
                and g.profile_id = auth.uid()
                and (g.expires_at is null or g.expires_at > now())
            )
            or (
              d.folder_id is not null
              and private.has_asset_folder_grant(d.folder_id)
            )
          )
      )
    end;
$$;

-- True when the caller may see a folder row (either full access, direct/inherited
-- folder grant, OR an active grant to any descendant folder/document so navigation
-- breadcrumbs work cleanly without exposing sibling items).
create or replace function private.can_view_asset_folder(target_folder_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, private, pg_temp
as $$
  select
    case
      when auth.uid() is null then false
      when private.can_audit_asset_documents() then true
      when private.has_asset_folder_grant(target_folder_id) then true
      else (
        with recursive subtree(id, depth) as (
          select f.id, 0
          from public.asset_folders f
          where f.id = target_folder_id
            and f.deleted_at is null
          union all
          select c.id, s.depth + 1
          from public.asset_folders c
          join subtree s on c.parent_id = s.id
          where c.deleted_at is null
            and s.depth < 16
        )
        select exists (
          select 1
          from public.asset_document_access g
          join subtree s on s.id = g.folder_id
          where g.profile_id = auth.uid()
            and (g.expires_at is null or g.expires_at > now())
        )
        or exists (
          select 1
          from public.asset_documents d
          join subtree s on s.id = d.folder_id
          join public.asset_document_access g on g.document_id = d.id
          where d.deleted_at is null
            and d.status = 'active'
            and g.profile_id = auth.uid()
            and (g.expires_at is null or g.expires_at > now())
        )
      )
    end;
$$;

-- True when a storage_objects row backs an asset document version the caller can view.
create or replace function private.can_view_asset_storage_object(target_storage_object_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, private, pg_temp
as $$
  select
    case
      when auth.uid() is null then false
      when private.can_audit_asset_documents() then true
      else exists (
        select 1
        from public.asset_document_versions v
        where v.storage_object_id = target_storage_object_id
          and private.can_view_asset_document(v.document_id)
      )
    end;
$$;

-- Validates storage.objects paths inside 'bauhaven-documents'.
-- Path convention: '<document_uuid>/v<version>/<filename>'
create or replace function private.can_access_document_bucket_path(object_name text)
returns boolean
language plpgsql
stable
security definer
set search_path = public, private, pg_temp
as $$
declare
  first_segment text;
  doc_uuid uuid;
begin
  if auth.uid() is null then
    return false;
  end if;

  if private.can_audit_asset_documents() then
    return true;
  end if;

  first_segment := split_part(coalesce(object_name, ''), '/', 1);
  if first_segment !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$' then
    return false;
  end if;

  doc_uuid := first_segment::uuid;
  return private.can_view_asset_document(doc_uuid);
end;
$$;

revoke execute on function private.can_manage_asset_documents() from public;
revoke execute on function private.can_audit_asset_documents() from public;
revoke execute on function private.has_asset_folder_grant(uuid) from public;
revoke execute on function private.can_view_asset_document(uuid) from public;
revoke execute on function private.can_view_asset_folder(uuid) from public;
revoke execute on function private.can_view_asset_storage_object(uuid) from public;
revoke execute on function private.can_access_document_bucket_path(text) from public;

grant execute on function private.can_manage_asset_documents() to authenticated, anon;
grant execute on function private.can_audit_asset_documents() to authenticated, anon;
grant execute on function private.has_asset_folder_grant(uuid) to authenticated, anon;
grant execute on function private.can_view_asset_document(uuid) to authenticated, anon;
grant execute on function private.can_view_asset_folder(uuid) to authenticated, anon;
grant execute on function private.can_view_asset_storage_object(uuid) to authenticated, anon;
grant execute on function private.can_access_document_bucket_path(text) to authenticated, anon;

-- ----------------------------------------------------------------------------
-- 5. Row Level Security Policies & Table Grants
-- ----------------------------------------------------------------------------

alter table public.asset_folders           enable row level security;
alter table public.asset_documents         enable row level security;
alter table public.asset_document_versions enable row level security;
alter table public.asset_document_access   enable row level security;
alter table public.asset_document_events   enable row level security;

grant select, insert, update, delete on table public.asset_folders to authenticated;
grant select, insert, update, delete on table public.asset_documents to authenticated;
grant select, insert, update, delete on table public.asset_document_versions to authenticated;
grant select, insert, update, delete on table public.asset_document_access to authenticated;
grant select, insert on table public.asset_document_events to authenticated;
grant select, insert, update, delete on table public.storage_objects to authenticated;

-- asset_folders
drop policy if exists asset_folders_select on public.asset_folders;
create policy asset_folders_select on public.asset_folders
  for select to authenticated
  using (deleted_at is null and private.can_view_asset_folder(id));

drop policy if exists asset_folders_manage on public.asset_folders;
create policy asset_folders_manage on public.asset_folders
  for all to authenticated
  using (private.can_manage_asset_documents())
  with check (private.can_manage_asset_documents());

-- asset_documents
drop policy if exists asset_documents_select on public.asset_documents;
create policy asset_documents_select on public.asset_documents
  for select to authenticated
  using (deleted_at is null and private.can_view_asset_document(id));

drop policy if exists asset_documents_manage on public.asset_documents;
create policy asset_documents_manage on public.asset_documents
  for all to authenticated
  using (private.can_manage_asset_documents())
  with check (private.can_manage_asset_documents());

-- asset_document_versions
drop policy if exists asset_document_versions_select on public.asset_document_versions;
create policy asset_document_versions_select on public.asset_document_versions
  for select to authenticated
  using (private.can_view_asset_document(document_id));

drop policy if exists asset_document_versions_manage on public.asset_document_versions;
create policy asset_document_versions_manage on public.asset_document_versions
  for all to authenticated
  using (private.can_manage_asset_documents())
  with check (private.can_manage_asset_documents());

-- asset_document_access
drop policy if exists asset_document_access_select on public.asset_document_access;
create policy asset_document_access_select on public.asset_document_access
  for select to authenticated
  using (
    private.can_audit_asset_documents()
    or (profile_id = auth.uid() and (expires_at is null or expires_at > now()))
  );

drop policy if exists asset_document_access_manage on public.asset_document_access;
create policy asset_document_access_manage on public.asset_document_access
  for all to authenticated
  using (private.can_manage_asset_documents())
  with check (private.can_manage_asset_documents());

-- asset_document_events (admins + auditors read full audit history; users can see own events)
drop policy if exists asset_document_events_select on public.asset_document_events;
create policy asset_document_events_select on public.asset_document_events
  for select to authenticated
  using (
    private.can_audit_asset_documents()
    or actor_id = auth.uid()
  );

drop policy if exists asset_document_events_insert on public.asset_document_events;
create policy asset_document_events_insert on public.asset_document_events
  for insert to authenticated
  with check (
    actor_id = auth.uid()
    and (
      private.can_manage_asset_documents()
      or (
        document_id is not null
        and event_type in ('viewed', 'downloaded', 'link_opened')
        and private.can_view_asset_document(document_id)
      )
    )
  );

-- Additive storage_objects policies for Bauhaven asset documents
drop policy if exists storage_objects_select_asset_documents on public.storage_objects;
create policy storage_objects_select_asset_documents on public.storage_objects
  for select to authenticated
  using (
    deleted_at is null
    and bucket_name = 'bauhaven-documents'
    and private.can_view_asset_storage_object(id)
  );

drop policy if exists storage_objects_manage_asset_documents on public.storage_objects;
create policy storage_objects_manage_asset_documents on public.storage_objects
  for all to authenticated
  using (
    bucket_name = 'bauhaven-documents'
    and private.can_manage_asset_documents()
  )
  with check (
    bucket_name = 'bauhaven-documents'
    and private.can_manage_asset_documents()
  );

-- Storage bucket RLS policies on storage.objects
drop policy if exists bauhaven_documents_select on storage.objects;
create policy bauhaven_documents_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'bauhaven-documents'
    and private.can_access_document_bucket_path(name)
  );

drop policy if exists bauhaven_documents_insert on storage.objects;
create policy bauhaven_documents_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'bauhaven-documents'
    and private.can_manage_asset_documents()
  );

drop policy if exists bauhaven_documents_update on storage.objects;
create policy bauhaven_documents_update on storage.objects
  for update to authenticated
  using (
    bucket_id = 'bauhaven-documents'
    and private.can_manage_asset_documents()
  )
  with check (
    bucket_id = 'bauhaven-documents'
    and private.can_manage_asset_documents()
  );

drop policy if exists bauhaven_documents_delete on storage.objects;
create policy bauhaven_documents_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'bauhaven-documents'
    and private.can_manage_asset_documents()
  );

-- ----------------------------------------------------------------------------
-- 6. Atomic Operational RPCs (Access Grants, Revocation, Tracking, Versioning)
-- ----------------------------------------------------------------------------

-- Grant (or update) access to a document or folder for a specific user,
-- log the event, and send an in-app notification to the recipient.
create or replace function public.grant_asset_document_access(
  p_profile_id  uuid,
  p_document_id uuid default null,
  p_folder_id   uuid default null,
  p_expires_at  timestamptz default null,
  p_note        text default null
)
returns uuid
language plpgsql
security definer
set search_path = public, private, pg_temp
as $$
declare
  v_caller_id uuid := auth.uid();
  v_access_id uuid;
  v_target_title text;
  v_entity_type text;
  v_entity_id uuid;
begin
  if not private.can_manage_asset_documents() then
    raise exception 'Permission denied: You cannot manage document access.'
      using errcode = '42501';
  end if;

  if (p_document_id is null and p_folder_id is null)
     or (p_document_id is not null and p_folder_id is not null) then
    raise exception 'Provide exactly one of p_document_id or p_folder_id.'
      using errcode = '22023';
  end if;

  if p_document_id is not null then
    select title into v_target_title
    from public.asset_documents
    where id = p_document_id and deleted_at is null;

    if v_target_title is null then
      raise exception 'Document not found.' using errcode = 'P0002';
    end if;

    insert into public.asset_document_access (
      document_id, profile_id, granted_by, expires_at, note
    ) values (
      p_document_id, p_profile_id, v_caller_id, p_expires_at, nullif(trim(coalesce(p_note, '')), '')
    )
    on conflict (document_id, profile_id) where document_id is not null
    do update set
      granted_by = excluded.granted_by,
      expires_at = excluded.expires_at,
      note       = excluded.note,
      updated_at = now()
    returning id into v_access_id;

    v_entity_type := 'asset_document';
    v_entity_id := p_document_id;
  else
    select name into v_target_title
    from public.asset_folders
    where id = p_folder_id and deleted_at is null;

    if v_target_title is null then
      raise exception 'Folder not found.' using errcode = 'P0002';
    end if;

    insert into public.asset_document_access (
      folder_id, profile_id, granted_by, expires_at, note
    ) values (
      p_folder_id, p_profile_id, v_caller_id, p_expires_at, nullif(trim(coalesce(p_note, '')), '')
    )
    on conflict (folder_id, profile_id) where folder_id is not null
    do update set
      granted_by = excluded.granted_by,
      expires_at = excluded.expires_at,
      note       = excluded.note,
      updated_at = now()
    returning id into v_access_id;

    v_entity_type := 'asset_folder';
    v_entity_id := p_folder_id;
  end if;

  insert into public.asset_document_events (
    document_id, folder_id, actor_id, target_profile_id, event_type, metadata
  ) values (
    p_document_id,
    p_folder_id,
    v_caller_id,
    p_profile_id,
    'access_granted',
    jsonb_build_object(
      'expires_at', p_expires_at,
      'note', nullif(trim(coalesce(p_note, '')), ''),
      'title', v_target_title
    )
  );

  -- Record an in-app notification for the recipient (best-effort)
  if p_profile_id is distinct from v_caller_id then
    begin
      insert into public.notifications (
        recipient_id,
        type,
        title,
        body,
        related_entity_type,
        related_entity_id,
        channel,
        status,
        sent_at
      ) values (
        p_profile_id,
        'document_shared',
        case when p_document_id is not null then 'Document shared with you' else 'Folder shared with you' end,
        case
          when p_document_id is not null then format('You have been granted access to "%s".', v_target_title)
          else format('You have been granted access to the "%s" folder.', v_target_title)
        end,
        v_entity_type,
        v_entity_id,
        'in_app',
        'delivered',
        now()
      );
    exception when others then
      null;
    end;
  end if;

  return v_access_id;
end;
$$;

-- Revoke an access grant and record the audit event.
create or replace function public.revoke_asset_document_access(p_access_id uuid)
returns void
language plpgsql
security definer
set search_path = public, private, pg_temp
as $$
declare
  v_row public.asset_document_access%ROWTYPE;
begin
  if not private.can_manage_asset_documents() then
    raise exception 'Permission denied: You cannot manage document access.'
      using errcode = '42501';
  end if;

  select * into v_row
  from public.asset_document_access
  where id = p_access_id;

  if v_row.id is null then
    return;
  end if;

  delete from public.asset_document_access where id = p_access_id;

  insert into public.asset_document_events (
    document_id, folder_id, actor_id, target_profile_id, event_type, metadata
  ) values (
    v_row.document_id,
    v_row.folder_id,
    auth.uid(),
    v_row.profile_id,
    'access_revoked',
    jsonb_build_object('revoked_access_id', p_access_id)
  );
end;
$$;

-- Record a view, download, or link-open event safely from any authorized client.
create or replace function public.record_asset_document_event(
  p_document_id    uuid,
  p_event_type     text,
  p_version_number integer default null,
  p_metadata       jsonb default '{}'::jsonb
)
returns void
language plpgsql
security definer
set search_path = public, private, pg_temp
as $$
declare
  v_current_ver integer;
begin
  if auth.uid() is null then
    raise exception 'Authentication required.' using errcode = '42501';
  end if;

  if p_event_type not in ('viewed', 'downloaded', 'link_opened') then
    if not private.can_manage_asset_documents() then
      raise exception 'Permission denied for event type "%".', p_event_type using errcode = '42501';
    end if;
  else
    if not private.can_view_asset_document(p_document_id) then
      raise exception 'Permission denied: You do not have access to this document.' using errcode = '42501';
    end if;
  end if;

  select current_version into v_current_ver
  from public.asset_documents
  where id = p_document_id;

  insert into public.asset_document_events (
    document_id,
    version_number,
    actor_id,
    event_type,
    metadata
  ) values (
    p_document_id,
    coalesce(p_version_number, v_current_ver),
    auth.uid(),
    p_event_type,
    coalesce(p_metadata, '{}'::jsonb)
  );
end;
$$;

-- Restore an earlier version of a document as the active current_version.
create or replace function public.set_asset_document_current_version(
  p_document_id    uuid,
  p_version_number integer
)
returns void
language plpgsql
security definer
set search_path = public, private, pg_temp
as $$
begin
  if not private.can_manage_asset_documents() then
    raise exception 'Permission denied: You cannot manage document versions.'
      using errcode = '42501';
  end if;

  if not exists (
    select 1 from public.asset_document_versions
    where document_id = p_document_id
      and version_number = p_version_number
  ) then
    raise exception 'Version % not found for document.', p_version_number
      using errcode = 'P0002';
  end if;

  update public.asset_documents
  set current_version = p_version_number,
      updated_by = auth.uid(),
      updated_at = now()
  where id = p_document_id;

  insert into public.asset_document_events (
    document_id, version_number, actor_id, event_type, metadata
  ) values (
    p_document_id,
    p_version_number,
    auth.uid(),
    'restored_version',
    jsonb_build_object('restored_to_version', p_version_number)
  );
end;
$$;

grant execute on function public.grant_asset_document_access(uuid, uuid, uuid, timestamptz, text) to authenticated;
grant execute on function public.revoke_asset_document_access(uuid) to authenticated;
grant execute on function public.record_asset_document_event(uuid, text, integer, jsonb) to authenticated;
grant execute on function public.set_asset_document_current_version(uuid, integer) to authenticated;

COMMIT;

notify pgrst, 'reload schema';
