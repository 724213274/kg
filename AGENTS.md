## 项目目标

renren-security（人人权限系统）v5.5.0 是一款前后端分离的 Java 快速开发平台，
包含管理后台服务、对外 API 和 Vue3 管理前端。

当前项目包含以下模块：

- `renren-admin/`：Spring Boot 管理后台核心服务，端口 8080，上下文路径 `/renren-admin`。
- `renren-api/`：对外 API 服务，使用 token 认证。
- `renren-ui/`：Vue3 + TypeScript 管理后台前端，开发端口 8001。
- `renren-common/`：公共模块，提供工具类、异常、分页、Redis、XSS 过滤和校验等基础能力。
- `renren-dynamic-datasource/`：动态数据源模块。
- `renren-generator/`：代码生成器，可在线生成 entity、dao、service、vue 和 sql 代码。

后端基于 Spring Boot 4.0.5 + Apache Shiro 2.1 + MyBatis-Plus 3.5，
数据存储默认使用 MySQL；Redis 为可选缓存，默认关闭。
系统提供用户、角色、菜单、部门、字典、参数等权限管理，
并内置定时任务、文件存储（OSS）和代码生成能力。

## 必须维护的根目录文件

以后每次开发、修复、验证或调整项目，都必须同步检查并更新这两个文件：

- `TODO.md`：记录所有功能、完成状态、未完成事项、后续计划和验证状态。
- `Go.md`：记录如何安装依赖、初始化数据库、启动后端、启动前端、执行测试和常见问题。

如果一次更新改变了功能状态、启动方式、依赖、端口、账号、测试命令、运行限制或已知问题，
就必须修改 `TODO.md` 和/或 `Go.md`。

提交代码前要确认：

- `TODO.md` 中的完成状态和实际代码一致。
- `Go.md` 中的启动命令仍然可用。
- 不要把临时数据库、构建产物、缓存、依赖目录提交到 Git
  （例如 `target/`、`node_modules/`、`.tools/`、`.codegraph/`）。

## 技术架构

### 后端

- 核心框架：Spring Boot 4.0.5（JDK 17）
- 安全框架：Apache Shiro 2.1（基于 token 的前后端分离认证）
- 持久层：MyBatis-Plus 3.5.16
- 数据库连接池：Druid 1.2.28
- 定时任务：Quartz 2.5
- 接口文档：knife4j 4.5 / springdoc（Swagger）
- 工具库：Hutool 5.8、jsoup 1.15
- 参数校验：Hibernate Validator
- 缓存：Redis（可选，默认关闭）
- 支持数据库：MySQL 8+、Oracle 11g+、SQL Server 2012+、PostgreSQL 12+、达梦 8
- 文件存储：开发和生产环境统一使用腾讯云 COS，密钥只能通过环境变量注入

### PC端

- 框架：Vue 3.5 + TypeScript
- UI 组件：Element Plus 2.10
- 路由：Vue Router 4
- 状态管理：Pinia 2.3
- 网络请求：Axios
- 构建工具：Vite 5.4
- 图表：ECharts
- 富文本编辑器：wangEditor
- 样式：Tailwind CSS 3.4 + Less / Sass

### 移动端

- 工程位置：`gsy_github_app_flutter/`，Web、Android、iOS 共用同一套 Flutter 代码。
- 应用展示名称：`今日有进`；Android/iOS 启动页使用同一名称和“墨叠笺”图标，包名与签名标识保持不变。
- Flutter：3.47.0；Dart：3.13。
- UI：Material 3 基础组件 + `tdesign_flutter 1.1.2`，笔记表单、筛选和状态组件优先使用 TDesign。
- 网络：`dio 5.11`；Renren Admin 接口统一使用 `token` 请求头。
- 状态管理：
  - `flutter_redux`：用户信息、登录状态、退出登录。
  - `flutter_riverpod 3.4`：主题、语言、灰度模式、震动反馈、强制全屏详情。
  - `provider`、`signals`：保留给 GSY 原有兼容页面，不做无意义迁移。
  - 页面内部简单交互使用 `StatefulWidget` 局部状态。
