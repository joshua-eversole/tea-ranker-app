-- Additive: grade F (0) plus four optional subratings on drink_entries.
-- Paste as the project owner. No service_role. Does not wipe Joshua’s log.
-- Existing rows: overall 1–5 unchanged; subratings stay NULL.
-- Skip a subrating in the app = NULL (not F). F is an explicit 0.

-- Overall numeric grade: allow 0 (F) through 5 (S).
ALTER TABLE public.drink_entries
  DROP CONSTRAINT IF EXISTS drink_entries_grade_range;

ALTER TABLE public.drink_entries
  ADD CONSTRAINT drink_entries_grade_range
  CHECK (grade IS NULL OR grade BETWEEN 0 AND 5);

COMMENT ON COLUMN public.drink_entries.grade IS
  'Overall letter as smallint: S=5, A=4, B=3, C=2, D=1, F=0. Independent of subratings.';

-- Keep overall_grade letter in sync including F. Do not rewrite existing letters.
DO $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM public.drink_entries
    WHERE overall_grade IS NOT NULL
      AND overall_grade NOT IN ('S', 'A', 'B', 'C', 'D', 'F')
  ) THEN
    RAISE NOTICE 'Skipped overall_grade letter check (unexpected letters present).';
  ELSE
    ALTER TABLE public.drink_entries
      DROP CONSTRAINT IF EXISTS drink_entries_overall_grade_letter;
    ALTER TABLE public.drink_entries
      ADD CONSTRAINT drink_entries_overall_grade_letter
      CHECK (
        overall_grade IS NULL
        OR overall_grade IN ('S', 'A', 'B', 'C', 'D', 'F')
      );
  END IF;
END $$;

-- Four optional subratings. Same 0–5 scale as overall. NULL = skipped.
ALTER TABLE public.drink_entries
  ADD COLUMN IF NOT EXISTS rating_tea smallint;

ALTER TABLE public.drink_entries
  ADD COLUMN IF NOT EXISTS rating_toppings smallint;

ALTER TABLE public.drink_entries
  ADD COLUMN IF NOT EXISTS rating_taste smallint;

ALTER TABLE public.drink_entries
  ADD COLUMN IF NOT EXISTS rating_price smallint;

ALTER TABLE public.drink_entries
  DROP CONSTRAINT IF EXISTS drink_entries_rating_tea_range;
ALTER TABLE public.drink_entries
  ADD CONSTRAINT drink_entries_rating_tea_range
  CHECK (rating_tea IS NULL OR rating_tea BETWEEN 0 AND 5);

ALTER TABLE public.drink_entries
  DROP CONSTRAINT IF EXISTS drink_entries_rating_toppings_range;
ALTER TABLE public.drink_entries
  ADD CONSTRAINT drink_entries_rating_toppings_range
  CHECK (rating_toppings IS NULL OR rating_toppings BETWEEN 0 AND 5);

ALTER TABLE public.drink_entries
  DROP CONSTRAINT IF EXISTS drink_entries_rating_taste_range;
ALTER TABLE public.drink_entries
  ADD CONSTRAINT drink_entries_rating_taste_range
  CHECK (rating_taste IS NULL OR rating_taste BETWEEN 0 AND 5);

ALTER TABLE public.drink_entries
  DROP CONSTRAINT IF EXISTS drink_entries_rating_price_range;
ALTER TABLE public.drink_entries
  ADD CONSTRAINT drink_entries_rating_price_range
  CHECK (rating_price IS NULL OR rating_price BETWEEN 0 AND 5);

COMMENT ON COLUMN public.drink_entries.rating_tea IS
  'Optional Tea subrating 0–5 (F–S). NULL = skipped. Does not drive overall.';
COMMENT ON COLUMN public.drink_entries.rating_toppings IS
  'Optional Toppings subrating 0–5 (F–S). NULL = skipped even when the drink has no toppings.';
COMMENT ON COLUMN public.drink_entries.rating_taste IS
  'Optional Taste subrating 0–5 (F–S). NULL = skipped. Does not drive overall.';
COMMENT ON COLUMN public.drink_entries.rating_price IS
  'Optional Price subrating 0–5 (F–S). NULL = skipped. Does not drive overall.';

-- Friends may only set hangout_id on a peer drink. Include the new columns.
CREATE OR REPLACE FUNCTION public.drink_entries_friend_hangout_guard()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF OLD.user_id = auth.uid() THEN
    RETURN NEW;
  END IF;

  IF NEW.user_id IS DISTINCT FROM OLD.user_id
     OR NEW.shop_id IS DISTINCT FROM OLD.shop_id
     OR NEW.tea_name IS DISTINCT FROM OLD.tea_name
     OR NEW.drink_type IS DISTINCT FROM OLD.drink_type
     OR NEW.sugar_level IS DISTINCT FROM OLD.sugar_level
     OR NEW.ice_level IS DISTINCT FROM OLD.ice_level
     OR NEW.price IS DISTINCT FROM OLD.price
     OR NEW.grade IS DISTINCT FROM OLD.grade
     OR NEW.overall_grade IS DISTINCT FROM OLD.overall_grade
     OR NEW.rating_tea IS DISTINCT FROM OLD.rating_tea
     OR NEW.rating_toppings IS DISTINCT FROM OLD.rating_toppings
     OR NEW.rating_taste IS DISTINCT FROM OLD.rating_taste
     OR NEW.rating_price IS DISTINCT FROM OLD.rating_price
     OR NEW.notes IS DISTINCT FROM OLD.notes
     OR NEW.logged_at IS DISTINCT FROM OLD.logged_at
     OR NEW.photo_url IS DISTINCT FROM OLD.photo_url THEN
    RAISE EXCEPTION 'friends may only set hangout_id on a peer drink';
  END IF;
  RETURN NEW;
END;
$$;
