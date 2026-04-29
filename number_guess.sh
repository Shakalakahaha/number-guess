#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read username

result=$($PSQL "select games_played, best_game from users where username='$username'")
if [[ -z $result ]]
  then
    echo "Welcome, $username! It looks like this is your first time here."
    $PSQL "insert into users(username) values('$username')"

  else
    IFS='|' read games_played best_game <<< "$result"
    echo "Welcome back, $username! You have played $games_played games, and your best game took $best_game guesses."
fi

#generate number
ans=$(( RANDOM % 1000 + 1))
guesses=0

echo "Guess the secret number between 1 and 1000:"

while true
do 
  read num

  if ! [[ $num =~ ^[0-9]+$ ]]
    then 
      echo "That is not an integer, guess again:"
      continue
  fi

  (( guesses++ ))

  if (( num < ans))
  then
    echo "It's higher than that, guess again:"

  elif (( num > ans))
  then
    echo "It's lower than that, guess again:"

  else
    echo "You guessed it in $guesses tries. The secret number was $ans. Nice job!"
    break
  fi
done      

$PSQL "update users 
set games_played = games_played + 1,
best_game = least(best_game, $guesses)
where username='$username'" > /dev/null

