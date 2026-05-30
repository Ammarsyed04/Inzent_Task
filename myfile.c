/*
 * myfile.c
 * A sample PostgreSQL extension written in C containing simple but unique utility functions.
 * Repository: https://github.com/ammar-inz/myfile
 */

#include "postgres.h"
#include "fmgr.h"
#include "utils/builtins.h"
#include "utils/array.h"
#include "catalog/pg_type.h"
#include "utils/date.h"
#include "utils/datetime.h"
#include "utils/numeric.h"
#include <ctype.h>
#include <string.h>

PG_MODULE_MAGIC;

/* Declarations for standard PostgreSQL functions called via DirectFunctionCall */
extern Datum numeric_cmp(PG_FUNCTION_ARGS);
extern Datum numeric_div(PG_FUNCTION_ARGS);

/* Function prototypes */
PG_FUNCTION_INFO_V1(anagram_check);
PG_FUNCTION_INFO_V1(censor_words);
PG_FUNCTION_INFO_V1(is_prime);
PG_FUNCTION_INFO_V1(safe_divide);
PG_FUNCTION_INFO_V1(zodiac_sign);

/* Helper function for case-insensitive substring search */
static char *my_strcasestr(const char *haystack, const char *needle) {
    if (!*needle) return (char *)haystack;
    for (; *haystack; haystack++) {
        if (tolower((unsigned char)*haystack) == tolower((unsigned char)*needle)) {
            const char *h = haystack;
            const char *n = needle;
            while (*h && *n && tolower((unsigned char)*h) == tolower((unsigned char)*n)) {
                h++;
                n++;
            }
            if (!*n) return (char *)haystack;
        }
    }
    return NULL;
}

/* Helper function to check if character is a word character */
static bool is_word_char(char c) {
    return (isalnum((unsigned char)c) || c == '_');
}

/* Character comparator for sorting */
static int compare_chars(const void *a, const void *b) {
    return (*(unsigned char*)a - *(unsigned char*)b);
}

/* Helper to lowercase, strip whitespace, and sort characters of a string */
static void normalize_and_sort(const char *src, char *dst) {
    int len = 0;
    while (*src) {
        if (!isspace((unsigned char)*src)) {
            dst[len++] = tolower((unsigned char)*src);
        }
        src++;
    }
    dst[len] = '\0';
    qsort(dst, len, sizeof(char), compare_chars);
}

/* 1. Anagram Check */
Datum anagram_check(PG_FUNCTION_ARGS) {
    text *text1 = PG_GETARG_TEXT_PP(0);
    text *text2 = PG_GETARG_TEXT_PP(1);
    char *str1 = text_to_cstring(text1);
    char *str2 = text_to_cstring(text2);
    char *norm1, *norm2;
    bool result;

    norm1 = palloc(strlen(str1) + 1);
    norm2 = palloc(strlen(str2) + 1);

    normalize_and_sort(str1, norm1);
    normalize_and_sort(str2, norm2);

    result = (strcmp(norm1, norm2) == 0);

    pfree(str1);
    pfree(str2);
    pfree(norm1);
    pfree(norm2);

    PG_RETURN_BOOL(result);
}

/* 2. Word Censor */
Datum censor_words(PG_FUNCTION_ARGS) {
    text *input_text = PG_GETARG_TEXT_PP(0);
    ArrayType *blacklisted_words = PG_GETARG_ARRAYTYPE_P(1);
    Datum *elems;
    bool *nulls;
    int nelems;
    char *str;
    text *result_text;
    int i;

    str = text_to_cstring(input_text);

    /* Deconstruct blacklisted words array */
    deconstruct_array(blacklisted_words, TEXTOID, -1, false, 'i', &elems, &nulls, &nelems);

    for (i = 0; i < nelems; i++) {
        char *word;
        int word_len;

        if (nulls[i]) continue;
        
        word = text_to_cstring(DatumGetTextPP(elems[i]));
        word_len = strlen(word);

        if (word_len > 0) {
            char *p = str;
            while ((p = my_strcasestr(p, word)) != NULL) {
                bool left_boundary = (p == str || !is_word_char(*(p - 1)));
                bool right_boundary = (*(p + word_len) == '\0' || !is_word_char(*(p + word_len)));
                
                if (left_boundary && right_boundary) {
                    memset(p, '*', word_len);
                }
                p += word_len;
            }
        }
        pfree(word);
    }

    result_text = cstring_to_text(str);
    pfree(str);

    PG_RETURN_TEXT_P(result_text);
}

/* 3. Prime Number Checker */
Datum is_prime(PG_FUNCTION_ARGS) {
    int32 n = PG_GETARG_INT32(0);
    int32 i;
    
    if (n <= 1) PG_RETURN_BOOL(false);
    if (n == 2) PG_RETURN_BOOL(true);
    if (n % 2 == 0) PG_RETURN_BOOL(false);
    
    for (i = 3; i * i <= n; i += 2) {
        if (n % i == 0) PG_RETURN_BOOL(false);
    }
    
    PG_RETURN_BOOL(true);
}

/* 4. Safe Division */
Datum safe_divide(PG_FUNCTION_ARGS) {
    Numeric num1 = PG_GETARG_NUMERIC(0);
    Numeric num2 = PG_GETARG_NUMERIC(1);
    Numeric zero = int64_to_numeric(0);
    Datum cmp_val;

    /* Check if divisor is zero using numeric_cmp */
    cmp_val = DirectFunctionCall2(numeric_cmp, NumericGetDatum(num2), NumericGetDatum(zero));
    if (DatumGetInt32(cmp_val) == 0) {
        PG_RETURN_NULL();
    }

    /* Perform numeric division */
    PG_RETURN_DATUM(DirectFunctionCall2(numeric_div, NumericGetDatum(num1), NumericGetDatum(num2)));
}

/* 5. Zodiac Sign Finder */
Datum zodiac_sign(PG_FUNCTION_ARGS) {
    DateADT birth_date = PG_GETARG_DATEADT(0);
    int year, month, day;
    const char *sign;

    j2date(birth_date + POSTGRES_EPOCH_JDATE, &year, &month, &day);

    if ((month == 3 && day >= 21) || (month == 4 && day <= 19)) sign = "Aries";
    else if ((month == 4 && day >= 20) || (month == 5 && day <= 20)) sign = "Taurus";
    else if ((month == 5 && day >= 21) || (month == 6 && day <= 20)) sign = "Gemini";
    else if ((month == 6 && day >= 21) || (month == 7 && day <= 22)) sign = "Cancer";
    else if ((month == 7 && day >= 23) || (month == 8 && day <= 22)) sign = "Leo";
    else if ((month == 8 && day >= 23) || (month == 9 && day <= 22)) sign = "Virgo";
    else if ((month == 9 && day >= 23) || (month == 10 && day <= 22)) sign = "Libra";
    else if ((month == 10 && day >= 23) || (month == 11 && day <= 21)) sign = "Scorpio";
    else if ((month == 11 && day >= 22) || (month == 12 && day <= 21)) sign = "Sagittarius";
    else if ((month == 12 && day >= 22) || (month == 1 && day <= 19)) sign = "Capricorn";
    else if ((month == 1 && day >= 20) || (month == 2 && day <= 18)) sign = "Aquarius";
    else sign = "Pisces";

    PG_RETURN_TEXT_P(cstring_to_text(sign));
}