- 路由：`MaterialApp` 根路由 + `GSYAdaptiveNavigation` 自适应导航。
  - 小屏幕使用底部导航。
  - 大屏使用 `NavigationRail`。
  - 支持 Master-Detail 双栏和“强制全屏详情”开关。
- 当前底部导航只保留“笔记”和“我的”，趋势页面及其接口已移除。
- 笔记业务：
  - 列表：`GET /renren-admin/note/page`。
  - 详情：携带 `id` 再次调用分页接口获取单条数据。
  - 上传：`POST /renren-admin/sys/oss/upload`。
  - 创建：`POST /renren-admin/note`。
  - 列表支持科目、状态筛选和分页，筛选栏向上滚动后吸顶。
  - 媒体轮播固定为 `8:5`，支持图片全屏缩放、视频播放、倍速、全屏和控制层自动隐藏。
- 登录与退出：
  - `POST /renren-admin/login`，请求包含 `username/password/captcha/uuid`。
  - 验证码来自 `GET /renren-admin/captcha`。
  - token 和用户名保存在 `SharedPreferences`。
  - `POST /renren-admin/logout` 退出；后端不可用时仍会清理本地会话。
  - token 缺失或接口返回 `401/403` 时，清理会话并跳转登录页。
- 本地存储：
  - `SharedPreferences`：token、用户名、主题、语言、震动、灰度、全屏详情配置。
  - `sqflite`：保留 GSY 原有缓存能力；Web 使用 `sqflite_common_ffi_web`。
- Web 与原生平台适配：
  - 使用条件导入隔离平台实现。
  - Web 文件选择使用原生 `input type=file`，移动端使用 `image_picker`。
  - Web 视频使用 HTML5 `<video>`，Android/iOS 使用 `video_player`。
  - App 根层使用 `GSYMediaQuery` 修正小米自由窗口异常安全区，避免小窗口黑屏。
- 后端地址按构建模式与运行平台自动切换：
  - Debug + Web：`http://127.0.0.1:8080/renren-admin`。
  - Debug + Android 模拟器：`http://127.0.0.1:8080/renren-admin`；Gradle 在 `preDebugBuild` 前自动执行 `adb reverse tcp:8080 tcp:8080`。
  - Debug + iOS 模拟器：`http://127.0.0.1:8080/renren-admin`。
  - Debug + 真机：通过 `--dart-define=RENREN_API=http://<电脑局域网IP>:8080/renren-admin` 指定，手机与电脑需处于同一局域网。
  - Release：`https://lucky-boy.xyz/renren-admin`。
  - `RENREN_API` 覆盖始终拥有最高优先级，不要在代码中写死会变化的局域网 IP。
- Android：
  - `compileSdk 36`、`targetSdk 35`、Java/Kotlin 17。
  - 当前 Release APK 限定 `arm64-v8a`。
  - 允许局域网 HTTP 明文访问。
- 运行和验证规则：
  - Flutter 默认运行在浏览器，不默认启动模拟器或真机。
  - 只有用户明确要求时才构建 Android APK。
  - 涉及 Web 和原生差异的修改，需要分别检查条件导入路径。

## 项目结构

