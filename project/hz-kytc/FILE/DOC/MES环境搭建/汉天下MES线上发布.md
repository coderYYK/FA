# 汉天下 MES 线上发布

### MES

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

1）上传发布使用以mycim用户通过ssh登入服务器

2）打开 /mes/application/lib/backups 目录，新建备份文件夹，如 20251201

3）文件上传至备份目录 

<img src="img/012.png" alt="" style="zoom:80%; float: left" />

4）查看进程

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
cp /mes/application/lib/backups/xxxxxxxx/* /mes/application/lib
```

7）等待自启动，登录mes验证是否成功

### PDA

#### 本地环境

#####  前置准备

1）安装node，版本推荐 16.13.1 （推荐使用[nvm](https://github.com/nvm-sh/nvm)下载和管理node版本）

<img src="img/014.png" alt="" style="zoom:100%; float: left" />

2）安装[yarn](https://yarnpkg.com/)工具

```shell
npm install yarn
```

##### 配置修改

1）baseConfig.js

```js
const production = process.env.NODE_ENV === 'production' || false;
const prefix = production ? '/mycim2' : '/';
const baseUrl = production ? '/api' : '/api';
```

<img src="img/015.png" alt="" style="zoom:100%; float: left" />

2）vue.config.js

```js
 devServer: {
      open: true, // 是否自动弹出浏览器
      host: '0.0.0.0', // 项目启动的时候的域名，可以不写，不写的时候默认是localhost 以及 自己的IP
      port: '9999', // 端口号
      hotOnly: true, //是否开启热更新
      // inline: true,  //是否开启热更新
      proxy: { // 代理实现
        '/api': {
        // target: 'http://10.41.10.102:8080/mycim2/mobile/',  //本地
        target: 'http://localhost:8080/mycim2/mobile/',
        changeOrigin: true, // 是够跨域，虚拟的站点需要更管origin  
        ws:true,
        pathRewrite: {
          '^/api': '',
          }
        },
      }
   }
```

<img src="img/016.png" alt="" style="zoom:100%; float: left" />

##### 启动

1）进入到项目根目录

```shell
yarn install
```

2）启动前端应用

```shell
yarn serve --port 9999
```

#### 正式环境

##### nginx配置

```shell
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
```

##### 代码配置修改

1）baseConfig.js

```js
const production = process.env.NODE_ENV === 'production' || true;
const prefix = production ? '/mycim2' : '/';
const baseUrl = production ? '/api' : '/api';
```

<img src="img/017.png" alt="" style="zoom:100%; float: left" />

##### 打包发布

1）打包

```shell
yarn build
```

2）发布

​	root 用户登录服务器 ,目录切至 /mes/soft/tengine/html

​	将打包好dist文件夹拷贝到nginx服务器上，修改一下名字叫`mycim2`

<img src="img/018.png" alt="" style="zoom:100%; float: left" />

3）重启nginx

```shell
/mes/soft/tengine/sbin/nginx -s reload
```

##### APK 生成方式

1）HBuilder 导入项目

<img src="img/019.png" alt="" style="zoom:100%; float: left" />

2）修改 index.html 

```html
<!-- 测试 -->
	ip:<input id="ip" type="text" value="10.41.10.102:4443" /><button onclick="connect()">连接</button>
	<!-- 正式 -->
<!-- ip:<input id="ip" type="text" value="10.41.110.19:4443" /><button onclick="connect()">连接</button> -->
```

<img src="img/020.png" alt="" style="zoom:100%; float: left" />

3）云打包

<img src="img/021.png" alt="" style="zoom:100%; float: left" />

4）登录uniapp开发者平台，找到应用信息

<img src="img/022.png" alt="" style="zoom:100%; float: left" />

5）打包配置

<img src="img/023.png" alt="" style="zoom:100%; float: left" />

6）打包完成，生成APK

