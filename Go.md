# Go

本文件记录项目的安装、初始化、启动和常见问题，命令均在 Windows PowerShell 下验证。

后端、PC 端和移动端的完整本地启动、开发、构建与产物路径命令矩阵已记录在根目录 `AGENTS.md` 的“本地开发与构建命令”章节，命令统一使用可直接复制执行的 PowerShell 单行形式。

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

## Linux 生产环境预配置

- 服务器公网 IP：`134.175.21.18`
- PC 生产接口地址：`renren-ui/.env.production` 中的 `VITE_APP_API=/renren-admin`
- PC 生产站点：`https://lucky-boy.xyz/`
- Flutter 后端地址按构建模式自动切换：
  - Debug Web：`http://127.0.0.1:8080/renren-admin`
  - Debug Android/iOS：`http://192.168.215.249:8080/renren-admin`
  - Release：`https://lucky-boy.xyz/renren-admin`
- 后端生产环境：`spring.profiles.active=prod`
- MySQL 地址：`127.0.0.1:3306/renren_security`
- 文件访问域名：`https://cenweijin-1303826632.cos.ap-guangzhou.myqcloud.com/note`
- FFmpeg 路径：`/usr/bin/ffmpeg`
- Nginx 必须将 `/renren-admin/` 反向代理到 `http://127.0.0.1:8080`
- 生产文件存储：腾讯云 COS，桶 `cenweijin-1303826632`，地域 `ap-guangzhou`，路径前缀 `note`
- `renren.oss.qcloud.bucket-name` 支持完整桶名 `cenweijin-1303826632`，也兼容分开填写 `BucketName + AppID`

服务器生产目录：

```text
/opt/renren-security/app/       renren-admin.jar
/opt/renren-security/config/    renren.env 等敏感运行配置
/opt/renren-security/logs/      后端启动、运行和归档日志
/opt/renren-security/db/        数据库导出、备份和升级 SQL
/var/www/renren-ui/             dist 中的 PC 前端静态文件
```

生产日志排查位置：

```text
/opt/renren-security/logs/renren-admin.log         后端标准输出
/opt/renren-security/logs/renren-admin.err.log     后端标准错误
/var/log/nginx/access.log                          Nginx 访问和代理请求
/var/log/nginx/error.log                           Nginx 配置、代理和 TLS 错误
```

MySQL 容器日志：

```bash
docker logs mysql8
docker logs -f mysql8
docker logs --tail 200 mysql8
```

后端 systemd 日志：

```bash
journalctl -u renren-admin -f
journalctl -u renren-admin -n 200 --no-pager
```

禁止将 `.git/`、`target/`、`node_modules/`、`.tools/`、`.codegraph/`、完整移动端工程、临时截图和签名文件上传到服务器。

生产启动前必须设置 COS 密钥环境变量，密钥不要写入 Git：

```powershell
if (!(Test-Path .\config\renren.env)) {
  Copy-Item .\config\renren.env.example .\config\renren.env
}
# 编辑 config\renren.env，填入轮换后的实际密钥
$env:JAVA_HOME = "D:\Java\jdk-17.0.21.1"
.\scripts\run-admin-cos.ps1 -Profile dev
```

Linux systemd 部署时建议把这两项放入仅 root 可读的 `/opt/renren-security/config/renren.env`，再通过 `EnvironmentFile` 加载。

腾讯云 COS 实际写入与公网读取冒烟测试：

```powershell
Get-Content .\config\renren.env | ForEach-Object {
  if ($_ -match '^([^#][^=]*)=(.*)$') {
    Set-Item -Path ("Env:" + $Matches[1].Trim()) -Value $Matches[2].Trim()
  }
}
$env:RENREN_COS_SMOKE_TEST = "true"
$env:JAVA_HOME = "D:\Java\jdk-17.0.21.1"
D:\project\gk\.tools\apache-maven-3.9.11\bin\mvn.cmd `
  -pl renren-admin -am -DskipTests=false `
  -Dtest=QcloudCosSmokeTest -Dsurefire.failIfNoSpecifiedTests=false test
```

### 导出并迁移本地最新数据库

首次部署不要只导入原始 `renren-admin/db/mysql.sql`，应从本地 `renren_security` 导出完整数据库，保留当前菜单、权限、笔记和日志数据。

