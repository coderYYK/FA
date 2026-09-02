# 汉天下 MES 环境搭建

### 环境

linux 版本:  CentOS Linux release 7.9.2009 (Core)

是否外网: 是

### 安装准备

#### 安装文件

```shell
mkdir /mes
mkdir /mes/soft
```

准备安装文件, 安装文件上传至 `/mes/soft` 目录

1) keepalived-1.3.9.tar.gz
2) tengine-2.3.1.tar.gz
3) pcre-8.32.zip
4) jdk-8u212-linux-x64.tar.gz

#### yum 源配置

1）备份

```shell
# CentOS-Base.repo备份
mv /etc/yum.repos.d/CentOS-Base.repo /etc/yum.repos.d/CentOS-Base.repo.bak
```

2）阿里云镜像源下载: https://mirrors.aliyun.com/repo/Centos-7.repo

3）文件上传至/etc/yum.repos.d/目录

<img src="img/001.png" alt="" style="zoom:80%; float: left" />

4）修改文件名称

```shell
cd /etc/yum.repos.d/
mv Centos-7.repo CentOS-Base.repo
```

5）清理缓存

```shell
yum clean all
```

6）生成缓存

```shell
yum makecache
```

#### 安装环境依赖

```shell
# vim工具
yum install -y vim
#unzip
yum install -y unzip
```

#### 系统环境配置

##### 修改主机名

```shell
hostnamectl set-hostname 主机名
```

##### 修改 hosts 映射

```shell
vim /etc/hosts
# 添加或修改对应的 IP 与主机名映射，例如：
10.41.110.17   mesapp001
```

##### 禁用 SELINUX 配置

```shell
vim /etc/selinux/config
修改 SELINUX=disabled
```

<img src="img/002.png" alt="" style="zoom:80%; float: left" />

##### 禁用 IPTABLES 防火墙

```shell
systemctl status firewalld.service
systemctl stop firewalld.service
systemctl disable firewalld.service
```

##### 新建用户和目录

```shell
groupadd mesgroup
useradd -g mesgroup mycim
passwd mycim
chown -R mycim:mesgroup /mes/soft/

mkdir /mes/application
chown -R mycim:mesgroup /mes/application
```

##### 内核参数调整

```shell
cat>>/etc/sysctl.conf<<EOF
fs.file-max = 6815744
net.ipv4.ip_local_port_range = 9000 65500
net.core.rmem_default = 262144
net.core.rmem_max = 4194304
net.core.wmem_default = 262144
net.core.wmem_max = 1048576
vm.min_free_kbytes=524288
EOF
```

```shell
sysctl -p
```

#####  Limits 配置(以实际为准)

```shell
cat>>/etc/security/limits.conf<<EOF
mycim   soft    nproc    2047
mycim   hard   nproc   16384
mycim   soft    nofile    10240
mycim   hard   nofile    65536
mycim   soft    stack    10240
mycim   hard   stack    10240
EOF
```

### 环境安装

#### JDK 安装

`以mycim用户通过ssh登入系统`

##### 解压

```shell
cd /mes/soft
tar -zxvf jdk-8u212-linux-x64.tar.gz
```

##### 配置 Java_Home

```shell
cd /home/mycim/
vim .bash_profile
```

末尾增加以下内容:

```shell
JAVA_HOME=/mes/soft/jdk1.8.0_212
export JAVA_HOME
PATH=$PATH:$HOME/bin:$JAVA_HOME/bin
export PATH
```

配置立即生效.

```shell
source .bash_profile
```

##### 修改 java.security

```shell
vim /mes/soft/jdk1.8.0_212/jre/lib/security/java.security
```

修改 securerandom.source

```shell
securerandom.source=file:/dev/./urandom
```

##### 检查

```shell
java -version
```

<img src="img/003.png" alt="" style="zoom:80%; float: left" />

#### mycim 服务部署

##### 部署

1）`以mycim用户通过ssh登入系统`

```shell
mkdir /mes/application/config
mkdir /mes/application/dump
mkdir /mes/application/lib
mkdir /mes/application/lib/backups
```

