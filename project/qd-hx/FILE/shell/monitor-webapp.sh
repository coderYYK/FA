#! /bin/sh

source /etc/profile

#这里是你监控脚本的目录
cd /mes/application

procnum=`ps -ef|grep mycim2.war|grep -v grep|wc -l`
if [ $procnum -eq 0 ]
then
    echo `date +%Y-%m-%d` `date +%H:%M:%S` "restart service" >>/mes/application/logs/restart-webapp.log
    #这个是你启动脚本的目录 如果跟监控脚本在同一目录 就是./app.sh 后面是启动命令
    ./mycim-webapp.sh start
fi

