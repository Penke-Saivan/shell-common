#!/bin/bash
source ./common.sh
app_name=shipping
check_root
app_setup
java_setup
systemd_setup
dnf install mysql -y&>>$LOG_FILE

mysql -h "mysql.believeinyou.fun" -uroot -pRoboShop@1 -e "use cities"&>>$LOG_FILE

if [ $? -ne 0 ]; then 
    echo "use cities bock"
    mysql -h $MYSQL_IP -uroot -pRoboShop@1 < /app/db/schema.sql&>>$LOG_FILE
    mysql -h $MYSQL_IP -uroot -pRoboShop@1 < /app/db/app-user.sql &>>$LOG_FILE
    mysql -h $MYSQL_IP -uroot -pRoboShop@1 < /app/db/master-data.sql&>>$LOG_FILE
else
     echo -e "Shipping data is already loaded ... $Y SKIPPING $N"
fi
app_restart

print_total_time