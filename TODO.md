# TODO

## 当前状态

- 项目已完成本地初始化，前后端可正常启动。
- 后端：Spring Boot 4.0.5，JDK 17，MySQL 8+，Redis 默认关闭。
- 前端：Vue 3 + TypeScript + Vite，开发端口 8001。

## 已完成

- [x] 创建数据库 `renren_security`（utf8mb4）
- [x] 导入 `renren-admin/db/mysql.sql`，共 27 张表
- [x] 将 `application-dev.yml` 数据库账号改为 `root` / `123456`
- [x] 安装 Maven 3.9.11 到 `.tools/`，完成 `mvn clean install`
- [x] 前端 `npm install` 完成
- [x] 启动后端（8080）与前端（8001），验证验证码接口正常
- [x] 执行 `codegraph init -i` 建立代码索引
- [x] 编写 `AGENTS.md`（项目目标、技术架构、项目结构）
- [x] 首页替换为「努力，努力，再努力」励志占位图，并加入淡入/浮动动画
- [x] 前端引入 Tailwind CSS 3.4，配置 PostCSS（禁用 preflight，避免影响 Element Plus）
- [x] 文件上传曾切换为本地磁盘存储（`D:\localfile`），现已统一改为腾讯云 COS
- [x] 生成文件内容管理列表页原型（新增/查看/编辑/删除）与需求文档（`原型/2026-12-10/`）
- [x] 使用 `lark-apps` 创意设计流程生成 iPhone 16 笔记移动端高保真交互原型，并改为双击 `index.html` 直接运行（`原型/2026-12-12/note-mobile-redesign/`）
- [x] 使用 `lark-apps` + `unslop` 重新设计去模板化的 iPhone 16 笔记高保真原型（`原型/2026-12-12/note-mobile-redesign2/`）
- [x] 参考当前 Flutter 笔记页真实功能，彻底重做精致化 iPhone 16 高保真交互原型，加入本地笔记媒体素材与全新卡片层级（`原型/2026-12-12/note-mobile-redesign3/`）
- [x] 按 `design-mobile-apps` Skill 使用 Sleek 重新设计“进步笔记”四屏高保真方案，并落成离线原生 HTML 原型（`原型/2026-12-12/note-mobile-redesign3/index.html`）
- [x] 原型移除 Tailwind CDN、在线字体、图标 CDN 和远程图片；筛选、搜索、详情轮播、图片全屏、视频播放演示、上传发布、“我的”和退出确认均可交互
- [x] 原型通过 JavaScript 语法检查、CSS 解析、HTML 结构校验和 JSDOM 核心流程冒烟测试
- [x] 配置 Linux 生产环境 HTTPS 域名：PC 前端使用同源 `/renren-admin`，生产 Release 后端地址为 `https://lucky-boy.xyz/renren-admin`
- [x] 移动端按构建模式自动切换后端：Debug Web 使用 `127.0.0.1:8080`，Debug Android/iOS 使用局域网 `192.168.165.249:8080`，Release 使用 `https://lucky-boy.xyz`
- [x] 生产后端数据库地址改为 `127.0.0.1:3306`，Linux 上传目录改为 `/var/lib/renren/files`，FFmpeg 路径改为 `/usr/bin/ffmpeg`
- [x] 开发和生产后端统一接入腾讯云 COS：桶 `cenweijin-1303826632`、地域 `ap-guangzhou`、路径前缀 `note`
- [x] 移除 OSSFactory 的本地存储回退，开发和生产配置均使用 `qcloud`
- [x] COS 生产密钥改为通过 `RENREN_QCLOUD_SECRET_ID`、`RENREN_QCLOUD_SECRET_KEY` 环境变量注入，不写入代码仓库
- [x] 增加本地 COS 密钥文件模板和 `scripts/run-admin-cos.ps1`，启动时自动加载环境变量
- [x] 本地 `config/renren.env` 已填入 COS 子用户密钥；文件被 Git 忽略，dev/prod 启动参数校验通过
- [x] 修复旧版 `cos_api 5.4.4` 不识别 `130` 开头新 AppID 的问题，升级到 `5.6.283`
- [x] 强制统一 Apache HttpClient 为 `4.5.13`，解决 COS SDK 的 `NoSuchMethodError`
- [x] COS 上传冒烟测试已验证子用户具备 `PutObject` 权限
- [x] 从本地 MySQL 26.10 导出最新 `renren_security` 全库备份：29 张表、7 条笔记，文件位于 `.tools/renren_security_latest_20261213.sql`
- [x] Linux 服务器已导入最新数据库备份，验证 29 张表、7 条笔记、`admin` 和 `cenweijin` 用户均存在
- [x] Linux 服务器 Nginx 已配置 `/var/www/renren-ui` 静态站点和 `/renren-admin/` 反向代理，`nginx -t` 与重载成功；后端启动前代理返回预期 502
- [x] Linux 服务器 HTTPS 本地回环验证通过：TLS 1.3、证书 CN=`lucky-boy.xyz`、前端返回 HTTP/2 200
- [x] Linux 服务器 HTTPS 公网验证通过：证书校验成功，前端和 `/renren-admin/` 验证码接口均返回 HTTP/2 200
- [x] 在 `AGENTS.md` 中明确 Linux 生产服务器目录：后端、前端构建产物，敏感配置、运行日志和数据库迁移文件分别存放
- [x] 在 `AGENTS.md` 中补充后端 Java、Nginx、MySQL 的日志位置、用途、systemd/journal 查询方式和日志保存约束
- [x] 在 `AGENTS.md` 中补充后端、PC 端、移动端 Web/Android 的本地启动、构建和产物路径
- [x] 将 `AGENTS.md` 本地构建命令统一为可直接复制的 PowerShell 单行形式，移除反引号续行

