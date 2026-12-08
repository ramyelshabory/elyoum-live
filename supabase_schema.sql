-- Elyoum Live (اليوم مباشر) — Complete Bilingual Supabase Schema
CREATE TABLE IF NOT EXISTS public.market_prices (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    category TEXT NOT NULL CHECK (category IN ('gold', 'silver', 'currency')),
    item_key TEXT UNIQUE NOT NULL,
    item_name_ar TEXT NOT NULL,
    item_name_en TEXT NOT NULL,
    buy_price NUMERIC(12, 2) NOT NULL,
    sell_price NUMERIC(12, 2) NOT NULL,
    change_amount NUMERIC(10, 2) DEFAULT 0,
    change_percent NUMERIC(6, 2) DEFAULT 0,
    sparkline_points JSONB DEFAULT '[]'::jsonb,
    source_name TEXT NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.daily_content (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    publish_date DATE UNIQUE NOT NULL,
    tip_text_ar TEXT NOT NULL,
    tip_text_en TEXT NOT NULL,
    story_title_ar TEXT NOT NULL,
    story_title_en TEXT NOT NULL,
    story_summary_ar TEXT NOT NULL,
    story_summary_en TEXT NOT NULL,
    story_body_ar TEXT NOT NULL,
    story_body_en TEXT NOT NULL,
    on_this_day_ar TEXT,
    on_this_day_en TEXT,
    riddle_question_ar TEXT,
    riddle_question_en TEXT,
    riddle_options_ar JSONB DEFAULT '[]'::jsonb,
    riddle_options_en JSONB DEFAULT '[]'::jsonb,
    riddle_answer_ar TEXT,
    riddle_answer_en TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.horoscopes (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    publish_date DATE NOT NULL,
    sign_key TEXT NOT NULL,
    sign_name_ar TEXT NOT NULL,
    sign_name_en TEXT NOT NULL,
    daily_text_ar TEXT NOT NULL,
    daily_text_en TEXT NOT NULL,
    UNIQUE(publish_date, sign_key)
);

CREATE TABLE IF NOT EXISTS public.astronomy_daily (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    publish_date DATE UNIQUE NOT NULL,
    moon_phase_ar TEXT NOT NULL,
    moon_phase_en TEXT NOT NULL,
    illumination_pct INT NOT NULL,
    fact_text_ar TEXT NOT NULL,
    fact_text_en TEXT NOT NULL,
    source_name TEXT DEFAULT 'NASA / AstronomyAPI'
);

CREATE TABLE IF NOT EXISTS public.daily_polls (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    publish_date DATE UNIQUE NOT NULL,
    question_ar TEXT NOT NULL,
    question_en TEXT NOT NULL,
    option_yes_count INT DEFAULT 0,
    option_no_count INT DEFAULT 0
);

ALTER TABLE public.market_prices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_content ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.horoscopes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.astronomy_daily ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_polls ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public Read Markets" ON public.market_prices FOR SELECT USING (true);
CREATE POLICY "Public Read Daily" ON public.daily_content FOR SELECT USING (true);
CREATE POLICY "Public Read Horoscopes" ON public.horoscopes FOR SELECT USING (true);
CREATE POLICY "Public Read Astronomy" ON public.astronomy_daily FOR SELECT USING (true);
CREATE POLICY "Public Read Polls" ON public.daily_polls FOR SELECT USING (true);

-- =====================================================================
-- Admin write access (added): only a signed-in Supabase Auth user
-- (created once by you in Supabase → Authentication → Users) can
-- insert/update/delete. The anon key used by the public site can still
-- only ever read these tables — the policies above are unchanged.
-- Run this block after creating your admin user, or any time after.
-- =====================================================================

CREATE POLICY "Authenticated Write Markets" ON public.market_prices
  FOR ALL USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Authenticated Write Daily" ON public.daily_content
  FOR ALL USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Authenticated Write Horoscopes" ON public.horoscopes
  FOR ALL USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Authenticated Write Astronomy" ON public.astronomy_daily
  FOR ALL USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Authenticated Write Polls" ON public.daily_polls
  FOR ALL USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');

-- Public voting: anonymous visitors may cast a poll vote, but only
-- through this narrow function — never with a direct UPDATE, so nobody
-- can rewrite a poll's question or inflate counts beyond +1 per call.
CREATE OR REPLACE FUNCTION public.vote_daily_poll(p_date DATE, p_choice TEXT)
RETURNS TABLE (option_yes_count INT, option_no_count INT)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF p_choice NOT IN ('yes', 'no') THEN
    RAISE EXCEPTION 'invalid choice';
  END IF;

  IF p_choice = 'yes' THEN
    UPDATE public.daily_polls p SET option_yes_count = p.option_yes_count + 1 WHERE p.publish_date = p_date;
  ELSE
    UPDATE public.daily_polls p SET option_no_count = p.option_no_count + 1 WHERE p.publish_date = p_date;
  END IF;

  RETURN QUERY SELECT p.option_yes_count, p.option_no_count FROM public.daily_polls p WHERE p.publish_date = p_date;
END;
$$;

GRANT EXECUTE ON FUNCTION public.vote_daily_poll(DATE, TEXT) TO anon, authenticated;
