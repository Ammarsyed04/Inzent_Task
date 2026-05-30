# myfile — PL/Python PostgreSQL Extension
A sample PostgreSQL extension written in PL/Python.

## Functions
| Function | Description |
| :--- | :--- |
| `myfile.anagram_check(text, text)` | Compares two strings and returns TRUE if they are anagrams of each other (e.g., `listen` and `silent`), ignoring case and whitespace. |
| `myfile.censor_words(text, text[])` | Replaces a set of blacklisted words in a text with asterisks (e.g., `censor_words('this is bad and awful', ARRAY['bad', 'awful'])` -> `this is *** and *****`). |
| `myfile.is_prime(integer)` | Checks if a positive integer is a prime number (e.g., `is_prime(17)` -> `TRUE`, `is_prime(4)` -> `FALSE`). |
| `myfile.safe_divide(num, num)` | Divides safely, returns NULL on divide-by-zero. |
| `myfile.zodiac_sign(date)` | Returns the Western astrological zodiac sign corresponding to a birth date. |

## Requirements
- PostgreSQL 16+
- PL/Python (specifically `plpython3u` enabled in the PostgreSQL server)

## Install
```bash
make
sudo make install
```

## Load in PostgreSQL
```sql
CREATE EXTENSION plpython3u;
CREATE EXTENSION myfile;
```

## Run Sample
```bash
sudo service postgresql start
sudo -u postgres createdb pgext_test
sudo -u postgres psql -d pgext_test -f sample.sql
```

## Uninstall
```sql
DROP EXTENSION myfile;
```
```bash
sudo make uninstall
```
