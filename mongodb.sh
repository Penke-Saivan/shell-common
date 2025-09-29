#!/bin/bash

source ./common.sh

check_root

cp $PRESENT_DIRECTORY/mongo.repo /etc/yum.repos.d/mongo.repo
VALIDATE $? "Adding mongodb repo"

dnf install mongodb-org -y  &>>$LOG_FILE
VALIDATE $? "Installing mongodb"

systemctl enable mongod
VALIDATE $? "Enable mongodb"

systemctl start mongod
VALIDATE $? "start mongodb"

sed -i "s/127.0.0.1/0.0.0.0/g" /etc/mongod.conf
VALIDATE $? "Allowing remote connections to mongodb"

systemctl restart mongod
VALIDATE $? "restart mongodb"

print_total_time