```text
renren-security
├─ pom.xml                        父 POM（Spring Boot 4.0.5，JDK 17）
├─ docker-compose.yml
├─ README.md
├─ .gitignore
├─ AGENTS.md
│
├─ renren-common/                 公共模块
│  ├─ pom.xml
│  └─ src/main
│     ├─ java/io/renren/common
│     │  ├─ aspect/               切面
│     │  ├─ constant/             常量
│     │  ├─ convert/              类型转换
│     │  ├─ dao/                  基础 DAO
│     │  ├─ entity/               基础实体
│     │  ├─ exception/            异常
│     │  ├─ page/                 分页
│     │  ├─ redis/                Redis 工具
│     │  ├─ service/              基础 Service
│     │  ├─ utils/                工具类
│     │  ├─ validator/            校验
│     │  └─ xss/                  XSS 过滤
│     └─ resources/i18n/          国际化（messages、validation）
│
├─ renren-dynamic-datasource/     动态数据源模块
│  ├─ pom.xml
│  └─ src/main/java/io/renren/commons/dynamic/datasource
│     ├─ annotation/              数据源注解
│     ├─ aspect/                  切面
│     ├─ config/                  动态数据源配置
│     └─ properties/              配置属性
│
├─ renren-admin/                  管理后台（核心服务，8080，/renren-admin）
│  ├─ pom.xml
│  ├─ Dockerfile
│  ├─ db/                         数据库脚本
│  │  ├─ mysql.sql / oracle.sql / sqlserver.sql / postgresql.sql / dm8.sql
│  └─ src/main
│     ├─ java/io/renren
│     │  ├─ AdminApplication.java 启动类
│     │  ├─ common/               后台公共
│     │  │  ├─ annotation/
│     │  │  ├─ aspect/
│     │  │  ├─ config/
│     │  │  ├─ exception/
│     │  │  ├─ handler/
│     │  │  ├─ interceptor/
│     │  │  ├─ utils/
│     │  │  └─ validator/
│     │  └─ modules/              业务模块
│     │     ├─ job/               定时任务（config/controller/dao/dto/entity/init/service/task/utils）
│     │     ├─ log/               日志管理（登录/操作/错误日志）
│     │     ├─ oss/               文件存储（cloud/controller/dao/entity/service）
│     │     ├─ security/          安全模块（登录、验证码、token、Shiro、OAuth2）
│     │     │  ├─ config/ controller/ dao/ dto/ entity/ oauth2/ password/ service/ user/
│     │     └─ sys/               系统管理（用户/角色/菜单/部门/字典/参数）
│     │        ├─ controller/ dao/ dto/ entity/ enums/ excel/ redis/ service/
│     └─ resources
│        ├─ mapper/               MyBatis XML（job/log/oss/sys）
│        ├─ public/               静态资源
│        └─ application*.yml      配置（dev/test/prod）
│
├─ renren-api/                    API 服务（对外接口，token 认证）
│  ├─ pom.xml
│  ├─ Dockerfile
│  ├─ db/                         数据库脚本（同 admin）
│  └─ src/main
│     ├─ java/io/renren
│     │  ├─ ApiApplication.java
│     │  ├─ annotation/ config/ controller/ dao/ dto/ entity/ exception/ interceptor/ resolver/ service/
│     └─ resources
│        ├─ mapper/               UserDao.xml、TokenDao.xml
│        └─ application*.yml
│
├─ renren-generator/              代码生成器
│  ├─ pom.xml
│  └─ src/main
│     ├─ java/io/renren
│     │  ├─ GeneratorApplication.java
│     │  ├─ config/ controller/ dao/ entity/ service/ utils/
│     └─ resources
│        ├─ mapper/
│        ├─ static/               静态资源
│        ├─ template/             代码生成模板（.vm）
│        └─ views/                页面
│
├─ renren-ui/                     Vue3 PC端（8001）
   ├─ package.json
   ├─ vite.config.ts
   ├─ tsconfig.json
   ├─ index.html
   ├─ .env.development / .env.production
   ├─ public/                     静态资源（favicon 等）
   └─ src
      ├─ assets/                  静态资源（css/icons/images/theme）
      ├─ components/              公共组件（base、ren-dept-tree、ren-select、wang-editor 等）
      ├─ constants/               常量（app/cacheKey/config/enum）
      ├─ hooks/                   组合式函数（useView.ts）
      ├─ layout/                  布局（header/sidebar/view + layout.vue 等）
      ├─ router/                  路由（base.ts、index.ts，动态菜单）
      ├─ service/                 接口请求封装（baseService.ts）
      ├─ store/                   Pinia 状态管理
      ├─ types/                   类型声明（env/interface/shims）
      ├─ utils/                   工具（cache/http/theme/utils 等）
      └─ views/                   页面（job/oss/sys）
│
└─ gsy_github_app_flutter/       Flutter Web / Android / iOS
   ├─ lib/
   │  ├─ app.dart                应用入口、Redux/Riverpod、主题与路由
   │  ├─ common/
   │  │  ├─ net/                 Renren API、Dio、GraphQL、REST
   │  │  ├─ repositories/        数据仓库
   │  │  ├─ style/               主题、断点、自适应 Shell、安全区处理
   │  │  ├─ local/               SharedPreferences 封装
   │  │  ├─ localization/        多语言
   │  │  └─ utils/               导航和公共工具
   │  ├─ db/provider/            SQLite 数据缓存
   │  ├─ env/                    环境配置
   │  ├─ model/                  数据模型
   │  ├─ page/
   │  │  ├─ home/                首页与底部/侧边导航
   │  │  ├─ login/               Renren 登录和验证码
   │  │  ├─ note/                笔记列表、详情、上传、媒体轮播
   │  │  ├─ search/              GSY 兼容搜索
   │  │  └─ user/ 等             GSY 兼容页面
   │  ├─ provider/               Riverpod 应用状态
   │  ├─ redux/                  登录与用户状态
   │  └─ widget/                 公共 Widget
   ├─ android/                    Android 工程
   ├─ ios/                        iOS 工程
   ├─ web/                        Web 工程
   ├─ test/                       单元与 Widget 测试
   ├─ patrol_test/                Patrol 端到端测试
   └─ pubspec.yaml                依赖与构建配置
```

