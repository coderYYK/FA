# 海信 MES 线上发布

### MES

#### 基础信息

虚拟桌面_WX: zhengzhuang1.ex/shangyang123#     yinyongkai.ex/shangyang123#  jiangzhou.ex/Jzh0312#1

堡垒机地址: https://itguard.hisense.com/shterm/#/business/resourceaccess  zhangpeipei4/QAZwsx1qa  yinyongkai.ex/BD^gx984   zhengzhuang1.ex/DP!ng151  jiangzhou.ex/EY%dc839

#### 打包

idea打包

```shell
gradle clean
```

<img src="img/009.png" alt="" style="zoom:80%; float: left" />

```shell
gradle buildAll
```

<img src="img/010.png" alt="" style="zoom:80%; float: left" />

打包文件

<img src="img/011.png" alt="" style="zoom:80%; float: left" />

#### 上传发布

1）服务器 172.16.101.86   172.16.101.98

2）打开 /mes/application/lib/backups 目录，新建备份文件夹，如 20260330

3）文件上传至备份目录

<img src="img/012.png" alt="" style="zoom:80%; float: left" />

4）赋权

```shell
chown -R mycim:mesgroup /mes/application/
```

5）切换用户

```shell
su - mycim
```

5）查看进程

```shell
ps -ef | grep mycim_
```

<img src="img/013.png" alt="" style="zoom:100%; float: left" />

5）杀死进程

```shell
kill -9 15482 15483 15484 15485
```

6）执行命令替换包

```shell
cp /mes/application/lib/backups/20260423/* /mes/application/lib
```

7）等待自启动，登录mes验证是否成功

```html
86单点: http://172.16.101.86:8080/mycim2/login.do
98单点:  http://172.16.101.98:8080/mycim2/login.do
sso登录: https://cmes.hisense.com
```

### PDA

#### 正式环境

##### 代码配置修改

1）baseConfig.js

```js
const production = process.env.NODE_ENV === 'production' || true;
const prefix = production ? '/mycim2' : '/';
const baseUrl = production ? '/api' : '/api';
```

<img src="img/017.png" alt="" style="zoom:100%; float: left" />

##### 打包发布

1）服务器 172.16.101.86   172.16.101.98

2）打包

```shell
yarn build
```

3）发布

​	root 用户登录服务器 ,目录切至 /mes/soft/tengine/html

​	将打包好dist文件夹拷贝到nginx服务器上，修改一下名字叫`mycim2`

<img src="img/018.png" alt="" style="zoom:100%; float: left" />

```shell
unzip dist.zip -d /mes/soft/tengine/html/mycim2
```



4）重启nginx

```shell
/mes/soft/tengine/sbin/nginx -s reload
```

5）等待自启动，验证是否成功

```html
86单点: http://172.16.101.86:8081/mycim2/login.html

98单点:  http://172.16.101.98:8081/mycim2/login.html

sso登录:  https://mbmes.hisense.com/mycim2/hxLogin.html
```