2）将启动包上传至 /mes/application/lib 目录下

3）将配置文件上传至 /mes/application/config 目录下

4）将启动文件上传至 /mes/application 目录下

<img src="img/004.png" alt="" style="zoom:80%; float: left" />

5）添加可执行权限

```shell
chmod +x mycim-*
```

<img src="img/005.png" alt="" style="zoom:80%; float: left" />

6）启动 mes 服务

```shel
/mes/application/mycim-server.sh start
/mes/application/mycim-webapp.sh start
```

##### 自启动

1）自启动脚本添加至 /mes/application 目录下

<img src="img/008.png" alt="" style="zoom:80%; float: left" />

2）添加可执行权限

```shell
chmod +x monitor-*
```

3）添加 crontab 配置

```shell
crontab -e
```

```shell
* * * * * sleep 30;/mes/application/monitor-server.sh
* * * * * sleep 30;/mes/application/monitor-webapp.sh
```

#### tengine 安装

`Tengine安装使用root权限,将以root登入系统`

##### 解压

```shell
cd /mes/soft/
tar -zxvf tengine-2.3.1.tar.gz
```

```shell
unzip pcre-8.32.zip -d /usr/local/
```

##### 创建依赖

```she
yum -y install make zlib zlib-devel gcc-c++ libtool  openssl openssl-devel
```

##### 编译安装

```shell
cd /mes/soft/tengine-2.3.1

./configure --prefix=/mes/soft/tengine --with-pcre=/usr/local/pcre-8.32

./configure --add-module=./modules/ngx_http_upstream_session_sticky_module/ --add-module=./modules/ngx_http_upstream_check_module/ --prefix=/mes/soft/tengine --with-pcre=/usr/local/pcre-8.32

chmod +x /usr/local/pcre-8.32/configure

make && make install
```

##### 配置 nginx.conf

```shell
cd /mes/soft/tengine/conf
cp nginx.conf nginx.conf.bak
```

将配置好的 nginx.conf 放至  /mes/soft/tengine/conf 目录下

```shell

#user  nobody;
worker_processes  4;

error_log  logs/nginx-4.error.log;
#error_log  logs/error.log  notice;
#error_log  logs/error.log  info;

#pid        logs/nginx.pid;


events {
	use epoll;
    worker_connections  65535;
}

# load modules compiled as Dynamic Shared Object (DSO)
#
#dso {
#    load ngx_http_fastcgi_module.so;
#    load ngx_http_rewrite_module.so;
#}

http {
    include       mime.types;
    default_type  application/octet-stream;

    log_format  main  '$remote_addr - $upstream_addr $remote_user [$time_local] "$request" '
                      '$status $body_bytes_sent "$http_referer" '
                      '"$http_user_agent" "$http_x_forwarded_for" $request_time $upstream_response_time';

	#proxy_temp_path   /home/oracle/tengine/cache/proxy_temp;
    #proxy_cache_path /home/oracle/tengine//cache/proxy_cache levels=1:2 keys_zone=cache_one:100m inactive=2d max_size=2g;
	
    #access_log  logs/access.log  main;

    sendfile        on;
    #tcp_nopush     on;

    #keepalive_timeout  0;
    keepalive_timeout  65;

    gzip  on;
	
	upstream mycim2 {
		session_sticky hash=plain;
		#ip_hash;
		server 10.41.110.17:8081;
		server 10.41.110.18:8081;
    check interval=3000 rise=2 fall=5 timeout=1000 default_down=false type=http;
    check_keepalive_requests 100;
    check_http_send "HEAD / HTTP/1.1\r\nHost: www.goushi.com\r\nConnection: keep-alive\r\n\r\n"; 
    check_http_expect_alive http_2xx http_3xx http_4xx;
	}
	
		

	
    server {
        listen 8888;
	client_max_body_size 100m;
        server_name mycim2;

        server_name_in_redirect off;


        charset utf-8;

        access_log logs/nginx-4.access.log main;

        location = /status.html {
        root html;
        index index.html index.htm index.jsp index.do index.action;
    }
		
		
        location / {
            proxy_pass http://mycim2;
            proxy_set_header Host $host:8888;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_connect_timeout 600s;
            proxy_read_timeout 600s;
            proxy_send_timeout 600s;
        }
        
        location /status {
            check_status;
        }
		
		
        #error_page  404              /404.html;

        # redirect server error pages to the static page /50x.html
        #
        error_page   500 502 503 504  /50x.html;
        location = /50x.html {
            root   html;
        }

        # deny access to .htaccess files, if Apache's document root
        # concurs with nginx's one
        #
        #location ~ /\.ht {
        #    deny  all;
        #}
    }
	server {                   
        listen  4443; 
        #charset koi8-r;

        #access_log  logs/host.access.log  main;

        root  html;

		#charset koi8-r;
		#access_log  /var/log/nginx/host.access.log  main;

		location /mycim2 {
			index  index.html;
		}
		location /api { 
            #rewrite ^/api/(.*)$ /$1 break; #重置api
			proxy_pass http://10.41.110.19:8888/mycim2/mobile;
        }

		# 配置设备页面，以facility开头的
		location ~ \/mycim2\/facility.* {
			try_files $uri /mycim2/facility.html;
		}

		# 配置lot操作页面，以lot开头的
		location ~ \/mycim2\/[lot]+.* {
			try_files  $uri $uri/ @lot;
		}

		# 配置主页
		location ~ \/mycim2\/[functions|my]* {
			try_files  $uri $uri/ @index;
			index  index.html;
		}

		# 重写uri
		location @index{
			rewrite \/mycim2\/[functions|my]* /mycim2/index.html last; 
		}

		location @lot {
			rewrite \/mycim2\/[lot]+.* /mycim2/lot.html last; 
		}

		# 图片资源直接请求
		location ~ \.[png|jpg|jpeg] {
			root   html;
		}

		error_page  404              /404.html;

		# redirect server error pages to the static page /50x.html
		#
		error_page   500 502 503 504  /50x.html;
		location = /50x.html {
			root   html;
		}
    }


}

```



