# QD-HX

## 基本信息

### 账号密码

MES-SVN 地址: http://svn.fa-software.com/svn/mycim2-semi/branches/QDLigent/module  yongkai.yin/yongkai123

HiChat3.0下载地址: https://hichat.hisense.com/  yinyongkai.ex/BD^gx980

堡垒机地址: https://itguard.hisense.com/shterm/#/business/resourceaccess  yinyongkai.ex/BD^gx980 zhengzhuang1.ex/shangyang2#  jiangzhou.ex/EY%dc838

SSO测试：zhutengbing/RT%ew8251 yinyongkai.ex/GR)qy224

虚拟桌面_WX: zhengzhuang1.ex/shangyang123#     yinyongkai.ex/shangyang1234#  jiangzhou.ex/Jzh0312#1

生产数据库: 

旧 ：172.16.101.19:1521/cimdb  mes_prod/Ud(3$n)1Gd7   sofa_registry/Ud7!3bYtcs sofa_registry_hx/Sp9)4G2f6r

新: 172.16.101.115:1521/cimmesdb  mes_prod/Ud(3$n)1Gd7  sofa_registry/Ud7!3bYtcs  sofa_registry_hx/Sp9)4G2f6r  SPC/4v7FvAJcEt SPC_XXL/4v7FvAJcEt

MES-TEST 地址:

​    http://10.19.197.62:8080/mycim2/login.do

​    https://10.19.197.62:8088/mycim2/login.do

​    sso登录：http://10.19.197.62:8080/mycim2/hxLogin.do

PDA-TEST 地址:

​	 https://10.19.197.62/mycim2/login.html

​	 http://10.19.197.62:4443/mycim2/login.html

​	 sso登录地址: https://10.19.197.62/mycim2/hxLogin.html

MES-PROD 地址:  

​	 F5:  https://172.16.101.110/mycim2/login.do

​    域名登录: https://cmes.hisense.com/mycim2/login.do

​	86单点: http://172.16.101.86:8080/mycim2/login.do

​	98单点:  http://172.16.101.98:8080/mycim2/login.do

​    sso登录: https://cmes.hisense.com

​    用户名/密码: ADMIN/LZmes666

PDA-PROD 地址: 

​	F5:  https://172.16.101.40/mycim2/login.html

​    域名登录: https://mbmes.hisense.com/mycim2/login.html

​	86单点: http://172.16.101.86:8081/mycim2/login.html

​	98单点:  http://172.16.101.98:8081/mycim2/login.html

   sso登录:  https://mbmes.hisense.com/mycim2/hxLogin.html

FTP服务器: 172.16.96.89 mes/lgtUpload#

## 流程功能描述

### 外延

外延是一种薄膜生长技术，在单晶衬底（晶圆）上生长一层与衬底晶体结构、晶格高度匹配的单晶薄膜。这层薄膜的质量直接决定了最终芯片（如功率器件、射频器件、LED等）的性能

#### 标准流程

裸片
 ↓
清洗
 ↓
氮气柜（短期存放）
 ↓
取片
 ↓
装石墨小盘
 ↓
洁净区
 ↓
外延炉

#### MO源管理

``半导体MO源``是制造高端化合物半导体芯片不可或缺的“高纯特种气体"。MO源在常温下通常是液体或固体。它们被封装在特殊的高洁净、高安全性不锈钢钢瓶（称为“源瓶”或“源罐”） 中。这些钢瓶并不直接放在反应炉（MOCVD反应室）里，而是放置在MOCVD设备的气体输送柜中。MO源本身就是“反应气体”的一部分，是“原料气”。它被精确输送到反应室，在衬底表面“生长”出新的材料层。

MO源材料创建 -> MO源放入钢瓶，绑定气体输送柜货架 -> 上机MOCVD炉

#### 外延片接料

接收外延片到`外延原材料库房`，绑定衬底号信息

#### 石墨盘管理

`外延石墨盘`是半导体制造中外延生长工艺所使用的一种关键承载部件（基座/托盘）。它用于承载半导体晶圆（如硅片、碳化硅片等），并在高温、反应气体的严苛工艺环境中，为晶圆提供稳定、平坦、加热均匀的支撑平台。简单来说，它就是外延炉里的托盘，晶圆放在它上面进行外延薄膜生长。新石墨盘首次使用、清洗后、或长时间停用后，都必须先烤。

`石墨大盘`:  整体一整块,跟加热系统直接耦合

`石墨小盘`:  镶嵌在大盘的凹槽里,一片晶圆对应一个小盘,晶圆直接放在小盘上。小盘嵌在大盘里

添加石磨盘物料 -> 接收到石墨盘库房，绑定货架位置 ->  石墨盘烘烤  ->  石墨盘上机（MOCVD炉）

#### 外延投片

外延作业面板，`一次外延进站`，将外延片装石墨小盘

$$PRODUCT_PROJECT添加产品号 -> 设置外延产品号规则  -> 设置外延产品流程规范 (根据工作区域自动带出)-> 投批 -> 外延出站

结构分类 + 结构代码 ------> 设备物理receip

#### 检测项进出站

根据外延产品流程规范配置的检测项，进出站，结束后批次FINISH 

#### 外延入库

入外延bank库房

### 制程

#### 原材料库

制程原材料库库房接收完工外延片

#### 制程创建批次

## 功能描述

## 相关配置

### 类表

$$PRODUCT_PROJECT  产品项目

$SUB_BANK_TYPE 外延原材料物料类型

$$USER_EVENT 设备事件权限设置

$EPI_TYPE 外延分类

$$PROJECT_CODE 投批类型