## 未完成 / 后续计划

- [ ] 登录流程端到端验证（admin/admin）
- [ ] 启动并验证 `renren-api`（8081）
- [ ] 启动并验证 `renren-generator`
- [x] 按规范在 `renren-ui/src/views/note/index.vue` 还原笔记上传原型
- [x] 后端新增 `io.renren.modules.note` 模块（controller/service/dao/entity/dto）
- [x] 修复手动新建「笔记上传」菜单缺少 `note:all` 导致的 403 / 服务器内部异常
- [x] 笔记列表分页统一为系统标准分页（总数、每页条数、页码、跳页）
- [x] 分页封装为 `components/pagination/index.vue`，笔记新增/编辑拆分为 `views/note/add-or-update.vue`
- [x] 笔记列表增加独立「内容」列，标题列不再显示摘要
- [x] 笔记列表的内容标题、筛选栏、表格和分页统一左右对齐
- [x] 前端所有列表页分页统一替换为 `components/pagination/index.vue`
- [ ] 补充自动化测试与 CI
- [x] 完成生产环境 MySQL 用户、Nginx 反向代理、systemd 服务和 HTTPS
- [ ] 轮换截图中已暴露的腾讯云密钥，并确认 COS 文件可公开读取
- [x] 腾讯云轻量应用服务器防火墙已放行公网 TCP 443
- [x] 将 PC 生产接口改为相对路径 `/renren-admin`，将 Flutter Release 地址改为 `https://lucky-boy.xyz/renren-admin`，PC 生产包已重新构建且 `dist` 不再包含 HTTP 服务器 IP
- [ ] 将最新的 `renren-ui/dist` 内容上传到服务器 `/var/www/renren-ui/` 并做 HTTPS 登录验收

## 验证状态

