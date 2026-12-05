-- Push notifications. Tokens are written by the server only; the member app sends them through issue_checkin_token.

create function set_push_token(p_user uuid, p_hash text, p_token text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if p_token is null or char_length(p_token) > 4096 then raise exception 'INVALID_INPUT'; end if;
  update public.devices set push_token = p_token
  where user_id = p_user and device_hash = p_hash and active;
  if not found then raise exception 'WRONG_DEVICE'; end if;
end $$;

-- Called when Google reports a token as no longer valid.
create function clear_push_token(p_token text) returns void
language sql security definer set search_path = '' as
$$ update public.devices set push_token = null where push_token = p_token $$;

-- Unsent push messages for members who have a registered phone.
create function push_queue(p_limit int)
returns table (id uuid, user_id uuid, template text, data jsonb, push_token text)
language sql stable security definer set search_path = '' as $$
  select n.id, n.user_id, n.template, n.data, d.push_token
  from public.notifications n
  join public.devices d on d.user_id = n.user_id and d.active and d.push_token is not null
  where n.channel = 'push' and n.sent_at is null
  order by n.created_at
  limit p_limit
$$;

create function mark_notifications_sent(p_ids uuid[]) returns void
language sql security definer set search_path = '' as
$$ update public.notifications set sent_at = now() where id = any(p_ids) $$;

do $$ declare f regprocedure; begin
  for f in select p.oid::regprocedure from pg_proc p where p.pronamespace = 'public'::regnamespace
      and p.proname in ('set_push_token','clear_push_token','push_queue','mark_notifications_sent') loop
    execute format('revoke execute on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
end $$;
