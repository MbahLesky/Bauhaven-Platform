-- ============================================================================
-- 0055: Admin 360 User Profile Management (`admin_update_user_profile` RPC)
--
-- Allows Super Admins to update any user's profile details (full_name, phone,
-- bio, status, participant_profiles, staff_profiles) and Organisation Admins
-- to update their own profile or non-admin users' profiles.
--
-- Non-destructive: does not alter or drop any existing tables, rows, or policies.
-- ============================================================================

BEGIN;

CREATE OR REPLACE FUNCTION public.admin_update_user_profile(
  p_user_id uuid,
  p_full_name text DEFAULT NULL,
  p_phone text DEFAULT NULL,
  p_bio text DEFAULT NULL,
  p_status text DEFAULT NULL,
  p_update_participant_profile boolean DEFAULT false,
  p_institution_name text DEFAULT NULL,
  p_education_level text DEFAULT NULL,
  p_city text DEFAULT NULL,
  p_address_text text DEFAULT NULL,
  p_gender text DEFAULT NULL,
  p_date_of_birth date DEFAULT NULL,
  p_emergency_contact_name text DEFAULT NULL,
  p_emergency_contact_phone text DEFAULT NULL,
  p_update_staff_profile boolean DEFAULT false,
  p_job_title text DEFAULT NULL,
  p_department text DEFAULT NULL,
  p_staff_type text DEFAULT NULL,
  p_staff_code text DEFAULT NULL,
  p_start_date date DEFAULT NULL,
  p_end_date date DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, private, auth, pg_temp
AS $$
DECLARE
  v_caller_id uuid := auth.uid();
  v_caller_is_super_admin boolean := false;
  v_caller_is_org_admin boolean := false;
  v_target_is_admin boolean := false;
  v_target_is_super_admin boolean := false;
  v_remaining_super_admins integer := 0;
  v_target public.profiles%ROWTYPE;
  v_next_name text;
  v_next_status public.profile_status;
BEGIN
  -- 1. Authority check
  IF coalesce(auth.role(), '') = 'service_role'
     OR current_user = 'service_role'
     OR coalesce(auth.jwt() ->> 'role', '') = 'service_role' THEN
    v_caller_is_super_admin := true;
  ELSIF v_caller_id IS NOT NULL THEN
    SELECT EXISTS (
      SELECT 1
      FROM public.user_role_assignments ura
      JOIN public.roles r ON r.id = ura.role_id
      WHERE ura.user_id = v_caller_id
        AND public.is_assignment_active(ura)
        AND r.code IN ('super_admin', 'platform_admin')
    ) INTO v_caller_is_super_admin;

    SELECT EXISTS (
      SELECT 1
      FROM public.user_role_assignments ura
      JOIN public.roles r ON r.id = ura.role_id
      WHERE ura.user_id = v_caller_id
        AND public.is_assignment_active(ura)
        AND r.code = 'organisation_admin'
    ) INTO v_caller_is_org_admin;
  END IF;

  IF NOT (coalesce(v_caller_is_super_admin, false) OR coalesce(v_caller_is_org_admin, false)) THEN
    RAISE EXCEPTION 'Permission denied: Only administrators can edit user profiles.'
      USING errcode = '42501';
  END IF;

  -- 2. Load target profile
  SELECT * INTO v_target
  FROM public.profiles
  WHERE id = p_user_id;

  IF v_target.id IS NULL THEN
    RAISE EXCEPTION 'User profile not found.'
      USING errcode = 'P0002';
  END IF;

  -- 3. Check target admin roles
  SELECT EXISTS (
    SELECT 1
    FROM public.user_role_assignments ura
    JOIN public.roles r ON r.id = ura.role_id
    WHERE ura.user_id = p_user_id
      AND public.is_assignment_active(ura)
      AND r.code IN ('super_admin', 'platform_admin')
  ) INTO v_target_is_super_admin;

  SELECT EXISTS (
    SELECT 1
    FROM public.user_role_assignments ura
    JOIN public.roles r ON r.id = ura.role_id
    WHERE ura.user_id = p_user_id
      AND public.is_assignment_active(ura)
      AND r.code IN ('super_admin', 'platform_admin', 'organisation_admin')
  ) INTO v_target_is_admin;

  -- Organisation Admins may edit themselves or non-admin users only
  IF NOT coalesce(v_caller_is_super_admin, false)
     AND v_caller_id IS DISTINCT FROM p_user_id
     AND coalesce(v_target_is_admin, false) THEN
    RAISE EXCEPTION 'Permission denied: Only a Super Admin can edit other administrators.'
      USING errcode = '42501';
  END IF;

  -- 4. Validate name & status transitions
  v_next_name := CASE
    WHEN p_full_name IS NOT NULL THEN nullif(trim(p_full_name), '')
    ELSE v_target.full_name
  END;
  IF p_full_name IS NOT NULL AND v_next_name IS NULL THEN
    RAISE EXCEPTION 'Full name cannot be empty.'
      USING errcode = '22023';
  END IF;

  v_next_status := v_target.status;
  IF p_status IS NOT NULL AND trim(p_status) <> '' THEN
    IF trim(p_status) NOT IN ('pending', 'active', 'suspended', 'deactivated') THEN
      RAISE EXCEPTION 'Invalid account status "%".', p_status
        USING errcode = '22023';
    END IF;
    v_next_status := trim(p_status)::public.profile_status;

    IF v_next_status IN ('suspended', 'deactivated') THEN
      IF v_caller_id IS NOT NULL AND p_user_id = v_caller_id THEN
        RAISE EXCEPTION 'Cannot suspend or deactivate your own account.'
          USING errcode = '22023';
      END IF;

      IF v_target_is_super_admin THEN
        SELECT count(DISTINCT ura.user_id) INTO v_remaining_super_admins
        FROM public.user_role_assignments ura
        JOIN public.roles r ON r.id = ura.role_id
        WHERE r.code IN ('super_admin', 'platform_admin')
          AND ura.user_id <> p_user_id
          AND public.is_assignment_active(ura);

        IF coalesce(v_remaining_super_admins, 0) < 1 THEN
          RAISE EXCEPTION 'Cannot suspend or deactivate the last active Super Admin.'
            USING errcode = '22023';
        END IF;
      END IF;
    END IF;
  END IF;

  -- 5. Update core profile
  UPDATE public.profiles
  SET full_name = coalesce(v_next_name, full_name),
      phone = CASE WHEN p_phone IS NOT NULL THEN nullif(trim(p_phone), '') ELSE phone END,
      bio = CASE WHEN p_bio IS NOT NULL THEN nullif(trim(p_bio), '') ELSE bio END,
      status = v_next_status,
      updated_at = now()
  WHERE id = p_user_id;

  -- Keep auth.users display name metadata synchronized
  IF v_next_name IS NOT NULL AND v_next_name IS DISTINCT FROM v_target.full_name THEN
    BEGIN
      UPDATE auth.users
      SET raw_user_meta_data = coalesce(raw_user_meta_data, '{}'::jsonb)
          || jsonb_build_object('full_name', v_next_name)
      WHERE id = p_user_id;
    EXCEPTION WHEN OTHERS THEN
      NULL;
    END;
  END IF;

  -- 6. Optional participant profile upsert
  IF coalesce(p_update_participant_profile, false) THEN
    INSERT INTO public.participant_profiles (
      profile_id,
      institution_name,
      education_level,
      city,
      address_text,
      gender,
      date_of_birth,
      emergency_contact_name,
      emergency_contact_phone,
      bio
    ) VALUES (
      p_user_id,
      nullif(trim(coalesce(p_institution_name, '')), ''),
      nullif(trim(coalesce(p_education_level, '')), ''),
      nullif(trim(coalesce(p_city, '')), ''),
      nullif(trim(coalesce(p_address_text, '')), ''),
      nullif(trim(coalesce(p_gender, '')), ''),
      p_date_of_birth,
      nullif(trim(coalesce(p_emergency_contact_name, '')), ''),
      nullif(trim(coalesce(p_emergency_contact_phone, '')), ''),
      CASE WHEN p_bio IS NOT NULL THEN nullif(trim(p_bio), '') ELSE NULL END
    )
    ON CONFLICT (profile_id) DO UPDATE
    SET institution_name = excluded.institution_name,
        education_level = excluded.education_level,
        city = excluded.city,
        address_text = excluded.address_text,
        gender = excluded.gender,
        date_of_birth = excluded.date_of_birth,
        emergency_contact_name = excluded.emergency_contact_name,
        emergency_contact_phone = excluded.emergency_contact_phone,
        bio = coalesce(excluded.bio, participant_profiles.bio),
        updated_at = now();
  END IF;

  -- 7. Optional staff profile upsert
  IF coalesce(p_update_staff_profile, false) THEN
    IF p_staff_type IS NOT NULL
       AND trim(p_staff_type) <> ''
       AND trim(p_staff_type) NOT IN ('permanent', 'temporary', 'contractor') THEN
      RAISE EXCEPTION 'Invalid staff type "%".', p_staff_type
        USING errcode = '22023';
    END IF;

    INSERT INTO public.staff_profiles (
      profile_id,
      job_title,
      department,
      staff_type,
      staff_code,
      start_date,
      end_date
    ) VALUES (
      p_user_id,
      nullif(trim(coalesce(p_job_title, '')), ''),
      nullif(trim(coalesce(p_department, '')), ''),
      nullif(trim(coalesce(p_staff_type, '')), ''),
      nullif(trim(coalesce(p_staff_code, '')), ''),
      p_start_date,
      p_end_date
    )
    ON CONFLICT (profile_id) DO UPDATE
    SET job_title = excluded.job_title,
        department = excluded.department,
        staff_type = excluded.staff_type,
        staff_code = excluded.staff_code,
        start_date = excluded.start_date,
        end_date = excluded.end_date,
        updated_at = now();
  END IF;

  -- 8. Audit log entry
  BEGIN
    PERFORM public.log_audit_event(
      p_actor_id    => v_caller_id,
      p_action      => 'user.profile_updated',
      p_entity_type => 'user',
      p_entity_id   => p_user_id::text,
      p_before      => jsonb_build_object(
        'full_name', v_target.full_name,
        'phone', v_target.phone,
        'bio', v_target.bio,
        'status', v_target.status
      ),
      p_after       => jsonb_build_object(
        'full_name', coalesce(v_next_name, v_target.full_name),
        'phone', CASE WHEN p_phone IS NOT NULL THEN nullif(trim(p_phone), '') ELSE v_target.phone END,
        'bio', CASE WHEN p_bio IS NOT NULL THEN nullif(trim(p_bio), '') ELSE v_target.bio END,
        'status', v_next_status,
        'updated_participant_profile', coalesce(p_update_participant_profile, false),
        'updated_staff_profile', coalesce(p_update_staff_profile, false)
      ),
      p_outcome     => 'success'
    );
  EXCEPTION WHEN OTHERS THEN
    NULL;
  END;
END;
$$;

GRANT EXECUTE ON FUNCTION public.admin_update_user_profile(
  uuid, text, text, text, text,
  boolean, text, text, text, text, text, date, text, text,
  boolean, text, text, text, text, date, date
) TO authenticated, service_role;

COMMIT;

notify pgrst, 'reload schema';
