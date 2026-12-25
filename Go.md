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
  - Debug Android 模拟器：`http://127.0.0.1:8080/renren-admin`，Gradle 在 `preDebugBuild` 前自动执行 `adb reverse tcp:8080 tcp:8080`
  - Debug iOS 模拟器：`http://127.0.0.1:8080/renren-admin`
  - Android/iOS 真机：通过 `--dart-define=RENREN_API=http://<电脑局域网IP>:8080/renren-admin` 覆盖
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

## 简历文档

- 通用版 Word：`简历/Java-Vue全栈工程师-5年经验-通用版.docx`
- 可编辑源稿：`简历/Java-Vue全栈工程师-5年经验-通用版.md`
- 使用前替换联系方式、公司、学校和其他方括号占位内容，并将项目中的量化结果改为真实数据
- Word 由 `.tools/build_resume_docx.py` 使用项目文档依赖生成；生成后应重新检查分页和字体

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
- 新视觉 v2 原型：`原型/2026-12-24/moblie/v2/index.html`，四屏（笔记列表 / 笔记详情 / 上传笔记 / 我的）单文件 HTML，直接双击打开；预览图 `preview.png`，说明见同目录 `原型说明.md`；原有 Figma 复刻页与 `原型/2026-12-24/moblie/sleek-source/` 源文件保留不变
- 新视觉 v3 原型：`原型/2026-12-24/moblie/v3/index.html`，在 v2 基础上改为内联搜索（不遮挡列表）并移除卡片底部操作行；v2 与 v3 各自独立保留；预览图包括 `preview.png`、`preview-search.png`、`preview-search-results.png`、`preview-fullscreen.png`，说明见同目录 `原型说明.md`
- 新视觉 v4 原型：`原型/2026-12-24/moblie/v4/index.html`，在 v3 基础上移除「我的」页「强制全屏详情」设置项；v2、v3、v4 各自独立保留；预览图与说明文档见同目录
- 新视觉 v5 原型：`原型/2026-12-24/moblie/v5/index.html`，修正为移除「震动反馈」、保留「强制全屏详情」，并在同一 HTML 内直接展示全部交互状态（搜索展开/搜索结果/正文全屏/退出确认）；v2–v4 均独立保留
- 新视觉 v6 原型：`原型/2026-12-24/moblie/v6/index.html`，新增重新设计的登录页（含记住密码/密码显隐/验证码刷新），列表卡片按方案1加入常驻「⋯」菜单与删除确认并保留左滑；`index.html` 内同时展示 5 个主界面和 8 组交互状态；v2–v5 各自保留
- 新视觉 v7 原型：`原型/2026-12-24/moblie/v7/index.html`，在 v6 基础上补齐详情页图片查看（可缩放）与视频播放查看（进度/倍速/播放暂停/全屏按钮），`index.html` 交互状态区直接展示图片查看与视频播放两态；v2–v6 均独立保留
- 新视觉 v8 原型：`原型/2026-12-24/moblie/v8/index.html`，压缩登录页高度并完成键盘弹起适配（顶部折叠/滚动/模拟软键盘/收起键盘），验证码改为 6 位随机字符可刷新，记住密码位于密码与验证码之间；`index.html` 交互状态区新增「登录·键盘弹起」；v2–v7 均独立保留
- 新视觉 v9 原型：`原型/2026-12-24/moblie/v9/index.html`，在 v8 基础上删除记住密码行右侧「账号由管理员开通」、移除验证码图片刷新图标，并将提示改为「看不清？点击图片刷新」放在验证码下方；v2–v8 均独立保留
- 新视觉 v10 原型：`原型/2026-12-24/moblie/v10/index.html`，验证码行使用两列网格，验证码框右边缘与账号/密码输入框对齐；v2–v9 均独立保留
- 新视觉 v11 原型：`原型/2026-12-24/moblie/v11/index.html`，视频播放器新增倍速选择浮层（0.75x/1.0x/1.25x/1.5x/2.0x），`index.html` 交互状态区新增「视频倍速选择」状态，并交付 `preview-video-speed.png`；v2–v10 均独立保留
- App 打包图标交付：`原型/2026-12-15/moblie/app-icons/`，最终采用“Ink Stack / 墨叠笺”方向，使用 MIT 开源 `anhao/icon-generator-skill` 从 1024 母版导出 Android adaptive/mipmap、Play Store、iOS AppIcon 全套；最终图标已替换到 `android/app/src/main/res/` 与 `ios/Runner/Assets.xcassets/AppIcon.appiconset/`，旧图标备份在 `.trash/icon-replacement-20261215/`；第三代对比见 `concepts-v3/concept-sheet.png`，预览见 `preview.png`
- 头像与欢迎页视觉素材：`原型/2026-12-15/moblie/brand-images/index.html`，同目录包含 `logo.png`（596×574 透明头像）和 `welcome.png`（1242×2208 欢迎图）；已替换到 `gsy_github_app_flutter/static/images/`，欢迎图主体边界保持 `(324,618)–(888,1061)`、中心 `(606,839.5)`；旧图备份在 `.trash/brand-images-before-20261215/`，重绘脚本为同目录 `make_brand_images.py`
- 添加笔记 FAB 图标方案：`原型/2026-12-15/moblie/note-fab-icons/index.html`，提供 8 个原创 SVG 方案与 56px/48px 实机尺寸预览；参考 Alibaba Iconfont、Ant Design Icons（MIT）、Material Symbols（Apache-2.0）、Lucide（ISC）和 Tabler（MIT），当前方案位于 `icons/`，尚未替换 `note_page.dart` 的 `Icons.add_rounded`
- 添加笔记 FAB 图标方案第二版：`原型/2026-12-15/moblie/note-fab-icons-v2/index.html`，包含 8 个更偏实心负形、开卷、墨印、清单新增与翻页叠页的原创 SVG，并可跳转对比第一版；当前两版均仅位于原型目录，尚未替换 Flutter 工程图标
- 添加笔记 FAB 图标方案第三、四版：`原型/2026-12-15/moblie/note-fab-icons-v3/` 为 8 套全彩 SVG；`原型/2026-12-15/moblie/note-fab-icons-v4/` 为 16 套 512px PNG FAB，按纸感扁平、柔和立体、玻璃光感、复古印刷四组分类，`index.html` 支持筛选和 56px/48px/32px 预览；第四版生成脚本为同目录 `make_fab_icons.py`。当前已接入第四版 01“松墨叠笺”：资源 `static/images/note_add_pine_stack.png`，`NotePage` 使用透明 `FloatingActionButton` + 56px `Image.asset`，按钮位置、尺寸和上传逻辑不变
- 底部 Tab 图标方案：`原型/2026-12-15/moblie/tabbar-icons/index.html`，包含 6 组“笔记 / 我的”配对图标（墨叠笺、软糖雾蓝、极简开卷、双色墨块、墨印双章、成长书叶），每组有未选中/选中两态 SVG，共 24 个；原型支持 24px 实际底栏和手机页面切换预览，当前未替换 `NoteBottomBar` 图标
- 底部 Tab 图标方案第二版：`原型/2026-12-15/moblie/tabbar-icons-v2/index.html`，改为原生 24×24 极简网格，提供墨线、留白、书签、手账、叠笺、墨块 6 组配对方案；最终采用方案 D“手账”：4 个状态 SVG 位于 `static/icons/tabbar/d-journal-*.svg`，`NoteBottomBar` 使用 `SvgPicture.asset` 切换选中/未选中态，未选中态跟随主题 `subtext`，图标和文字作为整体在 56px 内垂直居中
- 当前交付版覆盖搜索、科目/状态筛选、吸顶筛选、独立详情、鼠标拖动/触屏滑动轮播、图片全屏、视频播放演示、上传校验与发布、“我的”设置、主题/灰度切换和退出确认
- Flutter 移动端已按 `v11` 原型还原为新视觉：登录页、笔记列表（渐变头卡 + 内联搜索 + 卡片「⋯」菜单/左滑）、独立详情（8:5 媒体、缩略图条、图片缩放查看、视频倍速/全屏）、全屏上传页（正文 0/500、全屏富文本编辑）和“我的”页统一使用浅灰蓝背景、靛蓝紫渐变、白卡和悬浮圆角 Dock；本轮未改后端、未构建 APK
- 393×852 Flutter Web 回归入口：`D:\fvm\versions\3.47.0\bin\flutter.bat run -d web-server --web-hostname=127.0.0.1 --web-port=8090`
- Android 模拟器 `emulator-5554` 视觉回归入口（后端需先在 8080 启动，Gradle 会自动 `adb reverse tcp:8080 tcp:8080`）：

