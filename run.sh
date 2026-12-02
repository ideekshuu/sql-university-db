#!/bin/sh
# Usage: ./run.sh   (needs sqlite3 >= 3.25 for window functions)
rm -f university.db
sqlite3 university.db < schema.sql && sqlite3 university.db < seed.sql && sqlite3 university.db < queries.sql