##### 配置 log 归档

```shell
vim /mes/soft/tengine/sbin/cut_log.sh
```

```shell
#!/bin/sh
export NGINX_LOG=/mes/soft/tengine/logs
echo  "Cutting Nginx log..."
day=$(date -d yesterday +%Y-%m-%d)
prefix=$(find $NGINX_LOG -name *.access.log -exec basename {} \;|cut -d '.' -f1)
mv $NGINX_LOG/${prefix}.access.log $NGINX_LOG/${prefix}.access.log_${day}
kill -USR1 $(cat $NGINX_LOG/nginx.pid)
echo  "Cleaning Nginx log..."
find $NGINX_LOG/ -type f -mtime +15 -name '*log*' -exec rm {} \;
```

赋予执行权限

```shell
chmod +x /mes/soft/tengine/sbin/cut_log.sh
```

##### 配置 crontab

```shell
crontab -e
```

```shell
00 00 * * * /mes/soft/tengine/sbin/cut_log.sh
```

##### 开机自启

```shell
vim /etc/init.d/nginx
```

```shell
#!/bin/bash

# nginx Startup script for the Nginx HTTP Server

# it is v.0.0.2 version.

# chkconfig: - 85 15

# description: Nginx is a high-performance web and proxy server.

#              It has a lot of features, but it's not for everyone.

# processname: nginx

# pidfile: /var/run/nginx.pid

# config: /usr/local/nginx/conf/nginx.conf

nginxd=/mes/soft/tengine/sbin/nginx

nginx_config=/mes/soft/tengine/conf/nginx.conf

nginx_pid=/mes/soft/tengine/logs/nginx.pid

RETVAL=0

prog="nginx"

# Source function library.

. /etc/rc.d/init.d/functions

# Source networking configuration.

. /etc/sysconfig/network

# Check that networking is up.

[ ${NETWORKING} = "no" ] && exit 0

[ -x $nginxd ] || exit 0

# Start nginx daemons functions.

start() {

if [ -e $nginx_pid ];then

   echo "nginx already running...."

   exit 1

fi

   echo -n $"Starting $prog: "

   daemon $nginxd -c ${nginx_config}

   RETVAL=$?

   echo

   [ $RETVAL = 0 ] && touch /var/lock/subsys/nginx

   return $RETVAL

}

# Stop nginx daemons functions.

stop() {

        echo -n $"Stopping $prog: "

        killproc $nginxd

        RETVAL=$?

        echo

        [ $RETVAL = 0 ] && rm -f /var/lock/subsys/nginx /var/run/nginx.pid

}

# reload nginx service functions.

reload() {

    echo -n $"Reloading $prog: "

    #kill -HUP `cat ${nginx_pid}`

    killproc $nginxd -HUP

    RETVAL=$?

    echo

}

# See how we were called.

case "$1" in

start)

        start

        ;;

stop)

        stop

        ;;

reload)

        reload

        ;;

restart)

        stop

        start

        ;;

status)

        status $prog

        RETVAL=$?

        ;;

*)

        echo $"Usage: $prog {start|stop|restart|reload|status|help}"

        exit 1

esac

exit $RETVAL
```

