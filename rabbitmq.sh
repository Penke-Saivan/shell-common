#!/bin/bash

source ./common.sh

check_root
cp $PRESENT_DIRECTORY/rabbitmq.repo /etc/yum.repos.d/rabbitmq.repo&>>LOG_FILE

dnf install rabbitmq-server -y&>>LOG_FILE
VALIDATE $? "Install RabbitMQ"
systemctl enable rabbitmq-server&>>LOG_FILE
VALIDATE $? "Enable RabbitMQ"
systemctl start rabbitmq-server&>>LOG_FILE
VALIDATE $? "Start RabbitMQ"

rabbitmqctl list_users | grep 'roboshop'

if [ $? -eq 0 ]; then 
    echo "Already user exits"
else
    rabbitmqctl add_user roboshop roboshop123
    echo -e "Added user $G-RobOSHOP$N"
fi

rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*"
VALIDATE $? "setting permissions"

print_total_time