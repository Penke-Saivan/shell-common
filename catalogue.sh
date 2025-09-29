#!/bin/bash
source ./common.sh
app_name=catalogue
check_root
app_setup
nodejs_setup
systemd_setup

cp $PRESENT_DIRECTORY/mongo.repo /etc/yum.repos.d/mongo.repo
VALIDATE $? "Adding mongodb repo"

dnf install mongodb-mongosh -y &>>$LOG_FILE
VALIDATE $? "Install mongodb-mongosh client"

INDEX=$(mongosh $MONGO_IP --quiet --eval "db.getMongo().getDBNames().indexOf('catalogue')")

if [ $INDEX -le 0 ]; then
    mongosh --host $MONGO_IP </app/db/master-data.js &>>$LOG_FILE
    VALIDATE $? "Load catalogue products"
else
    echo -e "Catalogue products already loaded ... $Y SKIPPING $N"
fi

app_restart

print_total_time