```powershell
$env:JAVA_HOME='D:\Java\jdk-17.0.21.1'
$env:ANDROID_HOME='D:\Android\Sdk'
$env:ANDROID_SDK_ROOT='D:\Android\Sdk'
$env:PATH='D:\Android\Sdk\platform-tools;'+$env:PATH
cd D:\project\gk\gsy_github_app_flutter
D:\fvm\versions\3.47.0\bin\flutter.bat run -d emulator-5554 -t lib/main.dart --no-pub
```

- 模拟器截图：`D:\Android\Sdk\platform-tools\adb.exe -s emulator-5554 exec-out screencap -p > shot.png`；本轮已在 `emulator-5554` 逐屏核对登录、列表、内联搜索与结果、卡片「⋯」菜单、删除确认、左滑、详情、图片查看器、视频查看页、上传页、正文全屏编辑和我的页
- 新视觉定向回归：

```powershell
cd D:\project\gk\gsy_github_app_flutter
D:\fvm\versions\3.47.0\bin\flutter.bat test test/page/note test/page/login test/widget/note_bottom_bar_test.dart --no-pub
D:\fvm\versions\3.47.0\bin\flutter.bat analyze --no-pub
```

- 本轮定向测试 27 项全部通过；静态分析无本轮新增告警（项目既有 `test/widget_test.dart` 仍引用不存在的 `MyApp`）
- 模拟器访问个别历史腾讯云 COS 媒体时可能出现 `SSLHandshakeException` / `connection closed`（网络链路问题，页面已有深色占位兜底）；新上传视频的封面/时长由后端 FFmpeg 提取，旧素材缺少 `poster/duration` 时客户端回退到原生视频首帧和播放器时长
- 2026-12-25 后端与 PC/App 联动已补齐：执行增量 SQL `mysql -uroot -p123456 renren_security < renren-admin/db/note_upgrade_20261224.sql` 后重启 `renren-admin`；新增接口见 `NoteController`：`GET/PUT /note/profile`、`POST/DELETE /note/{id}/favorite`、`GET /note/search/suggestions`、`POST/GET /note/search/history`、`GET/POST/DELETE /note/hot-keyword`；`POST /note` 返回 `{id}`；视频上传 `/sys/oss/upload` 额外返回 `poster` 与 `duration`
- PC 管理端笔记页已接入收藏统计/筛选/切换、搜索热词管理、最近搜索记录和视频封面时长；编辑弹窗支持草稿自动保存。构建验证：`cd renren-ui; npm run build:prod`
- App 端已接入真实「我的」统计与资料编辑、收藏、搜索历史/热词、草稿自动保存、详情更多菜单和视频封面时长。定向验证：`D:\fvm\versions\3.47.0\bin\flutter.bat test test/page/note test/page/login test/widget/note_bottom_bar_test.dart --no-pub`（29 项）
- 若上传视频缺少封面/时长：确认 `renren.oss.ffmpeg-path` 可执行（本机 `.tools/ffmpeg-node/node_modules/ffmpeg-static/ffmpeg.exe`，生产 `/usr/bin/ffmpeg`），元数据提取失败不会阻断上传
- 2026-12-25 笔记权限规则：普通登录用户仅能访问自己的数据（`page` 服务层强制 `creator=当前用户`，详情/修改/删除/收藏校验归属，profile 仅统计自己）；全量数据接口 `GET /note/overview`、`GET /note/search/history`、热词管理、`PUT /note/publish` 需要 `note:all` 权限；内置 `super_admin=1`（admin）或获得 `note:all` 菜单授权的角色（如现有 superadmin 角色用户 cenweijin）可查看全量。普通用户无需 `note:all` 即可使用 App 个人接口；`POST /sys/oss/upload` 对所有登录用户开放但仅允许图片/视频且限制 100MB
- 2026-12-25 APP 版本控制：执行 `mysql -uroot -p123456 renren_security < renren-admin/db/app_version.sql`（新增 `app_version` 表、菜单 `app/version` 与权限 `app:version:all`）。PC 菜单「系统设置 → APP版本控制」只有管理员/超级管理员可见；APK 上传接口 `POST /app/version/upload` 将文件存入 COS `app/versions/yyyyMMdd/`，返回 `{url,fileName,fileSize}`；发布接口同一时间只保留一个已发布版本；App 公开读取 `GET /app/version/latest`（无需 token）
- App 更新行为：冷启动时 `WelcomePage` 静默检查最新版本，有更新才弹窗、无更新或请求失败不打扰；「我的 → 检测更新」手动检查。Android 采用应用内 Dio 下载并显示进度，下载完成后申请 `REQUEST_INSTALL_PACKAGES` 并通过 FileProvider 调起系统安装器；iOS/Web 点击更新用外部浏览器打开下载地址。版本比较使用语义化版本号（如 `8.1.2`），每次发版需同步修改 `gsy_github_app_flutter/android/app/build.gradle` 的 `versionName` 并上传对应 APK
- App 更新定向测试：`D:\fvm\versions\3.47.0\bin\flutter.bat test test/page/app_version test/page/note test/page/login test/widget/note_bottom_bar_test.dart --no-pub`
- 2026-12-25 App 当前版本升级为 `1.0.2`：Android `versionName 1.0.2` / `versionCode 75`，iOS 短版本 `1.0.2` / build `38`，`pubspec.yaml` 为 `1.0.2+75`。后续发版继续同时递增版本号与构建号；PC「APP版本控制」上传新 APK 时填写版本号 `1.0.2` 后发布
- 2026-12-25 App 细节修复：登录验证码图标与账号/密码左对齐；头像上传即时本地回显（`profile_avatar_cache`）；关于点击提示「暂无关于」；详情正文上下居中；列表/上传页底部留白收紧；新建笔记默认「行测」；附件横排缩略图、逐文件上传进度条、图片缩放预览、视频播放入口与右上角移除按钮，附件顺序按上传先后保持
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
- Debug 后端地址按平台自动选择：Web、Android 模拟器和 iOS 模拟器均使用 `http://127.0.0.1:8080/renren-admin`；Android Debug 构建会由 Gradle 自动执行 `adb reverse tcp:8080 tcp:8080`；真机或临时联调使用 `--dart-define=RENREN_API=...` 覆盖，Release 自动使用生产地址
- 退出：“我的”页 → 退出登录，调用 `POST /renren-admin/logout` 并清理本地 token
- 首页底部仅保留“笔记”和“我的”两个入口；“趋势”页面、中国用户趋势页面及对应网络接口已移除
- “我的”页：顶部仅保留头像/名称，原首页抽屉菜单已全部迁入；首页不再提供抽屉
- “我的”页不再显示“个人信息”和“震动反馈”入口，保留主题、语言、全屏详情、灰度开关和退出登录
- “我的”页用户名：优先使用当前用户资料，缺失时读取 `renren_username` 本地会话，刷新后仍能显示 Renren 登录名
- 笔记页：`GET /renren-admin/note/page?page=1&limit=10`，可附加 `subject/status`，请求头带 `token`，需要 `note:all` 权限
- 笔记详情复用同一分页接口，移动端附加 `id` 查询单条：`GET /renren-admin/note/page?page=1&limit=1&id=...`
- 分页响应返回 `creatorName`（用户名）和 `creatorNameID`（用户 ID）。数据库 creator 为空的历史记录已统一写入 admin 用户 ID，不再由接口运行时兜底成 admin
- 笔记上传：右下角圆形 `+` FAB 打开上传表单，支持标题、科目、正文、图片/视频，可保存草稿或发布
- 笔记正文采用富文本编辑：工具栏支持标题、粗体、斜体、下划线、删除线、列表、引用、清除格式和撤销/重做；工具栏上方提供“全屏编辑”，全屏页可“恢复原大小”，退出后正文、格式和光标状态保留；编辑已有笔记时会把后端 HTML 转成编辑态，保存时再转回 HTML；编辑器持有稳定焦点节点，正文刷新不会中断键盘输入
- 富文本工具栏采用紧凑尺寸：普通图标按钮点击区为 `34×32`，图标基础尺寸 `14`、显示比例 `1.35`，分组及行间距为 `2`；标题样式下拉按钮宽度随文字自适应、高度固定 `32`，避免中文正文或英文 Normal 文本溢出
- 富文本换行兼容：`noteHtmlToDelta` 将 `<p>` 视为块级元素，并把 HTML 文本节点里的原始换行转为 `<br>`，确保相邻段落、空段落 `<p><br></p>` 和手写换行在再次编辑时保留；全屏富文本使用 `resizeToAvoidBottomInset: false` + `MediaQuery.removeViewInsets(removeBottom: true)`，键盘弹出不压缩编辑区高度
- 全屏编辑使用独立 Quill 控制器，避免两个编辑器争抢同一文档；关闭全屏前统一回写正文和选区
- 笔记素材上传：`POST /renren-admin/sys/oss/upload`（multipart `file`），需要 `sys:oss:all` 权限，单文件限制 100MB
- 笔记创建：`POST /renren-admin/note`，请求体包含 `title/subject/status/content/media`，需要 `note:all` 权限
- 笔记编辑：`PUT /renren-admin/note`，请求体在创建字段基础上增加 `id`；删除：`DELETE /renren-admin/note`，请求体为笔记 ID 数组，均需要 `note:all` 权限
- 列表交互：普通笔记左滑显示“编辑 + 删除”，点击进入详情；草稿点击直接进入编辑页，左滑仅显示“删除”；动作托盘、按钮展开、编辑页转场和删除卡片收起均有动画
- 操作托盘关闭：托盘展开后轻微右滑或直接松手即可收起；横向手势覆盖整行，从右侧编辑/删除按钮区域右滑同样可关闭
- 图片/视频选择按平台分流：Web 使用 `package:web` 创建原生 `<input type="file">` 并通过 `Blob.arrayBuffer()` 读取文件，移动端保留 `image_picker 1.2.4`；上传成功后自动关闭弹窗并刷新笔记列表
- 笔记返回结构：`data.total` + `data.list`，列表展示标题、科目、状态、摘要、更新时间和封面
- 笔记详情正文按 HTML 富文本渲染，保留标题、加粗、斜体、列表、引用、链接和代码样式
- 笔记筛选参数：`subject=行测/申论`、`status=已发布/草稿`，与 `keyword` 可组合使用
- 笔记搜索栏：固定悬浮在笔记页顶部 `Stack + Positioned(0,0,0)`，不属于 `CustomScrollView`，展开或滚动时不改变下方周摘要、筛选栏和列表布局；展开时不自动获取焦点，用户点击输入框后才弹键盘，关闭时释放焦点并清理防抖与关键词
- 笔记页已移除搜索框、搜索/重置/刷新按钮、标题和总数；科目/状态使用 TDesign `TDropdownMenu`，保留深色横条、白色图标文字和吸顶效果
- 笔记页采用单个 `CustomScrollView` 管理本周学习、吸顶筛选和列表，搜索栏为顶部固定浮层；空列表及 1～2 条笔记使用 `NeverScrollableScrollPhysics`，拖动不会改变内容位置，竖向拉拽达到阈值后通过 `RefreshIndicator.show()` 刷新；3 条以上才允许正常滚动和触底分页
- 详情页和“我的”页的顶部状态栏区域由主题色头部吸收，不再出现白色安全区空白块
- 主 Tab 切换只响应底栏 / 侧栏点击；首页两个 Tab 使用 `IndexedStack`，本身不存在横向手势，其它默认 Tab 容器的 `PageView` 仍禁用左右拖动；笔记媒体轮播、图片缩放等页面内部横向手势不受影响
- 首页主 Tab 切换性能：`NoteBottomBar` 不再把 `onTap` 与 `onDoubleTap` 同时交给 Flutter 手势竞技场，单击立即切换，第二次点击同一 Tab 才用 300ms 计时器触发回顶；`HomePage` 的 `GSYTabBarWidget` 开启 `useIndexedStack: true` 预挂载“笔记/我的”，自定义底栏跳过不可见 `TabController` 动画；“我的”页异步用户名和版本号使用 `ValueNotifier` 局部刷新，避免重建整页
- 筛选横条使用 `SliverPersistentHeader`，列表上滑超过吸顶阈值后固定在顶部
- 笔记列表使用趋势页同款 `GSYCardItem`、圆角、阴影、边距和 `OpenContainer` 淡入转场
- 卡片右上角显示行测/申论科目；列表卡片不再显示头像和作者；发布状态使用无背景、无圆角的图标加文字，放在媒体数量与时间之间；卡片右侧不再显示 `>`
- 点击笔记进入独立路由详情页，不再使用弹窗；详情顶部仅保留无背景 `<` 返回键、科目和分享键，移除头像/作者/发布状态；轮播下方先显示科目标签和日期，再显示标题与正文；底部互动栏已移除
- 详情顶部不再显示科目标题；`#行测/#申论` 标签使用无背景纯文字；有图片/视频时轮播固定为 `8:5` 半高，页码状态与 PageView 分离，切换媒体时下方内容保持固定位置；没有媒体时不创建轮播且不保留空白占位
- 详情顶部栏跟随应用主题色，返回箭头、标题“你今天又进步了一点点”和分享按钮使用白色前景并保持水平/垂直居中
- 视频媒体使用 `video_player 2.14.1`，支持 Web 与 Android；点击视频区域可暂停/继续
- 视频播放按平台条件编译：Web 使用原生 HTML5 `<video controls>`，Android/iOS 使用 `video_player`；Web 右上角全屏按钮会调用浏览器全屏并开始播放
- 后端上传 MP4 时自动调用 FFmpeg 转码为 H.264/AAC，避免手机 HEVC/H.265 视频在浏览器中无法播放
- FFmpeg 静态程序位于 `.tools/ffmpeg-node/node_modules/ffmpeg-static/ffmpeg.exe`，配置项为 `renren.oss.ffmpeg-path`
- 现有 HEVC 视频已原地转换为 H.264，并保留 `.hevc.mp4` 备份；`.tools/` 不提交到 Git
- 详情页不再显示分享按钮；图片点击进入 `InteractiveViewer` 全屏缩放，视频点击全屏后播放
- Web 视频控制层采用居中播放/暂停按钮，底部显示进度、时间和全屏按钮；不再额外叠加右上角全屏图标
- token 失效处理：接口返回 `401/403` 或“token失效/重新登录”时，清理本地 token 并自动返回登录页
- 登录页键盘布局：表单使用 `Stack + Positioned.fill` 绝对定位浮层，`Scaffold.resizeToAvoidBottomInset: false`；表单在页面水平、垂直居中，验证码输入框与验证码图片上下居中对齐；键盘唤起不会改变表单位置，点击输入框正常聚焦并弹起键盘
- 登录验证码：按 150×40 原图完整显示，点击图片可刷新
- 笔记上传表单、加载和空状态继续使用 `tdesign_flutter`；列表卡片和详情页使用 Flutter 原生布局以对齐趋势页
- 灰度模式使用与震动反馈一致的 `SwitchListTile`，切换后立即对整个应用生效
- 8090 被占用时修改 `--web-port`
- 已知限制：Rive Native 动画替换为轻量图标；代码详情页以文本展示并支持打开 GitHub 新标签；通用 WebView 使用 iframe 或提示页；GraphQL 缓存仅内存；性能监控关闭

