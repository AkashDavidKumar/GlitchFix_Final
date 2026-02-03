-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: debug_marathon_v3
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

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

--
-- Table structure for table `admin_state`
--

DROP TABLE IF EXISTS `admin_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `admin_state` (
  `key_name` varchar(100) NOT NULL,
  `value` text DEFAULT NULL,
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`key_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admin_state`
--

LOCK TABLES `admin_state` WRITE;
/*!40000 ALTER TABLE `admin_state` DISABLE KEYS */;
INSERT INTO `admin_state` VALUES ('contest_1_countdown','{\"active\": false}','2026-02-03 13:08:21'),('contest_1_level_1_released','true','2026-02-03 09:47:55');
/*!40000 ALTER TABLE `admin_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `contests`
--

DROP TABLE IF EXISTS `contests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `contests` (
  `contest_id` int(11) NOT NULL AUTO_INCREMENT,
  `contest_name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `start_datetime` datetime NOT NULL,
  `end_datetime` datetime NOT NULL,
  `status` enum('draft','live','paused','ended') DEFAULT 'draft',
  `is_active` tinyint(1) DEFAULT 1,
  `max_violations_allowed` int(11) DEFAULT 5,
  `current_round` int(11) DEFAULT 1,
  `created_by` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`contest_id`),
  KEY `active_status` (`is_active`),
  KEY `fk_contests_creator` (`created_by`),
  CONSTRAINT `fk_contests_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `contests`
--

LOCK TABLES `contests` WRITE;
/*!40000 ALTER TABLE `contests` DISABLE KEYS */;
INSERT INTO `contests` VALUES (1,'Debug Marathon 2026','The ultimate coding challenge.','2026-02-03 00:30:04','2026-01-27 20:16:13','live',1,10,1,NULL,'2026-01-27 15:16:13');
/*!40000 ALTER TABLE `contests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leaderboard`
--

DROP TABLE IF EXISTS `leaderboard`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `leaderboard` (
  `leaderboard_id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `contest_id` int(11) NOT NULL,
  `rank_position` int(11) DEFAULT NULL,
  `total_score` decimal(7,2) DEFAULT 0.00,
  `total_time_taken_seconds` int(11) DEFAULT 0,
  `questions_attempted` int(11) DEFAULT 0,
  `questions_correct` int(11) DEFAULT 0,
  `violations_count` int(11) DEFAULT 0,
  `current_round` int(11) DEFAULT 1,
  `last_updated` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`leaderboard_id`),
  UNIQUE KEY `user_contest_unique` (`user_id`,`contest_id`),
  KEY `fk_lb_contest` (`contest_id`),
  CONSTRAINT `fk_lb_contest` FOREIGN KEY (`contest_id`) REFERENCES `contests` (`contest_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_lb_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leaderboard`
--

LOCK TABLES `leaderboard` WRITE;
/*!40000 ALTER TABLE `leaderboard` DISABLE KEYS */;
/*!40000 ALTER TABLE `leaderboard` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `participant_level_stats`
--

DROP TABLE IF EXISTS `participant_level_stats`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `participant_level_stats` (
  `stat_id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `contest_id` int(11) NOT NULL,
  `level` int(11) NOT NULL,
  `status` enum('NOT_STARTED','IN_PROGRESS','COMPLETED') DEFAULT 'NOT_STARTED',
  `questions_solved` int(11) DEFAULT 0,
  `level_score` decimal(5,2) DEFAULT 0.00,
  `violation_count` int(11) DEFAULT 0,
  `start_time` datetime DEFAULT NULL,
  `completed_at` datetime DEFAULT NULL,
  `run_count` int(11) DEFAULT 0,
  PRIMARY KEY (`stat_id`),
  UNIQUE KEY `user_contest_level` (`user_id`,`contest_id`,`level`)
) ENGINE=InnoDB AUTO_INCREMENT=272 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `participant_level_stats`
--

LOCK TABLES `participant_level_stats` WRITE;
/*!40000 ALTER TABLE `participant_level_stats` DISABLE KEYS */;
INSERT INTO `participant_level_stats` VALUES (230,7570,1,2,'IN_PROGRESS',0,0.00,0,'2026-02-03 04:19:28',NULL,0),(231,7537,1,2,'IN_PROGRESS',0,0.00,0,'2026-02-03 07:38:30',NULL,1),(233,7530,1,2,'COMPLETED',6,120.00,0,'2026-02-03 09:00:04','2026-02-03 09:27:38',9),(236,7598,1,2,'IN_PROGRESS',0,0.00,0,'2026-02-03 09:09:45',NULL,0),(237,7530,1,1,'COMPLETED',3,60.00,0,'2026-02-03 09:22:58','2026-02-03 09:24:00',4),(257,7530,1,3,'COMPLETED',8,160.00,0,'2026-02-03 09:28:39','2026-02-03 09:32:30',4),(265,7530,1,4,'COMPLETED',9,180.00,0,'2026-02-03 09:34:21','2026-02-03 09:36:39',2),(270,7530,1,5,'NOT_STARTED',0,0.00,0,NULL,NULL,0);
/*!40000 ALTER TABLE `participant_level_stats` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `participant_proctoring`
--

DROP TABLE IF EXISTS `participant_proctoring`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `participant_proctoring` (
  `id` varchar(36) NOT NULL,
  `participant_id` varchar(100) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `contest_id` int(11) NOT NULL,
  `risk_level` enum('low','medium','high','critical') DEFAULT 'low',
  `total_violations` int(11) DEFAULT 0,
  `violation_score` int(11) DEFAULT 0,
  `extra_violations` int(11) DEFAULT 0,
  `is_disqualified` tinyint(1) DEFAULT 0,
  `disqualified_at` datetime DEFAULT NULL,
  `disqualification_reason` text DEFAULT NULL,
  `is_suspended` tinyint(1) DEFAULT 0,
  `suspended_at` datetime DEFAULT NULL,
  `suspension_reason` text DEFAULT NULL,
  `last_heartbeat` datetime DEFAULT NULL,
  `client_ip` varchar(45) DEFAULT NULL,
  `tab_switches` int(11) DEFAULT 0,
  `focus_losses` int(11) DEFAULT 0,
  `copy_attempts` int(11) DEFAULT 0,
  `paste_attempts` int(11) DEFAULT 0,
  `screenshot_attempts` int(11) DEFAULT 0,
  `last_violation_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `participant_contest` (`participant_id`,`contest_id`),
  KEY `fk_pp_contest` (`contest_id`),
  KEY `fk_pp_user` (`user_id`),
  CONSTRAINT `fk_pp_contest` FOREIGN KEY (`contest_id`) REFERENCES `contests` (`contest_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pp_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `participant_proctoring`
--

LOCK TABLES `participant_proctoring` WRITE;
/*!40000 ALTER TABLE `participant_proctoring` DISABLE KEYS */;
INSERT INTO `participant_proctoring` VALUES ('4520eca7-fcd6-4a63-a838-db2a82e79f4f','PART042',7570,1,'low',0,0,0,0,NULL,NULL,0,NULL,NULL,NULL,NULL,0,0,0,0,0,NULL,'2026-02-03 09:47:59','2026-02-03 09:47:59'),('4d41e52a-ba22-48fb-9867-43d601f20d63','PART002',7530,1,'low',4,0,0,0,NULL,NULL,0,NULL,NULL,NULL,NULL,0,2,2,0,0,'2026-02-03 15:23:52','2026-02-03 14:23:47','2026-02-03 15:23:52'),('5c26dfad-1aa1-4a99-ac9e-ebb04d3ca9a7','PART070',7598,1,'low',0,0,0,0,NULL,NULL,0,NULL,NULL,NULL,NULL,0,0,0,0,0,NULL,'2026-02-03 14:38:58','2026-02-03 14:38:58'),('7672d3fa-099c-4237-8f0d-9a9286853512','PART009',7537,1,'low',0,0,0,0,NULL,NULL,0,NULL,NULL,NULL,NULL,0,0,0,0,0,NULL,'2026-02-03 13:08:04','2026-02-03 13:08:04');
/*!40000 ALTER TABLE `participant_proctoring` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `proctoring_alerts`
--

DROP TABLE IF EXISTS `proctoring_alerts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `proctoring_alerts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `contest_id` int(11) NOT NULL,
  `participant_id` varchar(100) DEFAULT NULL,
  `alert_type` varchar(50) NOT NULL,
  `severity` enum('info','warning','critical') DEFAULT 'warning',
  `message` text NOT NULL,
  `is_read` tinyint(1) DEFAULT 0,
  `read_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `proctoring_alerts`
--

LOCK TABLES `proctoring_alerts` WRITE;
/*!40000 ALTER TABLE `proctoring_alerts` DISABLE KEYS */;
/*!40000 ALTER TABLE `proctoring_alerts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `proctoring_config`
--

DROP TABLE IF EXISTS `proctoring_config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `proctoring_config` (
  `id` varchar(36) NOT NULL,
  `contest_id` int(11) NOT NULL,
  `enabled` tinyint(1) DEFAULT 1,
  `max_violations` int(11) DEFAULT 10,
  `auto_disqualify` tinyint(1) DEFAULT 1,
  `warning_threshold` int(11) DEFAULT 5,
  `grace_violations` int(11) DEFAULT 2,
  `strict_mode` tinyint(1) DEFAULT 0,
  `track_tab_switches` tinyint(1) DEFAULT 1,
  `track_focus_loss` tinyint(1) DEFAULT 1,
  `block_copy` tinyint(1) DEFAULT 1,
  `block_paste` tinyint(1) DEFAULT 1,
  `block_cut` tinyint(1) DEFAULT 1,
  `block_selection` tinyint(1) DEFAULT 0,
  `block_right_click` tinyint(1) DEFAULT 1,
  `detect_screenshot` tinyint(1) DEFAULT 1,
  `tab_switch_penalty` int(11) DEFAULT 1,
  `copy_paste_penalty` int(11) DEFAULT 2,
  `screenshot_penalty` int(11) DEFAULT 3,
  `focus_loss_penalty` int(11) DEFAULT 1,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `contest_config` (`contest_id`),
  CONSTRAINT `fk_pc_contest` FOREIGN KEY (`contest_id`) REFERENCES `contests` (`contest_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `proctoring_config`
--

LOCK TABLES `proctoring_config` WRITE;
/*!40000 ALTER TABLE `proctoring_config` DISABLE KEYS */;
INSERT INTO `proctoring_config` VALUES ('bd51cfd5-3b0e-42d4-b2a1-03e116c406a7',1,1,10,1,5,2,0,1,1,1,1,1,0,1,1,1,2,3,1,'2026-01-28 10:01:23','2026-02-03 09:10:42');
/*!40000 ALTER TABLE `proctoring_config` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `proctoring_logs`
--

DROP TABLE IF EXISTS `proctoring_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `proctoring_logs` (
  `id` varchar(36) NOT NULL,
  `contest_id` int(11) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `participant_id` varchar(100) DEFAULT NULL,
  `action_type` varchar(50) NOT NULL,
  `action_by` varchar(100) DEFAULT NULL,
  `details` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`details`)),
  `timestamp` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `proctoring_logs`
--

LOCK TABLES `proctoring_logs` WRITE;
/*!40000 ALTER TABLE `proctoring_logs` DISABLE KEYS */;
/*!40000 ALTER TABLE `proctoring_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `questions`
--

DROP TABLE IF EXISTS `questions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `questions` (
  `question_id` int(11) NOT NULL AUTO_INCREMENT,
  `round_id` int(11) NOT NULL,
  `question_number` int(11) NOT NULL,
  `question_title` varchar(500) NOT NULL,
  `question_description` text NOT NULL,
  `buggy_code` text NOT NULL,
  `expected_output` text DEFAULT NULL,
  `test_cases` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`test_cases`)),
  `difficulty_level` enum('easy','medium','hard') NOT NULL,
  `points` int(11) DEFAULT 10,
  `hints` text DEFAULT NULL,
  `time_estimate_minutes` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `test_input` longtext DEFAULT NULL,
  PRIMARY KEY (`question_id`),
  UNIQUE KEY `round_question` (`round_id`,`question_number`),
  CONSTRAINT `fk_questions_round` FOREIGN KEY (`round_id`) REFERENCES `rounds` (`round_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=129 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `questions`
--

LOCK TABLES `questions` WRITE;
/*!40000 ALTER TABLE `questions` DISABLE KEYS */;
INSERT INTO `questions` VALUES (120,1,1,'Count Number of Digits','','#include <stdio.h>\nint main() {\n int n, count;\n scanf(\"%d\", &n);\n // Problem: count is not initialized\n while(n > 0) {\n count++;\n n = n / 10;\n }\n printf(\"%d\", count);\n return 0;\n}','5','[]','medium',20,NULL,NULL,'2026-02-03 13:41:05','45678'),(121,1,2,'Sum of N Numbers Using Loop','','#include <stdio.h>\nint main() {\n int n, i, sum = 0;\n scanf(\"%d\", &n);\n // Problem: loop condition is wrong (i < n)\n for(i = 1; i < n; i++) {\n sum = sum + i;\n }\n printf(\"%d\", sum);\n return 0;\n}\n','15','[]','medium',20,NULL,NULL,'2026-02-03 13:41:50','5'),(122,1,3,'Find Largest Element in Array','','#include <stdio.h>\nint main() {\n int n, a[100], i;\n int max = 0;\n scanf(\"%d\", &n);\n for(i = 0; i < n; i++)\n scanf(\"%d\", &a[i]);\n // Problem: max initialized incorrectly for negative values\n for(i = 0; i < n; i++) {\n if(a[i] > max)\n max = a[i];\n }\n printf(\"%d\", max);\n return 0;\n}','9','[]','medium',20,NULL,NULL,'2026-02-03 13:42:51','5\n3 9 2 8 5'),(123,2,4,'Reverse a Number','','#include <stdio.h>\nint main() {\n int n, rev = 0;\n scanf(\"%d\", &n);\n // Problem: assignment operator used instead of comparison\n while(n = 0) {\n rev = rev * 10 + n % 10;\n n = n / 10;\n }\n printf(\"%d\", rev);\n return 0;\n}','4321','[]','medium',20,NULL,NULL,'2026-02-03 13:43:37','1234'),(124,2,1,'Factorial of a Number','','#include <stdio.h>\nint main() {\n int n, i;\n int fact = 0;\n scanf(\"%d\", &n);\n // Problem: factorial initialized to 0 instead of 1\n for(i = 1; i <= n; i++) {\n fact = fact * i;\n }\n printf(\"%d\", fact);\n return 0;\n}','120','[]','medium',20,NULL,NULL,'2026-02-03 13:44:27','5'),(125,2,2,'Count Even Numbers in Array','','#include <stdio.h>\nint main() {\n int n, a[100], i, count = 0;\n scanf(\"%d\", &n);\n // Problem: loop condition allows out-of-bound access\n for(i = 0; i <= n; i++)\n scanf(\"%d\", &a[i]);\n for(i = 0; i < n; i++) {\n if(a[i] % 2 == 0)\n count++;\n }\n printf(\"%d\", count);\n return 0;\n}\n','3\n','[]','medium',20,NULL,NULL,'2026-02-03 13:45:15','5\n1 2 4 7 8\n'),(126,3,1,' Find Second Largest Number in List','','arr = [10, 5, 20, 8, 15]\n# Problem 1: set removes duplicates but order not needed here\n# Problem 2: wrong index for second largest\narr = list(set(arr))\narr.sort()\nprint(arr[-1])\n','15','[]','medium',20,NULL,NULL,'2026-02-03 13:47:31','[10, 5, 20, 8, 15]'),(127,3,2,'Count Frequency of Words in Sentence','','sentence = input().split()\nfreq = {}\n# Problem: key error when key not present\nfor word in sentence:\n freq[word] += 1\nprint(freq)','{\'hello\': 2, \'world\': 1, \'python\': 1}','[]','medium',20,NULL,NULL,'2026-02-03 13:48:18','hello world hello python'),(128,4,1,'Find First Non-Repeating Character','','import java.util.*;\nclass Main {\n public static void main(String[] args) {\n Scanner sc = new Scanner(System.in);\n String s = sc.next();\n // Problem: HashMap not used correctly\n Map<Character, Integer> map = new HashMap<>();\n for(char c : s.toCharArray())\n map.put(c, 1);\n for(char c : s.toCharArray()) {\n if(map.get(c) == 1) {\n System.out.println(c);\n break;\n }\n }\n }\n}\n','w','[]','medium',20,NULL,NULL,'2026-02-03 15:03:55','swiss');
/*!40000 ALTER TABLE `questions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rounds`
--

DROP TABLE IF EXISTS `rounds`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `rounds` (
  `round_id` int(11) NOT NULL AUTO_INCREMENT,
  `contest_id` int(11) NOT NULL,
  `round_name` varchar(100) NOT NULL,
  `round_number` int(11) NOT NULL,
  `time_limit_minutes` int(11) NOT NULL,
  `total_questions` int(11) NOT NULL,
  `passing_score` decimal(5,2) DEFAULT NULL,
  `status` enum('pending','active','completed') DEFAULT 'pending',
  `is_locked` tinyint(1) DEFAULT 1,
  `unlock_condition` text DEFAULT NULL,
  `allowed_language` varchar(50) DEFAULT 'python',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`round_id`),
  UNIQUE KEY `contest_round` (`contest_id`,`round_number`),
  CONSTRAINT `fk_rounds_contest` FOREIGN KEY (`contest_id`) REFERENCES `contests` (`contest_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rounds`
--

LOCK TABLES `rounds` WRITE;
/*!40000 ALTER TABLE `rounds` DISABLE KEYS */;
INSERT INTO `rounds` VALUES (1,1,'Level 1',1,45,2,NULL,'active',1,NULL,'c','2026-01-27 15:16:13'),(2,1,'Level 2',2,45,2,NULL,'pending',1,NULL,'c','2026-01-27 15:16:13'),(3,1,'Level 3',3,60,1,NULL,'pending',1,NULL,'python','2026-01-27 15:16:13'),(4,1,'Level 4',4,60,1,NULL,'pending',1,NULL,'java','2026-01-27 15:16:13'),(5,1,'Level 5',5,90,1,NULL,'pending',1,NULL,'java','2026-01-27 15:16:13');
/*!40000 ALTER TABLE `rounds` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shortlisted_participants`
--

DROP TABLE IF EXISTS `shortlisted_participants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `shortlisted_participants` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `contest_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `level` int(11) NOT NULL,
  `is_allowed` tinyint(1) DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sl_user` (`contest_id`,`level`,`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=476 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shortlisted_participants`
--

LOCK TABLES `shortlisted_participants` WRITE;
/*!40000 ALTER TABLE `shortlisted_participants` DISABLE KEYS */;
INSERT INTO `shortlisted_participants` VALUES (183,1,7726,2,0),(184,1,7656,2,0),(185,1,7614,2,0),(186,1,7688,2,0),(187,1,7544,2,0),(188,1,7576,2,0),(189,1,7723,2,0),(190,1,7653,2,0),(191,1,7611,2,0),(192,1,7685,2,0),(193,1,7541,2,0),(194,1,7643,2,0),(195,1,7573,2,0),(196,1,7650,2,0),(197,1,7608,2,0),(198,1,7682,2,0),(199,1,7538,2,0),(200,1,7640,2,0),(201,1,7570,2,0),(202,1,7720,2,0),(243,1,7572,2,0),(244,1,7662,2,0),(245,1,7592,2,0),(246,1,7540,2,0),(247,1,7694,2,0),(248,1,7624,2,0),(249,1,7659,2,0),(250,1,7589,2,0),(251,1,7537,2,0),(252,1,7691,2,0),(253,1,7621,2,0),(254,1,7569,2,0),(257,1,7534,2,0),(259,1,7618,2,0),(260,1,7566,2,0),(261,1,7531,2,0),(263,1,7615,2,0),(264,1,7563,2,0),(267,1,7612,2,0),(268,1,7560,2,0),(269,1,7644,2,0),(276,1,7722,2,0),(277,1,7652,2,0),(278,1,7684,2,0),(281,1,7719,2,0),(282,1,7649,2,0),(283,1,7681,2,0),(286,1,7716,2,0),(287,1,7646,2,0),(288,1,7678,2,0),(293,1,7675,2,0),(294,1,7605,2,0),(295,1,7535,2,0),(296,1,7637,2,0),(297,1,7567,2,0),(298,1,7713,2,0),(299,1,7672,2,0),(300,1,7602,2,0),(301,1,7532,2,0),(302,1,7634,2,0),(303,1,7564,2,0),(304,1,7710,2,0),(305,1,7701,2,0),(306,1,7529,2,0),(307,1,7631,2,0),(308,1,7561,2,0),(309,1,7707,2,0),(310,1,7669,2,0),(311,1,7599,2,0),(312,1,7558,2,0),(313,1,7704,2,0),(314,1,7666,2,0),(315,1,7596,2,0),(316,1,7698,2,0),(317,1,7628,2,0),(318,1,7663,2,0),(319,1,7593,2,0),(320,1,7695,2,0),(321,1,7625,2,0),(322,1,7555,2,0),(323,1,7660,2,0),(324,1,7590,2,0),(325,1,7692,2,0),(326,1,7622,2,0),(327,1,7552,2,0),(328,1,7584,2,0),(329,1,7587,2,0),(330,1,7689,2,0),(331,1,7619,2,0),(332,1,7549,2,0),(333,1,7581,2,0),(334,1,7727,2,0),(335,1,7657,2,0),(336,1,7616,2,0),(337,1,7546,2,0),(338,1,7578,2,0),(339,1,7724,2,0),(340,1,7654,2,0),(341,1,7686,2,0),(342,1,7543,2,0),(343,1,7575,2,0),(344,1,7721,2,0),(345,1,7651,2,0),(346,1,7683,2,0),(347,1,7613,2,0),(349,1,7718,2,0),(350,1,7648,2,0),(351,1,7680,2,0),(352,1,7610,2,0),(354,1,7642,2,0),(355,1,7645,2,0),(356,1,7677,2,0),(357,1,7607,2,0),(359,1,7639,2,0),(361,1,7715,2,0),(362,1,7674,2,0),(363,1,7604,2,0),(365,1,7636,2,0),(367,1,7712,2,0),(368,1,7601,2,0),(370,1,7633,2,0),(372,1,7709,2,0),(373,1,7671,2,0),(374,1,7630,2,0),(376,1,7706,2,0),(377,1,7668,2,0),(378,1,7598,2,0),(379,1,7700,2,0),(380,1,7557,2,0),(381,1,7703,2,0),(382,1,7665,2,0),(383,1,7595,2,0),(384,1,7697,2,0),(385,1,7627,2,0),(386,1,7586,2,0),(391,1,7554,2,0),(396,1,7551,2,0),(397,1,7583,2,0),(400,1,7548,2,0),(401,1,7580,2,0),(405,1,7545,2,0),(406,1,7577,2,0),(410,1,7542,2,0),(412,1,7574,2,0),(417,1,7571,2,0),(418,1,7717,2,0),(419,1,7647,2,0),(420,1,7679,2,0),(421,1,7609,2,0),(422,1,7539,2,0),(423,1,7641,2,0),(424,1,7676,2,0),(425,1,7606,2,0),(426,1,7536,2,0),(427,1,7638,2,0),(428,1,7568,2,0),(429,1,7714,2,0),(430,1,7673,2,0),(431,1,7603,2,0),(432,1,7533,2,0),(433,1,7635,2,0),(434,1,7565,2,0),(435,1,7711,2,0),(436,1,7600,2,0),(437,1,7702,2,0),(438,1,7530,2,1),(439,1,7632,2,0),(440,1,7562,2,0),(441,1,7708,2,0),(442,1,7670,2,0),(443,1,7629,2,0),(444,1,7559,2,0),(445,1,7705,2,0),(446,1,7667,2,0),(447,1,7597,2,0),(448,1,7699,2,0),(449,1,7664,2,0),(450,1,7594,2,0),(451,1,7696,2,0),(452,1,7626,2,0),(453,1,7556,2,0),(454,1,7661,2,0),(455,1,7591,2,0),(456,1,7693,2,0),(457,1,7623,2,0),(458,1,7553,2,0),(459,1,7585,2,0),(460,1,7658,2,0),(461,1,7588,2,0),(462,1,7690,2,0),(463,1,7620,2,0),(464,1,7550,2,0),(465,1,7582,2,0),(466,1,7728,2,0),(467,1,7687,2,0),(468,1,7617,2,0),(469,1,7547,2,0),(470,1,7579,2,0),(471,1,7725,2,0),(472,1,7655,2,0),(474,1,7530,3,1),(475,1,7530,4,1);
/*!40000 ALTER TABLE `shortlisted_participants` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `submissions`
--

DROP TABLE IF EXISTS `submissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `submissions` (
  `submission_id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `contest_id` int(11) NOT NULL,
  `round_id` int(11) NOT NULL,
  `question_id` int(11) NOT NULL,
  `submitted_code` text DEFAULT NULL,
  `is_correct` tinyint(1) DEFAULT NULL,
  `score_awarded` decimal(5,2) DEFAULT 0.00,
  `test_results` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`test_results`)),
  `status` enum('pending','evaluated','failed') NOT NULL DEFAULT 'pending',
  `time_taken_seconds` int(11) DEFAULT NULL,
  `submission_timestamp` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`submission_id`),
  KEY `participant_contest` (`user_id`,`contest_id`),
  KEY `fk_sub_question` (`question_id`),
  KEY `fk_sub_round` (`round_id`),
  KEY `fk_sub_contest` (`contest_id`),
  CONSTRAINT `fk_sub_contest` FOREIGN KEY (`contest_id`) REFERENCES `contests` (`contest_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_sub_question` FOREIGN KEY (`question_id`) REFERENCES `questions` (`question_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_sub_round` FOREIGN KEY (`round_id`) REFERENCES `rounds` (`round_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_sub_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=42 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `submissions`
--

LOCK TABLES `submissions` WRITE;
/*!40000 ALTER TABLE `submissions` DISABLE KEYS */;
INSERT INTO `submissions` VALUES (33,7530,1,1,120,'#include <stdio.h>\nint main() {\n int n, count = 0;\n scanf(\"%d\", &n);\n // Problem: count is not initialized\n while(n > 0) {\n count++;\n n = n / 10;\n }\n printf(\"%d\", count);\n return 0;\n}',1,20.00,'[{\"input\": \"45678\", \"expected\": \"5\", \"output\": \"5\", \"passed\": true, \"error\": null, \"warnings\": \"\"}]','evaluated',0,'2026-02-03 14:53:13'),(34,7530,1,1,121,'#include <stdio.h>\nint main() {\n int n, i, sum = 0;\n scanf(\"%d\", &n);\n // Problem: loop condition is wrong (i < n)\n for(i = 1; i <= n; i++) {\n sum = sum + i;\n }\n printf(\"%d\", sum);\n return 0;\n}\n',1,20.00,'[{\"input\": \"5\", \"expected\": \"15\", \"output\": \"15\", \"passed\": true, \"error\": null, \"warnings\": \"\"}]','evaluated',0,'2026-02-03 14:53:25'),(35,7530,1,1,122,'#include <stdio.h>\nint main() {\n int n, a[100], i;\n int max = 0;\n scanf(\"%d\", &n);\n for(i = 0; i < n; i++)\n scanf(\"%d\", &a[i]);\n // Problem: max initialized incorrectly for negative values\n for(i = 0; i < n; i++) {\n if(a[i] > max)\n max = a[i];\n }\n printf(\"%d\", max);\n return 0;\n}',1,20.00,'[{\"input\": \"5\\n3 9 2 8 5\", \"expected\": \"9\", \"output\": \"9\", \"passed\": true, \"error\": null, \"warnings\": \"\"}]','evaluated',0,'2026-02-03 14:53:58'),(36,7530,1,2,124,'#include <stdio.h>\nint main() {\n int n, i;\n int fact = 1;\n scanf(\"%d\", &n);\n // Problem: factorial initialized to 0 instead of 1\n for(i = 1; i <= n; i++) {\n fact = fact * i;\n }\n printf(\"%d\", fact);\n return 0;\n}',1,20.00,'[{\"input\": \"5\", \"expected\": \"120\", \"output\": \"120\", \"passed\": true, \"error\": null, \"warnings\": \"\"}]','evaluated',0,'2026-02-03 14:55:42'),(37,7530,1,2,125,'#include <stdio.h>\nint main() {\n int n, a[100], i, count = 0;\n scanf(\"%d\", &n);\n // Problem: loop condition allows out-of-bound access\n for(i = 0; i < n; i++)\n scanf(\"%d\", &a[i]);\n for(i = 0; i < n; i++) {\n if(a[i] % 2 == 0)\n count++;\n }\n printf(\"%d\", count);\n return 0;\n}\n',1,20.00,'[{\"input\": \"5\\n1 2 4 7 8\\n\", \"expected\": \"3\", \"output\": \"3\", \"passed\": true, \"error\": null, \"warnings\": \"\"}]','evaluated',0,'2026-02-03 14:56:15'),(38,7530,1,2,123,'#include <stdio.h>\nint main() {\n int n, rev = 0;\n scanf(\"%d\", &n);\n // Problem: assignment operator used instead of comparison\n while(n != 0) {\n rev = rev * 10 + n % 10;\n n = n / 10;\n }\n printf(\"%d\", rev);\n return 0;\n}',1,20.00,'[{\"input\": \"1234\", \"expected\": \"4321\", \"output\": \"4321\", \"passed\": true, \"error\": null, \"warnings\": \"\"}]','evaluated',0,'2026-02-03 14:57:36'),(39,7530,1,3,126,'arr = [10, 5, 20, 8, 15]\n# Problem 1: set removes duplicates but order not needed here\n# Problem 2: wrong index for second largest\narr = list(set(arr))\narr.sort()\nprint(arr[-2])\n',1,20.00,'[{\"input\": \"[10, 5, 20, 8, 15]\", \"expected\": \"15\", \"output\": \"15\", \"passed\": true, \"error\": null, \"warnings\": null}]','evaluated',0,'2026-02-03 15:00:41'),(40,7530,1,3,127,'sentence = input().split()\nfreq = {}\n# Problem: key error when key not present\nfor word in sentence:\n freq[word] = freq.get(word, 0) + 1 \nprint(freq)',1,20.00,'[{\"input\": \"hello world hello python\", \"expected\": \"{\'hello\': 2, \'world\': 1, \'python\': 1}\", \"output\": \"{\'hello\': 2, \'world\': 1, \'python\': 1}\", \"passed\": true, \"error\": null, \"warnings\": null}]','evaluated',0,'2026-02-03 15:02:28'),(41,7530,1,4,128,'import java.util.*;\nclass Main {\n public static void main(String[] args) {\n Scanner sc = new Scanner(System.in);\n String s = sc.next();\n // Problem: HashMap not used correctly\n Map<Character, Integer> map = new HashMap<>();\n for(char c : s.toCharArray())\n map.put(c, map.getOrDefault(c, 0) + 1);\n for(char c : s.toCharArray()) {\n if(map.get(c) == 1) {\n System.out.println(c);\n break;\n }\n }\n }\n}\n',1,20.00,'[{\"input\": \"swiss\", \"expected\": \"w\", \"output\": \"w\", \"passed\": true, \"error\": null, \"warnings\": null}]','evaluated',0,'2026-02-03 15:06:37');
/*!40000 ALTER TABLE `submissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `users` (
  `user_id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `full_name` varchar(255) DEFAULT NULL,
  `role` enum('participant','admin','leader') NOT NULL DEFAULT 'participant',
  `department` varchar(255) DEFAULT NULL,
  `college` varchar(255) DEFAULT NULL,
  `status` enum('active','disqualified','held','suspended') DEFAULT 'active',
  `is_active` tinyint(1) DEFAULT 1,
  `admin_status` enum('PENDING','APPROVED','REJECTED') DEFAULT 'PENDING',
  `approved_by` int(11) DEFAULT NULL,
  `approval_at` datetime DEFAULT NULL,
  `profile_image` varchar(255) DEFAULT NULL,
  `registration_date` datetime DEFAULT current_timestamp(),
  `last_login` datetime DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `email` (`email`),
  KEY `role` (`role`)
) ENGINE=InnoDB AUTO_INCREMENT=7729 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (7317,'admin','admin@debugmarathon.com','240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9','Super Admin','admin',NULL,NULL,'active',1,'APPROVED',NULL,NULL,NULL,'2026-01-27 15:16:13',NULL,NULL),(7318,'leader1','leader1@college.edu','6b4b7f0b81d0b3494dd853bc45c0605fa99125c93de8a9850cbc62b2f6d52d13','Leader One','leader','CSE','Tech Institute','active',1,'APPROVED',NULL,NULL,NULL,'2026-01-27 15:16:13',NULL,NULL),(7334,'ak27','ak27@leader.com','scrypt:32768:8:1$JvFOaoXvjbMuT447$edbf9bbd465066c562d58096b7a18007a7ed7a61b600cf8dea4efcc3e956b1d181c5cf4c8da7d6566087faf95438a03654c8f476e7aebcda1f6443761e843956','akash','leader','cs','shc','active',1,'APPROVED',NULL,NULL,NULL,'2026-01-29 10:46:41',NULL,NULL),(7529,'PART001','part001@example.com','sha256_placeholder','Participant 1','participant','IT','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000001'),(7530,'PART002','part002@example.com','sha256_placeholder','Participant 2','participant','MCA','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000002'),(7531,'PART003','part003@example.com','sha256_placeholder','Participant 3','participant','ECE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000003'),(7532,'PART004','part004@example.com','sha256_placeholder','Participant 4','participant','EEE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000004'),(7533,'PART005','part005@example.com','sha256_placeholder','Participant 5','participant','CS','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000005'),(7534,'PART006','part006@example.com','sha256_placeholder','Participant 6','participant','IT','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000006'),(7535,'PART007','part007@example.com','sha256_placeholder','Participant 7','participant','MCA','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000007'),(7536,'PART008','part008@example.com','sha256_placeholder','Participant 8','participant','ECE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000008'),(7537,'PART009','part009@example.com','sha256_placeholder','Participant 9','participant','EEE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000009'),(7538,'PART010','part010@example.com','sha256_placeholder','Participant 10','participant','CS','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000010'),(7539,'PART011','part011@example.com','sha256_placeholder','Participant 11','participant','IT','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000011'),(7540,'PART012','part012@example.com','sha256_placeholder','Participant 12','participant','MCA','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000012'),(7541,'PART013','part013@example.com','sha256_placeholder','Participant 13','participant','ECE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000013'),(7542,'PART014','part014@example.com','sha256_placeholder','Participant 14','participant','EEE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000014'),(7543,'PART015','part015@example.com','sha256_placeholder','Participant 15','participant','CS','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000015'),(7544,'PART016','part016@example.com','sha256_placeholder','Participant 16','participant','IT','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000016'),(7545,'PART017','part017@example.com','sha256_placeholder','Participant 17','participant','MCA','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000017'),(7546,'PART018','part018@example.com','sha256_placeholder','Participant 18','participant','ECE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000018'),(7547,'PART019','part019@example.com','sha256_placeholder','Participant 19','participant','EEE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000019'),(7548,'PART020','part020@example.com','sha256_placeholder','Participant 20','participant','CS','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000020'),(7549,'PART021','part021@example.com','sha256_placeholder','Participant 21','participant','IT','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000021'),(7550,'PART022','part022@example.com','sha256_placeholder','Participant 22','participant','MCA','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000022'),(7551,'PART023','part023@example.com','sha256_placeholder','Participant 23','participant','ECE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000023'),(7552,'PART024','part024@example.com','sha256_placeholder','Participant 24','participant','EEE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000024'),(7553,'PART025','part025@example.com','sha256_placeholder','Participant 25','participant','CS','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000025'),(7554,'PART026','part026@example.com','sha256_placeholder','Participant 26','participant','IT','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000026'),(7555,'PART027','part027@example.com','sha256_placeholder','Participant 27','participant','MCA','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000027'),(7556,'PART028','part028@example.com','sha256_placeholder','Participant 28','participant','ECE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000028'),(7557,'PART029','part029@example.com','sha256_placeholder','Participant 29','participant','EEE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000029'),(7558,'PART030','part030@example.com','sha256_placeholder','Participant 30','participant','CS','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000030'),(7559,'PART031','part031@example.com','sha256_placeholder','Participant 31','participant','IT','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000031'),(7560,'PART032','part032@example.com','sha256_placeholder','Participant 32','participant','MCA','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000032'),(7561,'PART033','part033@example.com','sha256_placeholder','Participant 33','participant','ECE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000033'),(7562,'PART034','part034@example.com','sha256_placeholder','Participant 34','participant','EEE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000034'),(7563,'PART035','part035@example.com','sha256_placeholder','Participant 35','participant','CS','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000035'),(7564,'PART036','part036@example.com','sha256_placeholder','Participant 36','participant','IT','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000036'),(7565,'PART037','part037@example.com','sha256_placeholder','Participant 37','participant','MCA','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000037'),(7566,'PART038','part038@example.com','sha256_placeholder','Participant 38','participant','ECE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000038'),(7567,'PART039','part039@example.com','sha256_placeholder','Participant 39','participant','EEE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000039'),(7568,'PART040','part040@example.com','sha256_placeholder','Participant 40','participant','CS','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000040'),(7569,'PART041','part041@example.com','sha256_placeholder','Participant 41','participant','IT','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000041'),(7570,'PART042','part042@example.com','sha256_placeholder','Participant 42','participant','MCA','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:27',NULL,'9000000042'),(7571,'PART043','part043@example.com','sha256_placeholder','Participant 43','participant','ECE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000043'),(7572,'PART044','part044@example.com','sha256_placeholder','Participant 44','participant','EEE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000044'),(7573,'PART045','part045@example.com','sha256_placeholder','Participant 45','participant','CS','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000045'),(7574,'PART046','part046@example.com','sha256_placeholder','Participant 46','participant','IT','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000046'),(7575,'PART047','part047@example.com','sha256_placeholder','Participant 47','participant','MCA','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000047'),(7576,'PART048','part048@example.com','sha256_placeholder','Participant 48','participant','ECE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000048'),(7577,'PART049','part049@example.com','sha256_placeholder','Participant 49','participant','EEE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000049'),(7578,'PART050','part050@example.com','sha256_placeholder','Participant 50','participant','CS','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000050'),(7579,'PART051','part051@example.com','sha256_placeholder','Participant 51','participant','IT','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000051'),(7580,'PART052','part052@example.com','sha256_placeholder','Participant 52','participant','MCA','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000052'),(7581,'PART053','part053@example.com','sha256_placeholder','Participant 53','participant','ECE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000053'),(7582,'PART054','part054@example.com','sha256_placeholder','Participant 54','participant','EEE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000054'),(7583,'PART055','part055@example.com','sha256_placeholder','Participant 55','participant','CS','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000055'),(7584,'PART056','part056@example.com','sha256_placeholder','Participant 56','participant','IT','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000056'),(7585,'PART057','part057@example.com','sha256_placeholder','Participant 57','participant','MCA','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000057'),(7586,'PART058','part058@example.com','sha256_placeholder','Participant 58','participant','ECE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000058'),(7587,'PART059','part059@example.com','sha256_placeholder','Participant 59','participant','EEE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000059'),(7588,'PART060','part060@example.com','sha256_placeholder','Participant 60','participant','CS','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000060'),(7589,'PART061','part061@example.com','sha256_placeholder','Participant 61','participant','IT','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000061'),(7590,'PART062','part062@example.com','sha256_placeholder','Participant 62','participant','MCA','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000062'),(7591,'PART063','part063@example.com','sha256_placeholder','Participant 63','participant','ECE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000063'),(7592,'PART064','part064@example.com','sha256_placeholder','Participant 64','participant','EEE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000064'),(7593,'PART065','part065@example.com','sha256_placeholder','Participant 65','participant','CS','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000065'),(7594,'PART066','part066@example.com','sha256_placeholder','Participant 66','participant','IT','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000066'),(7595,'PART067','part067@example.com','sha256_placeholder','Participant 67','participant','MCA','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000067'),(7596,'PART068','part068@example.com','sha256_placeholder','Participant 68','participant','ECE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000068'),(7597,'PART069','part069@example.com','sha256_placeholder','Participant 69','participant','EEE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000069'),(7598,'PART070','part070@example.com','sha256_placeholder','Participant 70','participant','CS','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000070'),(7599,'PART071','part071@example.com','sha256_placeholder','Participant 71','participant','IT','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000071'),(7600,'PART072','part072@example.com','sha256_placeholder','Participant 72','participant','MCA','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000072'),(7601,'PART073','part073@example.com','sha256_placeholder','Participant 73','participant','ECE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000073'),(7602,'PART074','part074@example.com','sha256_placeholder','Participant 74','participant','EEE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000074'),(7603,'PART075','part075@example.com','sha256_placeholder','Participant 75','participant','CS','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000075'),(7604,'PART076','part076@example.com','sha256_placeholder','Participant 76','participant','IT','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000076'),(7605,'PART077','part077@example.com','sha256_placeholder','Participant 77','participant','MCA','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000077'),(7606,'PART078','part078@example.com','sha256_placeholder','Participant 78','participant','ECE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000078'),(7607,'PART079','part079@example.com','sha256_placeholder','Participant 79','participant','EEE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000079'),(7608,'PART080','part080@example.com','sha256_placeholder','Participant 80','participant','CS','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000080'),(7609,'PART081','part081@example.com','sha256_placeholder','Participant 81','participant','IT','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000081'),(7610,'PART082','part082@example.com','sha256_placeholder','Participant 82','participant','MCA','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000082'),(7611,'PART083','part083@example.com','sha256_placeholder','Participant 83','participant','ECE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000083'),(7612,'PART084','part084@example.com','sha256_placeholder','Participant 84','participant','EEE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000084'),(7613,'PART085','part085@example.com','sha256_placeholder','Participant 85','participant','CS','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000085'),(7614,'PART086','part086@example.com','sha256_placeholder','Participant 86','participant','IT','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000086'),(7615,'PART087','part087@example.com','sha256_placeholder','Participant 87','participant','MCA','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000087'),(7616,'PART088','part088@example.com','sha256_placeholder','Participant 88','participant','ECE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000088'),(7617,'PART089','part089@example.com','sha256_placeholder','Participant 89','participant','EEE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000089'),(7618,'PART090','part090@example.com','sha256_placeholder','Participant 90','participant','CS','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000090'),(7619,'PART091','part091@example.com','sha256_placeholder','Participant 91','participant','IT','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000091'),(7620,'PART092','part092@example.com','sha256_placeholder','Participant 92','participant','MCA','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000092'),(7621,'PART093','part093@example.com','sha256_placeholder','Participant 93','participant','ECE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000093'),(7622,'PART094','part094@example.com','sha256_placeholder','Participant 94','participant','EEE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000094'),(7623,'PART095','part095@example.com','sha256_placeholder','Participant 95','participant','CS','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000095'),(7624,'PART096','part096@example.com','sha256_placeholder','Participant 96','participant','IT','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000096'),(7625,'PART097','part097@example.com','sha256_placeholder','Participant 97','participant','MCA','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000097'),(7626,'PART098','part098@example.com','sha256_placeholder','Participant 98','participant','ECE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000098'),(7627,'PART099','part099@example.com','sha256_placeholder','Participant 99','participant','EEE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000099'),(7628,'PART100','part100@example.com','sha256_placeholder','Participant 100','participant','CS','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:28',NULL,'9000000100'),(7629,'PART101','part101@example.com','sha256_placeholder','Participant 101','participant','IT','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000101'),(7630,'PART102','part102@example.com','sha256_placeholder','Participant 102','participant','MCA','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000102'),(7631,'PART103','part103@example.com','sha256_placeholder','Participant 103','participant','ECE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000103'),(7632,'PART104','part104@example.com','sha256_placeholder','Participant 104','participant','EEE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000104'),(7633,'PART105','part105@example.com','sha256_placeholder','Participant 105','participant','CS','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000105'),(7634,'PART106','part106@example.com','sha256_placeholder','Participant 106','participant','IT','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000106'),(7635,'PART107','part107@example.com','sha256_placeholder','Participant 107','participant','MCA','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000107'),(7636,'PART108','part108@example.com','sha256_placeholder','Participant 108','participant','ECE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000108'),(7637,'PART109','part109@example.com','sha256_placeholder','Participant 109','participant','EEE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000109'),(7638,'PART110','part110@example.com','sha256_placeholder','Participant 110','participant','CS','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000110'),(7639,'PART111','part111@example.com','sha256_placeholder','Participant 111','participant','IT','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000111'),(7640,'PART112','part112@example.com','sha256_placeholder','Participant 112','participant','MCA','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000112'),(7641,'PART113','part113@example.com','sha256_placeholder','Participant 113','participant','ECE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000113'),(7642,'PART114','part114@example.com','sha256_placeholder','Participant 114','participant','EEE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000114'),(7643,'PART115','part115@example.com','sha256_placeholder','Participant 115','participant','CS','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000115'),(7644,'PART116','part116@example.com','sha256_placeholder','Participant 116','participant','IT','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000116'),(7645,'PART117','part117@example.com','sha256_placeholder','Participant 117','participant','MCA','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000117'),(7646,'PART118','part118@example.com','sha256_placeholder','Participant 118','participant','ECE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000118'),(7647,'PART119','part119@example.com','sha256_placeholder','Participant 119','participant','EEE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000119'),(7648,'PART120','part120@example.com','sha256_placeholder','Participant 120','participant','CS','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000120'),(7649,'PART121','part121@example.com','sha256_placeholder','Participant 121','participant','IT','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000121'),(7650,'PART122','part122@example.com','sha256_placeholder','Participant 122','participant','MCA','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000122'),(7651,'PART123','part123@example.com','sha256_placeholder','Participant 123','participant','ECE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000123'),(7652,'PART124','part124@example.com','sha256_placeholder','Participant 124','participant','EEE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000124'),(7653,'PART125','part125@example.com','sha256_placeholder','Participant 125','participant','CS','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000125'),(7654,'PART126','part126@example.com','sha256_placeholder','Participant 126','participant','IT','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000126'),(7655,'PART127','part127@example.com','sha256_placeholder','Participant 127','participant','MCA','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000127'),(7656,'PART128','part128@example.com','sha256_placeholder','Participant 128','participant','ECE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000128'),(7657,'PART129','part129@example.com','sha256_placeholder','Participant 129','participant','EEE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000129'),(7658,'PART130','part130@example.com','sha256_placeholder','Participant 130','participant','CS','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000130'),(7659,'PART131','part131@example.com','sha256_placeholder','Participant 131','participant','IT','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000131'),(7660,'PART132','part132@example.com','sha256_placeholder','Participant 132','participant','MCA','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000132'),(7661,'PART133','part133@example.com','sha256_placeholder','Participant 133','participant','ECE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000133'),(7662,'PART134','part134@example.com','sha256_placeholder','Participant 134','participant','EEE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000134'),(7663,'PART135','part135@example.com','sha256_placeholder','Participant 135','participant','CS','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000135'),(7664,'PART136','part136@example.com','sha256_placeholder','Participant 136','participant','IT','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000136'),(7665,'PART137','part137@example.com','sha256_placeholder','Participant 137','participant','MCA','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000137'),(7666,'PART138','part138@example.com','sha256_placeholder','Participant 138','participant','ECE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000138'),(7667,'PART139','part139@example.com','sha256_placeholder','Participant 139','participant','EEE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000139'),(7668,'PART140','part140@example.com','sha256_placeholder','Participant 140','participant','CS','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000140'),(7669,'PART141','part141@example.com','sha256_placeholder','Participant 141','participant','IT','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000141'),(7670,'PART142','part142@example.com','sha256_placeholder','Participant 142','participant','MCA','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000142'),(7671,'PART143','part143@example.com','sha256_placeholder','Participant 143','participant','ECE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000143'),(7672,'PART144','part144@example.com','sha256_placeholder','Participant 144','participant','EEE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000144'),(7673,'PART145','part145@example.com','sha256_placeholder','Participant 145','participant','CS','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000145'),(7674,'PART146','part146@example.com','sha256_placeholder','Participant 146','participant','IT','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000146'),(7675,'PART147','part147@example.com','sha256_placeholder','Participant 147','participant','MCA','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000147'),(7676,'PART148','part148@example.com','sha256_placeholder','Participant 148','participant','ECE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000148'),(7677,'PART149','part149@example.com','sha256_placeholder','Participant 149','participant','EEE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000149'),(7678,'PART150','part150@example.com','sha256_placeholder','Participant 150','participant','CS','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000150'),(7679,'PART151','part151@example.com','sha256_placeholder','Participant 151','participant','IT','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:29',NULL,'9000000151'),(7680,'PART152','part152@example.com','sha256_placeholder','Participant 152','participant','MCA','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000152'),(7681,'PART153','part153@example.com','sha256_placeholder','Participant 153','participant','ECE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000153'),(7682,'PART154','part154@example.com','sha256_placeholder','Participant 154','participant','EEE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000154'),(7683,'PART155','part155@example.com','sha256_placeholder','Participant 155','participant','CS','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000155'),(7684,'PART156','part156@example.com','sha256_placeholder','Participant 156','participant','IT','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000156'),(7685,'PART157','part157@example.com','sha256_placeholder','Participant 157','participant','MCA','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000157'),(7686,'PART158','part158@example.com','sha256_placeholder','Participant 158','participant','ECE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000158'),(7687,'PART159','part159@example.com','sha256_placeholder','Participant 159','participant','EEE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000159'),(7688,'PART160','part160@example.com','sha256_placeholder','Participant 160','participant','CS','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000160'),(7689,'PART161','part161@example.com','sha256_placeholder','Participant 161','participant','IT','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000161'),(7690,'PART162','part162@example.com','sha256_placeholder','Participant 162','participant','MCA','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000162'),(7691,'PART163','part163@example.com','sha256_placeholder','Participant 163','participant','ECE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000163'),(7692,'PART164','part164@example.com','sha256_placeholder','Participant 164','participant','EEE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000164'),(7693,'PART165','part165@example.com','sha256_placeholder','Participant 165','participant','CS','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000165'),(7694,'PART166','part166@example.com','sha256_placeholder','Participant 166','participant','IT','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000166'),(7695,'PART167','part167@example.com','sha256_placeholder','Participant 167','participant','MCA','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000167'),(7696,'PART168','part168@example.com','sha256_placeholder','Participant 168','participant','ECE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000168'),(7697,'PART169','part169@example.com','sha256_placeholder','Participant 169','participant','EEE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000169'),(7698,'PART170','part170@example.com','sha256_placeholder','Participant 170','participant','CS','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000170'),(7699,'PART171','part171@example.com','sha256_placeholder','Participant 171','participant','IT','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000171'),(7700,'PART172','part172@example.com','sha256_placeholder','Participant 172','participant','MCA','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000172'),(7701,'PART173','part173@example.com','sha256_placeholder','Participant 173','participant','ECE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000173'),(7702,'PART174','part174@example.com','sha256_placeholder','Participant 174','participant','EEE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000174'),(7703,'PART175','part175@example.com','sha256_placeholder','Participant 175','participant','CS','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000175'),(7704,'PART176','part176@example.com','sha256_placeholder','Participant 176','participant','IT','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000176'),(7705,'PART177','part177@example.com','sha256_placeholder','Participant 177','participant','MCA','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000177'),(7706,'PART178','part178@example.com','sha256_placeholder','Participant 178','participant','ECE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000178'),(7707,'PART179','part179@example.com','sha256_placeholder','Participant 179','participant','EEE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000179'),(7708,'PART180','part180@example.com','sha256_placeholder','Participant 180','participant','CS','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000180'),(7709,'PART181','part181@example.com','sha256_placeholder','Participant 181','participant','IT','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000181'),(7710,'PART182','part182@example.com','sha256_placeholder','Participant 182','participant','MCA','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000182'),(7711,'PART183','part183@example.com','sha256_placeholder','Participant 183','participant','ECE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000183'),(7712,'PART184','part184@example.com','sha256_placeholder','Participant 184','participant','EEE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000184'),(7713,'PART185','part185@example.com','sha256_placeholder','Participant 185','participant','CS','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000185'),(7714,'PART186','part186@example.com','sha256_placeholder','Participant 186','participant','IT','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000186'),(7715,'PART187','part187@example.com','sha256_placeholder','Participant 187','participant','MCA','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000187'),(7716,'PART188','part188@example.com','sha256_placeholder','Participant 188','participant','ECE','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000188'),(7717,'PART189','part189@example.com','sha256_placeholder','Participant 189','participant','EEE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000189'),(7718,'PART190','part190@example.com','sha256_placeholder','Participant 190','participant','CS','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000190'),(7719,'PART191','part191@example.com','sha256_placeholder','Participant 191','participant','IT','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000191'),(7720,'PART192','part192@example.com','sha256_placeholder','Participant 192','participant','MCA','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000192'),(7721,'PART193','part193@example.com','sha256_placeholder','Participant 193','participant','ECE','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000193'),(7722,'PART194','part194@example.com','sha256_placeholder','Participant 194','participant','EEE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000194'),(7723,'PART195','part195@example.com','sha256_placeholder','Participant 195','participant','CS','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000195'),(7724,'PART196','part196@example.com','sha256_placeholder','Participant 196','participant','IT','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000196'),(7725,'PART197','part197@example.com','sha256_placeholder','Participant 197','participant','MCA','Other College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000197'),(7726,'PART198','part198@example.com','sha256_placeholder','Participant 198','participant','ECE','National Institute','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000198'),(7727,'PART199','part199@example.com','sha256_placeholder','Participant 199','participant','EEE','City Engineering College','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000199'),(7728,'PART200','part200@example.com','sha256_placeholder','Participant 200','participant','CS','Tech University','active',1,'PENDING',NULL,NULL,NULL,'2026-02-03 09:27:30',NULL,'9000000200');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `violations`
--

DROP TABLE IF EXISTS `violations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `violations` (
  `violation_id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `contest_id` int(11) NOT NULL,
  `round_id` int(11) DEFAULT NULL,
  `question_id` int(11) DEFAULT NULL,
  `violation_type` varchar(50) NOT NULL,
  `description` text DEFAULT NULL,
  `severity` enum('low','medium','high','critical') NOT NULL DEFAULT 'medium',
  `penalty_points` int(11) DEFAULT 1,
  `level` int(11) DEFAULT 1,
  `ip_address` varchar(45) DEFAULT NULL,
  `timestamp` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`violation_id`),
  KEY `tracking_index` (`user_id`,`contest_id`),
  KEY `fk_v_contest` (`contest_id`),
  CONSTRAINT `fk_v_contest` FOREIGN KEY (`contest_id`) REFERENCES `contests` (`contest_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_v_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=59 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `violations`
--

LOCK TABLES `violations` WRITE;
/*!40000 ALTER TABLE `violations` DISABLE KEYS */;
INSERT INTO `violations` VALUES (55,7530,1,NULL,NULL,'CLIPBOARD_SHORTCUT','Clipboard shortcut blocked','medium',1,1,NULL,'2026-02-03 09:53:41'),(56,7530,1,NULL,NULL,'CLIPBOARD_SHORTCUT','Clipboard shortcut blocked','medium',1,1,NULL,'2026-02-03 09:53:44'),(57,7530,1,NULL,NULL,'FOCUS_LOST','Window focus lost (Alt+Tab or outside click)','medium',1,1,NULL,'2026-02-03 09:53:48'),(58,7530,1,NULL,NULL,'FOCUS_LOST','Window focus lost (Alt+Tab or outside click)','medium',1,1,NULL,'2026-02-03 09:53:52');
/*!40000 ALTER TABLE `violations` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-02-03 21:51:11
