# myfile C extension Makefile

MODULES = myfile
EXTENSION = myfile
DATA = myfile--1.0.sql

# Define target paths for build (robust detection)
CUSTOM_PG_CONFIG = /home/ammar/postgres_dev/install/bin/pg_config
PG_CONFIG = $(shell if [ -x $(CUSTOM_PG_CONFIG) ]; then echo $(CUSTOM_PG_CONFIG); else echo pg_config; fi)

# PostgreSQL Extension Building Infrastructure
PGXS := $(shell $(PG_CONFIG) --pgxs)
include $(PGXS)
