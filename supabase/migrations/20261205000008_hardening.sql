-- Security review fixes.

-- Managers could insert any user id as staff and then read that person's name and phone.
-- Staff are now added only through add_gym_staff; managers may just switch reception staff on and off.
drop policy manage on gym_staff;
create policy admin on gym_staff for all to authenticated using (is_admin()) with check (is_admin());
create policy manage on gym_staff for update to authenticated
  using (role = 'staff' and gym_id in (select manager_gym_ids()))
  with check (role = 'staff' and gym_id in (select manager_gym_ids()));

create function guard_staff_fields() returns trigger
language plpgsql set search_path = '' as $$
begin
  if auth.uid() is not null and not public.is_admin()
     and (new.user_id, new.gym_id, new.role) is distinct from (old.user_id, old.gym_id, old.role) then
    raise exception 'ADMIN_ONLY';
  end if;
  return new;
end $$;
revoke execute on function guard_staff_fields() from public, anon, authenticated;
create trigger gym_staff_guard before update on gym_staff for each row execute function guard_staff_fields();

-- Gender and birth date decide women-only access and the age limit, so a member sets them once.
create function guard_identity_fields() returns trigger
language plpgsql set search_path = '' as $$
begin
  if auth.uid() = old.user_id and not public.is_admin()
     and ((old.gender is not null and new.gender is distinct from old.gender)
       or (old.dob is not null and new.dob is distinct from old.dob)) then
    raise exception 'LOCKED_FIELD';
  end if;
  return new;
end $$;
revoke execute on function guard_identity_fields() from public, anon, authenticated;
create trigger profiles_identity before update of gender, dob on profiles
for each row execute function guard_identity_fields();

create function admin_correct_identity(p_user uuid, p_gender public.gender, p_dob date) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform public.require_admin();
  update public.profiles set gender = p_gender, dob = p_dob where user_id = p_user and deleted_at is null;
  if not found then raise exception 'MEMBER_NOT_FOUND'; end if;
  perform public.audit_note('CORRECT_IDENTITY', 'profiles', p_user::text,
    jsonb_build_object('gender', p_gender, 'dob', p_dob));
end $$;
revoke execute on function admin_correct_identity(uuid, public.gender, date) from public, anon;
grant execute on function admin_correct_identity(uuid, public.gender, date) to authenticated, service_role;
