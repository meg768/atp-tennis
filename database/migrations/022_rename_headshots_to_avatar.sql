ALTER TABLE `headshots`
  RENAME TO `avatar`,
  CHANGE COLUMN `is_placeholder` `placeholder` tinyint(1) NOT NULL DEFAULT 0,
  CHANGE COLUMN `updated_at` `timestamp` datetime NOT NULL DEFAULT current_timestamp() COMMENT 'UTC: last image update';