## 服务器生产环境目录

Linux 生产服务器采用构建产物部署，不上传完整源码、依赖目录或开发缓存。

```text
/opt/renren-security/
├─ app/                         后端构建产物
├─ config/                      敏感运行配置
├─ logs/                        后端 Java 运行日志
└─ db/                          数据库导出与迁移文件

/opt/mysql/
├─ data/                        MySQL 容器数据目录
└─ conf/my.cnf                  MySQL 容器配置文件

/var/www/renren-ui/             PC 前端构建产物
├─ index.html
└─ assets/
```

### 后端构建产物

- 目录：`/opt/renren-security/app/`
- 存放 `renren-admin.jar`
- 不存放源码、数据库文件、前端文件或日志
- 建议目录权限 `755`，JAR 文件权限 `640`，属主 `root:renren`

### 前端构建产物

- 目录：`/var/www/renren-ui/`
- 直接存放 `renren-ui/dist/` 目录中的内容
- 必须存在 `/var/www/renren-ui/index.html`
- 不允许形成 `/var/www/renren-ui/dist/index.html`
- 建议属主为 `www-data:www-data`，目录权限 `755`，普通文件权限 `644`

### 敏感配置

- 目录：`/opt/renren-security/config/`
- 存放 `renren.env`
- 包含数据库密码、腾讯云 COS SecretId、SecretKey 等敏感变量
- 不得提交到 Git，不得通过 Nginx 公开访问
- `renren.env` 建议权限为 `640` 或 `600`，所属组为 `renren`

### 数据迁移

- 目录：`/opt/renren-security/db/`
- 存放数据库导出、备份和生产升级 SQL
- SQL 包含用户、菜单和业务数据，不得通过 Nginx 公开访问
- 建议目录权限 `700`，由 root 管理

### 后端 Java 日志

后端日志目录：

```text
/opt/renren-security/logs/
```

主要文件：

```text
renren-admin.log       标准输出 stdout，主要应用日志
renren-admin.err.log   标准错误 stderr，底层运行错误
```

systemd 服务应配置：

```ini
StandardOutput=append:/opt/renren-security/logs/renren-admin.log
StandardError=append:/opt/renren-security/logs/renren-admin.err.log
```

日志主要用于排查：

- Spring Boot 启动和停止异常
- Tomcat、Druid、Quartz、MyBatis 初始化问题
- 数据库连接和业务接口异常
- 腾讯云 COS 上传异常
- JVM、类加载和未捕获异常

生产环境的 `io.renren` 日志级别为 `ERROR`，正常业务日志不会大量写入。`renren-admin.err.log` 为空不代表没有业务错误，业务异常通常仍会写入 `renren-admin.log`。

systemd 也会保存同一进程的日志，可使用：

```bash
journalctl -u renren-admin -f
journalctl -u renren-admin -n 200 --no-pager
```

### Nginx 访问和代理日志

Nginx 日志位置：

```text
/var/log/nginx/access.log
/var/log/nginx/error.log
```

用途：

- `access.log`：页面访问、接口请求、代理请求和 HTTP 状态码
- `error.log`：Nginx 配置错误、后端代理错误、502/504、TLS 和连接异常

常用命令：

```bash
tail -f /var/log/nginx/access.log
tail -f /var/log/nginx/error.log
```

### MySQL 容器日志

MySQL 容器运行日志使用：

