-- Repository: https://github.com/ammar-inz/myfile
-- Description: SQL declarations mapping to the C implementation functions.

-- Prevent execution directly without CREATE EXTENSION
\echo Use "CREATE EXTENSION myfile" to load this file. \quit

CREATE FUNCTION anagram_check(text, text)
RETURNS boolean
AS 'MODULE_PATHNAME', 'anagram_check'
LANGUAGE C IMMUTABLE STRICT;

CREATE FUNCTION censor_words(text, text[])
RETURNS text
AS 'MODULE_PATHNAME', 'censor_words'
LANGUAGE C IMMUTABLE STRICT;

CREATE FUNCTION is_prime(integer)
RETURNS boolean
AS 'MODULE_PATHNAME', 'is_prime'
LANGUAGE C IMMUTABLE STRICT;

CREATE FUNCTION safe_divide(numeric, numeric)
RETURNS numeric
AS 'MODULE_PATHNAME', 'safe_divide'
LANGUAGE C IMMUTABLE;

CREATE FUNCTION zodiac_sign(date)
RETURNS text
AS 'MODULE_PATHNAME', 'zodiac_sign'
LANGUAGE C IMMUTABLE STRICT;
