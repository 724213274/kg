-- 笔记模块增量升级（收藏 / 搜索历史 / 热门搜索词）
-- 执行方式：mysql -uroot -p123456 renren_security < renren-admin/db/note_upgrade_20261224.sql
-- 本脚本只新增表与默认热词，不修改已有 note 数据和素材 JSON 结构。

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
