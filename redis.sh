#!/bin/bash

source ./common.sh

check_root

dnf module disable redis -y &>>$LOG_FILE
VALIDATE $? "Disbale Redis module"

dnf module enable redis:7 -y &>>$LOG_FILE
VALIDATE $? "Enable Redis module"

dnf install redis -y &>>$LOG_FILE
VALIDATE $? "Install Redis"

sed -i "s/127.0.0.1/0.0.0.0/g" /etc/redis/redis.conf
VALIDATE $? "Allowing Remote connections to Redis"

sed -i "/protected-mode/c protected-mode no" /etc/redis/redis.conf
VALIDATE $? "Not allowing protected-mode"

systemctl enable redis  &>>$LOG_FILE
VALIDATE $? "Enable Redis"

systemctl start redis  &>>$LOG_FILE
VALIDATE $? "Start Redis"

print_total_time