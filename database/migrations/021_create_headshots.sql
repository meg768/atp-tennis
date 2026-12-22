CREATE TABLE IF NOT EXISTS `headshots` (
  `player` varchar(32) NOT NULL COMMENT 'ATP player ID; players.id',
  `image` mediumblob NOT NULL COMMENT 'PNG image; original dimensions',
  `is_placeholder` tinyint(1) NOT NULL DEFAULT 0,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() COMMENT 'UTC: last image update',
  PRIMARY KEY (`player`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