- 后端接口文档：http://localhost:8080/renren-admin/doc.html（200）
- 验证码接口：http://localhost:8080/renren-admin/captcha?uuid=xxx（200）
- 前端页面：http://localhost:8001（200）
- 前端生产构建：`vite build` 通过
- 生产地址配置：PC 生产构建使用同源 `/renren-admin`，Flutter Release 使用 `https://lucky-boy.xyz/renren-admin`
- 腾讯云 COS 开发/生产统一接入：`mvn -pl renren-admin -am -DskipTests package` 构建成功
- COS 完整链路验证：子用户上传成功，公网 URL 匿名读取返回 HTTP 200，测试对象为 `note/_smoke/20261213/25b7538ab425450e86e9a048d0824f9c.txt`
- 页面同款上传接口验证：`POST /renren-admin/sys/oss/upload` 返回成功，测试图片 `note/20261213/68a0a373e1a2476d8c61457505c83bee.png` 公网读取 HTTP 200（`image/png`）
- 最新数据库备份校验：包含完整 `CREATE DATABASE`、`USE renren_security`、29 条建表语句和 17 条数据插入语句，SHA-256 为 `DDA5997D9584916019CF835B0F656C9D164255E0E737D9A39D11FEC36427952E`
- COS 环境加载：`run-admin-cos.ps1 -ValidateOnly` 在 dev/prod 两种 profile 下均通过
- 本地开发启动：后端 `http://127.0.0.1:8080/renren-admin`（dev + COS）和 PC 前端 `http://127.0.0.1:8001` 均已启动，验证码、接口文档和首页均返回 HTTP 200
- 移动端开发/生产地址切换：代码与文档已更新，按要求未执行 APK 打包；本机 FVM 定向分析进程无输出挂起，未取得分析结果
- 笔记模块接口：新增、分页、发布通过；富文本 XSS 过滤已生效
- 默认账号：admin / admin

## GSY GitHub App Web 精简版