登录页、笔记详情和富文本工具栏回归命令：

```powershell
cd D:\project\gk\gsy_github_app_flutter
fvm flutter analyze lib/page/login/login_page.dart lib/page/note/note_detail_page.dart lib/page/note/note_media_carousel.dart lib/page/note/note_rich_text_editor.dart test/page/login/login_keyboard_layout_test.dart test/page/note/note_card_test.dart
fvm flutter test --no-pub test/page/login test/page/note
```

## GSY Flutter Android APK

- 移动工程：`gsy_github_app_flutter/`
- 应用显示名称：`今日有进`（包名保持 `com.shuyu.gsygithub.gsygithubappflutter`，可覆盖升级）
- Android SDK：`D:\Android\Sdk`
- Flutter：`D:\fvm\versions\3.47.0\bin\flutter.bat`
- Debug 后端地址：Android 模拟器默认 `http://127.0.0.1:8080/renren-admin`，`fvm flutter run` 构建前会由 Gradle 自动执行 `adb reverse tcp:8080 tcp:8080`；单设备自动选择目标，多设备时通过 `-d` 或 `ANDROID_SERIAL` 指定；真机通过 `--dart-define=RENREN_API=http://<电脑局域网IP>:8080/renren-admin` 指定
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
D:\fvm\versions\3.47.0\bin\flutter.bat run -d 26e22f1f -t lib/main.dart --dart-define=RENREN_API=http://192.168.193.249:8080/renren-admin
```

- 上面的真机命令使用当前电脑局域网 IP `192.168.193.249`；局域网 IP 变化时替换为电脑当前 IP，并确认手机与电脑在同一局域网且防火墙放行 8080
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

## 后端生产部署包（2026-12-25）

最新后端 JAR 构建命令：

```powershell
$env:JAVA_HOME = "D:\Java\jdk-17.0.21.1"
cd D:\project\gk
D:\project\gk\.tools\apache-maven-3.9.11\bin\mvn.cmd -q -pl renren-admin -am -DskipTests clean package
```

构建产物：`D:\project\gk\renren-admin\target\renren-admin.jar`

交付目录：`D:\project\gk\releases\backend-20261225\`

压缩包：`D:\project\gk\releases\renren-backend-20261225.zip`

- JAR：114,596,099 字节，SHA-256 `66CC2004752B1430C491EA27E2D4849806513B9367AAE85013A0F81C2DC7B178`
- ZIP：102,414,748 字节，SHA-256 `21BB46607905D3CAEC664937BF8272563BC0E9F7BCFCC71FBCA6770727DD2269`
- 交付目录与压缩包均被 `.gitignore` 的 `releases/` 规则排除，不提交 Git
- 完整步骤见 `releases/backend-20261225/DEPLOY.md`

数据库执行顺序：

```bash
# 已部署过旧版后端
mysql -u root -p --default-character-set=utf8mb4 renren_security < /opt/renren-security/db/01_note.sql
mysql -u root -p --default-character-set=utf8mb4 renren_security < /opt/renren-security/db/02_app_version.sql

