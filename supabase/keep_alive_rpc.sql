-- Additive: lightweight keep-alive RPC so a scheduled GitHub Action can ping
-- Postgres every few days and prevent Supabase Free Tier from pausing after
-- 7 days of inactivity.
--
-- Paste in the Supabase SQL Editor as project owner.
-- No service_role. Exposes zero user data. Anon still has no table grants.

CREATE OR REPLACE FUNCTION public.keep_alive()
RETURNS timestamptz
LANGUAGE sql
VOLATILE
SECURITY INVOKER
SET search_path = ''
AS $$
  SELECT now();
$$;

REVOKE ALL ON FUNCTION public.keep_alive() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.keep_alive() TO anon, authenticated;

COMMENT ON FUNCTION public.keep_alive() IS
  'No-op DB heartbeat returning current timestamp to prevent Free Tier inactivity pauses.';
