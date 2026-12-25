-- 笔记上传模块
-- 执行方式：mysql -uroot -p123456 renren_security < renren-admin/db/note.sql

CREATE TABLE IF NOT EXISTS `note` (
  `id` bigint NOT NULL COMMENT 'id',
  `title` varchar(120) NOT NULL COMMENT '标题',
  `subject` varchar(16) NOT NULL COMMENT '科目：行测/申论',
  `type` varchar(16) DEFAULT '图文' COMMENT '类型：图文/图片/视频（内部字段）',
  `status` varchar(16) NOT NULL DEFAULT '草稿' COMMENT '状态：已发布/草稿',
  `cover` varchar(500) DEFAULT NULL COMMENT '封面地址',
  `summary` varchar(500) DEFAULT NULL COMMENT '摘要',
  `content` longtext COMMENT '富文本内容',
  `media` longtext COMMENT '素材 JSON 数组',
  `creator` bigint DEFAULT NULL COMMENT '创建者',
  `create_date` datetime DEFAULT NULL COMMENT '创建时间',
  `updater` bigint DEFAULT NULL COMMENT '更新者',
  `update_date` datetime DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_note_subject` (`subject`),
  KEY `idx_note_status` (`status`),
  KEY `idx_note_update_date` (`update_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='笔记内容';

-- 兼容通过「菜单管理」手动创建 url=note/index 的情况：只补权限，不改变已有父级结构
UPDATE `sys_menu`
SET `permissions` = 'note:all', `menu_type` = 0, `update_date` = NOW()
WHERE `url` = 'note/index';

-- 全新数据库没有笔记菜单时，创建默认菜单（挂在系统设置下）
INSERT INTO `sys_menu`
  (`id`, `pid`, `name`, `url`, `permissions`, `menu_type`, `icon`, `sort`, `creator`, `create_date`)
SELECT 2130887498019729409, 1067246875800000035, '笔记上传', 'note/index', 'note:all', 0, 'icon-upload', 5, 1067246875800000001, NOW()
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_menu` WHERE `url` = 'note/index');

-- 笔记收藏（按用户隔离）
CREATE TABLE IF NOT EXISTS `note_favorite` (
  `id` bigint NOT NULL COMMENT 'id',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `note_id` bigint NOT NULL COMMENT '笔记ID',
  `creator` bigint DEFAULT NULL COMMENT '创建者',
  `create_date` datetime DEFAULT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_note_favorite_user_note` (`user_id`, `note_id`),
  KEY `idx_note_favorite_note` (`note_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='笔记收藏';

-- 用户搜索历史
CREATE TABLE IF NOT EXISTS `note_search_history` (
  `id` bigint NOT NULL COMMENT 'id',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `keyword` varchar(64) NOT NULL COMMENT '搜索词',
  `search_count` bigint NOT NULL DEFAULT 1 COMMENT '搜索次数',
  `last_search_date` datetime DEFAULT NULL COMMENT '最近搜索时间',
  `creator` bigint DEFAULT NULL COMMENT '创建者',
  `create_date` datetime DEFAULT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_note_search_history_user_keyword` (`user_id`, `keyword`),
  KEY `idx_note_search_history_last_date` (`last_search_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='笔记搜索历史';

-- 热门搜索词（PC 可维护，App 搜索面板读取）
CREATE TABLE IF NOT EXISTS `note_hot_keyword` (
  `id` bigint NOT NULL COMMENT 'id',
  `keyword` varchar(32) NOT NULL COMMENT '热词',
  `sort` int NOT NULL DEFAULT 0 COMMENT '排序（升序）',
  `enabled` tinyint NOT NULL DEFAULT 1 COMMENT '是否启用：0否 1是',
  `creator` bigint DEFAULT NULL COMMENT '创建者',
  `create_date` datetime DEFAULT NULL COMMENT '创建时间',
  `updater` bigint DEFAULT NULL COMMENT '更新者',
  `update_date` datetime DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_note_hot_keyword_keyword` (`keyword`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='笔记热门搜索词';

INSERT IGNORE INTO `note_hot_keyword`
  (`id`, `keyword`, `sort`, `enabled`, `creator`, `create_date`, `updater`, `update_date`)
VALUES
  (2132500000000000001, '申论', 1, 1, 1067246875800000001, NOW(), 1067246875800000001, NOW()),
  (2132500000000000002, '行测', 2, 1, 1067246875800000001, NOW(), 1067246875800000001, NOW()),
  (2132500000000000003, '语句衔接', 3, 1, 1067246875800000001, NOW(), 1067246875800000001, NOW());