- [x] 将原独立 Web 副本的条件编译适配合并回 `gsy_github_app_flutter/`，以后 Web 与 Android 共用主工程
- [x] 重复的 `gsy_github_app_flutter_web/` 已从项目根目录移入 `.trash/gsy_github_app_flutter_web_20261212/`，可恢复
- [x] 补齐 `web/`、SQLite Web worker/wasm，使用 Flutter 3.47.0 构建
- [x] 接入 renren-admin 登录/退出：`POST /renren-admin/login`、`POST /renren-admin/logout`，使用 `token` 请求头
- [x] 登录页支持用户名/密码/验证码，token 持久化；退出调用后端并清理本地会话
- [x] 关闭原生 OAuth WebView、Rive Native、性能监控和 Android Intent
- [x] 抽屉菜单迁移到“我的”页，顶部仅保留头像/名称，移除首页抽屉/汉堡入口
- [x] 首页“动态”Tab 改为“笔记”，接入 `GET /renren-admin/note/page`，支持分页和科目/状态筛选
- [x] 笔记接口返回 401/403 或 token 失效时，清空本地会话并自动跳转登录页
- [x] 笔记页搜索框右侧增加“搜索”按钮，下方增加科目/状态筛选下拉并接入接口参数
- [x] 重设计笔记搜索区：统一卡片、搜索框/按钮同高圆角、筛选改为标签在上 + 圆角下拉
- [x] 筛选下拉改为 PopupMenuButton，固定从框下方展开并限制菜单宽度，修复错位
- [x] 搜索框/搜索按钮/筛选框统一 48 高，筛选菜单宽度动态等于筛选框宽度
- [x] 登录页验证码改为完整显示，避免 150×40 图片被裁切
- [x] 引入 `tdesign_flutter 1.1.2`，笔记页全部改用 TDesign 组件：SearchBar、ActionSheet、Cell、Tag、Image、Dialog、Empty、Loading
- [x] 修复 TDesign 下拉/刷新手势层挡住页面输入的问题：筛选改用 TDesign ActionSheet，移除 TPullDownRefresh 手势壳，搜索框恢复可输入
- [x] 笔记搜索栏右侧增加 TDesign 重置按钮，清空关键词、科目和状态并重新查询
- [x] 搜索、重置共用同一个 `_searchActionText` 动作控件和 48px 高点击区，在 400px 手机宽度下验证文字水平与垂直基线一致
- [x] “我的”页头像下方用户名增加 Renren 本地登录名回退，刷新后仍显示当前用户名
- [x] 灰度模式改为与震动反馈一致的 `SwitchListTile`，开关状态可直接切换全局灰度效果
- [x] 笔记上传入口改为趋势页同款右下角圆形 `+` FAB，表单支持标题、科目、正文、图片/视频素材、保存草稿和发布
- [x] 笔记素材接入 `POST /sys/oss/upload`，笔记创建接入 `POST /note`，上传成功后自动刷新列表
- [x] 笔记本地上传完成端到端验证：素材上传、草稿创建、分页查询通过，验证数据已删除
- [x] 修复 Web 端图片/视频无法选择：使用 `package:web` + 原生 file input 读取 `ArrayBuffer`，移动端保留 `image_picker` 分支
- [x] 使用桌面 `视频图片文件夹/1.png` 与 `2.mp4` 验证 OSS 上传接口，图片和视频均返回成功
- [x] 笔记页顶部标题由 `GSYGithubApp` 替换为“你今天又进步了一点点”
- [x] 本地 8090 端口 release 运行，浏览器控制台无错误
- [x] 笔记页移除搜索框、搜索按钮、重置按钮、刷新按钮、标题“笔记”和“共 N 条”
- [x] 科目/状态筛选使用 `TDropdownMenu + TDropdownSingleSelectPanel`，保留深色横条、白色图标文字和 `SliverPersistentHeader` 吸顶效果
- [x] 笔记列表改为趋势页同款 `GSYCardItem` 卡片和 `OpenContainer` 淡入转场
- [x] 笔记卡片的圆角、阴影、边距和标题样式与趋势页一致；右上角显示行测/申论，列表头像和作者信息移除，状态以无背景图标文字放在媒体数与时间之间，移除右侧箭头
- [x] 移除首页“趋势”Tab、中国用户趋势页面及仓库趋势/趋势用户相关接口、模型和本地缓存代码，首页底部仅保留“笔记”和“我的”
- [x] 补全根目录 `AGENTS.md` 的移动端技术架构、模块目录和开发约束
- [x] 安装 Codex 全局移动端设计 Skills：`flutter-dev`、`lark-apps`、`unslop`
- [x] “我的”页面移除“个人信息”入口，保留主题、语言、震动、全屏详情、灰度和退出登录
- [x] 按最新 Sleek 高保真原型还原 Flutter 移动端笔记列表：深松墨顶栏、本周学习卡、双行吸顶筛选、纸面重点卡、14px 内容卡片和珊瑚红 FAB
- [x] 笔记详情改为全屏 `NoteChromeBar`、线性媒体分页条、科目描边标签、日期前置和宋体阅读标题/长文排版
- [x] 上传笔记改为独立全屏页面：空标题初始不报错，点击发布后才校验；保留图片/视频上传、草稿、发布和 100MB 限制
- [x] “我的”页改为深松墨身份区、本周记录条、分组设置卡、主题开关、语言值、灰度/震动/全屏开关和退出二次确认
- [x] 首页搜索入口改为简洁线性图标，底部 Tab 改为白底、石墨选中态；`GSYTabBarWidget` 增加可选底栏与标签颜色参数
- [x] 笔记页相关 Flutter 静态分析通过；笔记、主题、TabBar、自适应 Shell 相关 43 个测试全部通过
- [x] 393×852 Flutter Web 调试回归通过，列表、详情、“我的”和上传页均完成视觉核对，运行日志无新增 error/warn
- [x] 按浏览器标注继续收口原型差异：搜索按钮展开本地搜索框并按关键词请求笔记；普通卡片正文严格两行省略
- [x] 首页 TabBar 改为原型同款笔记/个人图标和白底选中线；详情页在 compact 下使用显式根 Navigator 全屏打开，不再残留底部 TabBar
- [x] “我的”页移除额外顶部标题栏，保留原型中的身份区；“切换主题”改为全应用亮/暗模式并持久化，版本更新仍沿用原有 `ReposRepository.getNewsVersion` 逻辑
- [x] 修复主题从暗色切回亮色时的 `Color` → `MaterialColor` 运行时类型异常；新增亮暗主题切换回归测试
- [x] 最终 393×852 回归中搜索展开/关键词过滤、列表两行摘要、详情全屏、我的顶部布局和 TabBar 选中态均已验证，运行日志 0 error/warn
- [x] 引入离线精简 `NoteSansSC` / `NoteSerifSC` 字体（约 3.96MB + 5.54MB），统一列表标题、正文、详情和全局设置文字字体
- [x] 科目描边标签改为 shrink-wrap + 水平/垂直居中，列表和详情共用同一组件
- [x] 笔记时间格式改为“今天 HH:mm / 昨天 / M月d日 / 跨年日期”，与原型一致
- [x] 顶栏统一使用原型松墨色 `#1E2B27`；设置开关改为纯自绘 44×24 胶囊，避免 Material Switch 的默认尺寸与悬浮过渡
- [x] 退出弹窗正文改为“确定退出登录？”，统一字体、间距、圆角和按钮尺寸
- [x] 笔记卡、筛选、上传科目和设置行的 InkWell 全部关闭 hover/focus/pressed 背景叠加
- [x] 笔记详情顶部移除头像、作者和发布状态，返回按钮改为无背景 `<` 图标；底部“说点什么/赞/收藏/评论”整栏移除；科目标签和日期移动到标题上方
- [x] 详情科目标签去除背景色；顶部移除“行测”等科目标题；媒体轮播改为固定 `8:5` 半高布局，页码独立监听更新，切换时不再推动下方内容
- [x] 详情顶部栏使用主题色背景；返回箭头、标题和分享按钮统一白色，并通过固定高度容器保持水平/垂直居中对齐
- [x] `GET /renren-admin/note/page` 返回 `creatorName`（真实创建人用户名）和 `creatorNameID`（真实创建人用户 ID），旧 `creator` 字段不再返回
- [x] 数据库 `note.creator` 为 NULL/0 的旧记录已统一改为 admin 用户 ID；后端不再把运行时空值映射成 admin
- [x] 笔记分页接口新增 `id` 查询参数；移动端点击卡片后仅传 `noteId`，详情页再次调用分页接口并携带 `id` 加载内容
- [x] 已实测 `id=2131485792257286146` 返回 `creatorName=admin`、`creatorNameID=1067246875800000001`
- [x] 上传 MP4 自动使用 FFmpeg 转为 H.264/AAC，解决浏览器无法播放手机 HEVC/H.265 视频的问题
- [x] 现有 HEVC 视频已转换为 H.264，原文件保留为 `.hevc.mp4` 备份
- [x] 视频渲染按平台拆分：Web 使用原生 HTML5 `<video controls>`，Android/iOS 继续使用 `video_player`，解决 Flutter Web `<HtmlElementView>` 初始化卡住问题
- [x] 详情页移除分享按钮；图片点击进入可缩放全屏，视频全屏按钮会放大并开始播放
- [x] Web 视频移除右上角重复全屏按钮；播放/暂停按钮居中，底部保留进度、时间、音量/原生全屏能力
- [x] 笔记详情由 TDesign 弹窗改为独立小红书式路由：顶部作者栏、图片/视频轮播、标题正文、标签、日期和底部互动栏
- [x] 图片与视频统一进入 4:5 媒体轮播，视频使用 `video_player 2.14.1` 播放并支持点击暂停/继续
- [ ] 如需完整 GitHub OAuth 登录，单独实现 Web OAuth 回调和服务端换取 token

