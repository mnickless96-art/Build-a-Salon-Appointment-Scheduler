#! /bin/bash

echo -e "\n~~~~~ MY SALON ~~~~~\n"
PSQL="psql --username=freecodecamp --dbname=salon --tuples-only --no-align -c"
echo -e "\nWelcome to My Salon, how can I help you?"
salon(){
  i=0
  $PSQL "SELECT service_id,name FROM services;" | while IFS="|" read -r id name
  do
  i=$((i+1))
  echo "$id) $name"
  done
  read SERVICE_ID_SELECTED
  test="$($PSQL "SELECT service_id,name FROM services WHERE service_id = $SERVICE_ID_SELECTED;")"
  if [[ ! $test ]]
  then
  echo "I could not find that service. What would you like today?"
  salon
  else
  service="$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED;")"
  echo "What's your phone number?"
  read CUSTOMER_PHONE
    test="$($PSQL "SELECT customer_id,phone,name FROM customers WHERE phone = '$CUSTOMER_PHONE';")"
  if [[ ! $test ]]
  then
  echo "I don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME
  test="$($PSQL "INSERT INTO customers(phone,name) VALUES ('$CUSTOMER_PHONE','$CUSTOMER_NAME');")"
  user_id="$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE';")"
  echo "What time would you like your cut, $CUSTOMER_NAME?"
  read SERVICE_TIME
  test="$($PSQL "INSERT INTO appointments(time,customer_id,service_id) VALUES ('$SERVICE_TIME','$user_id',$SERVICE_ID_SELECTED);")"
  fi
  echo "I have put you down for a $service at $SERVICE_TIME, $CUSTOMER_NAME."
  fi
  }

salon