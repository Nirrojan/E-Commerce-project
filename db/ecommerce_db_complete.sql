-- MySQL dump 10.13  Distrib 8.4.13, for Linux (x86_64)
--
-- Host: database-1.culscc2cmrt5.us-east-1.rds.amazonaws.com    Database: ecommerce_db
-- ------------------------------------------------------
-- Server version	8.4.11

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `appointment_payments`
--

DROP TABLE IF EXISTS `appointment_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `appointment_payments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `appointment_id` int NOT NULL,
  `provider` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'demo',
  `order_id` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `provider_payment_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL,
  `currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'LKR',
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'initiated',
  `method` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status_message` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `refund_amount` decimal(10,2) DEFAULT NULL,
  `refund_status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'not_requested',
  `refund_requested_at` datetime DEFAULT NULL,
  `refund_completed_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_appointment_payments_appointment_id` (`appointment_id`),
  UNIQUE KEY `uq_appointment_payments_order_id` (`order_id`),
  UNIQUE KEY `uq_appointment_payments_provider_payment_id` (`provider_payment_id`),
  CONSTRAINT `fk_appointment_payments_appointment` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `appointment_payments`
--

LOCK TABLES `appointment_payments` WRITE;
/*!40000 ALTER TABLE `appointment_payments` DISABLE KEYS */;
INSERT INTO `appointment_payments` VALUES (1,1,'demo','DEMO-APT-1-522DCE1988','DEMO-81FAF55479814C189850E521CB0EC656',6500.00,'LKR','success','demo_card','Simulated portfolio payment; no money was charged.','2026-11-24 06:37:36','2026-11-24 06:37:36',NULL,'not_requested',NULL,NULL),(2,2,'demo','DEMO-APT-2-C9F18B0352','DEMO-8B2E13E45D6C420D87A4D90C86DC29B5',6500.00,'LKR','success','demo_card','Simulated portfolio payment; no money was charged.','2026-11-24 06:40:06','2026-11-24 06:40:06',NULL,'not_requested',NULL,NULL),(3,3,'demo','DEMO-APT-3-F66B072172','DEMO-E58F0F84AC354CABBC1A3AD33A4223C5',5500.00,'LKR','success','demo_card','Simulated portfolio payment; no money was charged.','2026-11-24 12:44:26','2026-11-24 12:44:26',NULL,'not_requested',NULL,NULL),(4,4,'demo','DEMO-APT-4-4DB3C11E98','DEMO-1747631D22054949B394824341E63E9A',4500.00,'LKR','success','demo_card','Simulated portfolio payment; no money was charged.','2026-11-24 12:55:27','2026-11-24 12:55:27',NULL,'not_requested',NULL,NULL),(5,5,'demo','DEMO-APT-5-51DB6FBAB4','DEMO-9924F75E98A24486B8D073898EBAC9C3',4500.00,'LKR','success','demo_card','Simulated portfolio payment; no money was charged.','2026-11-24 14:20:25','2026-11-24 14:20:25',NULL,'not_requested',NULL,NULL),(6,6,'demo','DEMO-APT-6-EDAD57407E','DEMO-6B4CD84DD307446582F5B6311E6BFB39',6500.00,'LKR','success','demo_card','Appointment cancelled. Refund request submitted.','2026-11-24 14:21:15','2026-11-24 14:21:34',4875.00,'pending','2026-11-24 19:51:34',NULL),(7,9,'demo','DEMO-APT-9-31CB1F6F75','DEMO-93F66B77A1CF49F68C7338EA648D814B',6500.00,'LKR','success','demo_card','Simulated portfolio payment; no money was charged.','2026-11-24 14:37:13','2026-11-24 14:37:13',NULL,'not_requested',NULL,NULL);
/*!40000 ALTER TABLE `appointment_payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `appointments`
--

DROP TABLE IF EXISTS `appointments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `appointments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `service_id` int NOT NULL,
  `therapist_id` int NOT NULL,
  `starts_at` datetime NOT NULL,
  `ends_at` datetime NOT NULL,
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'held',
  `slot_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hold_expires_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `confirmed_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_appointments_slot_key` (`slot_key`),
  KEY `ix_appointments_starts_status` (`starts_at`,`status`),
  KEY `ix_appointments_user_id` (`user_id`),
  KEY `ix_appointments_service_id` (`service_id`),
  KEY `ix_appointments_therapist_id` (`therapist_id`),
  CONSTRAINT `fk_appointments_service` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_appointments_therapist` FOREIGN KEY (`therapist_id`) REFERENCES `therapists` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_appointments_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `appointments`
--

LOCK TABLES `appointments` WRITE;
/*!40000 ALTER TABLE `appointments` DISABLE KEYS */;
INSERT INTO `appointments` VALUES (1,1,2,2,'2026-11-24 13:00:00','2026-11-24 15:00:00','confirmed','2:20261124130000',NULL,'2026-11-24 06:36:40','2026-11-24 12:07:36'),(2,2,2,2,'2026-11-25 09:00:00','2026-11-25 11:00:00','confirmed','2:20261125090000',NULL,'2026-11-24 06:39:34','2026-11-24 12:10:06'),(3,1,3,2,'2026-11-26 13:00:00','2026-11-26 15:00:00','confirmed','2:20261126130000',NULL,'2026-11-24 12:44:04','2026-11-24 18:14:26'),(4,1,1,1,'2026-11-25 13:00:00','2026-11-25 15:00:00','confirmed','1:20261125130000',NULL,'2026-11-24 12:55:08','2026-11-24 18:25:27'),(5,1,1,1,'2026-11-25 15:00:00','2026-11-25 17:00:00','confirmed','1:20261125150000',NULL,'2026-11-24 14:19:59','2026-11-24 19:50:25'),(6,1,2,1,'2026-12-01 09:00:00','2026-12-01 11:00:00','cancelled',NULL,NULL,'2026-11-24 14:21:02','2026-11-24 19:51:15'),(7,1,2,1,'2026-11-26 11:00:00','2026-11-26 13:00:00','held','1:20261126110000','2026-11-24 20:07:28','2026-11-24 14:22:28',NULL),(8,1,1,2,'2026-11-30 09:00:00','2026-11-30 11:00:00','held','2:20261130090000','2026-11-24 20:16:29','2026-11-24 14:31:29',NULL),(9,1,2,1,'2026-11-28 15:00:00','2026-11-28 17:00:00','confirmed','1:20261128150000',NULL,'2026-11-24 14:36:50','2026-11-24 20:07:13'),(10,1,3,2,'2026-11-30 15:00:00','2026-11-30 17:00:00','held','2:20261130150000','2026-11-24 20:24:16','2026-11-24 14:39:16',NULL);
/*!40000 ALTER TABLE `appointments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cart_items`
--

DROP TABLE IF EXISTS `cart_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `product_id` int NOT NULL,
  `quantity` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_user_product_cart` (`user_id`,`product_id`),
  KEY `ix_cart_items_product_id` (`product_id`),
  CONSTRAINT `fk_cart_items_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `fk_cart_items_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cart_items`
--

LOCK TABLES `cart_items` WRITE;
/*!40000 ALTER TABLE `cart_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `cart_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_categories_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES (1,'Creams',1),(2,'Face Washes',1),(3,'Lip Balms',1),(4,'Nail Polish',1);
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `email_outbox`
--

DROP TABLE IF EXISTS `email_outbox`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `email_outbox` (
  `id` int NOT NULL AUTO_INCREMENT,
  `event_type` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` json NOT NULL,
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `attempts` int NOT NULL DEFAULT '0',
  `last_error` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `published_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_email_outbox_status_created` (`status`,`created_at`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `email_outbox`
--

LOCK TABLES `email_outbox` WRITE;
/*!40000 ALTER TABLE `email_outbox` DISABLE KEYS */;
/*!40000 ALTER TABLE `email_outbox` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `title` varchar(150) NOT NULL,
  `message` varchar(500) NOT NULL,
  `type` varchar(50) NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_notifications_user_created` (`user_id`,`created_at`),
  KEY `ix_notifications_user_read` (`user_id`,`is_read`),
  CONSTRAINT `fk_notifications_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `product_id` int DEFAULT NULL,
  `product_name` varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `quantity` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_order_items_order_id` (`order_id`),
  KEY `ix_order_items_product_id` (`product_id`),
  CONSTRAINT `fk_order_items_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`),
  CONSTRAINT `fk_order_items_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_items`
--

LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
INSERT INTO `order_items` VALUES (1,1,1,'Rose Glow Face Cream',2450.00,1),(2,2,5,'Peach Nourish Lip Balm',850.00,1),(3,3,2,'Hydra Comfort Cream',2850.00,1),(4,4,2,'Hydra Comfort Cream',2850.00,1),(5,5,2,'Hydra Comfort Cream',2850.00,1),(6,5,3,'Gentle Daily Cleanser',1750.00,1),(7,6,2,'Hydra Comfort Cream',2850.00,1);
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `total_amount` decimal(10,2) NOT NULL,
  `shipping_address` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'Pending',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_orders_user_id` (`user_id`),
  CONSTRAINT `fk_orders_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES (1,1,2450.00,'Demo address (customer details removed)','Pending','2026-11-24 13:19:29'),(2,1,850.00,'Demo address (customer details removed)','Confirmed (Simulation)','2026-11-24 14:19:04'),(3,1,2850.00,'Demo address (customer details removed)','Payment Pending','2026-11-24 14:27:12'),(4,1,2850.00,'Demo address (customer details removed)','Payment Pending','2026-11-24 14:31:07'),(5,1,4600.00,'Demo address (customer details removed)','Payment Pending','2026-11-24 14:36:21'),(6,1,2850.00,'Demo address (customer details removed)','Payment Pending','2026-11-24 14:39:02');
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pending_registrations`
--

DROP TABLE IF EXISTS `pending_registrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pending_registrations` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `otp_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `expires_at` datetime NOT NULL,
  `attempts` int NOT NULL DEFAULT '0',
  `last_sent_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pending_registrations_email` (`email`),
  KEY `ix_pending_registrations_expires_at` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pending_registrations`
--

LOCK TABLES `pending_registrations` WRITE;
/*!40000 ALTER TABLE `pending_registrations` DISABLE KEYS */;
/*!40000 ALTER TABLE `pending_registrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_payments`
--

DROP TABLE IF EXISTS `product_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_payments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `provider` varchar(30) NOT NULL DEFAULT 'simulation',
  `transaction_reference` varchar(100) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `currency` varchar(3) NOT NULL DEFAULT 'LKR',
  `status` varchar(30) NOT NULL DEFAULT 'simulated_success',
  `method` varchar(40) NOT NULL DEFAULT 'test_card_format',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_product_payments_order_id` (`order_id`),
  UNIQUE KEY `uq_product_payments_reference` (`transaction_reference`),
  CONSTRAINT `fk_product_payments_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_payments`
--

LOCK TABLES `product_payments` WRITE;
/*!40000 ALTER TABLE `product_payments` DISABLE KEYS */;
INSERT INTO `product_payments` VALUES (1,2,'simulation','SIM-596A9BDCA3274172930F',850.00,'LKR','simulated_success','test_card_format','2026-11-24 14:19:37');
/*!40000 ALTER TABLE `product_payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `price` decimal(10,2) NOT NULL,
  `image_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `stock` int DEFAULT '0',
  `category_id` int DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  KEY `ix_products_category_id` (`category_id`),
  CONSTRAINT `fk_products_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES (1,'Rose Glow Face Cream','A lightweight daily moisturising cream that leaves skin feeling soft and refreshed.',2450.00,'https://images.unsplash.com/photo-1608248543803-ba4f8c70ae0b?auto=format&fit=crop&w=900&q=85',19,1,1),(2,'Hydra Comfort Cream','A comforting cream for a smooth, hydrated-feeling finish.',2850.00,'https://images.unsplash.com/photo-1556229010-6c3f2c9ca5f8?auto=format&fit=crop&w=900&q=85',18,1,1),(3,'Gentle Daily Cleanser','A gentle daily cleanser that helps wash away everyday impurities.',1750.00,'https://images.unsplash.com/photo-1556228720-195a672e8a03?auto=format&fit=crop&w=900&q=85',25,2,1),(4,'Fresh Foam Face Wash','A refreshing foaming wash for your morning and evening routine.',1950.00,'https://images.unsplash.com/photo-1601049541289-9b1b7bbbfe19?auto=format&fit=crop&w=900&q=85',22,2,1),(5,'Peach Nourish Lip Balm','A pocket-sized lip balm for a soft, comfortable feel.',850.00,'https://images.unsplash.com/photo-1586495777744-4413f21062fa?auto=format&fit=crop&w=900&q=85',29,3,1),(6,'Berry Tint Lip Balm','A subtle berry tint with a smooth balm texture.',950.00,'https://images.unsplash.com/photo-1586495777744-4413f21062fa?auto=format&fit=crop&w=900&q=85',30,3,1),(7,'Blush Rose Nail Colour','A soft rose shade for a simple, polished look.',1250.00,'https://images.unsplash.com/photo-1610992015732-2449b76344bc?auto=format&fit=crop&w=900&q=85',15,4,1),(8,'Classic Red Nail Colour','A classic red nail colour for a bold pop of colour.',1250.00,'https://images.unsplash.com/photo-1632345031435-8727f6897d53?auto=format&fit=crop&w=900&q=85',15,4,1);
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `services`
--

DROP TABLE IF EXISTS `services`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `services` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `image_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  `duration` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_services_is_active` (`is_active`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `services`
--

LOCK TABLES `services` WRITE;
/*!40000 ALTER TABLE `services` DISABLE KEYS */;
INSERT INTO `services` VALUES (1,'Face Cleanup','A refreshing cleansing treatment with professional skin-care steps.','https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=900',4500.00,'45 - 60 minutes',1,'2026-11-24 11:55:09'),(2,'Deep Cleansing Facial','A facial treatment focused on cleansing and hydration.','https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=900',6500.00,'60 minutes',1,'2026-11-24 11:55:09'),(3,'Hair Treatment','A nourishing salon treatment for hair care and conditioning.','https://images.unsplash.com/photo-1562322140-8baeececf3df?w=900',5500.00,'60 minutes',1,'2026-11-24 11:55:09'),(4,'Manicure & Pedicure','A complete nail-care appointment with shaping and finishing.','https://images.unsplash.com/photo-1604654894610-df63bc536371?w=900',3500.00,'60 minutes',1,'2026-11-24 11:55:09');
/*!40000 ALTER TABLE `services` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `therapist_schedule_exceptions`
--

DROP TABLE IF EXISTS `therapist_schedule_exceptions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `therapist_schedule_exceptions` (
  `id` int NOT NULL AUTO_INCREMENT,
  `therapist_id` int NOT NULL,
  `exception_date` date NOT NULL,
  `is_closed` tinyint(1) NOT NULL DEFAULT '1',
  `start_time` time DEFAULT NULL,
  `end_time` time DEFAULT NULL,
  `note` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_therapist_exception_date` (`therapist_id`,`exception_date`),
  CONSTRAINT `fk_therapist_schedule_exceptions_therapist` FOREIGN KEY (`therapist_id`) REFERENCES `therapists` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `therapist_schedule_exceptions`
--

LOCK TABLES `therapist_schedule_exceptions` WRITE;
/*!40000 ALTER TABLE `therapist_schedule_exceptions` DISABLE KEYS */;
/*!40000 ALTER TABLE `therapist_schedule_exceptions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `therapist_schedules`
--

DROP TABLE IF EXISTS `therapist_schedules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `therapist_schedules` (
  `id` int NOT NULL AUTO_INCREMENT,
  `therapist_id` int NOT NULL,
  `day_of_week` int NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_therapist_weekday_start` (`therapist_id`,`day_of_week`,`start_time`),
  CONSTRAINT `fk_therapist_schedules_therapist` FOREIGN KEY (`therapist_id`) REFERENCES `therapists` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `therapist_schedules`
--

LOCK TABLES `therapist_schedules` WRITE;
/*!40000 ALTER TABLE `therapist_schedules` DISABLE KEYS */;
INSERT INTO `therapist_schedules` VALUES (1,1,0,'09:00:00','17:00:00',1),(2,1,1,'09:00:00','17:00:00',1),(3,1,2,'09:00:00','17:00:00',1),(4,1,3,'09:00:00','17:00:00',1),(5,1,4,'09:00:00','17:00:00',1),(6,1,5,'09:00:00','17:00:00',1),(7,2,0,'09:00:00','17:00:00',1),(8,2,1,'09:00:00','17:00:00',1),(9,2,2,'09:00:00','17:00:00',1),(10,2,3,'09:00:00','17:00:00',1),(11,2,4,'09:00:00','17:00:00',1),(12,2,5,'09:00:00','17:00:00',1),(13,3,0,'09:00:00','17:00:00',1),(14,3,1,'09:00:00','17:00:00',1),(15,3,2,'09:00:00','17:00:00',1),(16,3,3,'09:00:00','17:00:00',1),(17,3,4,'09:00:00','17:00:00',1),(18,3,5,'09:00:00','17:00:00',1);
/*!40000 ALTER TABLE `therapist_schedules` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `therapist_services`
--

DROP TABLE IF EXISTS `therapist_services`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `therapist_services` (
  `therapist_id` int NOT NULL,
  `service_id` int NOT NULL,
  PRIMARY KEY (`therapist_id`,`service_id`),
  KEY `ix_therapist_services_service_id` (`service_id`),
  CONSTRAINT `fk_therapist_services_service` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_therapist_services_therapist` FOREIGN KEY (`therapist_id`) REFERENCES `therapists` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `therapist_services`
--

LOCK TABLES `therapist_services` WRITE;
/*!40000 ALTER TABLE `therapist_services` DISABLE KEYS */;
INSERT INTO `therapist_services` VALUES (1,1),(2,1),(1,2),(2,2),(2,3),(3,4);
/*!40000 ALTER TABLE `therapist_services` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `therapists`
--

DROP TABLE IF EXISTS `therapists`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `therapists` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Beauty Therapist',
  `bio` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `experience_years` int NOT NULL DEFAULT '0',
  `photo_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_therapists_is_active` (`is_active`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `therapists`
--

LOCK TABLES `therapists` WRITE;
/*!40000 ALTER TABLE `therapists` DISABLE KEYS */;
INSERT INTO `therapists` VALUES (1,'Amaya Perera','Senior Beauty Therapist','Amaya specialises in cleansing and facial-care treatments and focuses on a calm, welcoming appointment experience.',5,'https://images.unsplash.com/photo-1551836022-d5d88e9218df?w=900',1,'2026-11-24 11:55:09'),(2,'Nethmi Silva','Beauty Therapist','Nethmi provides facial and hair-care treatments and enjoys helping customers choose a suitable service.',3,'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=900',1,'2026-11-24 11:55:09'),(3,'Kavindi Fernando','Nail Technician','Kavindi focuses on manicure and pedicure services with attention to detail and a friendly approach.',4,'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=900',1,'2026-11-24 11:55:09');
/*!40000 ALTER TABLE `therapists` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'customer',
  `picture` longblob,
  `picture_mimetype` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'Demo Customer 1','demo-customer-1@example.invalid','!DISABLED_DEMO_ACCOUNT_NO_LOGIN!','customer',NULL,NULL,'2026-11-24 00:00:00'),(2,'Demo Customer 2','demo-customer-2@example.invalid','!DISABLED_DEMO_ACCOUNT_NO_LOGIN!','customer',NULL,NULL,'2026-11-24 00:00:00');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'ecommerce_db'
--

--
-- Dumping routines for database 'ecommerce_db'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-01 19:20:19
