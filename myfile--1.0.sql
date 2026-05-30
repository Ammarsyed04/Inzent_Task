-- Repository: https://github.com/ammar-inz/myfile
-- Description: PL/Python3u implementations for the myfile extension utility functions.

-- Prevent execution directly without CREATE EXTENSION
\echo Use "CREATE EXTENSION myfile" to load this file. \quit

-- 1. Anagram Check
CREATE OR REPLACE FUNCTION anagram_check(text1 text, text2 text)
RETURNS boolean AS $$
    if text1 is None or text2 is None:
        return False
    s1 = sorted("".join(text1.split()).lower())
    s2 = sorted("".join(text2.split()).lower())
    return s1 == s2
$$ LANGUAGE plpython3u IMMUTABLE STRICT;

-- 2. Word Censor
CREATE OR REPLACE FUNCTION censor_words(input_text text, blacklisted_words text[])
RETURNS text AS $$
    import re
    if input_text is None:
        return None
    if not blacklisted_words:
        return input_text
    censored = input_text
    for word in blacklisted_words:
        if word:
            pattern = r'\b' + re.escape(word) + r'\b'
            censored = re.sub(pattern, '*' * len(word), censored, flags=re.IGNORECASE)
    return censored
$$ LANGUAGE plpython3u IMMUTABLE STRICT;

-- 3. Prime Number Checker
CREATE OR REPLACE FUNCTION is_prime(n integer)
RETURNS boolean AS $$
    if n is None or n <= 1:
        return False
    if n == 2:
        return True
    if n % 2 == 0:
        return False
    i = 3
    while i * i <= n:
        if n % i == 0:
            return False
        i += 2
    return True
$$ LANGUAGE plpython3u IMMUTABLE STRICT;

-- 4. Safe Division
CREATE OR REPLACE FUNCTION safe_divide(num1 numeric, num2 numeric)
RETURNS numeric AS $$
    if num1 is None or num2 is None:
        return None
    try:
        if float(num2) == 0.0:
            return None
    except (ValueError, TypeError):
        return None
    return num1 / num2
$$ LANGUAGE plpython3u IMMUTABLE;

-- 5. Western Zodiac Sign Finder
CREATE OR REPLACE FUNCTION zodiac_sign(birth_date date)
RETURNS text AS $$
    if birth_date is None:
        return None
    try:
        # Date is passed as string representation 'YYYY-MM-DD'
        parts = birth_date.split('-')
        month = int(parts[1])
        day = int(parts[2])
    except Exception:
        return None

    if (month == 3 and day >= 21) or (month == 4 and day <= 19): return 'Aries'
    elif (month == 4 and day >= 20) or (month == 5 and day <= 20): return 'Taurus'
    elif (month == 5 and day >= 21) or (month == 6 and day <= 20): return 'Gemini'
    elif (month == 6 and day >= 21) or (month == 7 and day <= 22): return 'Cancer'
    elif (month == 7 and day >= 23) or (month == 8 and day <= 22): return 'Leo'
    elif (month == 8 and day >= 23) or (month == 9 and day <= 22): return 'Virgo'
    elif (month == 9 and day >= 23) or (month == 10 and day <= 22): return 'Libra'
    elif (month == 10 and day >= 23) or (month == 11 and day <= 21): return 'Scorpio'
    elif (month == 11 and day >= 22) or (month == 12 and day <= 21): return 'Sagittarius'
    elif (month == 12 and day >= 22) or (month == 1 and day <= 19): return 'Capricorn'
    elif (month == 1 and day >= 20) or (month == 2 and day <= 18): return 'Aquarius'
    else: return 'Pisces'
$$ LANGUAGE plpython3u IMMUTABLE STRICT;
