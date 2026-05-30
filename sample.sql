-- Sample SQL demonstrating myfile extension usage (PL/Python)

-- 0. Enable PL/Python if not already enabled
CREATE EXTENSION IF NOT EXISTS plpython3u;

-- 1. Enable the extension
CREATE EXTENSION IF NOT EXISTS myfile;

-- 2. Test anagram_check
\echo '=== TEST 1: Anagram Check ==='
SELECT 
    'listen' AS word1, 'silent' AS word2, myfile.anagram_check('listen', 'silent') AS is_anagram
UNION ALL
SELECT 
    'hello' AS word1, 'world' AS word2, myfile.anagram_check('hello', 'world') AS is_anagram
UNION ALL
SELECT 
    'Astronomer' AS word1, 'Moon starer' AS word2, myfile.anagram_check('Astronomer', 'Moon starer') AS is_anagram;

-- 3. Test censor_words
\echo '=== TEST 2: Censor Words ==='
SELECT myfile.censor_words('This bad code is an absolute catastrophe!', ARRAY['bad', 'catastrophe']) AS censored_text;

-- 4. Test is_prime
\echo '=== TEST 3: Prime Number Checker ==='
SELECT 
    n, 
    myfile.is_prime(n) AS is_prime
FROM (VALUES (1), (2), (4), (17), (97), (100)) AS t(n);

-- 5. Test safe_divide
\echo '=== TEST 4: Safe Division ==='
SELECT 
    10 AS numerator, 2 AS denominator, myfile.safe_divide(10, 2) AS result
UNION ALL
SELECT 
    5 AS numerator, 0 AS denominator, myfile.safe_divide(5, 0) AS result;

-- 6. Test zodiac_sign
\echo '=== TEST 5: Zodiac Sign Finder ==='
SELECT 
    name, 
    birth_date, 
    myfile.zodiac_sign(birth_date) AS zodiac
FROM (VALUES 
    ('Alice', '1995-10-25'::date), 
    ('Bob', '2000-05-15'::date), 
    ('Charlie', '1988-12-25'::date)
) AS t(name, birth_date);

-- 7. Clean up
DROP EXTENSION myfile CASCADE;
