-- =============================================================================
-- Tea Ranker — App language (additive). Paste in the SQL Editor
-- as project owner.
-- =============================================================================
-- Does NOT drop rows. Does NOT use service_role.
-- Keeps Joshua’s drink_entries / shops / toppings / profile username.
--
-- profiles.app_language: 'en' | 'zh' | 'mix' (default mix).
--   en  = English chrome; shop line uses name, fallback name_zh
--   zh  = Traditional Chinese chrome; shop line uses name_zh, fallback name
--   mix = English chrome; shop line is English / 中文 when both exist
-- Own-write stays profiles_update_own. Friends do not need this column;
-- directory SELECT already covers own-row reads.
-- =============================================================================

BEGIN;

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS app_language text;

UPDATE public.profiles
SET app_language = 'mix'
WHERE app_language IS NULL;

ALTER TABLE public.profiles
  ALTER COLUMN app_language SET DEFAULT 'mix';

ALTER TABLE public.profiles
  DROP CONSTRAINT IF EXISTS profiles_app_language_chk;

ALTER TABLE public.profiles
  ADD CONSTRAINT profiles_app_language_chk
  CHECK (app_language IN ('en', 'zh', 'mix'));

COMMENT ON COLUMN public.profiles.app_language IS
  'UI language: en, zh (Traditional Chinese chrome), or mix (English chrome + bilingual shop names). Default mix. Owner writes; not a directory field.';

COMMIT;