在本地 Windows PowerShell 执行：

```powershell
$dump="C:\Program Files\MySQL\MySQL Server 26.10\bin\mysqldump.exe"
$out="D:\project\gk\.tools\renren_security_latest.sql"
$env:MYSQL_PWD="123456"
& $dump --host=127.0.0.1 --port=3306 --user=root `
  --default-character-set=utf8mb4 --single-transaction --quick `
  --routines --triggers --events --no-tablespaces `
  --set-gtid-purged=OFF --databases renren_security --result-file=$out
Remove-Item Env:MYSQL_PWD
```

将 SQL 文件上传到服务器：

```text
/opt/renren-security/db/renren_security_latest.sql
```

首次导入服务器空库时执行：

```bash
docker cp /opt/renren-security/db/renren_security_latest.sql mysql8:/tmp/renren_security_latest.sql
docker exec -it mysql8 sh -c \
  'mysql -uroot -p --default-character-set=utf8mb4 < /tmp/renren_security_latest.sql'
```

该导出包含 `CREATE DATABASE`、`USE renren_security` 以及每个表的 `DROP TABLE IF EXISTS`。不要在已有正式数据的数据库上直接重复导入，除非已经确认备份并准备覆盖。

生产构建在本地 Windows 电脑执行，只上传后端 JAR、前端 `dist` 和数据库 SQL，不在服务器安装 Node.js、npm、nvm 或 Maven：

```powershell
cd D:\project\gk
D:\project\gk\.tools\apache-maven-3.9.11\bin\mvn.cmd clean package -DskipTests

cd .\renren-ui
npm ci
npm run build:prod
```

正常情况下不需要传 `--dart-define`，临时联调时才覆盖：

```powershell
--dart-define=RENREN_API=https://lucky-boy.xyz/renren-admin
```

## 测试

```powershell
$env:JAVA_HOME = "D:\Java\jdk-17.0.21.1"
D:\project\gk\.tools\apache-maven-3.9.11\bin\mvn.cmd test
```

## 文件上传

- 开发和生产环境统一使用腾讯云 COS，不再保存到本地磁盘
- 存储桶：`cenweijin-1303826632`
- 地域：`ap-guangzhou`
- 路径前缀：`note`
- 文件地址格式：`https://cenweijin-1303826632.cos.ap-guangzhou.myqcloud.com/note/yyyyMMdd/uuid.后缀`
- 启动后端前必须设置 `RENREN_QCLOUD_SECRET_ID` 和 `RENREN_QCLOUD_SECRET_KEY`
- COS 密钥禁止写入代码、配置文件或提交到 Git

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
6. COS 报 `bucket name must contain legal appid`：项目已升级 `cos_api` 到 `5.6.283`，旧版 `5.4.4` 不支持 `130` 开头的新 AppID。
7. COS 报 `NoSuchMethodError` 且涉及 HttpClient：项目已显式统一 `httpclient 4.5.13`，不要降级阿里云 SDK 带回的 `4.4.1`。
8. COS 上传成功但访问 URL 返回 403：将存储桶访问权限改为“公有读、私有写”，或实现签名 URL 访问。
9. Android App 请求生产验证码报 `HandshakeException` 或 Cronet `ERR_CONNECTION_CLOSED`：先确认模拟器 DNS 可解析 `lucky-boy.xyz`，再确认浏览器和 App 是否使用同一网络路径。当前已验证 Chrome 经 Clash 代理可访问，但 Dart/Cronet 直连 443 会被中断；不要仅通过修改 User-Agent 处理，因为该异常发生在 TLS 握手阶段。下一步应验证独立 HTTPS 端口或 CDN/代理入口。

## GSY GitHub App Web 精简版