# 全新数据库
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS renren_security DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
mysql -u root -p --default-character-set=utf8mb4 renren_security < /opt/renren-security/db/00_mysql_base.sql
mysql -u root -p --default-character-set=utf8mb4 renren_security < /opt/renren-security/db/01_note.sql
mysql -u root -p --default-character-set=utf8mb4 renren_security < /opt/renren-security/db/02_app_version.sql
```

生产启动前从 `releases/backend-20261225/config/renren.env.production.example` 创建 `/opt/renren-security/config/renren.env`，填写真实 COS 密钥与数据库连接；不要把真实密钥写进仓库。systemd 模板位于 `releases/backend-20261225/systemd/renren-admin.service.example`。

启动后快速验证：

```bash
curl -fsS -o /tmp/renren-captcha.gif -w '%{http_code} %{content_type}\n' \
  'http://127.0.0.1:8080/renren-admin/captcha?uuid=deploy-check'
```

预期返回 `200 image/gif`。APK 下载域名已配置为 `https://download.lucky-boy.xyz`，直连该域名的 APK 请求应返回 `200 application/vnd.android.package-archive`。

## 最新移动端原型（2026-12-25 v12）

直接用浏览器打开：

```text
D:\project\gk\原型\2026-12-25\moblie\v12\index.html
```

- 本次新增：新版应用图标、品牌启动页、“我的收藏”完整查看流程（列表/筛选/排序/笔记预览/取消收藏/空状态）。
- 新版应用图标母版：`原型/2026-12-25/moblie/v12/assets/app-icon-v12.svg`，已导出 1024/512/192/180/128 PNG。
- 预览图：`preview.png`、`preview-splash.png`、`preview-favorites.png`、`preview-favorite-preview.png`、`preview-favorite-empty.png`、`preview-icon-system.png`。
- 完整说明：`原型/2026-12-25/moblie/v12/原型说明.md`。
- 历史原型 `原型/2026-12-24/moblie/v2/` 至 `v11/` 均不修改。
