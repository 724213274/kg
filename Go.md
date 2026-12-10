# Go

本文件记录项目的安装、初始化、启动和常见问题，命令均在 Windows PowerShell 下验证。

## 开发环境

- JDK 17（本机：`D:\Java\jdk-17.0.21.1`）
- Maven 3.6+（本机：`D:\project\gk\.tools\apache-maven-3.9.11`）
- MySQL 8.0+（本机服务：`MySQL2610`，端口 3306）
- Node.js 18 / 20（本机：nvm 安装的 `v18.20.8`）
- Redis 可选，默认关闭

## 初始化数据库

```powershell
$mysql = "C:\Program Files\MySQL\MySQL Server 26.10\bin\mysql.exe"

# 创建数据库
& $mysql -uroot -p123456 --default-character-set=utf8mb4 -e "CREATE DATABASE IF NOT EXISTS renren_security DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"

# 导入表结构（在项目根目录执行）
$OutputEncoding = New-Object System.Text.UTF8Encoding $false
$sql = Get-Content -Raw -Encoding UTF8 ".\renren-admin\db\mysql.sql"
$sql | & $mysql -uroot -p123456 --default-character-set=utf8mb4 renren_security
```

数据库连接配置位于 `renren-admin/src/main/resources/application-dev.yml`，默认 `root` / `123456`。

## 启动后端

```powershell
# 构建（首次会下载依赖）
$env:JAVA_HOME = "D:\Java\jdk-17.0.21.1"
D:\project\gk\.tools\apache-maven-3.9.11\bin\mvn.cmd clean install -DskipTests

# 运行管理后台
& "D:\Java\jdk-17.0.21.1\bin\java.exe" -jar .\renren-admin\target\renren-admin.jar --spring.profiles.active=dev
```

- 后端地址：http://localhost:8080/renren-admin
- 接口文档：http://localhost:8080/renren-admin/doc.html

## 启动前端

```powershell
cd renren-ui
npm install
npm run dev
```

- 前端地址：http://localhost:8001
- 默认账号：admin / admin
- Tailwind CSS 已通过 PostCSS 接入，页面开发可直接使用工具类；`preflight` 已关闭，避免覆盖 Element Plus 样式。

## 测试

```powershell
$env:JAVA_HOME = "D:\Java\jdk-17.0.21.1"
D:\project\gk\.tools\apache-maven-3.9.11\bin\mvn.cmd test
```

## 文件上传

- 当前上传文件保存到本地 `D:\localfile`
- 访问地址：`http://localhost:8080/renren-admin/localfile/yyyyMMdd/uuid.后缀`
- 配置项：`renren.oss.local-path`、`renren.oss.local-domain`（`application.yml`）
- 原七牛/阿里云/腾讯云实现已在 `OSSFactory.java` 中注释保留
- `/localfile/**` 已在 `ShiroConfig` 中放行，便于浏览器直接访问图片

## 笔记模块

- 建表与菜单初始化：在项目根目录执行 `mysql -uroot -p123456 renren_security < renren-admin/db/note.sql`
- 前端入口：`renren-ui/src/views/note/index.vue`
- 新增/编辑弹窗：`renren-ui/src/views/note/add-or-update.vue`
- 通用分页组件：`renren-ui/src/components/pagination/index.vue`
- 后端模块：`io.renren.modules.note`（controller/service/dao/entity/dto）
- 菜单路径：`note/index`，权限标识：`note:all`
- 如果通过「菜单管理」手动创建笔记菜单，必须把权限标识填为 `note:all`，否则接口会返回 403

## 前端公共组件

- 通用分页：`renren-ui/src/components/pagination/index.vue`
- 所有列表页统一通过该组件传入 `page / limit / total`，并监听 `size-change / current-change`

## 常见问题

1. `java` / `mvn` 不是内部命令：使用上面的完整路径，或把 JDK、Maven 的 `bin` 加入 PATH。
2. 前端启动报 `No active Node.js version`：用 nvm 切换到 18/20，或直接使用 nvm 安装目录下的 node/npm。
3. 数据库连接失败：确认 MySQL 服务已启动、`renren_security` 库已创建、账号密码与 `application-dev.yml` 一致。
4. 登录页验证码不显示：确认后端 8080 已启动，前端 `VITE_APP_API` 指向 `http://localhost:8080/renren-admin`。
5. Redis 相关报错：默认 `renren.redis.open=false`，无需安装 Redis；如需开启，修改 `application.yml` 并启动 Redis。