- 目录：`gsy_github_app_flutter/`（Web 与移动端共用主工程）
- 移动端技术架构、目录职责和开发约束以根目录 `AGENTS.md` 的“技术架构 → 移动端”为准
- iPhone 16 移动端交互原型：`原型/2026-12-12/note-mobile-redesign/index.html`，逻辑尺寸 `393 × 852`；可直接双击打开，无 React/Babel/CDN 或服务器依赖
- 去模板化重设计版本：`原型/2026-12-12/note-mobile-redesign2/index.html`，可直接双击打开，采用原生 HTML/CSS/JavaScript，不依赖网络或构建
- 当前交付版：`原型/2026-12-12/note-mobile-redesign3/index.html`，使用 `design-mobile-apps` Skill 的 Sleek 四屏设计落成，直接双击打开；运行时仅加载同目录 `sleek.css`、`sleek.js` 与本地 `assets/` 图片，不依赖 CDN、在线字体、远程图片或构建步骤
- App 打包图标交付：`原型/2026-12-15/moblie/app-icons/`，最终采用“Ink Stack / 墨叠笺”方向，使用 MIT 开源 `anhao/icon-generator-skill` 从 1024 母版导出 Android adaptive/mipmap、Play Store、iOS AppIcon 全套；最终图标已替换到 `android/app/src/main/res/` 与 `ios/Runner/Assets.xcassets/AppIcon.appiconset/`，旧图标备份在 `.trash/icon-replacement-20261215/`；第三代对比见 `concepts-v3/concept-sheet.png`，预览见 `preview.png`
- 当前交付版覆盖搜索、科目/状态筛选、吸顶筛选、独立详情、鼠标拖动/触屏滑动轮播、图片全屏、视频播放演示、上传校验与发布、“我的”设置、主题/灰度切换和退出确认
- Flutter 移动端已按该版原型还原：笔记列表、独立详情、全屏上传页和“我的”页统一使用松墨/纸面视觉；本轮未构建 APK
- 393×852 Flutter Web 回归入口：`D:\fvm\versions\3.47.0\bin\flutter.bat run -d web-server --web-hostname=127.0.0.1 --web-port=8090`
- 移动端视觉证据目录：`gsy_github_app_flutter/tool/dbg/note_redesign_20261212/`
  - `note-list.png`
  - `note-list-mobile-debug.png`
  - `note-search-mobile.png`
  - `note-detail.png`
  - `note-detail-mobile-debug.png`
  - `my-page.png`
  - `my-page-mobile-debug.png`
  - `note-upload-widget.png`
- 最新移动端回归重点：搜索按钮会展开原生笔记搜索框并请求 `keyword`；卡片正文最多两行；compact 详情使用根 Navigator 全屏；我的页不显示额外 AppBar；主题开关为全局亮/暗模式，版本更新仍走原有更新检查。
- 笔记视觉字体使用本地精简资源 `static/font/NotoSansSC-Subset.ttf` 与 `static/font/NotoSerifSC-Subset.ttf`，离线运行不需要 Google Fonts。
- 科目标签、相对时间格式（今天/昨天/M月d日）、松墨顶栏、44×24 自绘胶囊开关和退出确认弹窗均按最新原型对齐。
- 原型本地验证命令（在 `原型/2026-12-12/note-mobile-redesign3` 目录执行）：

