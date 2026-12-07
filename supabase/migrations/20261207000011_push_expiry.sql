-- A push that has failed for an hour is dropped from the queue, so it is not retried every minute for ever.
-- The messages are time sensitive ("checked in", "confirm your visit"), so a later delivery is no use.
create or replace function push_queue(p_limit int)
returns table (id uuid, user_id uuid, template text, data jsonb, push_token text)
language sql stable security definer set search_path = '' as $$
  select n.id, n.user_id, n.template, n.data, d.push_token
  from public.notifications n
  join public.devices d on d.user_id = n.user_id and d.active and d.push_token is not null
  where n.channel = 'push' and n.sent_at is null and n.created_at > now() - interval '1 hour'
  order by n.created_at
  limit p_limit
$$;
