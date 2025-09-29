#!/bin/bash

USERID=$(id -u)

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"
PRESENT_DIRECTORY=$PWD
MONGO_IP=mongodb.believeinyou.fun
MYSQL_IP=mysql.believeinyou.fun
LOGS_FOLDER="/var/log/catalogue-logs"
SCRIPT_NAME=$(echo $0 | cut -d "." -f1)
LOG_FILE="$LOGS_FOLDER/$FILE_NAME.log"
START_TIME=$(date +%s)

mkdir -p  $LOGS_FOLDER
echo "Script started executed $Y at $(date) ........$N" | tee -a $LOG_FILE

check_root(){

    if [ $USERID -ne 0 ]; then
        echo -e "Please use $G super user privilege $N" | tee -a $LOG_FILE
        exit 1
    else 
        echo -e "Already had $R Super User$N Privilege" | tee -a $LOG_FILE
    fi
}

VALIDATE(){

    if [ $1 -ne 0 ]; then
        echo -e "ERROR::  $2 is $R failure.... $N " | tee -a $LOG_FILE
        exit 1
    else
        echo -e " $2 is $G SUCCESS......$N" | tee -a $LOG_FILE
    fi        
}

print_total_time(){

END_TIME=$(date +%s)
TOTAL_TIME=$(( $END_TIME - $START_TIME ))
echo -e "Script executed in: $Y $TOTAL_TIME Seconds $N"

}

nodejs_setup(){
    dnf module disable nodejs -y  &>>$LOG_FILE
    VALIDATE $? "Disabling NodeJS"

    dnf module enable nodejs:20 -y  &>>$LOG_FILE
    VALIDATE $? "Enabling NodeJS"

    dnf install nodejs -y  &>>$LOG_FILE
    VALIDATE $? "Installing NodeJS"
    npm install  &>>$LOG_FILE
    VALIDATE $? "installing dependencies in the app directory where package.json is present"
}
java_setup(){
    dnf install maven -y &>>$LOG_FILE
    mvn clean package &>>$LOG_FILE
    VALIDATE $? "Cleaning packages and deps"

    mv target/shipping-1.0.jar shipping.jar &>>$LOG_FILE
    VALIDATE $? "Moved to folder where pom.xml is present"
}
python_setup(){
    dnf install python3 gcc python3-devel -y &>>$LOG_FILE
    VALIDATE $? "Instaling python"
    pip3 install -r requirements.txt &>>$LOG_FILE
    VALIDATE $? "Installing Deps"
}
systemd_setup(){

cp $PRESENT_DIRECTORY/$app_name.service "/etc/systemd/system/$app_name.service"
VALIDATE $? "copying $app_name to /etc/systemd/system/$app_name.service"

systemctl daemon-reload
VALIDATE $? "Daemon reloaded"

systemctl enable $app_name  &>>$LOG_FILE
VALIDATE $? "Enable $app_name"

systemctl start $app_name
VALIDATE $? "Start $app_name"
}
app_setup(){
    id roboshop&>>$LOG_FILE
    if [ $? -ne 0 ]; then 
        useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
        VALIDATE $? "Adding User"

    else
        echo -e "user alrerady exits.. $Y ..Skipping>>$N"
    fi  
    mkdir -p /app 
    VALIDATE $? "creating app directory"

    curl -o /tmp/$app_name.zip https://roboshop-artifacts.s3.amazonaws.com/$app_name-v3.zip 
    VALIDATE $? "Downloading $app_name code"

    cd /app 
    VALIDATE $? "changing directory to app"

    rm -rf /app/*
    VALIDATE $? "removing existing code "

    unzip /tmp/$app_name.zip &>>$LOG_FILE
    VALIDATE $? "Unzipping $app_name code into app"
}

app_restart(){
systemctl restart $app_name
VALIDATE $? "Restarted $app_name"
}