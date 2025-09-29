#!/bin/bash

source ./common.sh

check_root

dnf install mysql-server -y&>>$LOG_FILE
VALIDATE $? "Installng MYsql-server"
systemctl enable mysqld&>>$LOG_FILE
VALIDATE $? "enable MYsql-server"
systemctl start mysqld &>>$LOG_FILE
VALIDATE $? "Start MYsql-server"
mysql_secure_installation --set-root-pass RoboShop@1&>>$LOG_FILE
VALIDATE $? "Setting root passwrod for MYsql-server"

print_total_time