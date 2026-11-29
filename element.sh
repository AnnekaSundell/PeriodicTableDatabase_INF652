#!/bin/bash

if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

element="$1"

ELEMENT=$(
  psql --username=freecodecamp --dbname=periodic_table --tuples-only --no-align -c "
    SELECT elements.atomic_number,
           elements.name,
           elements.symbol,
           properties.atomic_mass,
           properties.melting_point_celsius,
           properties.boiling_point_celsius,
           types.type
    FROM elements
    INNER JOIN properties
    ON elements.atomic_number = properties.atomic_number
    INNER JOIN types
    ON properties.type_id = types.type_id
    WHERE elements.atomic_number::TEXT = '$element'
       OR elements.symbol ILIKE '$element'
       OR elements.name ILIKE '$element';
  "
)

if [[ -z $ELEMENT ]]
then echo "I could not find that element in the database."
exit
fi

IFS="|" read -r atomic_number name symbol atomic_mass melting_point boiling_point type <<< "$ELEMENT"


echo "The element with atomic number $atomic_number is $name ($symbol). It's a $type, with a mass of $atomic_mass amu. $name has a melting point of $melting_point celsius and a boiling point of $boiling_point celsius."