```powershell
node --check .\sleek.js
npx --yes esbuild .\sleek.css | Out-Null
npx --yes html-validate (Get-Item .\index.html).FullName
```
- 本次原型为本地静态 HTML，不调用 `lark-cli`，不会创建或发布飞书妙搭应用
- Codex 移动端设计 Skills 位于 `C:\Users\58356\.codex\skills\`：
  - `flutter-dev`：Flutter 页面、状态管理、响应式和性能规范。
  - `lark-apps`：UI mockup、高保真原型、线框图和视觉探索；该 Skill 可通过 `lark-cli` 操作飞书应用，执行前需要确认。
  - `unslop`：修正 AI 生成页面常见的间距、配色、图标和模板化问题。
- Flutter：3.47.0（FVM），Dart 3.13
- Flutter / Dart 版本以 `gsy_github_app_flutter/.fvmrc` 为唯一来源，切换时执行：

```powershell
cd D:\project\gk\gsy_github_app_flutter
fvm use <flutter版本>
fvm flutter --version
```

- VS Code 的 `dart.flutterSdkPath` 固定指向项目内稳定入口 `.fvm/flutter_sdk`，不要把路径改成 `.fvm/versions/<版本>` 或用户目录绝对路径。`fvm use` 会重定向该入口，Dart 版本随之变化。
- 切换后如果编辑器状态栏没有刷新，执行命令 `Dart: Restart Analysis Server` 或重新加载 VS Code 窗口。
- `.fvmrc` 中的 `updateVscodeSettings: false` 是为了保留上述稳定入口；否则 FVM 会把 VS Code 配置改写成带版本号的路径，并在切换时产生该警告，这是预期行为。`privilegedAccess: true` 用于让 FVM 重建本地符号链接；若 Windows 提示无权限，开启“开发者模式”后重新执行 `fvm use`。
- 终端里的裸 `flutter` / `dart` 使用 FVM 全局默认版本（本机当前为 Flutter 3.38.9 / Dart 3.10.8），不会自动读取当前目录的 `.fvmrc`；本工程必须使用 `fvm flutter` / `fvm dart`，否则 Dart 低于 `pubspec.yaml` 要求的 `>=3.13.0` 时会直接依赖解析失败。
- Android 通用 Release 包使用：

```powershell
cd D:\project\gk\gsy_github_app_flutter
fvm flutter build apk --release
```

  产物为 `build\app\outputs\flutter-apk\app-release.apk`。
- 仅用于临时验证的服务器 IP 直连构建（HTTP 明文，必须限制 `8080` 来源 IP，验证后立即关闭端口，禁止作为正式发布包）：

```powershell
$env:JAVA_HOME = 'D:\Java\jdk-17.0.21.1'
$env:ANDROID_HOME = 'D:\Android\Sdk'
$env:ANDROID_SDK_ROOT = 'D:\Android\Sdk'
$env:PATH = 'D:\fvm\versions\3.47.0\bin;D:\Android\Sdk\platform-tools;D:\Android\Sdk\cmdline-tools\latest\bin;' + $env:PATH
cd D:\project\gk\gsy_github_app_flutter
fvm flutter build apk --release `
  -t lib/main_prod.dart `
  --target-platform=android-arm64 `
  --no-shrink `
  --dart-define=RENREN_API=http://134.175.21.18:8080/renren-admin
```

  构建前先确认 `http://134.175.21.18:8080/renren-admin/captcha?uuid=diag` 从目标网络返回 `HTTP 200 image/gif`。正式使用仍需恢复已备案的 HTTPS 域名或提供带 IP SAN 的 HTTPS 证书。
- 若 Windows 报 `Daemon compilation failed`、`Could not close incremental caches` 或 `this and base files have different roots`，是 C 盘 Pub 缓存与 D 盘工程跨盘触发 Kotlin 增量缓存问题；`android/gradle.properties` 已设置 `kotlin.incremental=false` 规避。
- 若构建突然报 `Gradle build daemon disappeared unexpectedly` 或 `Gradle build daemon has disappeared`，本机已多次确认是 Gradle 9.1 + JDK 17 默认 G1 GC 在 `jvm.dll` 的 GC 线程中崩溃；`android/gradle.properties` 已改用 `-XX:+UseParallelGC -XX:ParallelGCThreads=4` 并设置 `org.gradle.workers.max=4`。该配置会增加少量打包时间，但可稳定完成 Release 构建。
- 打包时必须先进入 `gsy_github_app_flutter` 目录并配置上面的 `JAVA_HOME`、`ANDROID_HOME`、`ANDROID_SDK_ROOT`，否则会出现找不到 `pubspec.yaml`、目标入口或 Android SDK 的错误。
- 2026-12-15 已将该 IP 直连包安装到 Android 真机，确认登录和网络访问正常；该结果仅证明临时 HTTP 链路可用，不改变正式发布必须恢复 HTTPS 的安全要求。
- 首次安装 Web SQLite 资源：

```powershell
cd D:\project\gk\gsy_github_app_flutter
D:\fvm\versions\3.47.0\bin\flutter.bat pub get
D:\fvm\versions\3.47.0\bin\dart.exe run sqflite_common_ffi_web:setup
```

- 启动 Web 服务：

```powershell
cd D:\project\gk\gsy_github_app_flutter
D:\fvm\versions\3.47.0\bin\flutter.bat run -d web-server --web-hostname=127.0.0.1 --web-port=8090
```

