USE logdb;
CREATE TABLE IF NOT EXISTS `player_log1` (
  `name` varchar(30) NOT NULL DEFAULT '',
  `uid` varchar(20) DEFAULT '',
  `type` int(4) DEFAULT 0,
  `find` varchar(50) DEFAULT '',
  `key1` varchar(50) DEFAULT '',
  `key2` varchar(50) DEFAULT '',
  `key3` varchar(50) DEFAULT '',
  `key4` varchar(50) DEFAULT '',
  `note` varchar(512) DEFAULT '',
  `time` timestamp /* mariadb-5.3 */ NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  KEY `idx` (`name`,`uid`,`key1`,`find`),
  KEY `idx_2` (`time`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

CREATE TABLE IF NOT EXISTS `player_log2` (
  `name` varchar(30) NOT NULL DEFAULT '',
  `uid` varchar(20) DEFAULT '',
  `type` int(4) DEFAULT 0,
  `find` varchar(50) DEFAULT '',
  `key1` varchar(50) DEFAULT '',
  `key2` varchar(50) DEFAULT '',
  `key3` varchar(50) DEFAULT '',
  `key4` varchar(50) DEFAULT '',
  `note` varchar(512) DEFAULT '',
  `time` timestamp /* mariadb-5.3 */ NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  KEY `idx` (`name`,`uid`,`key1`,`find`),
  KEY `idx_2` (`time`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

CREATE TABLE IF NOT EXISTS `player_log3` (
  `name` varchar(30) NOT NULL DEFAULT '',
  `uid` varchar(20) DEFAULT '',
  `type` int(4) DEFAULT 0,
  `find` varchar(50) DEFAULT '',
  `key1` varchar(50) DEFAULT '',
  `key2` varchar(50) DEFAULT '',
  `key3` varchar(50) DEFAULT '',
  `key4` varchar(50) DEFAULT '',
  `note` varchar(512) DEFAULT '',
  `time` timestamp /* mariadb-5.3 */ NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  KEY `idx` (`name`,`uid`,`key1`,`find`),
  KEY `idx_2` (`time`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

CREATE TABLE IF NOT EXISTS `player_log4` (
  `name` varchar(30) NOT NULL DEFAULT '',
  `uid` varchar(20) DEFAULT '',
  `type` int(4) DEFAULT 0,
  `find` varchar(50) DEFAULT '',
  `key1` varchar(50) DEFAULT '',
  `key2` varchar(50) DEFAULT '',
  `key3` varchar(50) DEFAULT '',
  `key4` varchar(50) DEFAULT '',
  `note` varchar(512) DEFAULT '',
  `time` timestamp /* mariadb-5.3 */ NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  KEY `idx` (`name`,`uid`,`key1`,`find`),
  KEY `idx_2` (`time`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

CREATE TABLE IF NOT EXISTS `player_log5` (
  `name` varchar(30) NOT NULL DEFAULT '',
  `uid` varchar(20) DEFAULT '',
  `type` int(4) DEFAULT 0,
  `find` varchar(50) DEFAULT '',
  `key1` varchar(50) DEFAULT '',
  `key2` varchar(50) DEFAULT '',
  `key3` varchar(50) DEFAULT '',
  `key4` varchar(50) DEFAULT '',
  `note` varchar(512) DEFAULT '',
  `time` timestamp /* mariadb-5.3 */ NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  KEY `idx` (`name`,`uid`,`key1`,`find`),
  KEY `idx_2` (`time`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

CREATE TABLE IF NOT EXISTS `player_log6` (
  `name` varchar(30) NOT NULL DEFAULT '',
  `uid` varchar(20) DEFAULT '',
  `type` int(4) DEFAULT 0,
  `find` varchar(50) DEFAULT '',
  `key1` varchar(50) DEFAULT '',
  `key2` varchar(50) DEFAULT '',
  `key3` varchar(50) DEFAULT '',
  `key4` varchar(50) DEFAULT '',
  `note` varchar(512) DEFAULT '',
  `time` timestamp /* mariadb-5.3 */ NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  KEY `idx` (`name`,`uid`,`key1`,`find`),
  KEY `idx_2` (`time`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

CREATE TABLE IF NOT EXISTS `player_log7` (
  `name` varchar(30) NOT NULL DEFAULT '',
  `uid` varchar(20) DEFAULT '',
  `type` int(4) DEFAULT 0,
  `find` varchar(50) DEFAULT '',
  `key1` varchar(50) DEFAULT '',
  `key2` varchar(50) DEFAULT '',
  `key3` varchar(50) DEFAULT '',
  `key4` varchar(50) DEFAULT '',
  `note` varchar(512) DEFAULT '',
  `time` timestamp /* mariadb-5.3 */ NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  KEY `idx` (`name`,`uid`,`key1`,`find`),
  KEY `idx_2` (`time`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

CREATE TABLE IF NOT EXISTS `player_log8` (
  `name` varchar(30) NOT NULL DEFAULT '',
  `uid` varchar(20) DEFAULT '',
  `type` int(4) DEFAULT 0,
  `find` varchar(50) DEFAULT '',
  `key1` varchar(50) DEFAULT '',
  `key2` varchar(50) DEFAULT '',
  `key3` varchar(50) DEFAULT '',
  `key4` varchar(50) DEFAULT '',
  `note` varchar(512) DEFAULT '',
  `time` timestamp /* mariadb-5.3 */ NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  KEY `idx` (`name`,`uid`,`key1`,`find`),
  KEY `idx_2` (`time`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

CREATE TABLE IF NOT EXISTS `player_log9` (
  `name` varchar(30) NOT NULL DEFAULT '',
  `uid` varchar(20) DEFAULT '',
  `type` int(4) DEFAULT 0,
  `find` varchar(50) DEFAULT '',
  `key1` varchar(50) DEFAULT '',
  `key2` varchar(50) DEFAULT '',
  `key3` varchar(50) DEFAULT '',
  `key4` varchar(50) DEFAULT '',
  `note` varchar(512) DEFAULT '',
  `time` timestamp /* mariadb-5.3 */ NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  KEY `idx` (`name`,`uid`,`key1`,`find`),
  KEY `idx_2` (`time`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

CREATE TABLE IF NOT EXISTS `item_log` (
  `config` varchar(20) DEFAULT '',
  `uid` varchar(50) DEFAULT '',
  `type` int(11) DEFAULT 0,
  `user` varchar(100) DEFAULT '',
  `find` varchar(100) DEFAULT '',
  `note` varchar(512) DEFAULT '',
  `time` timestamp /* mariadb-5.3 */ NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  KEY `idx` (`config`,`uid`,`type`,`find`,`user`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

CREATE TABLE IF NOT EXISTS `gm_log` (
  `account` varchar(100) DEFAULT '',
  `gmcom` varchar(100) DEFAULT '',
  `note` varchar(100) DEFAULT '',
  `time` timestamp /* mariadb-5.3 */ NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  KEY `idx` (`account`,`gmcom`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
CREATE TABLE IF NOT EXISTS other (_key VARCHAR(100) PRIMARY KEY, value VARCHAR(100));
