-- Repository: https://github.com/ammar-inz/myfile
-- Description: A sample PostgreSQL extension written in PL/pgSQL containing unique utility functions.

-- Prevent execution directly without CREATE EXTENSION
\echo Use "CREATE EXTENSION myfile" to load this file. \quit

-- 1. Anagram Check Function
CREATE OR REPLACE FUNCTION anagram_check(text1 text, text2 text)
RETURNS boolean AS $$
DECLARE
    s1 text;
    s2 text;
BEGIN
    IF text1 IS NULL OR text2 IS NULL THEN
        RETURN FALSE;
    END IF;

    -- Normalize, split into characters, sort, and aggregate back
    SELECT string_agg(ch, '') INTO s1 
    FROM (SELECT regexp_split_to_table(regexp_replace(lower(text1), '\s+', '', 'g'), '') AS ch ORDER BY ch) AS t1;
    
    SELECT string_agg(ch, '') INTO s2 
    FROM (SELECT regexp_split_to_table(regexp_replace(lower(text2), '\s+', '', 'g'), '') AS ch ORDER BY ch) AS t2;

    RETURN s1 = s2;
END;
$$ LANGUAGE plpgsql IMMUTABLE;


-- 2. Word Censor Function
CREATE OR REPLACE FUNCTION censor_words(input_text text, blacklisted_words text[])
RETURNS text AS $$
DECLARE
    w text;
    censored text := input_text;
BEGIN
    IF input_text IS NULL THEN
        RETURN NULL;
    END IF;
    IF blacklisted_words IS NULL OR array_length(blacklisted_words, 1) IS NULL THEN
        RETURN input_text;
    END IF;

    -- Loop through words and replace with asterisks (using \y for word boundaries in Postgres regex)
    FOREACH w IN ARRAY blacklisted_words LOOP
        censored := regexp_replace(censored, '\y' || regexp_replace(w, '([.*+?^=!:${}()|\[\]\/\\])', '\\\1', 'g') || '\y', repeat('*', char_length(w)), 'gi');
    END LOOP;

    RETURN censored;
END;
$$ LANGUAGE plpgsql IMMUTABLE;


-- 3. Prime Number Checker
CREATE OR REPLACE FUNCTION is_prime(n integer)
RETURNS boolean AS $$
DECLARE
    i integer;
BEGIN
    IF n IS NULL OR n <= 1 THEN
        RETURN FALSE;
    END IF;
    IF n = 2 THEN
        RETURN TRUE;
    END IF;
    IF n % 2 = 0 THEN
        RETURN FALSE;
    END IF;
    
    -- Check odd divisors up to square root of n
    FOR i IN 3..floor(sqrt(n)) BY 2 LOOP
        IF n % i = 0 THEN
            RETURN FALSE;
        END IF;
    END LOOP;
    
    RETURN TRUE;
END;
$$ LANGUAGE plpgsql IMMUTABLE;


-- 4. Safe Divide Function
CREATE OR REPLACE FUNCTION safe_divide(num1 numeric, num2 numeric)
RETURNS numeric AS $$
BEGIN
    IF num1 IS NULL OR num2 IS NULL OR num2 = 0 THEN
        RETURN NULL;
    END IF;
    RETURN num1 / num2;
END;
$$ LANGUAGE plpgsql IMMUTABLE;


-- 5. Western Zodiac Sign Finder
CREATE OR REPLACE FUNCTION zodiac_sign(birth_date date)
RETURNS text AS $$
DECLARE
    m integer;
    d integer;
BEGIN
    IF birth_date IS NULL THEN
        RETURN NULL;
    END IF;
    
    m := EXTRACT(MONTH FROM birth_date);
    d := EXTRACT(DAY FROM birth_date);

    IF (m = 3 AND d >= 21) OR (m = 4 AND d <= 19) THEN RETURN 'Aries';
    ELSIF (m = 4 AND d >= 20) OR (m = 5 AND d <= 20) THEN RETURN 'Taurus';
    ELSIF (m = 5 AND d >= 21) OR (m = 6 AND d <= 20) THEN RETURN 'Gemini';
    ELSIF (m = 6 AND d >= 21) OR (m = 7 AND d <= 22) THEN RETURN 'Cancer';
    ELSIF (m = 7 AND d >= 23) OR (m = 8 AND d <= 22) THEN RETURN 'Leo';
    ELSIF (m = 8 AND d >= 23) OR (m = 9 AND d <= 22) THEN RETURN 'Virgo';
    ELSIF (m = 9 AND d >= 23) OR (m = 10 AND d <= 22) THEN RETURN 'Libra';
    ELSIF (m = 10 AND d >= 23) OR (m = 11 AND d <= 21) THEN RETURN 'Scorpio';
    ELSIF (m = 11 AND d >= 22) OR (m = 12 AND d <= 21) THEN RETURN 'Sagittarius';
    ELSIF (m = 12 AND d >= 22) OR (m = 1 AND d <= 19) THEN RETURN 'Capricorn';
    ELSIF (m = 1 AND d >= 20) OR (m = 2 AND d <= 18) THEN RETURN 'Aquarius';
    ELSE RETURN 'Pisces';
    END IF;
END;
$$ LANGUAGE plpgsql IMMUTABLE;
