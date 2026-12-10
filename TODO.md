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
- [x] 文件上传改为本地磁盘存储，保存到 `D:\localfile`；原七牛/阿里云/腾讯云实现已注释保留
- [x] 生成文件内容管理列表页原型（新增/查看/编辑/删除）与需求文档（`原型/2026-12-10/`）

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
- [ ] 整理生产环境配置（数据库、Redis、OSS）

## 验证状态

- 后端接口文档：http://localhost:8080/renren-admin/doc.html（200）
- 验证码接口：http://localhost:8080/renren-admin/captcha?uuid=xxx（200）
- 前端页面：http://localhost:8001（200）
- 前端生产构建：`vite build` 通过
- 笔记模块接口：新增、分页、发布通过；富文本 XSS 过滤已生效
- 默认账号：admin / admin
