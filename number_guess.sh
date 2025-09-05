#!/bin/bash
PSQL="psql -X --username=freecodecamp --dbname=number_guess -t --no-align -c"
SECRET_NUMBER=$(( (RANDOM % 1000) + 1 ))
NUMBER_OF_GUESSES=0

GUESS_NUMBER(){
  USERNAME=$1
  EXISITING_USER=$($PSQL "SELECT username FROM users WHERE username = '$USERNAME';")

  echo "Guess the secret number between 1 and 1000: "
  read GUESS
  NUMBER_OF_GUESSES=1

  while [[ $SECRET_NUMBER -ne $GUESS ]];
  do
    if ! [[ $GUESS =~ ^[0-9]+$ ]];
    then
    echo "That is not an integer, guess again:"
    read GUESS
    continue
    fi

    if (( $GUESS < $SECRET_NUMBER ));
    then
    echo "It's higher than that, guess again:"

    elif (( $GUESS > $SECRET_NUMBER ));
    then
    echo "It's lower than that, guess again:"
    fi

    ((NUMBER_OF_GUESSES++))
    read GUESS
  done

  echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

  # Check user's stats
  # Since the games_played is default 0, then games_played should only be updated
  # Therefore, best_game should have a value inserted
  BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username = '$USERNAME';")

  if [[ -z $BEST_GAME ]];
  then
  INSERT_USER_AND_BEST_GAME=$($PSQL "INSERT INTO users(username, best_game) VALUES('$USERNAME', $NUMBER_OF_GUESSES);")

  elif [[ $NUMBER_OF_GUESSES -lt $BEST_GAME ]];
  then
  UPDATE_BEST_GAME=$($PSQL "UPDATE users SET best_game = $NUMBER_OF_GUESSES WHERE username = '$USERNAME';")

  fi
  
  UPDATE_GAMES_PLAYED=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE username = '$USERNAME';")
}

echo $SECRET_NUMBER

echo Enter your username: 
read USERNAME_INPUT
USERNAME=$($PSQL "SELECT username FROM users WHERE username = '$USERNAME_INPUT';")

if [[ -z $USERNAME ]];
then
echo -e "\nWelcome, $USERNAME_INPUT! It looks like this is your first time here."
GUESS_NUMBER $USERNAME_INPUT

else
GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username = '$USERNAME';")
BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username = '$USERNAME';")

echo -e "\nWelcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
GUESS_NUMBER $USERNAME

fi
