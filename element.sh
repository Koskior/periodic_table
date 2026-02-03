#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# If no argument provided
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

INPUT=$1

# Check if input is a number (atomic_number)
if [[ $INPUT =~ ^[0-9]+$ ]]
then
  QUERY="atomic_number = $INPUT"
else
  QUERY="symbol = '$INPUT' OR name = '$INPUT'"
fi

RESULT=$($PSQL "
SELECT
  e.atomic_number,
  e.name,
  e.symbol,
  t.type,
  TRIM(TRAILING '0' FROM TRIM(TRAILING '.' FROM p.atomic_mass::TEXT)),
  p.melting_point_celsius,
  p.boiling_point_celsius
FROM elements e
JOIN properties p USING(atomic_number)
JOIN types t USING(type_id)
WHERE $QUERY
")


# If not found
if [[ -z $RESULT ]]
then
  echo "I could not find that element in the database."
  exit
fi

# Read query result
IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING <<< "$RESULT"

# Output exactly as FCC expects
echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
