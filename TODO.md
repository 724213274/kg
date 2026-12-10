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

## 未完成 / 后续计划

- [ ] 登录流程端到端验证（admin/admin）
- [ ] 启动并验证 `renren-api`（8081）
- [ ] 启动并验证 `renren-generator`
- [ ] 补充自动化测试与 CI
- [ ] 整理生产环境配置（数据库、Redis、OSS）

## 验证状态

- 后端接口文档：http://localhost:8080/renren-admin/doc.html（200）
- 验证码接口：http://localhost:8080/renren-admin/captcha?uuid=xxx（200）
- 前端页面：http://localhost:8001（200）
- 前端生产构建：`vite build` 通过
- 默认账号：admin / admin
