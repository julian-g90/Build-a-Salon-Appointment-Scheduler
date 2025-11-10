#! /bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"

echo -e "\n~~~~~~ OUR SALON ~~~~~~"
echo -e "\nWelcome to our salon, here are the sevices we offer :"

# service menu
SERVICES() {
  # get services
  SERVICES=$($PSQL "SELECT service_id, name FROM services")

  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi
  # display services
  echo "$SERVICES" | while read SERVICE_ID SERVICE_NAME
  do 
    SERVICE_NAME_FORMATED=$(echo $SERVICE_NAME | sed 's/| //')
    echo "$SERVICE_ID) $SERVICE_NAME_FORMATED"
  done
  # ask to select a service 
  read SERVICE_ID_SELECTED
  # if input is not a number
  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then 
    # send customer back to main menu
    SERVICES "That is not a valid service number"
  else
    # get service name selected
    SERVICE_NAME_SELECTED=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
    # if service doesn't exist
    if [[ -z $SERVICE_NAME_SELECTED ]]
    then 
      # send customer back to main menu
      SERVICES "This service doesn't exist, please select a service in the list:"
    else
      # ask for phone number
      echo -e "\nWhat's your phone number ?"
      read CUSTOMER_PHONE
      # get customer info
      CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")
      # if customer doesn't exist
      if [[ -z $CUSTOMER_NAME ]]
      then 
        # ask for customer name
        echo -e "\nYou are not registered, what's your name?"
        read CUSTOMER_NAME
        # insert new customer
        INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
      fi
      # get customer id
      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
      # ask for the time
      echo -e "\nWhat time would you like your $(echo $SERVICE_NAME_SELECTED | sed 's/| //'), $(echo $CUSTOMER_NAME | sed -E 's/^ *| *$//g')?"
      read SERVICE_TIME
      # insert appointment
      INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES('$CUSTOMER_ID', '$SERVICE_ID_SELECTED', '$SERVICE_TIME')")
      echo -e "\nI have put you down for a $(echo $SERVICE_NAME_SELECTED | sed 's/| //') at $SERVICE_TIME, $(echo $CUSTOMER_NAME | sed -E 's/^ *| *$//g')."
    fi
  fi
}

SERVICES