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

### 前端

- 框架：Vue 3.5 + TypeScript
- UI 组件：Element Plus 2.10
- 路由：Vue Router 4
- 状态管理：Pinia 2.3
- 网络请求：Axios
- 构建工具：Vite 5.4
- 图表：ECharts
- 富文本编辑器：wangEditor
- 样式：Tailwind CSS 3.4 + Less / Sass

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
└─ renren-ui/                     Vue3 前端（8001）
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
```

# 原型与需求

生成原型页面时，统一参考当前系统的页面风格（白色卡片和 Element Plus 风格的交互）；每次生成的文件都放在 `原型/` 目录下，并按当前日期建立子目录（如 `原型/2026-12-10/`），原型文件和对应的需求文档放在同一目录；需求文档需说明功能范围、页面结构、核心交互流程、接口建议和验收标准，原型以可直接打开的单文件 HTML 为主，数据可使用浏览器本地模拟并在文档中注明正式开发时的接口对接方式。

## 开发流程

- 每次新增业务，前端在 `renren-ui/src/views/` 下新建对应业务目录，并以 `index.vue` 作为页面入口；例如笔记业务使用 `renren-ui/src/views/note/index.vue`，原型还原也以该文件为准。
- 后端按同样的业务边界组织，在 `io.renren.modules.<业务名>` 下新增业务模块（如 `note`），并按 `controller / service / dao / entity / dto` 分层，不要将新业务堆放在 `sys` 等公共模块中。
- 新增业务需同步补充路由、菜单、权限标识和必要的接口文档，并保持前后端目录、接口路径和业务命名一致。

## 开发和验证要求

- 优先使用小而清晰的模块，每个文件职责明确。
- 遵守 Spring Boot、Vue3 各自生态的常规项目结构。
- 前端页面统一使用 Tailwind CSS 编写样式。
- 开发页面时优先复用 `renren-ui/src/components/` 下的公共组件，避免重复实现。
- 新增、编辑弹窗必须拆分为独立组件，放到对应业务目录下（如 `views/note/add-or-update.vue`）。
- 单个 Vue/TS 文件超过 500 行时必须拆分，保持模块职责单一、便于维护。