添加开机启动

```shell
chkconfig --add /etc/init.d/nginx
chmod +x /etc/init.d/nginx
chkconfig --add nginx
/sbin/chkconfig --level 345 nginx on
```

##### Nginx 操作

```shell
#启动nginx服务
/mes/soft/tengine/sbin/nginx 
#停止nginx服务
/mes/soft/tengine/sbin/nginx -s stop
#重启nginx服务
/mes/soft/tengine/sbin/nginx -s reload
```

#### keepalived 安装

`keepalived安装使用root权限,将以root登入系统`

##### 依赖环境安装

```shell
yum -y install libnl libnl-devel gcc openssl-devel libnl3-devel pcre-devel net-snmp-agent-libs libnfnetlink-devel curl wget
```

##### 解压

```shell
cd /mes/soft
tar -zxvf keepalived-1.3.9.tar.gz
```

##### 安装

```shell
cd /mes/soft/keepalived-1.3.9

mkdir /usr/local/keepalived

./configure --prefix=/usr/local/keepalived/

make && make install
```

##### 自启动

```shell
vim /etc/init.d/keepalived
```

```shell
#!/bin/sh
#
# Startup script for the Keepalived daemon
#
# processname: keepalived
# pidfile: /var/run/keepalived.pid
# config: /etc/keepalived/keepalived.conf
# chkconfig: - 21 79
# description: Start and stop Keepalived

# Source function library
. /etc/rc.d/init.d/functions

# Source configuration file (we set KEEPALIVED_OPTIONS there)
#. /etc/sysconfig/keepalived
. /usr/local/keepalived/etc/sysconfig/keepalived

RETVAL=0

prog="keepalived"

start() {
    echo -n $"Starting $prog: "
    daemon keepalived ${KEEPALIVED_OPTIONS}
    RETVAL=$?
    echo
    [ $RETVAL -eq 0 ] && touch /var/lock/subsys/$prog
}

stop() {
    echo -n $"Stopping $prog: "
    killproc keepalived
    RETVAL=$?
    echo
    [ $RETVAL -eq 0 ] && rm -f /var/lock/subsys/$prog
}

reload() {
    echo -n $"Reloading $prog: "
    killproc keepalived -1
    RETVAL=$?
    echo
}

# See how we were called.
case "$1" in
    start)
        start
        ;;
    stop)
        stop
        ;;
    reload)
        reload
        ;;
    restart)
        stop
        start
        ;;
    condrestart)
        if [ -f /var/lock/subsys/$prog ]; then
            stop
            start
        fi
        ;;
    status)
        status keepalived
        RETVAL=$?
        ;;
    *)
        echo "Usage: $0 {start|stop|reload|restart|condrestart|status}"
        RETVAL=1
esac

exit $RETVAL
```

```shell
#赋予执行权限
chmod +x /etc/init.d/keepalived

cp /usr/local/keepalived/sbin/keepalived /usr/sbin/
```

修改 keepalived 配置文件

