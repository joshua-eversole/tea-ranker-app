-- =============================================================================
-- Tea Ranker — Other topping (grey) + per-user topping names
-- Paste in the Supabase SQL Editor as the project owner.
-- =============================================================================
-- Additive. Does NOT delete, rename, or rewrite Joshua’s 11 toppings,
-- drink_entries, or existing color_hex / color_intensity.
-- Leftover global UNIQUE(name) (toppings_name_key) blocked Other for a
-- second user (23505). Drop it as a constraint or unique index, then
-- UNIQUE (user_id, name) like shops. Insert Other per user who has a
-- catalog and no Other. No service_role. Safe after toppings_color_hex.sql
-- + toppings_color_intensity.sql.
-- =============================================================================

BEGIN;

ALTER TABLE public.toppings
  DROP CONSTRAINT IF EXISTS toppings_name_key;

DROP INDEX IF EXISTS public.toppings_name_key;

CREATE UNIQUE INDEX IF NOT EXISTS toppings_user_id_name_key
  ON public.toppings (user_id, name);

INSERT INTO public.toppings (
  user_id,
  name,
  is_user_added,
  color_hex,
  color_intensity
)
SELECT DISTINCT
  t.user_id,
  'Other',
  false,
  '#BDBDBD',
  100
FROM public.toppings t
WHERE t.user_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1
    FROM public.toppings o
    WHERE o.user_id = t.user_id
      AND lower(btrim(o.name)) = 'other'
  );

COMMIT;
