#!/bin bash
export USER='...'
export PASSWORD='...'
export DBNAME='...'

for f in $(ls schema/*.sql patches/*.sql); do
  mysql -u{$USER} -p{$PASSWORD} {$DBNAME} < "$f"
done
