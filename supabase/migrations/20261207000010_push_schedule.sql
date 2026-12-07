-- Sends waiting push notifications every minute.
-- Needs two Vault secrets, set once per project (never in git): project_url and cron_secret.
-- Without them nothing is called.

create function dispatch_push() returns void
language plpgsql security definer set search_path = '' as $$
declare v_url text; v_secret text;
begin
  -- Most minutes have nothing to send, so no Edge Function call is spent on them.
  if not exists (select 1 from public.push_queue(1)) then return; end if;
  select decrypted_secret into v_url from vault.decrypted_secrets where name = 'project_url';
  select decrypted_secret into v_secret from vault.decrypted_secrets where name = 'cron_secret';
  if v_url is null or v_secret is null then return; end if;
  perform net.http_post(
    url := v_url || '/functions/v1/send_notifications',
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-cron-secret', v_secret),
    body := '{}'::jsonb
  );
end $$;

revoke execute on function dispatch_push() from public, anon, authenticated;

-- The test database has neither extension, so only the function is created there.
do $$ begin
  if (select count(*) from pg_available_extensions where name in ('pg_cron', 'pg_net')) < 2 then return; end if;
  create extension if not exists pg_cron;
  create extension if not exists pg_net;
  perform cron.schedule('send-push', '* * * * *', 'select public.dispatch_push()');
end $$;