- 浏览器地址：`http://127.0.0.1:8090/#login`
- 笔记页顶部标题：固定显示“你今天又进步了一点点”
- 登录方式：renren-admin 用户名/密码/验证码（默认 `admin / admin`，验证码必填）
- Debug Web 后端地址：`http://127.0.0.1:8080/renren-admin`；Release 自动使用生产地址，可用 `--dart-define=RENREN_API=...` 临时覆盖
- 退出：“我的”页 → 退出登录，调用 `POST /renren-admin/logout` 并清理本地 token
- 首页底部仅保留“笔记”和“我的”两个入口；“趋势”页面、中国用户趋势页面及对应网络接口已移除
- “我的”页：顶部仅保留头像/名称，原首页抽屉菜单已全部迁入；首页不再提供抽屉
- “我的”页不再显示“个人信息”入口，其余主题、语言、显示开关和退出登录保持不变
- “我的”页用户名：优先使用当前用户资料，缺失时读取 `renren_username` 本地会话，刷新后仍能显示 Renren 登录名
- 笔记页：`GET /renren-admin/note/page?page=1&limit=10`，可附加 `subject/status`，请求头带 `token`，需要 `note:all` 权限
- 笔记详情复用同一分页接口，移动端附加 `id` 查询单条：`GET /renren-admin/note/page?page=1&limit=1&id=...`
- 分页响应返回 `creatorName`（用户名）和 `creatorNameID`（用户 ID）。数据库 creator 为空的历史记录已统一写入 admin 用户 ID，不再由接口运行时兜底成 admin
- 笔记上传：右下角圆形 `+` FAB 打开上传表单，支持标题、科目、正文、图片/视频，可保存草稿或发布
- 笔记正文采用富文本编辑：工具栏支持标题、粗体、斜体、下划线、删除线、列表、引用、清除格式和撤销/重做；工具栏上方提供“全屏编辑”，全屏页可“恢复原大小”，退出后正文、格式和光标状态保留；编辑已有笔记时会把后端 HTML 转成编辑态，保存时再转回 HTML；编辑器持有稳定焦点节点，正文刷新不会中断键盘输入
- 全屏编辑使用独立 Quill 控制器，避免两个编辑器争抢同一文档；关闭全屏前统一回写正文和选区
- 笔记素材上传：`POST /renren-admin/sys/oss/upload`（multipart `file`），需要 `sys:oss:all` 权限，单文件限制 100MB
- 笔记创建：`POST /renren-admin/note`，请求体包含 `title/subject/status/content/media`，需要 `note:all` 权限
- 笔记编辑：`PUT /renren-admin/note`，请求体在创建字段基础上增加 `id`；删除：`DELETE /renren-admin/note`，请求体为笔记 ID 数组，均需要 `note:all` 权限
- 列表交互：普通笔记左滑显示“编辑 + 删除”，点击进入详情；草稿点击直接进入编辑页，左滑仅显示“删除”；动作托盘、按钮展开、编辑页转场和删除卡片收起均有动画
- 图片/视频选择按平台分流：Web 使用 `package:web` 创建原生 `<input type="file">` 并通过 `Blob.arrayBuffer()` 读取文件，移动端保留 `image_picker 1.2.4`；上传成功后自动关闭弹窗并刷新笔记列表
- 笔记返回结构：`data.total` + `data.list`，列表展示标题、科目、状态、摘要、更新时间和封面
- 笔记详情正文按 HTML 富文本渲染，保留标题、加粗、斜体、列表、引用、链接和代码样式
- 笔记筛选参数：`subject=行测/申论`、`status=已发布/草稿`，与 `keyword` 可组合使用
- 笔记页已移除搜索框、搜索/重置/刷新按钮、标题和总数；科目/状态使用 TDesign `TDropdownMenu`，保留深色横条、白色图标文字和吸顶效果
- 笔记页采用单个 `CustomScrollView` 管理搜索栏、本周学习、吸顶筛选和列表；空列表及 1～2 条笔记使用 `NeverScrollableScrollPhysics`，拖动不会改变内容位置，竖向拉拽达到阈值后通过 `RefreshIndicator.show()` 刷新；3 条以上才允许正常滚动和触底分页
- 详情页和“我的”页的顶部状态栏区域由主题色头部吸收，不再出现白色安全区空白块
- 主 Tab 切换只响应底栏 / 侧栏点击，`PageView` 已禁用左右拖动；笔记媒体轮播、图片缩放等其他页面的横向手势不受影响
- 筛选横条使用 `SliverPersistentHeader`，列表上滑超过吸顶阈值后固定在顶部
- 笔记列表使用趋势页同款 `GSYCardItem`、圆角、阴影、边距和 `OpenContainer` 淡入转场
- 卡片右上角显示行测/申论科目；列表卡片不再显示头像和作者；发布状态使用无背景、无圆角的图标加文字，放在媒体数量与时间之间；卡片右侧不再显示 `>`
- 点击笔记进入独立路由详情页，不再使用弹窗；详情顶部仅保留无背景 `<` 返回键、科目和分享键，移除头像/作者/发布状态；轮播下方先显示科目标签和日期，再显示标题与正文；底部互动栏已移除
- 详情顶部不再显示科目标题；`#行测/#申论` 标签使用无背景纯文字；轮播固定为 `8:5` 半高，页码状态与 PageView 分离，切换媒体时下方内容保持固定位置
- 详情顶部栏跟随应用主题色，返回箭头、标题“你今天又进步了一点点”和分享按钮使用白色前景并保持水平/垂直居中
- 视频媒体使用 `video_player 2.14.1`，支持 Web 与 Android；点击视频区域可暂停/继续
- 视频播放按平台条件编译：Web 使用原生 HTML5 `<video controls>`，Android/iOS 使用 `video_player`；Web 右上角全屏按钮会调用浏览器全屏并开始播放
- 后端上传 MP4 时自动调用 FFmpeg 转码为 H.264/AAC，避免手机 HEVC/H.265 视频在浏览器中无法播放
- FFmpeg 静态程序位于 `.tools/ffmpeg-node/node_modules/ffmpeg-static/ffmpeg.exe`，配置项为 `renren.oss.ffmpeg-path`
- 现有 HEVC 视频已原地转换为 H.264，并保留 `.hevc.mp4` 备份；`.tools/` 不提交到 Git
- 详情页不再显示分享按钮；图片点击进入 `InteractiveViewer` 全屏缩放，视频点击全屏后播放
- Web 视频控制层采用居中播放/暂停按钮，底部显示进度、时间和全屏按钮；不再额外叠加右上角全屏图标
- token 失效处理：接口返回 `401/403` 或“token失效/重新登录”时，清理本地 token 并自动返回登录页
- 登录验证码：按 150×40 原图完整显示，点击图片可刷新
- 笔记上传表单、加载和空状态继续使用 `tdesign_flutter`；列表卡片和详情页使用 Flutter 原生布局以对齐趋势页
- 灰度模式使用与震动反馈一致的 `SwitchListTile`，切换后立即对整个应用生效
- 8090 被占用时修改 `--web-port`
- 已知限制：Rive Native 动画替换为轻量图标；代码详情页以文本展示并支持打开 GitHub 新标签；通用 WebView 使用 iframe 或提示页；GraphQL 缓存仅内存；性能监控关闭