## GSY Flutter Android APK

- [x] 将 Renren 登录/退出、token 启动恢复、笔记卡片列表/吸顶筛选/独立详情/媒体轮播/上传、我的页面、灰度开关和顶部标题移植到原生移动工程
- [x] 移动端媒体选择使用 `image_picker`；开发环境自动使用本机/局域网后端，生产 Release 自动使用 `https://lucky-boy.xyz/renren-admin`
- [x] Android Manifest 放行局域网 HTTP，并补充本地 OAuth 占位配置
- [x] 安装 Android SDK 36、Build Tools 36 和所需平台，`flutter build apk --release --target-platform=android-arm64 --no-shrink` 构建成功
- [x] 配置 Flutter 的 Android SDK 路径（`flutter config --android-sdk "D:\Android\Sdk"`），修复 `flutter devices` 检测不到手机的问题，并将 Debug 版部署到真机 `24129PN74C` 运行验证
- [x] 2026-12-12 已按最新移动端原型重新构建 Release APK；产物为 `D:\project\gk\进步笔记-最新版.apk`（28.03 MB，versionCode 72 / versionName 8.1.1），SHA-256：`EC3C31C090C7D7AD5F4EA837A9CF03805D1D89B3EE6BC169820F7170FBA3EA14`
- [x] 2026-12-13 已使用 HTTPS 生产后端重新构建 Release APK；产物为 `D:\project\gk\进步笔记-HTTPS-20261213.apk`（29,388,000 字节，versionCode 72 / versionName 8.1.1），SHA-256：`7D74712CCB8AE8B32D8EAE713F9FC24E6B86A3F54E6DDA4581950EECEF6E72D8`
- [x] 新 APK 通过 APK Signature Scheme v2 校验，并确认 `libapp.so` 内生产地址为 `https://lucky-boy.xyz/renren-admin`
- [x] 已将 Android Release 从 Debug keystore 切换为独立生产签名：证书 `CN=Progress Note`、RSA 4096、有效期 10000 天
- [x] 2026-12-13 生产签名 APK：`D:\project\gk\进步笔记-生产签名-20261213.apk`，大小 29,388,000 字节，SHA-256 `EFCE38215910704D9D2C13FAFF79D5A219398ED9018DAA2EC088AF5304AA5885`
- [x] 生产签名密钥和凭据分别保存在 Git 忽略的 `gsy_github_app_flutter/android/keys/progress-note-release.jks` 与 `progress-note-release-credentials.txt`
- [x] 最新 APK 通过 APK Signature Scheme v2 签名校验；包名 `com.shuyu.gsygithub.gsygithubappflutter`
- [x] 局域网后端验证码接口通过 `http://192.168.165.249:8080/renren-admin/captcha` 返回 200
- [x] 修复小米工具助手自由窗口黑屏：应用根层校验异常 `MediaQuery` 安全区，当 `padding.top` 占满窗口高度时将异常边归零，正常刘海/手势区不受影响
- [x] 修复黑屏恢复后暴露出的窄窗口笔记筛选栏横向溢出：筛选值改为可收缩文本
- [x] 新增 `GSYMediaQuery.sanitizeViewInsets` 单元测试，覆盖正常刘海区、小米异常整窗顶部安全区和横向/纵向边合计占满窗口
- [x] 在小米 `24129PN74C`、Android 15、横屏游戏上方 `369dp × 554dp` 自由窗口中验证 Release 包：笔记列表正常显示，无崩溃、ANR 或 Flutter 渲染异常
- [x] 最终 Release 包已重新安装到真机，保留原应用数据
- [ ] 全量 `flutter test` 当前仍有 3 个与本次修复无关的既有失败：`search_user_ql_test` 语言解析、`search_page_route_topology_test` 弧形动画断言、模板遗留 `widget_test` 引用不存在的 `MyApp`
