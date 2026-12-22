
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `atp` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `atp`;
DROP TABLE IF EXISTS `events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `events` (
  `id` varchar(20) NOT NULL DEFAULT '' COMMENT 'Unique ID',
  `date` date DEFAULT NULL COMMENT 'Start of event',
  `name` varchar(50) DEFAULT NULL COMMENT 'Name of event',
  `location` varchar(50) DEFAULT NULL COMMENT 'Country',
  `type` varchar(50) DEFAULT NULL COMMENT 'Typically ''Grand Slam'', ''Masters'', ''ATP-500'', ''ATP-250''',
  `surface` varchar(50) DEFAULT NULL COMMENT 'Typically ''Hard'', ''Clay'', ''Grass''',
  `url` varchar(100) DEFAULT NULL COMMENT 'URL to atptour.com',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `flatly`;
/*!50001 DROP VIEW IF EXISTS `flatly`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `flatly` AS SELECT
 1 AS `id`,
  1 AS `event_date`,
  1 AS `event_id`,
  1 AS `event_name`,
  1 AS `event_location`,
  1 AS `event_type`,
  1 AS `event_surface`,
  1 AS `round`,
  1 AS `winner`,
  1 AS `loser`,
  1 AS `winner_id`,
  1 AS `winner_rank`,
  1 AS `loser_id`,
  1 AS `loser_rank`,
  1 AS `score`,
  1 AS `status`,
  1 AS `duration` */;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `log` (
  `timestamp` datetime DEFAULT current_timestamp(),
  `message` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `matches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `matches` (
  `id` varchar(50) NOT NULL DEFAULT '' COMMENT 'Match ID',
  `event` varchar(50) DEFAULT NULL COMMENT 'ID of event',
  `round` varchar(50) DEFAULT 'NUL' COMMENT 'Typically ''F'', ''SF'', ''QF'', ''R16'', ''R32'', ''R128''',
  `winner` varchar(50) DEFAULT NULL COMMENT 'ID of winner',
  `loser` varchar(50) DEFAULT NULL COMMENT 'ID of loser',
  `winner_rank` int(11) DEFAULT NULL COMMENT 'Winner current rank',
  `loser_rank` int(11) DEFAULT NULL COMMENT 'Loser current rank',
  `score` varchar(50) DEFAULT NULL COMMENT 'Final score - example ''7-6(5) 3-6 6-3 6-4''',
  `status` enum('Completed','Aborted','Walkover','Unknown') DEFAULT NULL COMMENT 'Status of match',
  `duration` varchar(50) DEFAULT NULL COMMENT 'Duration of the match in format H:MM',
  PRIMARY KEY (`id`),
  KEY `events` (`event`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `odds`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `odds` (
  `id` bigint(20) unsigned NOT NULL COMMENT 'Svenska Spel event ID; one updatable row per event',
  `time` datetime DEFAULT NULL COMMENT 'UTC: scheduled match start',
  `event` varchar(20) DEFAULT NULL COMMENT 'ATP tournament edition; events.id',
  `event_name` varchar(255) DEFAULT NULL,
  `player` varchar(32) DEFAULT NULL,
  `player_name` varchar(255) DEFAULT NULL,
  `player_oddset` decimal(12,3) DEFAULT NULL,
  `player_ta` decimal(12,2) DEFAULT NULL,
  `opponent` varchar(32) DEFAULT NULL,
  `opponent_name` varchar(255) DEFAULT NULL,
  `opponent_oddset` decimal(12,3) DEFAULT NULL,
  `opponent_ta` decimal(12,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `odds_player_id` (`player`),
  KEY `odds_opponent_id` (`opponent`),
  KEY `odds_event` (`event`),
  CONSTRAINT `odds_valid_ta_prices` CHECK (`player_ta` is null and `opponent_ta` is null or `player_ta` is not null and `opponent_ta` is not null and `player_ta` >= 1 and `opponent_ta` >= 1),
  CONSTRAINT `odds_valid_prices` CHECK (`player_oddset` > 0 and `opponent_oddset` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Latest known Svenska Spel data per unique event; id is provider event ID; times UTC';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `headshots`;
CREATE TABLE `headshots` (
  `player` varchar(32) NOT NULL COMMENT 'ATP player ID; players.id',
  `image` mediumblob NOT NULL COMMENT 'PNG image; original dimensions',
  `is_placeholder` tinyint(1) NOT NULL DEFAULT 0,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() COMMENT 'UTC: last image update',
  PRIMARY KEY (`player`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
DROP TABLE IF EXISTS `players`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `players` (
  `id` varchar(32) NOT NULL DEFAULT '' COMMENT 'Unique ID',
  `name` varchar(64) DEFAULT NULL COMMENT 'Full name',
  `country` varchar(16) DEFAULT NULL COMMENT 'Country code',
  `age` int(11) DEFAULT NULL COMMENT 'Age',
  `birthdate` date DEFAULT NULL COMMENT 'Date of birth',
  `pro` int(11) DEFAULT NULL COMMENT 'Year turned professional',
  `active` tinyint(1) DEFAULT NULL COMMENT 'Currently active',
  `height` int(11) DEFAULT NULL COMMENT 'Height in cm',
  `weight` int(11) DEFAULT NULL COMMENT 'Weight in kg',
  `rank` int(11) DEFAULT NULL COMMENT 'Current rank',
  `highest_rank` int(11) DEFAULT NULL COMMENT 'Highest rank',
  `highest_rank_date` date DEFAULT NULL COMMENT 'Highest rank date',
  `career_wins` int(11) DEFAULT NULL COMMENT 'Career wins',
  `career_losses` int(11) DEFAULT NULL COMMENT 'Career losses',
  `career_titles` int(11) DEFAULT NULL COMMENT 'Career titles',
  `career_prize` int(11) DEFAULT NULL COMMENT 'Career prize money',
  `ytd_wins` int(11) DEFAULT NULL COMMENT 'YTD wins',
  `ytd_losses` int(11) DEFAULT NULL COMMENT 'YTD losses',
  `ytd_titles` int(11) DEFAULT NULL COMMENT 'YTD titles',
  `ytd_prize` int(11) DEFAULT NULL COMMENT 'YTD prize money',
  `coach` varchar(100) DEFAULT NULL COMMENT 'Name of current coach',
  `points` int(11) DEFAULT NULL COMMENT 'ATP ranking points',
  `serve_rating` double DEFAULT NULL COMMENT 'ATP Serve rating (52 weeks)',
  `return_rating` double DEFAULT NULL COMMENT 'ATP Return rating (52 weeka)',
  `pressure_rating` double DEFAULT NULL COMMENT 'ATP Under pressure rating (52 weeks)',
  `elo_rank` int(11) DEFAULT NULL COMMENT 'ELO rank',
  `elo_rank_hard` int(11) DEFAULT NULL COMMENT 'ELO rank on hardcourt',
  `elo_rank_clay` int(11) DEFAULT NULL COMMENT 'ELO rank on clay',
  `elo_rank_grass` int(11) DEFAULT NULL COMMENT 'ELO rank on grass',
  `hard_factor` int(11) DEFAULT NULL COMMENT 'Performance on hardcourt (0-100)',
  `clay_factor` int(11) DEFAULT NULL COMMENT 'Performance on clay (0-100)',
  `grass_factor` int(11) DEFAULT NULL COMMENT 'Performance on grass (0-100)',
  `url` varchar(100) DEFAULT NULL COMMENT 'URL to ATP home page',
  `wikipedia` varchar(100) DEFAULT NULL COMMENT 'URL to Wikipedia',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `settings` (
  `key` varchar(100) NOT NULL DEFAULT '',
  `value` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`value`)),
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `NUMBER_OF_GAMES` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`%` FUNCTION `NUMBER_OF_GAMES`(score TEXT) RETURNS int(11)
    DETERMINISTIC
BEGIN

/*
NUMBER_OF_GAMES(score)

Purpose
- Return the total number of games in a tennis score string.

Expected score format
- Space-separated set scores
- Each set must look like:
  6-4
  7-6(5)
  6-7(8)

Examples
- '6-4 6-4' => 22
- '7-6(5) 3-6 6-3' => 31

Rules
- Tie-break points inside parentheses are ignored.
- Only the game counts on each side of the set are summed.
- Extra whitespace is normalized before parsing.

Edge cases
- NULL input => NULL
- Empty string => 0
- Invalid token anywhere in the score => NULL
- No valid sets parsed => NULL

Why this is strict
- It is intended as a helper for repo-controlled ATP score strings.
- Returning NULL on malformed input is safer than guessing.
*/

    DECLARE working TEXT;
    DECLARE token TEXT;
    DECLARE pos INT;
    DECLARE total_games INT DEFAULT 0;
    DECLARE set_count INT DEFAULT 0;
    DECLARE cleaned_token TEXT;
    DECLARE left_games INT;
    DECLARE right_games INT;

    IF score IS NULL THEN
        RETURN NULL;
    END IF;

    SET working = TRIM(score);

    IF working = '' THEN
        RETURN 0;
    END IF;

    SET working = REGEXP_REPLACE(working, '[[:space:]]+', ' ');

    WHILE working <> '' DO
        SET pos = LOCATE(' ', working);

        IF pos = 0 THEN
            SET token = working;
            SET working = '';
        ELSE
            SET token = LEFT(working, pos - 1);
            SET working = TRIM(SUBSTRING(working, pos + 1));
        END IF;

        IF token NOT REGEXP '^[0-9]+-[0-9]+(\\([0-9]+\\))?$' THEN
            RETURN NULL;
        END IF;

        SET cleaned_token = REGEXP_REPLACE(token, '\\([0-9]+\\)$', '');
        SET left_games = CAST(SUBSTRING_INDEX(cleaned_token, '-', 1) AS UNSIGNED);
        SET right_games = CAST(SUBSTRING_INDEX(cleaned_token, '-', -1) AS UNSIGNED);

        SET total_games = total_games + left_games + right_games;
        SET set_count = set_count + 1;
    END WHILE;

    IF set_count = 0 THEN
        RETURN NULL;
    END IF;

    RETURN total_games;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `NUMBER_OF_SETS` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`%` FUNCTION `NUMBER_OF_SETS`(score TEXT) RETURNS int(11)
    DETERMINISTIC
BEGIN
    /*
    NUMBER_OF_SETS(score)

    Purpose
    - Return the number of sets in a tennis score string.

    Expected score format
    - Space-separated set scores
    - Each set must look like:
      6-4
      7-6(5)
      6-7(8)

    Examples
    - '6-4 6-4' => 2
    - '7-6(5) 3-6 6-3' => 3

    Rules
    - Each valid set token counts as one set.
    - Tie-break points inside parentheses do not change the set count.
    - Extra whitespace is normalized before parsing.

    Edge cases
    - NULL input => NULL
    - Empty string => 0
    - Invalid token anywhere in the score => NULL
    - No valid sets parsed => NULL

    Why this is strict
    - It is intended as a helper for repo-controlled ATP score strings.
    - Returning NULL on malformed input is safer than guessing.
    */

    DECLARE working TEXT;
    DECLARE token TEXT;
    DECLARE pos INT;
    DECLARE total_sets INT DEFAULT 0;

    IF score IS NULL THEN
        RETURN NULL;
    END IF;

    SET working = TRIM(score);

    IF working = '' THEN
        RETURN 0;
    END IF;

    SET working = REGEXP_REPLACE(working, '[[:space:]]+', ' ');

    WHILE working <> '' DO
        SET pos = LOCATE(' ', working);

        IF pos = 0 THEN
            SET token = working;
            SET working = '';
        ELSE
            SET token = LEFT(working, pos - 1);
            SET working = TRIM(SUBSTRING(working, pos + 1));
        END IF;

        IF token NOT REGEXP '^[0-9]+-[0-9]+(\\([0-9]+\\))?$' THEN
            RETURN NULL;
        END IF;

        SET total_sets = total_sets + 1;
    END WHILE;

    IF total_sets = 0 THEN
        RETURN NULL;
    END IF;

    RETURN total_sets;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `NUMBER_OF_TIE_BREAKS` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`%` FUNCTION `NUMBER_OF_TIE_BREAKS`(score TEXT) RETURNS int(11)
    DETERMINISTIC
BEGIN
    /*
    NUMBER_OF_TIE_BREAKS(score)

    Purpose
    - Return how many sets in a tennis score string were decided by tie-break.

    Expected score format
    - Space-separated set scores
    - Each set must look like:
      6-4
      7-6(5)
      6-7(8)

    Examples
    - '6-4 6-4' => 0
    - '7-6(5) 3-6 6-3' => 1
    - '7-6(4) 6-7(8) 7-6(6)' => 3

    Rules
    - A set counts as a tie-break set when it ends with '(...)'.
    - The number inside the parentheses is not interpreted further.
    - Extra whitespace is normalized before parsing.

    Edge cases
    - NULL input => NULL
    - Empty string => 0
    - Invalid token anywhere in the score => NULL
    - No valid sets parsed => NULL

    Why this is strict
    - It is intended as a helper for repo-controlled ATP score strings.
    - Returning NULL on malformed input is safer than guessing.
    */

    DECLARE working TEXT;
    DECLARE token TEXT;
    DECLARE pos INT;
    DECLARE total_tie_breaks INT DEFAULT 0;
    DECLARE set_count INT DEFAULT 0;

    IF score IS NULL THEN
        RETURN NULL;
    END IF;

    SET working = TRIM(score);

    IF working = '' THEN
        RETURN 0;
    END IF;

    SET working = REGEXP_REPLACE(working, '[[:space:]]+', ' ');

    WHILE working <> '' DO
        SET pos = LOCATE(' ', working);

        IF pos = 0 THEN
            SET token = working;
            SET working = '';
        ELSE
            SET token = LEFT(working, pos - 1);
            SET working = TRIM(SUBSTRING(working, pos + 1));
        END IF;

        IF token NOT REGEXP '^[0-9]+-[0-9]+(\\([0-9]+\\))?$' THEN
            RETURN NULL;
        END IF;

        SET set_count = set_count + 1;

        IF token REGEXP '\\([0-9]+\\)$' THEN
            SET total_tie_breaks = total_tie_breaks + 1;
        END IF;
    END WHILE;

    IF set_count = 0 THEN
        RETURN NULL;
    END IF;

    RETURN total_tie_breaks;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `PLAYER_LOOKUP` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`%` FUNCTION `PLAYER_LOOKUP`(searchTerm VARCHAR(255)
) RETURNS varchar(32) CHARSET utf8mb4 COLLATE utf8mb4_general_ci
    DETERMINISTIC
BEGIN
    /*
    PLAYER_LOOKUP(searchTerm)

    Purpose
    - Return the best matching player id for a search term.
    - This follows the same matching and ranking rules as `PLAYER_SEARCH`.

    Input
    - searchTerm:
      ATP player id or free-text player name

    Output
    - Best matching `players.id`
    - `NULL` when no match is found

    Matching rules
    - Exact player id match first
    - Exact player name match second
    - Exact last name match third
    - Prefix name match fourth
    - Broader contains match fifth

    Ordering
    - Best match_score first
    - Active players before inactive players
    - Ranked players before unranked players
    - Better ATP rank first
    - Name as final tiebreaker

    Validation
    - Empty searchTerm returns `NULL`

    Example usage
    - SELECT PLAYER_LOOKUP('S0AG');
    - SELECT PLAYER_LOOKUP('Sinner');
    */

    DECLARE normalizedTerm VARCHAR(255) DEFAULT TRIM(COALESCE(searchTerm, ''));
    DECLARE prefixTerm VARCHAR(256);
    DECLARE containsTerm VARCHAR(257);
    DECLARE resultPlayerID VARCHAR(32) DEFAULT NULL;

    IF normalizedTerm = '' THEN
        RETURN NULL;
    END IF;

    SET prefixTerm = CONCAT(normalizedTerm, '%');
    SET containsTerm = CONCAT('%', normalizedTerm, '%');

    SELECT
        id
    INTO
        resultPlayerID
    FROM (
        SELECT
            id,
            name,
            country,
            rank,
            active,
            CASE
                WHEN UPPER(id) = UPPER(normalizedTerm) THEN 1
                WHEN LOWER(name) = LOWER(normalizedTerm) THEN 2
                WHEN LOWER(SUBSTRING_INDEX(name, ' ', -1)) = LOWER(normalizedTerm) THEN 3
                WHEN LOWER(name) LIKE LOWER(prefixTerm) THEN 4
                WHEN LOWER(name) LIKE LOWER(containsTerm) THEN 5
                ELSE 6
            END AS match_score
        FROM players
        WHERE
            UPPER(id) = UPPER(normalizedTerm)
            OR LOWER(name) = LOWER(normalizedTerm)
            OR LOWER(name) LIKE LOWER(prefixTerm)
            OR LOWER(name) LIKE LOWER(containsTerm)
        ORDER BY
            match_score ASC,
            (active = 1) DESC,
            (rank IS NULL) ASC,
            rank ASC,
            name ASC
        LIMIT 1
    ) ranked_candidates;

    RETURN resultPlayerID;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `WIN_PROBABILITY_GPT` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `WIN_PROBABILITY_GPT`(playerID VARCHAR(32),
    opponentID VARCHAR(32),
    surface VARCHAR(50)
) RETURNS double
    DETERMINISTIC
BEGIN
    /*
    WIN_PROBABILITY_GPT(playerID, opponentID, surface)

    Purpose
    - Return the modelled fair win probability for playerID against opponentID.
    - This is the canonical TA-calibrated GPT probability model used by
      PLAYER_ODDS. It returns probability only; PLAYER_ODDS converts the result
      to decimal odds and applies the pricing margin.

    Input
    - playerID, opponentID:
      ATP player id or free-text player name resolved through PLAYER_LOOKUP.
    - surface:
      Hard, Clay, or Grass (case-insensitive). NULL, empty, or another value
      selects the surface-neutral fallback.

    Output
    - Probability for playerID in the range 0.005 to 0.995.
    - NULL when either player cannot be resolved or both inputs resolve to the
      same player.

    Surface-neutral fallback
    - Uses pure overall Tennis Abstract Elo with the standard Elo expectation
      formula and no additional factors.

    Surface model
    - Overall Tennis Abstract Elo difference:
      coefficient 0.308259581872, scale 0.480841409542.
    - Surface Tennis Abstract Elo difference:
      coefficient 0.271303033199, scale 0.453431590526.
    - ATP ranking ratio (log transformed):
      coefficient 0.226042701631, scale 1.032929982385.
    - Career win-rate difference on the selected surface:
      coefficient 0.067860094189, scale 0.218879304230.
    - Win-rate difference over each player's latest 12 completed main-tour
      matches (Grand Slam, Masters, ATP-500, ATP-250):
      coefficient 0.066165906183, scale 0.253832178694.
    - Win-rate difference over the latest 365 days:
      coefficient 0.031416125989, scale 0.211008586769.

    Missing data and calculation
    - Missing Elo defaults to 1500.
    - Missing form samples default to a neutral 0.5 win rate.
    - Ranking contributes zero unless both rankings are positive.
    - The weighted score includes intercept 0.0000253868667645 and is converted
      to probability with the logistic function.
    */

    DECLARE v_player_id VARCHAR(32) DEFAULT NULL;
    DECLARE v_opponent_id VARCHAR(32) DEFAULT NULL;
    DECLARE v_surface VARCHAR(50) DEFAULT NULL;
    DECLARE v_surface_name VARCHAR(50) DEFAULT NULL;

    DECLARE v_overall_a DOUBLE DEFAULT 1500;
    DECLARE v_overall_b DOUBLE DEFAULT 1500;
    DECLARE v_surface_a DOUBLE DEFAULT 1500;
    DECLARE v_surface_b DOUBLE DEFAULT 1500;
    DECLARE v_rank_a INT DEFAULT NULL;
    DECLARE v_rank_b INT DEFAULT NULL;

    DECLARE v_surface_matches_a INT DEFAULT 0;
    DECLARE v_surface_wins_a INT DEFAULT 0;
    DECLARE v_surface_matches_b INT DEFAULT 0;
    DECLARE v_surface_wins_b INT DEFAULT 0;
    DECLARE v_form_matches_a INT DEFAULT 0;
    DECLARE v_form_wins_a INT DEFAULT 0;
    DECLARE v_form_matches_b INT DEFAULT 0;
    DECLARE v_form_wins_b INT DEFAULT 0;
    DECLARE v_recent_matches_a INT DEFAULT 0;
    DECLARE v_recent_wins_a INT DEFAULT 0;
    DECLARE v_recent_matches_b INT DEFAULT 0;
    DECLARE v_recent_wins_b INT DEFAULT 0;

    DECLARE v_feature_overall DOUBLE DEFAULT 0;
    DECLARE v_feature_surface DOUBLE DEFAULT 0;
    DECLARE v_feature_ranking DOUBLE DEFAULT 0;
    DECLARE v_feature_surface_form DOUBLE DEFAULT 0;
    DECLARE v_feature_form12 DOUBLE DEFAULT 0;
    DECLARE v_feature_form365 DOUBLE DEFAULT 0;
    DECLARE v_score DOUBLE DEFAULT 0.0000253868667645;
    DECLARE v_probability DOUBLE DEFAULT NULL;

    IF playerID IS NULL OR TRIM(playerID) = '' OR opponentID IS NULL OR TRIM(opponentID) = '' THEN
        RETURN NULL;
    END IF;

    SET v_player_id = PLAYER_LOOKUP(playerID);
    SET v_opponent_id = PLAYER_LOOKUP(opponentID);
    IF v_player_id IS NULL OR v_opponent_id IS NULL OR UPPER(v_player_id) = UPPER(v_opponent_id) THEN
        RETURN NULL;
    END IF;

    SET v_surface = UPPER(NULLIF(TRIM(surface), ''));
    SET v_surface_name = CASE v_surface
        WHEN 'HARD' THEN 'Hard'
        WHEN 'CLAY' THEN 'Clay'
        WHEN 'GRASS' THEN 'Grass'
        ELSE NULL
    END;

    SELECT
        COALESCE(elo_rank, 1500),
        COALESCE(CASE v_surface
            WHEN 'HARD' THEN elo_rank_hard
            WHEN 'CLAY' THEN elo_rank_clay
            WHEN 'GRASS' THEN elo_rank_grass
            ELSE elo_rank
        END, elo_rank, 1500),
        rank
    INTO v_overall_a, v_surface_a, v_rank_a
    FROM players WHERE id = v_player_id LIMIT 1;

    SELECT
        COALESCE(elo_rank, 1500),
        COALESCE(CASE v_surface
            WHEN 'HARD' THEN elo_rank_hard
            WHEN 'CLAY' THEN elo_rank_clay
            WHEN 'GRASS' THEN elo_rank_grass
            ELSE elo_rank
        END, elo_rank, 1500),
        rank
    INTO v_overall_b, v_surface_b, v_rank_b
    FROM players WHERE id = v_opponent_id LIMIT 1;

    IF v_surface_name IS NULL THEN
        RETURN WIN_PROBABILITY_TA(v_player_id, v_opponent_id, NULL);
    END IF;

    SELECT COUNT(*), COALESCE(SUM(m.winner = v_player_id), 0)
    INTO v_surface_matches_a, v_surface_wins_a
    FROM matches m JOIN events e ON e.id = m.event
    WHERE m.winner IS NOT NULL AND m.loser IS NOT NULL
      AND e.surface = v_surface_name
      AND (m.winner = v_player_id OR m.loser = v_player_id);

    SELECT COUNT(*), COALESCE(SUM(m.winner = v_opponent_id), 0)
    INTO v_surface_matches_b, v_surface_wins_b
    FROM matches m JOIN events e ON e.id = m.event
    WHERE m.winner IS NOT NULL AND m.loser IS NOT NULL
      AND e.surface = v_surface_name
      AND (m.winner = v_opponent_id OR m.loser = v_opponent_id);

    SELECT COUNT(*), COALESCE(SUM(recent.winner = v_player_id), 0)
    INTO v_form_matches_a, v_form_wins_a
    FROM (
        SELECT m.winner
        FROM matches m JOIN events e ON e.id = m.event
        WHERE e.date IS NOT NULL
          AND e.type IN ('Grand Slam', 'Masters', 'ATP-500', 'ATP-250')
          AND m.winner IS NOT NULL AND m.loser IS NOT NULL
          AND (m.winner = v_player_id OR m.loser = v_player_id)
        ORDER BY e.date DESC, e.id DESC, m.id DESC
        LIMIT 12
    ) recent;

    SELECT COUNT(*), COALESCE(SUM(recent.winner = v_opponent_id), 0)
    INTO v_form_matches_b, v_form_wins_b
    FROM (
        SELECT m.winner
        FROM matches m JOIN events e ON e.id = m.event
        WHERE e.date IS NOT NULL
          AND e.type IN ('Grand Slam', 'Masters', 'ATP-500', 'ATP-250')
          AND m.winner IS NOT NULL AND m.loser IS NOT NULL
          AND (m.winner = v_opponent_id OR m.loser = v_opponent_id)
        ORDER BY e.date DESC, e.id DESC, m.id DESC
        LIMIT 12
    ) recent;

    SELECT COUNT(*), COALESCE(SUM(m.winner = v_player_id), 0)
    INTO v_recent_matches_a, v_recent_wins_a
    FROM matches m JOIN events e ON e.id = m.event
    WHERE e.date IS NOT NULL AND e.date >= CURDATE() - INTERVAL 365 DAY
      AND m.winner IS NOT NULL AND m.loser IS NOT NULL
      AND (m.winner = v_player_id OR m.loser = v_player_id);

    SELECT COUNT(*), COALESCE(SUM(m.winner = v_opponent_id), 0)
    INTO v_recent_matches_b, v_recent_wins_b
    FROM matches m JOIN events e ON e.id = m.event
    WHERE e.date IS NOT NULL AND e.date >= CURDATE() - INTERVAL 365 DAY
      AND m.winner IS NOT NULL AND m.loser IS NOT NULL
      AND (m.winner = v_opponent_id OR m.loser = v_opponent_id);

    SET v_feature_overall = (v_overall_a - v_overall_b) / 400;
    SET v_feature_surface = (v_surface_a - v_surface_b) / 400;
    IF v_rank_a IS NOT NULL AND v_rank_a > 0 AND v_rank_b IS NOT NULL AND v_rank_b > 0 THEN
        SET v_feature_ranking = LN(v_rank_b / v_rank_a);
    END IF;
    SET v_feature_surface_form =
        (CASE WHEN v_surface_matches_a > 0 THEN v_surface_wins_a / v_surface_matches_a ELSE 0.5 END)
        - (CASE WHEN v_surface_matches_b > 0 THEN v_surface_wins_b / v_surface_matches_b ELSE 0.5 END);
    SET v_feature_form12 =
        (CASE WHEN v_form_matches_a > 0 THEN v_form_wins_a / v_form_matches_a ELSE 0.5 END)
        - (CASE WHEN v_form_matches_b > 0 THEN v_form_wins_b / v_form_matches_b ELSE 0.5 END);
    SET v_feature_form365 =
        (CASE WHEN v_recent_matches_a > 0 THEN v_recent_wins_a / v_recent_matches_a ELSE 0.5 END)
        - (CASE WHEN v_recent_matches_b > 0 THEN v_recent_wins_b / v_recent_matches_b ELSE 0.5 END);

    SET v_score = v_score
        + 0.308259581872 * (v_feature_overall / 0.480841409542)
        + 0.271303033199 * (v_feature_surface / 0.453431590526)
        + 0.226042701631 * (v_feature_ranking / 1.032929982385)
        + 0.067860094189 * (v_feature_surface_form / 0.218879304230)
        + 0.066165906183 * (v_feature_form12 / 0.253832178694)
        + 0.031416125989 * (v_feature_form365 / 0.211008586769);

    SET v_probability = 1 / (1 + EXP(-v_score));
    RETURN LEAST(0.995, GREATEST(0.005, v_probability));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `WIN_PROBABILITY_TA` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `WIN_PROBABILITY_TA`(playerID VARCHAR(32),
    opponentID VARCHAR(32),
    surface VARCHAR(50)
) RETURNS double
    DETERMINISTIC
BEGIN
    /*
    WIN_PROBABILITY_TA(playerID, opponentID, surface)

    Purpose
    - Return the fair Tennis Abstract Elo win probability for playerID against
      opponentID.
    - This is the canonical TA model. It performs no pricing and applies no
      margin; PLAYER_ODDS converts the probability to decimal odds.

    Input
    - playerID, opponentID:
      ATP player id or free-text player name resolved through PLAYER_LOOKUP.
    - surface:
      Hard, Clay, or Grass (case-insensitive). NULL, empty, or another value
      selects overall Tennis Abstract Elo.

    Output
    - Fair probability for playerID between 0 and 1.
    - NULL when either player cannot be resolved, both inputs resolve to the
      same player, or the selected stored Elo is missing or non-positive.

    Model
    - Select overall or surface-specific Tennis Abstract Elo from players.
    - Apply the standard Elo expectation formula:
      1 / (1 + 10 ^ ((opponentElo - playerElo) / 400)).
    */

    DECLARE v_player_id VARCHAR(32) DEFAULT NULL;
    DECLARE v_opponent_id VARCHAR(32) DEFAULT NULL;
    DECLARE v_surface VARCHAR(50) DEFAULT NULL;
    DECLARE v_elo_player DOUBLE DEFAULT NULL;
    DECLARE v_elo_opponent DOUBLE DEFAULT NULL;

    IF playerID IS NULL OR TRIM(playerID) = '' OR opponentID IS NULL OR TRIM(opponentID) = '' THEN
        RETURN NULL;
    END IF;

    SET v_player_id = PLAYER_LOOKUP(playerID);
    SET v_opponent_id = PLAYER_LOOKUP(opponentID);
    IF v_player_id IS NULL OR v_opponent_id IS NULL OR UPPER(v_player_id) = UPPER(v_opponent_id) THEN
        RETURN NULL;
    END IF;

    SET v_surface = UPPER(NULLIF(TRIM(surface), ''));

    SELECT CASE v_surface
        WHEN 'HARD' THEN elo_rank_hard
        WHEN 'CLAY' THEN elo_rank_clay
        WHEN 'GRASS' THEN elo_rank_grass
        ELSE elo_rank
    END
    INTO v_elo_player
    FROM players WHERE id = v_player_id LIMIT 1;

    SELECT CASE v_surface
        WHEN 'HARD' THEN elo_rank_hard
        WHEN 'CLAY' THEN elo_rank_clay
        WHEN 'GRASS' THEN elo_rank_grass
        ELSE elo_rank
    END
    INTO v_elo_opponent
    FROM players WHERE id = v_opponent_id LIMIT 1;

    IF v_elo_player IS NULL OR v_elo_opponent IS NULL OR v_elo_player <= 0 OR v_elo_opponent <= 0 THEN
        RETURN NULL;
    END IF;

    RETURN 1 / (1 + POW(10, (v_elo_opponent - v_elo_player) / 400));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `PLAYER_ODDS` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `PLAYER_ODDS`(
    IN playerA VARCHAR(255),
    IN playerB VARCHAR(255),
    IN surface VARCHAR(50)
)
BEGIN
    /*
    PLAYER_ODDS(playerA, playerB, surface)

    Purpose
    - Return priced decimal odds for two players in the requested matchup.
    - Resolve both inputs through PLAYER_LOOKUP and return both the TA and GPT
      models in one result set.

    Input
    - playerA, playerB:
      ATP player id or free-text player name.
    - surface:
      Hard, Clay, or Grass (case-insensitive). NULL, empty, or another value
      selects each model's surface-neutral behavior.

    Output columns
    - player: resolved players.id.
    - name: resolved player name.
    - TA: Tennis Abstract Elo decimal odds rounded to two decimals.
    - GPT: weighted GPT-model decimal odds rounded to two decimals.
    - Two rows in input order: playerA first, playerB second.

    Pricing
    - Fair probabilities come from WIN_PROBABILITY_TA and WIN_PROBABILITY_GPT.
    - The opponent probability is 1 minus the player probability.
    - Every probability is multiplied by 1.05 and clamped to 0.001..0.999
      before conversion with 1 / p. Each model therefore has a 5 percent
      pricing margin and never returns decimal odds below 1.00.

    Validation and empty results
    - Returns an empty result set when either player cannot be resolved, both
      inputs resolve to the same player, or either model returns an invalid
      probability.

    Example usage
    - CALL PLAYER_ODDS('S0AG', 'A0E2', 'Hard');
    - CALL PLAYER_ODDS('Sinner', 'Alcaraz', NULL);
    */


    DECLARE resolvedPlayerA VARCHAR(32) DEFAULT NULL;
    DECLARE resolvedPlayerB VARCHAR(32) DEFAULT NULL;
    DECLARE normalizedSurface VARCHAR(50) DEFAULT NULL;
    DECLARE taProbabilityA DOUBLE DEFAULT NULL;
    DECLARE taProbabilityB DOUBLE DEFAULT NULL;
    DECLARE gptProbabilityA DOUBLE DEFAULT NULL;
    DECLARE gptProbabilityB DOUBLE DEFAULT NULL;

    SET resolvedPlayerA = PLAYER_LOOKUP(playerA);
    SET resolvedPlayerB = PLAYER_LOOKUP(playerB);
    SET normalizedSurface = NULLIF(TRIM(surface), '');

    IF resolvedPlayerA IS NULL
        OR resolvedPlayerB IS NULL
        OR UPPER(resolvedPlayerA) = UPPER(resolvedPlayerB)
    THEN
        SELECT
            id AS player,
            name AS name,
            CAST(NULL AS DECIMAL(10,2)) AS TA,
            CAST(NULL AS DECIMAL(10,2)) AS GPT
        FROM players
        WHERE 1 = 0;
    ELSE
        SET taProbabilityA = WIN_PROBABILITY_TA(resolvedPlayerA, resolvedPlayerB, normalizedSurface);
        SET gptProbabilityA = WIN_PROBABILITY_GPT(resolvedPlayerA, resolvedPlayerB, normalizedSurface);

        IF taProbabilityA IS NULL OR taProbabilityA <= 0 OR taProbabilityA >= 1
            OR gptProbabilityA IS NULL OR gptProbabilityA <= 0 OR gptProbabilityA >= 1
        THEN
            SELECT
                id AS player,
                name AS name,
                CAST(NULL AS DECIMAL(10,2)) AS TA,
                CAST(NULL AS DECIMAL(10,2)) AS GPT
            FROM players
            WHERE 1 = 0;
        ELSE
            SET taProbabilityB = 1 - taProbabilityA;
            SET gptProbabilityB = 1 - gptProbabilityA;

            SELECT
                p.id AS player,
                p.name AS name,
                ROUND(1 / LEAST(0.999, GREATEST(0.001, taProbabilityA * 1.05)), 2) AS TA,
                ROUND(1 / LEAST(0.999, GREATEST(0.001, gptProbabilityA * 1.05)), 2) AS GPT
            FROM players p
            WHERE p.id = resolvedPlayerA

            UNION ALL

            SELECT
                p.id AS player,
                p.name AS name,
                ROUND(1 / LEAST(0.999, GREATEST(0.001, taProbabilityB * 1.05)), 2) AS TA,
                ROUND(1 / LEAST(0.999, GREATEST(0.001, gptProbabilityB * 1.05)), 2) AS GPT
            FROM players p
            WHERE p.id = resolvedPlayerB;
        END IF;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `PLAYER_SEARCH` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`%` PROCEDURE `PLAYER_SEARCH`(
    IN searchTerm VARCHAR(255)
)
BEGIN
    /*
    PLAYER_SEARCH(searchTerm)

    Purpose
    - Return a ranked list of player candidates for a search term.
    - This is the primary lookup/search interface for player-name resolution.

    Input
    - searchTerm:
      ATP player id or free-text player name

    Output columns
    - id
    - name
    - country
    - rank
    - active
    - At most 5 rows

    Matching rules
    - Exact player id match first
    - Exact player name match second
    - Exact last name match third
    - Prefix name match fourth
    - Broader contains match fifth

    Ordering
    - Best match_score first
    - Active players before inactive players
    - Ranked players before unranked players
    - Better ATP rank first
    - Name as final tiebreaker

    Validation
    - Empty searchTerm returns an empty result set

    Example usage
    - CALL PLAYER_SEARCH('S0AG');
    - CALL PLAYER_SEARCH('Sinner');
    */

    DECLARE normalizedTerm VARCHAR(255) DEFAULT TRIM(COALESCE(searchTerm, ''));
    DECLARE prefixTerm VARCHAR(256);
    DECLARE containsTerm VARCHAR(257);

    IF normalizedTerm = '' THEN
        SELECT
            id,
            name,
            country,
            rank,
            active
        FROM players
        WHERE 1 = 0;
    ELSE
        SET prefixTerm = CONCAT(normalizedTerm, '%');
        SET containsTerm = CONCAT('%', normalizedTerm, '%');

        SELECT
            id,
            name,
            country,
            rank,
            active
        FROM (
            SELECT
                id,
                name,
                country,
                rank,
                active,
                CASE
                    WHEN UPPER(id) = UPPER(normalizedTerm) THEN 1
                    WHEN LOWER(name) = LOWER(normalizedTerm) THEN 2
                    WHEN LOWER(SUBSTRING_INDEX(name, ' ', -1)) = LOWER(normalizedTerm) THEN 3
                    WHEN LOWER(name) LIKE LOWER(prefixTerm) THEN 4
                    WHEN LOWER(name) LIKE LOWER(containsTerm) THEN 5
                    ELSE 6
                END AS match_score
            FROM players
            WHERE
                UPPER(id) = UPPER(normalizedTerm)
                OR LOWER(name) = LOWER(normalizedTerm)
                OR LOWER(name) LIKE LOWER(prefixTerm)
                OR LOWER(name) LIKE LOWER(containsTerm)
        ) ranked_candidates
        WHERE
            1 = 1
        ORDER BY
            match_score ASC,
            (active = 1) DESC,
            (rank IS NULL) ASC,
            rank ASC,
            name ASC
        LIMIT 5;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

USE `atp`;
/*!50001 DROP VIEW IF EXISTS `flatly`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `flatly` AS select `matches`.`id` AS `id`,`C`.`date` AS `event_date`,`C`.`id` AS `event_id`,`C`.`name` AS `event_name`,`C`.`location` AS `event_location`,`C`.`type` AS `event_type`,`C`.`surface` AS `event_surface`,`matches`.`round` AS `round`,`A`.`name` AS `winner`,`B`.`name` AS `loser`,`A`.`id` AS `winner_id`,`matches`.`winner_rank` AS `winner_rank`,`B`.`id` AS `loser_id`,`matches`.`loser_rank` AS `loser_rank`,`matches`.`score` AS `score`,`matches`.`status` AS `status`,`matches`.`duration` AS `duration` from (((`matches` left join `players` `A` on(`matches`.`winner` = `A`.`id`)) left join `players` `B` on(`matches`.`loser` = `B`.`id`)) left join `events` `C` on(`matches`.`event` = `C`.`id`)) order by `C`.`date` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Paper portfolio; structure only, never seed or replace live records.
DROP TABLE IF EXISTS `bets`;
CREATE TABLE `bets` (
  `id` varchar(20) NOT NULL,
  `player` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `player_name` varchar(255) NOT NULL,
  `opponent` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `opponent_name` varchar(255) NOT NULL,
  `scheduled_at` datetime(6) DEFAULT NULL COMMENT 'UTC; last verified planned start',
  `odds` decimal(12,3) DEFAULT NULL,
  `stake` decimal(12,2) NOT NULL,
  `status` enum('pending','won','lost','void','review','declined') NOT NULL,
  `score` varchar(100) DEFAULT NULL COMMENT 'Selected player perspective',
  `rationale` text NOT NULL,
  `risk` text NOT NULL,
  `event` varchar(32) DEFAULT NULL,
  `tournament` varchar(255) NOT NULL,
  `surface` varchar(16) DEFAULT NULL,
  `recommended_at` datetime(6) DEFAULT NULL COMMENT 'UTC; NULL for declined matches',
  `registered_at` datetime(6) NOT NULL COMMENT 'UTC',
  `odds_at` datetime(6) DEFAULT NULL COMMENT 'UTC',
  `ta_odds` decimal(12,3) DEFAULT NULL,
  `ta_probability` decimal(12,10) DEFAULT NULL,
  `gpt_probability` decimal(12,10) DEFAULT NULL,
  `gpt_minimum_odds` decimal(12,3) DEFAULT NULL,
  `selection_method` text NOT NULL,
  `sources` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`sources`)),
  `match_status` varchar(32) DEFAULT NULL,
  `winner` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `payout` decimal(12,2) DEFAULT NULL,
  `net` decimal(12,2) DEFAULT NULL,
  `checked_at` datetime(6) DEFAULT NULL COMMENT 'UTC; saved verification time',
  `verification_source` text DEFAULT NULL,
  `verification_match_id` varchar(128) DEFAULT NULL,
  `verification_note` text DEFAULT NULL,
  `history` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`history`)),
  `retrospectives` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`retrospectives`)),
  `details` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`details`)),
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`data`)),
  PRIMARY KEY (`id`),
  KEY `idx_player` (`player`),
  KEY `idx_opponent` (`opponent`),
  KEY `idx_status` (`status`),
  CONSTRAINT `chk_declined_without_stake` CHECK (`status` <> 'declined' or `stake` = 0 and `payout` is null and `net` is null and `recommended_at` is null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Betting history, canonical documents and archived attachments';

DROP FUNCTION IF EXISTS MATCH_LOOKUP;
DELIMITER $$
CREATE FUNCTION MATCH_LOOKUP(
  p_date DATE,
  p_tournament VARCHAR(255),
  p_player_a VARCHAR(255),
  p_player_b VARCHAR(255)
) RETURNS VARCHAR(50)
NOT DETERMINISTIC
READS SQL DATA
SQL SECURITY INVOKER
COMMENT 'Unique ATP match by tournament edition and player pair; missing or ambiguous returns NULL'
BEGIN
  DECLARE v_count INT DEFAULT 0;
  DECLARE v_player_a VARCHAR(50);
  DECLARE v_player_b VARCHAR(50);
  DECLARE v_event VARCHAR(50);
  DECLARE v_match VARCHAR(50);
  DECLARE v_tournament VARCHAR(255);

  IF p_date IS NULL OR NULLIF(TRIM(p_tournament), '') IS NULL
     OR NULLIF(TRIM(p_player_a), '') IS NULL
     OR NULLIF(TRIM(p_player_b), '') IS NULL THEN
    RETURN NULL;
  END IF;

  -- Exact IDs or full names under the database's case/accent-insensitive collation.
  -- Do not use PLAYER_LOOKUP's fuzzy ranking to resolve ambiguous identities.
  SELECT COUNT(*), MIN(id) INTO v_count, v_player_a
  FROM players WHERE id = TRIM(p_player_a) OR name = TRIM(p_player_a);
  IF v_count <> 1 THEN RETURN NULL; END IF;

  SELECT COUNT(*), MIN(id) INTO v_count, v_player_b
  FROM players WHERE id = TRIM(p_player_b) OR name = TRIM(p_player_b);
  IF v_count <> 1 OR v_player_a = v_player_b THEN RETURN NULL; END IF;

  SET v_tournament = CASE LOWER(TRIM(p_tournament))
    WHEN 'wien' THEN 'Vienna'
    WHEN 'rom' THEN 'Rome'
    WHEN 'paris masters' THEN 'Paris'
    ELSE TRIM(p_tournament)
  END;

  -- events.date is the edition start, not the match date. Allow qualifying
  -- up to seven days before it and matches up to twenty days after it.
  SELECT COUNT(*), MIN(id) INTO v_count, v_event
  FROM events
  WHERE (id = TRIM(p_tournament) OR name = v_tournament)
    AND date BETWEEN DATE_SUB(p_date, INTERVAL 20 DAY)
                 AND DATE_ADD(p_date, INTERVAL 7 DAY);
  IF v_count <> 1 THEN RETURN NULL; END IF;

  SELECT COUNT(*), MIN(id) INTO v_count, v_match
  FROM matches
  WHERE event = v_event AND (
    (winner = v_player_a AND loser = v_player_b)
    OR (winner = v_player_b AND loser = v_player_a)
  );
  IF v_count = 1 THEN RETURN v_match; END IF;
  RETURN NULL;
END$$
DELIMITER ;

DROP FUNCTION IF EXISTS EVENT_LOOKUP;
DELIMITER $$
CREATE FUNCTION EVENT_LOOKUP(
  p_date DATE,
  p_name VARCHAR(255)
) RETURNS VARCHAR(20)
NOT DETERMINISTIC
READS SQL DATA
SQL SECURITY INVOKER
COMMENT 'ATP event edition by name and match date; unresolved or ambiguous returns NULL'
BEGIN
  DECLARE v_name VARCHAR(255) DEFAULT TRIM(p_name);
  DECLARE v_alias VARCHAR(255);

  IF p_date IS NULL OR NULLIF(v_name, '') IS NULL THEN RETURN NULL; END IF;

  SET v_alias = CASE LOWER(v_name)
    WHEN 'wien' THEN 'Vienna'
    WHEN 'rom' THEN 'Rome'
    ELSE REGEXP_REPLACE(LOWER(v_name), '[[:space:]]+(open|masters)$', '')
  END;

  -- Use the wider window for a unique match. In a tie, use narrower
  -- windows and require the remaining edition to have started.
  RETURN (
    SELECT CASE
      WHEN COUNT(*) = 1 THEN NULLIF(MIN(id), '')
      WHEN SUM(in_narrow_window) = 1 THEN
        NULLIF(MIN(CASE WHEN in_narrow_window AND date <= p_date THEN id END), '')
    END
    FROM (
      SELECT id, date, CASE WHEN id = v_name OR name = v_name THEN 0 ELSE 1 END AS name_priority,
             date >= CASE
               WHEN type IN ('ATP-250', 'ATP-500', 'Challenger') THEN DATE_SUB(p_date, INTERVAL 10 DAY)
               ELSE DATE_SUB(p_date, INTERVAL 14 DAY)
             END AS in_narrow_window
      FROM events
      WHERE date BETWEEN DATE_SUB(p_date, INTERVAL 20 DAY) AND DATE_ADD(p_date, INTERVAL 7 DAY)
        AND (id = v_name OR name = v_name
          OR (name = v_alias AND (LOWER(v_name) NOT LIKE '% masters' OR type = 'Masters')))
    ) AS candidates
    GROUP BY name_priority
    ORDER BY name_priority
    LIMIT 1
  );
END$$
DELIMITER ;
