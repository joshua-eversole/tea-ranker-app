-- =============================================================================
-- Tea Ranker — Other topping (grey)
-- Paste in the Supabase SQL Editor as the project owner.
-- =============================================================================
-- Additive. Inserts a catalog row named Other for users who already have
-- toppings but no Other. Does NOT insert the six popular seeds. Does NOT
-- delete, rename, or rewrite Joshua’s existing 11 toppings or drink_entries.
-- Grey fill #BDBDBD. Safe after toppings_color_hex.sql +
-- toppings_color_intensity.sql. RLS stays owner-only. No service_role.
-- =============================================================================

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
