#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

echo "Enter your username:"
read USERNAME

USER_INFO=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_INFO ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."

  INSERT_USER=$($PSQL "
    INSERT INTO users(username)
    VALUES('$USERNAME')
  ")
else
  echo "$USER_INFO" | while IFS="|" read GAMES_PLAYED BEST_GAME
  do
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  done
fi

NUMBER_OF_GUESSES=0

echo "Guess the secret number between 1 and 1000:"
read GUESS

while [[ $GUESS != $SECRET_NUMBER ]]
do
  NUMBER_OF_GUESSES=$((NUMBER_OF_GUESSES + 1))

  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  else
    if [[ $GUESS -gt $SECRET_NUMBER ]]
    then
      echo "It's lower than that, guess again:"
    else
      echo "It's higher than that, guess again:"
    fi
  fi

  read GUESS
done

NUMBER_OF_GUESSES=$((NUMBER_OF_GUESSES + 1))

USER_GAMES=$($PSQL "
  SELECT games_played
  FROM users
  WHERE username='$USERNAME'
")

NEW_TOTAL=$((USER_GAMES + 1))

UPDATE_GAMES=$($PSQL "
  UPDATE users
  SET games_played=$NEW_TOTAL
  WHERE username='$USERNAME'
")

BEST_GAME=$($PSQL "
  SELECT best_game
  FROM users
  WHERE username='$USERNAME'
")

if [[ -z $BEST_GAME || $NUMBER_OF_GUESSES -lt $BEST_GAME ]]
then
  UPDATE_BEST=$($PSQL "
    UPDATE users
    SET best_game=$NUMBER_OF_GUESSES
    WHERE username='$USERNAME'
  ")
fi

echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"