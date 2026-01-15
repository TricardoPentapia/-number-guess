#!/bin/bash
# A number gessing game with a random number between 1 to 1000 that player must gess
# define a PSQL connection
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
echo -e "\n~~~~  Guess The Number  ~~~~\n"

echo "Enter your username"
read USERNAME

# check if the user exist
USER_INFO=$($PSQL "
SELECT u.user_id,
       COUNT(g.game_id),
       COALESCE(MIN(g.guesses), 0)
FROM users u
LEFT JOIN games g ON u.user_id = g.user_id
WHERE u.username = '$USERNAME'
GROUP BY u.user_id;
")

# if user doesn't exist
if [[ -z $USER_INFO ]]
then
  
  # insert in to the users table
  $PSQL "INSERT INTO users(username) VALUES('$USERNAME');"

  # get the new user_id for the recent add
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME';")

  # print the new user welcome message
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else

  # if user exist, parse returned values
  IFS="|" read USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_INFO"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# generate a random number
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

# generate a start (0 guesses) 
NUMBER_OF_GUESSES=0

echo "Guess the secret number between 1 and 1000:"
while read GUESS
do
  # Validate integer
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  ((NUMBER_OF_GUESSES++))

  if [[ $GUESS -lt $SECRET_NUMBER ]]
  then
    echo "It's higher than that, guess again:"
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  else
    break
  fi
done

$PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $NUMBER_OF_GUESSES);"

echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