```shell
vim /usr/local/keepalived/etc/sysconfig/keepalived
```

将参数替换成

```shell
KEEPALIVED_OPTIONS="-D -f /usr/local/keepalived/etc/keepalived/keepalived.conf -D -S 0"
```

##### 设置 keepalived 日志

```shell
vim /etc/rsyslog.conf
```

在末尾添加

```shell
local0.*                                                /var/log/keepalived.log
```

<img src="img/006.png" alt="" style="zoom:80%; float: left" />

```shell
#重启日志服务
systemctl start rsyslog
```

设置 keepalived 自启动

```shell
chkconfig keepalived on
```

##### 配置 nginx 脚本

```shell
cd /usr/local/keepalived/etc/keepalived
```

```shell
vim check_nginx.sh
```

添加内容

```shell
#!/bin/sh
counter=$(ps -C nginx --no-heading|wc -l)
if [ "${counter}" = "0" ]; then
    /mes/soft/tengine/sbin/nginx
    sleep 2
    counter=$(ps -C nginx --no-heading|wc -l)
    if [ "${counter}" = "0" ]; then
        /etc/init.d/keepalived stop
    fi
fi
```

```shell
#赋予执行权限
chmod +x check_nginx.sh
```

##### 配置 keepalived 虚拟 IP

1）查看网卡：`ip addr` 查找本机 IP 地址的网卡 如：eth0 或者 eth1

<img src="img/007.png" alt="" style="zoom:80%; float: left" />

2）备份

```shell
cd /usr/local/keepalived/etc/keepalived
cp keepalived.conf keepalived.conf.bak
```

3）配置 keepalived.conf

```shell
! Configuration File for keepalived

global_defs {
   notification_email { #TODO modify it
   #  admin@xxx.com
   #  admin2@xxx.com
   }
   #notification_email_from mycim@gcl.com
   #smtp_server 192.168.200.1
   #smtp_connect_timeout 30
   router_id LVS_DEVEL
}
vrrp_script chk_http_port {
	script "/usr/local/keepalived/etc/keepalived/check_nginx.sh"
	interval 2
	weight 2
}

vrrp_instance VI_1 {
    state MASTER          #主MASTER/备BACKUP
    interface eth0        #绑定网卡
    virtual_router_id 51  #VRRP组名，两个节点的设置必须一样，以指明各个节点属于同一VRRP组
    priority 100          #主节点的优先级（1-254之间），备用节点必须比主节点优先级低
    advert_int 1          #组播信息发送间隔，两个节点设置必须一样
    authentication {      #设置验证信息，两个节点必须一致
        auth_type PASS
        auth_pass myCIM
    }
    virtual_ipaddress {   #指定VIP, 两个节点设置必须一样 
		10.41.110.19
    }
	track_script {
		chk_http_port
	}
}
```

```shell
! Configuration File for keepalived

global_defs {
   notification_email { #TODO modify it
   #  admin@xxx.com
   #  admin2@xxx.com
   }
   #notification_email_from mycim@gcl.com
   #smtp_server 192.168.200.1
   #smtp_connect_timeout 30
   router_id LVS_DEVEL
}

vrrp_script chk_http_port {
	script "/usr/local/keepalived/etc/keepalived/check_nginx.sh" ##Monitor nginx status
	interval 2
	weight 2
}

vrrp_instance VI_1 {
    state BACKUP          #主MASTER/备BACKUP
    interface eth0       #绑定网卡
    virtual_router_id 51  #VRRP组名，两个节点的设置必须一样，以指明各个节点属于同一VRRP组
    priority 99           #主节点的优先级（1-254之间），备用节点必须比主节点优先级低
    advert_int 1          #组播信息发送间隔，两个节点设置必须一样
    authentication {      #设置验证信息，两个节点必须一致
        auth_type PASS
        auth_pass myCIM
    }
    virtual_ipaddress {   #指定VIP, 两个节点设置必须一样
        10.41.110.19
    }
	track_script {
		chk_http_port
	}
}
```

##### keepalived 操作

```shell
# 启动
service keepalived restart
# keepalived状态查看
service keepalived status
```