## GSY Flutter Android APK

- 移动工程：`gsy_github_app_flutter/`
- 应用显示名称：`今日有进`（包名保持 `com.shuyu.gsygithub.gsygithubappflutter`，可覆盖升级）
- Android SDK：`D:\Android\Sdk`
- Flutter：`D:\fvm\versions\3.47.0\bin\flutter.bat`
- Debug 后端地址：`http://192.168.215.249:8080/renren-admin`，手机需要和电脑处于同一局域网
- Release 后端地址：自动使用 `https://lucky-boy.xyz/renren-admin`
- 首次真机调试前，必须先配置 Flutter 的 Android SDK 路径，否则 `flutter devices` 检测不到手机（一次性操作）：

```powershell
D:\fvm\versions\3.47.0\bin\flutter.bat config --android-sdk "D:\Android\Sdk"
```

- 查看已连接手机序列号：`D:\Android\Sdk\platform-tools\adb.exe devices`；本机小米 `24129PN74C` 的 serial 为 `26e22f1f`
- 真机 Debug 运行（手机需开启 USB 调试并在手机上授权）：

```powershell
$env:JAVA_HOME='D:\Java\jdk-17.0.21.1'
$env:ANDROID_HOME='D:\Android\Sdk'
$env:ANDROID_SDK_ROOT='D:\Android\Sdk'
$env:PATH='D:\Android\Sdk\platform-tools;D:\Android\Sdk\cmdline-tools\latest\bin;'+$env:PATH
cd D:\project\gk\gsy_github_app_flutter
D:\fvm\versions\3.47.0\bin\flutter.bat run -d 26e22f1f -t lib/main.dart
```

