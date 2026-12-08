-- =============================================================================
-- Tea Ranker — Home feed list/grid (additive). Paste in the SQL Editor
-- as project owner.
-- =============================================================================
-- Does NOT drop rows. Does NOT use service_role.
-- Keeps Joshua’s drink_entries / shops / toppings / profile username.
--
-- profiles.home_feed_layout: 'list' (row cards, default) or 'grid'
-- (logo circles). Own-write stays profiles_update_own. Friends do not
-- need this column; directory SELECT already covers own-row reads.
-- =============================================================================

BEGIN;

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS home_feed_layout text;

UPDATE public.profiles
SET home_feed_layout = 'list'
WHERE home_feed_layout IS NULL;

ALTER TABLE public.profiles
  ALTER COLUMN home_feed_layout SET DEFAULT 'list';

ALTER TABLE public.profiles
  DROP CONSTRAINT IF EXISTS profiles_home_feed_layout_chk;

ALTER TABLE public.profiles
  ADD CONSTRAINT profiles_home_feed_layout_chk
  CHECK (home_feed_layout IN ('list', 'grid'));

COMMENT ON COLUMN public.profiles.home_feed_layout IS
  'Home shop feed: list (row cards) or grid (logo circles). Default list. Owner writes; not a directory field.';

COMMIT;
