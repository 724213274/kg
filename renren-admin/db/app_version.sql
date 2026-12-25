-- APP 版本控制（Android APK）
-- 执行方式：mysql -uroot -p123456 renren_security < renren-admin/db/app_version.sql

CREATE TABLE IF NOT EXISTS `app_version` (
  `id` bigint NOT NULL COMMENT 'id',
  `version_name` varchar(32) NOT NULL COMMENT '版本号，如 8.1.2',
  `download_url` varchar(500) NOT NULL COMMENT 'APK 下载地址',
  `file_name` varchar(255) DEFAULT NULL COMMENT 'APK 文件名',
  `file_size` bigint DEFAULT NULL COMMENT 'APK 文件大小（字节）',
  `release_notes` text COMMENT '更新说明',
  `force_update` tinyint NOT NULL DEFAULT 0 COMMENT '是否强制更新：0否 1是',
  `status` tinyint NOT NULL DEFAULT 0 COMMENT '状态：0草稿 1已发布',
  `creator` bigint DEFAULT NULL COMMENT '创建者',
  `create_date` datetime DEFAULT NULL COMMENT '创建时间',
  `updater` bigint DEFAULT NULL COMMENT '更新者',
  `update_date` datetime DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_app_version_status` (`status`),
  KEY `idx_app_version_create_date` (`create_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='APP版本控制';

-- PC 菜单：系统设置 → APP版本控制
INSERT INTO `sys_menu`
  (`id`, `pid`, `name`, `url`, `permissions`, `menu_type`, `icon`, `sort`, `creator`, `create_date`)
SELECT 2136500000000000001, 1067246875800000035, 'APP版本控制', 'app/version', 'app:version:all', 0, 'icon-command', 6, 1067246875800000001, NOW()
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_menu` WHERE `url` = 'app/version');

-- 默认授权给叫 superadmin / 超级管理员的角色（内置 admin 超级管理员自动拥有全部权限）
INSERT INTO `sys_role_menu` (`id`, `role_id`, `menu_id`, `creator`, `create_date`)
SELECT 2136500000000000002, r.id, 2136500000000000001, 1067246875800000001, NOW()
FROM `sys_role` r
WHERE r.name IN ('superadmin', '超级管理员')
  AND NOT EXISTS (
    SELECT 1 FROM `sys_role_menu` rm WHERE rm.role_id = r.id AND rm.menu_id = 2136500000000000001
  )
LIMIT 1;