```bash
docker logs mysql8
docker logs -f mysql8
docker logs --tail 200 mysql8
```

MySQL 数据目录映射：

```text
宿主机 /opt/mysql/data
→ 容器 /var/lib/mysql
```

MySQL 错误日志通常位于容器数据目录中：

```text
/var/lib/mysql/<hostname>.err
```

对应宿主机路径通常在：

```text
/opt/mysql/data/
```

MySQL 慢查询日志只有在 `/opt/mysql/conf/my.cnf` 中明确开启后才会产生。慢查询日志的具体路径以 MySQL 配置中的 `slow_query_log_file` 为准。

### 日志保存约束

- 日志和数据库文件不得提交到 Git
- 日志不得放入 `/var/www/renren-ui/`，避免被 Nginx 公开访问
- 需要为 `/opt/renren-security/logs/*.log` 和 `/var/log/nginx/*.log` 配置日志轮转
- 日志中可能包含用户 ID、请求地址、SQL 和错误堆栈，不应随意外传或公开分享

禁止在生产服务器部署或存放：

- `.git/`
- 后端 `target/` 目录
- 前端 `node_modules/` 目录
- `.tools/`、`.codegraph/` 等本地工具和缓存
- 完整移动端、Android、iOS 开发工程
- 临时截图、调试日志和签名文件

## 本地开发与构建命令

本地命令默认使用 Windows PowerShell，项目根目录为：

```text
D:\project\gk
```

### 后端

本地开发启动：

```powershell
cd D:\project\gk
$env:JAVA_HOME = "D:\Java\jdk-17.0.21.1"
.\scripts\run-admin-cos.ps1 -Profile dev
```

启动脚本会自动加载：

```text
D:\project\gk\config\renren.env
```

不得直接使用裸 `java -jar` 启动开发环境，否则不会自动加载腾讯云 COS 密钥。

后端本地地址：

```text
http://127.0.0.1:8080/renren-admin
http://127.0.0.1:8080/renren-admin/doc.html
```

本地构建：

```powershell
cd D:\project\gk
$env:JAVA_HOME = "D:\Java\jdk-17.0.21.1"
D:\project\gk\.tools\apache-maven-3.9.11\bin\mvn.cmd clean package -DskipTests
```

构建产物：

```text
D:\project\gk\renren-admin\target\renren-admin.jar
```

### PC 端

首次安装依赖或 `package-lock.json` 变更后执行：

```powershell
nvm use 18.20.8
cd D:\project\gk\renren-ui
npm i
```

本地开发启动：

```powershell
cd D:\project\gk\renren-ui
npm run dev
```

本地开发地址：

```text
http://127.0.0.1:8001/
```

生产构建：

```powershell
cd D:\project\gk\renren-ui
npm run build:prod
```

构建产物：

```text
D:\project\gk\renren-ui\dist\
```

PC 生产接口使用同源地址：

```env
VITE_APP_API=/renren-admin
```

### 移动端 Web

首次安装依赖和 Web SQLite 资源：

```powershell
cd D:\project\gk\gsy_github_app_flutter
D:\fvm\versions\3.47.0\bin\flutter.bat pub get
D:\fvm\versions\3.47.0\bin\dart.bat run sqflite_common_ffi_web:setup
```

本地 Debug Web 启动：

```powershell
cd D:\project\gk\gsy_github_app_flutter

D:\fvm\versions\3.47.0\bin\flutter.bat run -d web-server -t lib/main.dart --web-hostname=127.0.0.1 --web-port=8090
```

本地地址：

```text
http://127.0.0.1:8090/#login
```

Debug Web 自动使用：

```text
http://127.0.0.1:8080/renren-admin
```

Release Web 构建：

```powershell
cd D:\project\gk\gsy_github_app_flutter

D:\fvm\versions\3.47.0\bin\flutter.bat build web --release -t lib/main_prod.dart
```

构建产物：

```text
D:\project\gk\gsy_github_app_flutter\build\web\
```

Release 自动使用：

```text
https://lucky-boy.xyz/renren-admin
```

### 移动端 Android

默认不构建 Android APK。只有用户明确要求 Android 安装包时才执行。

Release APK 构建：