- Debug 包后端为 `http://192.168.215.249:8080/renren-admin`，手机与电脑需在同一局域网且防火墙放行 8080
- 最新安装包：`D:\project\gk\进步笔记-生产环境-20261214.apk`（29,388,212 字节）
- 包名：`com.shuyu.gsygithub.gsygithubappflutter`
- 版本：`versionName 8.1.1` / `versionCode 72`
- 生产 API：`https://lucky-boy.xyz/renren-admin`
- SHA-256：`FA977B71349FFB685275DEFBA429752CABF5F6DAB7213498FC0B5D9F2F0E6577`
- 签名校验：APK Signature Scheme v2 通过
- 签名证书：`CN=Progress Note, OU=Mobile, O=Lucky Boy, L=Guangzhou, ST=Guangdong, C=CN`，RSA 4096
- 生产 keystore：`gsy_github_app_flutter/android/keys/progress-note-release.jks`
- 签名凭据备份：`gsy_github_app_flutter/android/keys/progress-note-release-credentials.txt`
- 上述 JKS、凭据文件和 `android/key.properties` 均被 Git 忽略，必须离线备份；丢失后无法覆盖更新已发布应用
- 之前使用 Debug 证书签名的旧安装包不能直接升级到生产签名包，需要先卸载旧版
- 重新构建：

```powershell
$env:JAVA_HOME='D:\Java\jdk-17.0.21.1'
$env:ANDROID_HOME='D:\Android\Sdk'
$env:ANDROID_SDK_ROOT='D:\Android\Sdk'
$env:PATH='D:\fvm\versions\3.47.0\bin;D:\Android\Sdk\platform-tools;D:\Android\Sdk\cmdline-tools\latest\bin;' + $env:PATH
$env:PSModulePath='C:\Windows\System32\WindowsPowerShell\v1.0\Modules'
cd D:\project\gk\gsy_github_app_flutter
D:\fvm\versions\3.47.0\bin\flutter.bat build apk --release -t lib/main_prod.dart --target-platform=android-arm64 --no-shrink
```

- 首次构建如果 Rive 原生库下载失败，先执行：

```powershell
$env:PSModulePath='C:\Windows\System32\WindowsPowerShell\v1.0\Modules'
D:\fvm\versions\3.47.0\bin\dart.bat run rive_native:setup --verbose -p android
```

- 小米自由窗口黑屏修复验证：

```powershell
cd D:\project\gk\gsy_github_app_flutter
D:\fvm\versions\3.47.0\bin\flutter.bat test test/common/style/gsy_media_query_test.dart
D:\fvm\versions\3.47.0\bin\flutter.bat analyze lib/app.dart lib/common/style/gsy_media_query.dart test/common/style/gsy_media_query_test.dart
```

- 兼容问题：小米工具助手在横屏应用上启动竖屏自由窗口时，可能向 Flutter 上报 `padding.top = 窗口完整高度`。应用根层 `GSYMediaQuery.sanitizeViewInsets` 会归零该异常边，避免 `Scaffold.body` 被压成 0 高度；正常状态栏、刘海和底部手势区保持不变。
- 已在 `24129PN74C`（Android 15）的 `369dp × 554dp` 自由窗口中验证 Release 包，笔记页和底部 Tab 正常显示。
- 全量 `flutter test` 当前有 3 个既有失败（搜索用户语言解析、搜索页弧形动画断言、模板测试引用不存在的 `MyApp`），与小米自由窗口修复无关；本次定向测试、静态分析、Release 构建和真机回归均通过。
- 手机与电脑跨网段或 Windows 防火墙拦截 8080 时，APP 无法连接后端。
