#!/bin/bash

OUTPUT="start.psql"

echo "\\echo ''" > $OUTPUT
echo "\\echo '================================='" >> $OUTPUT
echo "\\echo '     PostgreSQL DBA Toolkit'" >> $OUTPUT
echo "\\echo '================================='" >> $OUTPUT
echo "\\echo ''" >> $OUTPUT

while IFS="|" read -r key label; do
  echo "\\echo '$key - $label'" >> $OUTPUT
done < menu/main.menu

echo "\\echo ''" >> $OUTPUT
echo "\\prompt 'Choose option: ' choice" >> $OUTPUT
echo "\\i sql/:\"choice\"_*.sql" >> $OUTPUT
echo "\\prompt 'Press Enter to continue...' dummy" >> $OUTPUT
echo "\\i start.psql" >> $OUTPUT