```powershell
$env:JAVA_HOME = "D:\Java\jdk-17.0.21.1"
$env:ANDROID_HOME = "D:\Android\Sdk"
$env:ANDROID_SDK_ROOT = "D:\Android\Sdk"

$env:PATH = "D:\fvm\versions\3.47.0\bin;D:\Android\Sdk\platform-tools;D:\Android\Sdk\cmdline-tools\latest\bin;" + $env:PATH

cd D:\project\gk\gsy_github_app_flutter

fvm flutter build apk --release `
  -t lib/main_prod.dart `
  --target-platform=android-arm64 `
  --no-shrink `
```

构建产物：

```text
D:\project\gk\gsy_github_app_flutter\build\app\outputs\flutter-apk\app-release.apk
```

Windows 不构建 iOS；iOS 构建必须在 macOS 和 Xcode 环境中执行。

### 本地环境地址

```text
后端开发：http://127.0.0.1:8080/renren-admin
PC 开发：http://127.0.0.1:8001/
移动端 Debug Web：http://127.0.0.1:8090/
移动端 Debug Android 模拟器：http://127.0.0.1:8080/renren-admin（自动 adb reverse）
移动端 Debug Web 后端：http://127.0.0.1:8080/renren-admin
移动端 Debug iOS 模拟器后端：http://127.0.0.1:8080/renren-admin
生产 HTTPS：https://lucky-boy.xyz/
生产 API：https://lucky-boy.xyz/renren-admin
```

Android/iOS 真机或临时联调其他后端时覆盖地址：

```powershell
--dart-define=RENREN_API=http://192.168.193.249:8080/renren-admin
```

## 原型与需求

生成原型页面时，统一参考当前系统的页面风格（白色卡片和 Element Plus 风格的交互）；每次生成的文件都放在 `原型/` 目录下，并按当前日期建立子目录（如 `原型/2026-12-10/`），PC端文件夹名称PC，移动端文件夹名称moblie，原型文件和对应的需求文档放在对应的PC文件夹或moblie文件夹里面；需求文档需说明功能范围、页面结构、核心交互流程、接口建议和验收标准，原型以可直接打开的单文件 HTML 为主，HTML + 原生 CSS/JavaScript ，数据可使用浏览器本地模拟并在文档中注明正式开发时的接口对接方式，其中一个端的没有需求则创建该端的空文件夹。

## 开发流程

- 每次新增业务，前端在 `renren-ui/src/views/` 下新建对应业务目录，并以 `index.vue` 作为页面入口；例如笔记业务使用 `renren-ui/src/views/note/index.vue`，原型还原也以该文件为准。
- 后端按同样的业务边界组织，在 `io.renren.modules.<业务名>` 下新增业务模块（如 `note`），并按 `controller / service / dao / entity / dto` 分层，不要将新业务堆放在 `sys` 等公共模块中。
- 新增业务需同步补充路由、菜单、权限标识和必要的接口文档，并保持前后端目录、接口路径和业务命名一致。
- 移动端新业务页面放在 `gsy_github_app_flutter/lib/page/<业务名>/`，接口、模型和页面组件按业务就近组织。
- 移动端双栏详情跳转必须使用 `GSYAdaptiveNavigation.openDetail`，不要在页面中写死双栏处理逻辑。
- 移动端涉及文件、视频、安全区或平台 API 时，必须考虑 Web 与 Android/iOS 的条件导入差异。

## 运行要求

- flutter项目没有要求运行在真机或者模拟器上面默认运行在浏览器上面。

## 打包和构建

- 移动端明确要打包安卓apk安装包的时候才打包Android包。

## 开发和验证要求

- 优先使用小而清晰的模块，每个文件职责明确。
- 遵守 Spring Boot、Vue3 、flutter各自生态的常规项目结构。
- PC端页面统一使用 Tailwind CSS 编写样式。
- PC端开发页面时优先复用 `renren-ui/src/components/` 下的公共组件，避免重复实现。
- 新增、编辑弹窗必须拆分为独立组件，放到对应业务目录下（如 `views/note/add-or-update.vue`）。
- 单个 Vue/TS 文件超过 500 行时必须拆分，保持模块职责单一、便于维护。
- 移动端优先使用TDesign组件库组件编写页面。
