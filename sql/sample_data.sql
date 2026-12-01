-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: minecake
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `banner`
--

DROP TABLE IF EXISTS `banner`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `banner` (
  `banner_id` int NOT NULL AUTO_INCREMENT,
  `eyebrow` varchar(50) DEFAULT NULL,
  `title` varchar(50) NOT NULL,
  `description` varchar(200) DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `link_url` varchar(255) DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`banner_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `banner`
--

LOCK TABLES `banner` WRITE;
/*!40000 ALTER TABLE `banner` DISABLE KEYS */;
INSERT INTO `banner` VALUES (1,'Handmade Custom Cake','MINE CAKE','세상에 하나뿐인 나만의 케이크를 만들어 보세요','/images/banner/banner1.jpg','/cake/list.jsp',1),(2,'Christmas Season','크리스마스 케이크 예약','12/1 ~ 12/20 사전 예약 시 숫자초 무료 증정','/images/banner/banner2.jpg','/cake/list.jsp?category=SEASON',2),(3,'AI Recommend','디자인 고민은 AI에게','상황과 분위기만 고르면 디자인·문구를 추천해 드려요','/images/banner/banner3.jpg','/ai/aiCake.jsp',3);
/*!40000 ALTER TABLE `banner` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cart`
--

DROP TABLE IF EXISTS `cart`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart` (
  `cart_id` int NOT NULL AUTO_INCREMENT,
  `member_id` int NOT NULL,
  `product_id` int NOT NULL,
  `options` varchar(255) DEFAULT NULL,
  `lettering` varchar(40) DEFAULT NULL,
  `request` varchar(255) DEFAULT NULL,
  `quantity` int NOT NULL DEFAULT '1',
  `price` int NOT NULL,
  PRIMARY KEY (`cart_id`),
  KEY `member_id` (`member_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `cart_ibfk_1` FOREIGN KEY (`member_id`) REFERENCES `member` (`member_id`) ON DELETE CASCADE,
  CONSTRAINT `cart_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cart`
--

LOCK TABLES `cart` WRITE;
/*!40000 ALTER TABLE `cart` DISABLE KEYS */;
/*!40000 ALTER TABLE `cart` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `faq`
--

DROP TABLE IF EXISTS `faq`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `faq` (
  `faq_id` int NOT NULL AUTO_INCREMENT,
  `question` varchar(200) NOT NULL,
  `answer` text NOT NULL,
  PRIMARY KEY (`faq_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `faq`
--

LOCK TABLES `faq` WRITE;
/*!40000 ALTER TABLE `faq` DISABLE KEYS */;
INSERT INTO `faq` VALUES (1,'주문은 며칠 전까지 해야 하나요?','픽업일 기준 최소 2일 전까지 주문해 주세요.'),(2,'레터링 글자 수 제한이 있나요?','최대 20자까지 가능하며 10자를 넘으면 1,000원이 추가됩니다.'),(3,'픽업 시간을 바꿀 수 있나요?','제작 시작 전(접수 상태)까지 1:1 문의로 변경할 수 있어요.');
/*!40000 ALTER TABLE `faq` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inquiry`
--

DROP TABLE IF EXISTS `inquiry`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inquiry` (
  `inquiry_id` int NOT NULL AUTO_INCREMENT,
  `member_id` int NOT NULL,
  `title` varchar(100) NOT NULL,
  `content` text,
  `answer` text,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`inquiry_id`),
  KEY `member_id` (`member_id`),
  CONSTRAINT `inquiry_ibfk_1` FOREIGN KEY (`member_id`) REFERENCES `member` (`member_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inquiry`
--

LOCK TABLES `inquiry` WRITE;
/*!40000 ALTER TABLE `inquiry` DISABLE KEYS */;
/*!40000 ALTER TABLE `inquiry` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `member`
--

DROP TABLE IF EXISTS `member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `member` (
  `member_id` int NOT NULL AUTO_INCREMENT,
  `login_id` varchar(30) NOT NULL,
  `password` varchar(255) NOT NULL,
  `name` varchar(30) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `role` varchar(10) NOT NULL DEFAULT 'USER',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`member_id`),
  UNIQUE KEY `login_id` (`login_id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `member`
--

LOCK TABLES `member` WRITE;
/*!40000 ALTER TABLE `member` DISABLE KEYS */;
INSERT INTO `member` VALUES (1,'admin','ac9689e2272427085e35b9d3e3e8bed88cb3434828b43b86fc0596cad4c6e270','관리자','010-0000-0000',NULL,'ADMIN','2026-11-17 11:28:27'),(2,'yeji','03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4','문예지','010-1111-1111',NULL,'USER','2026-11-17 11:28:27'),(13,'minji','03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4','김민지','010-2222-2222',NULL,'USER','2026-11-24 10:00:09'),(14,'junho','03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4','이준호','010-3333-3333',NULL,'USER','2026-11-24 10:00:09'),(15,'seoyeon','03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4','박서연','010-4444-4444',NULL,'USER','2026-11-24 10:00:09');
/*!40000 ALTER TABLE `member` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notice`
--

DROP TABLE IF EXISTS `notice`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notice` (
  `notice_id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(100) NOT NULL,
  `content` text,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`notice_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notice`
--

LOCK TABLES `notice` WRITE;
/*!40000 ALTER TABLE `notice` DISABLE KEYS */;
INSERT INTO `notice` VALUES (1,'Mine Cake 오픈 안내','Mine Cake 온라인 주문이 시작되었습니다.','2026-11-17 11:28:27'),(2,'크리스마스 시즌 예약 안내','12/24~25 픽업 주문은 12/20까지 받습니다.','2026-11-17 11:28:27');
/*!40000 ALTER TABLE `notice` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_item`
--

DROP TABLE IF EXISTS `order_item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_item` (
  `order_item_id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `product_id` int NOT NULL,
  `options` varchar(255) DEFAULT NULL,
  `lettering` varchar(40) DEFAULT NULL,
  `request` varchar(255) DEFAULT NULL,
  `quantity` int NOT NULL DEFAULT '1',
  `price` int NOT NULL,
  PRIMARY KEY (`order_item_id`),
  KEY `order_id` (`order_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `order_item_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE,
  CONSTRAINT `order_item_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_item`
--

LOCK TABLES `order_item` WRITE;
/*!40000 ALTER TABLE `order_item` DISABLE KEYS */;
/*!40000 ALTER TABLE `order_item` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `order_id` int NOT NULL AUTO_INCREMENT,
  `member_id` int NOT NULL,
  `total_price` int NOT NULL,
  `pickup_date` date NOT NULL,
  `pickup_time` time NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'RECEIVED',
  `ordered_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`order_id`),
  KEY `member_id` (`member_id`),
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`member_id`) REFERENCES `member` (`member_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES (1,13,32000,'2026-11-08','14:00:00','PICKED_UP','2026-11-24 10:00:09'),(2,14,21000,'2026-11-12','18:00:00','PICKED_UP','2026-11-24 10:00:09'),(3,15,31000,'2026-11-15','16:00:00','PICKED_UP','2026-11-24 10:00:09'),(4,13,33000,'2026-11-20','12:00:00','PICKED_UP','2026-11-24 10:00:09');
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product`
--

DROP TABLE IF EXISTS `product`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product` (
  `product_id` int NOT NULL AUTO_INCREMENT,
  `type` varchar(10) NOT NULL DEFAULT 'CAKE',
  `category` varchar(20) DEFAULT NULL,
  `name` varchar(50) NOT NULL,
  `price` int NOT NULL,
  `description` text,
  `image_url` varchar(255) DEFAULT NULL,
  `is_best` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=171 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product`
--

LOCK TABLES `product` WRITE;
/*!40000 ALTER TABLE `product` DISABLE KEYS */;
INSERT INTO `product` VALUES (9,'CAKE','COUPLE','Our 100 days 토끼·곰돌이 케이크',24000,'귀여운 캐릭터와 100일 기념 레터링 케이크','/images/cakes/couple_1.jpg',1,'2026-11-24 19:59:11'),(10,'CAKE','COUPLE','우리 사랑 영원히 도시락 케이크',19000,'심플한 블랙 라인 레터링 기념일 케이크','/images/cakes/couple_2.jpg',0,'2026-11-24 19:59:11'),(11,'CAKE','COUPLE','+365 하트 물결 쉐입 케이크',28000,'1주년 기념일에 어울리는 화이트 웨이브 케이크','/images/cakes/couple_3.jpg',1,'2026-11-24 19:59:11'),(12,'CAKE','COUPLE','100일 커플 일러스트 레터링 케이크',32000,'사랑스러운 커플 일러스트와 기념일 문구 케이크','/images/cakes/couple_4.jpg',0,'2026-11-24 19:59:11'),(13,'CAKE','COUPLE','하늘 구름 물결 데코 케이크',26000,'몽글몽글한 하늘빛 구름 디자인 기념일 케이크','/images/cakes/couple_5.jpg',0,'2026-11-24 19:59:11'),(14,'CAKE','COUPLE','LOVE 100 민트 하트 미니 케이크',25000,'파스텔 민트 컬러의 미니 하트 기념일 케이크','/images/cakes/couple_6.jpg',0,'2026-11-24 19:59:11'),(15,'CAKE','COUPLE','귀여운 말풍선 커플 레터링 케이크',23000,'아기자기한 말풍선 레터링이 돋보이는 케이크','/images/cakes/couple_7.jpg',0,'2026-11-24 19:59:11'),(16,'CAKE','COUPLE','It\'s our day! 달력 디데이 케이크',25000,'특별한 날짜를 표시하는 캘린더 디자인 케이크','/images/cakes/couple_8.jpg',0,'2026-11-24 19:59:11'),(17,'CAKE','COUPLE','커플 얼굴 미니 1st 기념일 케이크',27000,'귀여운 커플 얼굴 일러스트 1주년 기념 케이크','/images/cakes/couple_9.jpg',0,'2026-11-24 19:59:11'),(18,'CAKE','COUPLE','핑크 하트 365 도시락 케이크',21000,'러블리한 핑크 톤의 1주년 미니 케이크','/images/cakes/couple_10.jpg',0,'2026-11-24 19:59:11'),(19,'CAKE','COUPLE','1 year 풀캘린더 기념일 도시락 케이크',20000,'한 달 달력에 기념일을 체크한 감성 케이크','/images/cakes/couple_11.jpg',0,'2026-11-24 19:59:11'),(20,'CAKE','COUPLE','추억의 커플 포토 프린팅 케이크',35000,'추억이 담긴 커플 사진을 올린 포토 케이크','/images/cakes/couple_12.jpg',1,'2026-11-24 19:59:11'),(21,'CAKE','COUPLE','동전 500일 기념일 도시락 케이크',22000,'500일 기념을 축하하는 심플 레터링 케이크','/images/cakes/couple_13.jpg',0,'2026-11-24 19:59:11'),(22,'CAKE','FRIEND','다섯 친구 얼굴 일러스트 케이크',34000,'친구들의 특징을 살린 귀여운 얼굴 일러스트 우정 케이크','/images/cakes/friend_1.jpg',1,'2026-11-24 20:19:34'),(23,'CAKE','FRIEND','6조각 캐릭터 파티 피스 케이크',36000,'각기 다른 귀여운 동물 캐릭터가 올라간 6조각 우정 파티 케이크','/images/cakes/friend_2.jpg',1,'2026-11-24 20:19:34'),(24,'CAKE','FRIEND','우리 평생 친구 할거지? 가나디 케이크',24000,'귀여운 강아지 라인 드로잉과 우정 다짐 레터링 케이크','/images/cakes/friend_3.jpg',0,'2026-11-24 20:19:34'),(25,'CAKE','FRIEND','레인보우 파워퍼프걸 우정 케이크',33000,'화려한 무지개 크림 위에 세 친구 캐릭터를 올린 파티 케이크','/images/cakes/friend_4.jpg',0,'2026-11-24 20:19:34'),(26,'CAKE','FRIEND','3색 컬러 생일 날짜 조각 케이크',29000,'세 친구의 생일 날짜를 파스텔 3색 조각으로 나눈 우정 케이크','/images/cakes/friend_5.jpg',0,'2026-11-24 20:19:34'),(27,'CAKE','FRIEND','손잡은 네 친구 드로잉 도시락 케이크',20000,'나란히 손을 잡은 친구들 라인 드로잉 미니 도시락 케이크','/images/cakes/friend_6.jpg',0,'2026-11-24 20:19:34'),(28,'CAKE','FRIEND','만찢녀 우정 일러스트 레터링 케이크',31000,'개성 넘치는 네 친구 일러스트와 재치 있는 문구의 우정 케이크','/images/cakes/friend_7.jpg',0,'2026-11-24 20:19:34'),(29,'CAKE','FRIEND','노을 바다 네 친구 감성 일러스트 케이크',35000,'아름다운 노을 배경 속 친구들의 뒷모습을 담은 감성 일러스트 케이크','/images/cakes/friend_8.jpg',1,'2026-11-24 20:19:34'),(30,'CAKE','FRIEND','우리는 모두하나! 하트 친구들 우정 케이크',30000,'가운데 빨간 하트를 둘러싼 귀여운 친구들 일러스트 케이크','/images/cakes/friend_9.jpg',0,'2026-11-24 20:19:34'),(31,'CAKE','FRIEND','미니 케이크 위 동물 파티 케이크',32000,'화이트 시트 위에 아기자기한 병아리와 미니 케이크를 올린 파티 케이크','/images/cakes/friend_10.jpg',0,'2026-11-24 20:19:34'),(32,'CAKE','BIRTHDAY','리락쿠마 파티 도시락 케이크',21000,'파스텔 크림 위에 귀여운 곰돌이와 토끼 장식이 올라간 생일 도시락 케이크','/images/cakes/birthday_1.jpg',0,'2026-11-24 20:31:59'),(33,'CAKE','BIRTHDAY','미니 체리 생일 달력 사각 케이크',31000,'새하얀 사각 시트 위에 붉은 체리와 달력 디자인을 올린 감성 생일 케이크','/images/cakes/birthday_2.jpg',1,'2026-11-24 20:31:59'),(34,'CAKE','BIRTHDAY','블랙 시크 생일 캘린더 케이크',29000,'시크한 블랙 크림 위에 레드 하트와 달력 포인트를 더한 생일 케이크','/images/cakes/birthday_3.jpg',0,'2026-11-24 20:31:59'),(35,'CAKE','BIRTHDAY','동물의 숲 생일 파티 케이크',33000,'아기자기한 동물 캐릭터와 알록달록한 장식이 가득한 생일 축하 케이크','/images/cakes/birthday_4.jpg',0,'2026-11-24 20:31:59'),(36,'CAKE','BIRTHDAY','스폰지밥생일 축하 케이크',34000,'시원한 블루 톤의 바닷속 풍경과 산호초 데코가 돋보이는 생일 케이크','/images/cakes/birthday_5.jpg',0,'2026-11-24 20:31:59'),(37,'CAKE','BIRTHDAY','행운의 네잎클로버 생일 편지 도시락 케이크',20000,'행운을 기원하는 네잎클로버와 따뜻한 축하 편지를 담은 도시락 케이크','/images/cakes/birthday_7.jpg',0,'2026-11-24 20:31:59'),(38,'CAKE','BIRTHDAY','밤하늘 곰돌이·토끼 생일 편지 도시락 케이크',21000,'차분한 블루 톤 바탕에 곰돌이·토끼와 진심 어린 문구를 새긴 케이크','/images/cakes/birthday_8.jpg',0,'2026-11-24 20:31:59'),(39,'CAKE','BIRTHDAY','빈티지 체리 크림 Happy Birthday 케이크',35000,'클래식한 빈티지 파이핑과 생체리가 어우러진 화려한 생일 파티 케이크','/images/cakes/birthday_9.jpg',1,'2026-11-24 20:31:59'),(40,'CAKE','BIRTHDAY','이과생 전용 생일 축하 케이크',36000,'감각적인 영자신문 레이아웃과 주인공 사진을 프린팅한 특별 생일 케이크','/images/cakes/birthday_10.jpg',1,'2026-11-24 20:31:59'),(41,'CAKE','BIRTHDAY','파스텔 핑크·블루 스마일 생일 케이크',27000,'사랑스러운 파스텔 컬러 조합에 귀여운 스마일 데코를 더한 생일 케이크','/images/cakes/birthday_11.jpg',0,'2026-11-24 20:31:59'),(42,'CAKE','BIRTHDAY','하트 쉐입 리본 리락쿠마 생일 케이크',28000,'러블리한 하트 모양 시트 위에 리본 곰돌이를 올린 미니 생일 케이크','/images/cakes/birthday_12.jpg',0,'2026-11-24 20:31:59'),(43,'CAKE','BIRTHDAY','윈도우 픽셀 생일 축하 케이크',32000,'추억의 휴대용 게임기 디자인에 생일 축하 메시지를 담은 이색 케이크','/images/cakes/birthday_13.jpg',0,'2026-11-24 20:31:59'),(44,'CAKE','BIRTHDAY','계란 한 판 30살 계란판 사각 케이크',34000,'서른 살 생일을 유쾌하게 축하하는 계란 한 판 컨셉의 사각 케이크','/images/cakes/birthday_14.jpg',0,'2026-11-24 20:31:59'),(45,'CAKE','BIRTHDAY','파스텔 동물 캐릭터 3단 생일 파티 케이크',48000,'다양한 동물 캐릭터 장식이 올라간 풍성한 2단 생일 파티 케이크','/images/cakes/birthday_15.jpg',0,'2026-11-24 20:31:59'),(60,'CAKE','PARENTS','자식농사대박! 케이크',36000,'푸른 잔디 필드와 골프 피규어가 올라간 부모님 취미 맞춤형 케이크','/images/cakes/parents_1.jpg',1,'2026-11-24 21:01:01'),(61,'CAKE','PARENTS','정성 가득 황금 냄비 미역국 케이크',35000,'양은냄비 뚜껑과 따뜻한 미역국을 그대로 재현한 이색 효도 케이크','/images/cakes/parents_2.jpg',1,'2026-11-24 21:01:01'),(62,'CAKE','PARENTS','푸른 산 정상 등산 입체 케이크',38000,'등산을 좋아하시는 부모님을 위한 입체 산 모양 디자인 케이크','/images/cakes/parents_3.jpg',0,'2026-11-24 21:01:01'),(63,'CAKE','PARENTS','엄마·아빠 사랑해요 생신상 케이크',34000,'아기자기한 일러스트와 감사 문구를 9칸에 담은 정성 가득 케이크','/images/cakes/parents_4.jpg',0,'2026-11-24 21:01:01'),(64,'CAKE','PARENTS','황금 골든바 꽃장식 2단 생신 축하 케이크',48000,'화사한 옐로우 플라워와 토퍼로 품격을 높인 2단 생신 케이크','/images/cakes/parents_5.jpg',0,'2026-11-24 21:01:01'),(65,'CAKE','PARENTS','인생 역전 로또 1등 당첨 기원 케이크',32000,'부모님의 행운과 대박을 기원하는 유쾌한 로또 용지 디자인 케이크','/images/cakes/parents_6.jpg',0,'2026-11-24 21:01:01'),(66,'CAKE','PARENTS','만수무강 돈다발 3D 케이크',42000,'화려한 오만원권 지폐 부채 장식이 포인트인 특별한 용돈 케이크','/images/cakes/parents_7.jpg',1,'2026-11-24 21:01:01'),(67,'CAKE','PARENTS','종점없음! 만수무강 인생열차 케이크',33000,'든든한 백만원권 지폐와 감사 메시지를 담은 센스 만점 효도 케이크','/images/cakes/parents_8.jpg',0,'2026-11-24 21:01:01'),(68,'CAKE','PARENTS','젊음과 건강! 깃발 케이크',34000,'푸른 산길과 정상 깃발 데코로 건강을 기원하는 부모님 케이크','/images/cakes/parents_9.jpg',0,'2026-11-24 21:01:01'),(69,'CAKE','PARENTS','레드 카네이션 엄마사랑해! 일러스트 케이크',35000,'풍성한 빨간 카네이션 테두리와 따뜻한 부모님 일러스트 케이크','/images/cakes/parents_10.jpg',0,'2026-11-24 21:01:01'),(70,'CAKE','PARENTS','감사와 사랑을 담은 감사패 케이크',27000,'단아한 화환 데코와 진심 어린 감사 레터링이 돋보이는 케이크','/images/cakes/parents_11.jpg',0,'2026-11-24 21:01:01'),(71,'CAKE','CAREER','핑크 리본 강아지 취업 축하 도시락 케이크',21000,'사랑스러운 핑크 리본을 단 강아지 일러스트의 합격·취업 축하 도시락 케이크','/images/cakes/career_1.jpg',0,'2026-11-24 21:44:02'),(72,'CAKE','CAREER','네잎클로버 합격 기원 사각 도시락 케이크',22000,'행운의 네잎클로버 프레임에 합격 응원 문구를 담은 미니 사각 케이크','/images/cakes/career_2.jpg',0,'2026-11-24 21:44:02'),(73,'CAKE','CAREER','사표 투척! 회사 그만두겠소 퇴사 케이크',26000,'유쾌한 사표 아이콘과 센스 있는 퇴사 선언 레터링이 돋보이는 케이크','/images/cakes/career_3.jpg',1,'2026-11-24 21:44:02'),(74,'CAKE','CAREER','꽃길만 걸어요 퇴사 응원 도시락 케이크',20000,'아기자기한 꽃 장식과 진심 어린 응원 메시지를 담은 퇴사 기념 도시락 케이크','/images/cakes/career_4.jpg',0,'2026-11-24 21:44:02'),(75,'CAKE','CAREER','그린 시트 퇴사·새출발 응원 레터링 케이크',28000,'산뜻한 그린 컬러 시트 위에 가득 채운 정성 손글씨 새출발 축하 케이크','/images/cakes/career_5.jpg',0,'2026-11-24 21:44:02'),(76,'CAKE','CAREER','블랙 리본 가지마 아련한 퇴사 송별 케이크',27000,'시크한 블랙 리본과 재치 있는 송별 문구로 웃음을 선사하는 퇴사 케이크','/images/cakes/career_6.jpg',0,'2026-11-24 21:44:02'),(77,'CAKE','CAREER','학사모 투척! 드디어 졸업 축하 일기 케이크',33000,'학사모를 던지며 졸업을 만끽하는 귀여운 캐릭터 일기 케이크','/images/cakes/career_7.jpg',1,'2026-11-24 21:44:02'),(78,'CAKE','CAREER','하늘빛 바다 학사모 입체 졸업 축하 케이크',34000,'시원한 블루 톤 시트 위에 입체 졸업생 피규어를 올린 특별한 졸업 케이크','/images/cakes/career_8.jpg',0,'2026-11-24 21:44:02'),(79,'CAKE','CAREER','황금 독수리 경찰 공무원 최종 합격 케이크',36000,'네이비 시트 위에 웅장한 경찰 엠블럼 장식을 올린 최종 합격 축하 케이크','/images/cakes/career_9.jpg',1,'2026-11-24 21:44:02'),(80,'CAKE','CAREER','대학교 엠블럼 입학 축하 캘린더 케이크',32000,'대학 로고와 입학 날짜를 깔끔하게 담아 새내기의 시작을 축하하는 케이크','/images/cakes/career_10.jpg',0,'2026-11-24 21:44:02'),(81,'CAKE','CAREER','넥타이 사원증 첫 출근·취업 축하 케이크',35000,'사원증 사진과 넥타이 데코로 사회초년생의 첫 출발을 응원하는 케이크','/images/cakes/career_11.jpg',0,'2026-11-24 21:44:02'),(82,'CAKE','CAREER','핑크 곰돌이 합격 통지서 입학·취업 축하 케이크',29000,'귀여운 핑크 곰돌이가 합격증을 들고 있는 사랑스러운 축하 케이크','/images/cakes/career_12.jpg',0,'2026-11-24 21:44:02'),(83,'CAKE','DESIGN','파스텔 핑크 로즈 빈티지 크림 케이크',34000,'부드러운 아이보리 크림 위에 은은한 핑크 장미를 올린 로맨틱 빈티지 케이크','/images/cakes/design_1.jpg',0,'2026-11-24 21:55:40'),(84,'CAKE','DESIGN','블랙 빅리본 핑크 하트 쉐입 케이크',32000,'사랑스러운 핑크 하트 시트에 시크한 블랙 빅리본 포인트를 더한 케이크','/images/cakes/design_2.jpg',1,'2026-11-24 21:55:40'),(85,'CAKE','DESIGN','핑크 체크 화이트 리본 선물상자 케이크',36000,'화사한 핑크 체크 패턴과 화이트 리본으로 선물 상자를 재현한 디자인 케이크','/images/cakes/design_3.jpg',0,'2026-11-24 21:55:40'),(86,'CAKE','DESIGN','픽셀 도트 마인크래프트 사각 생일 케이크',33000,'게임 속 픽셀 아트 감성을 그대로 살린 레트로 사각 디자인 케이크','/images/cakes/design_4.jpg',1,'2026-11-24 21:55:40'),(87,'CAKE','DESIGN','핑크 피아노 건반 산리오 케이크',48000,'피아노 건반 데코와 귀여운 산리오 장식이 어우러진 파티 케이크','/images/cakes/design_5.jpg',0,'2026-11-24 21:55:40'),(88,'CAKE','DESIGN','고요한 연못 비단잉어·연꽃 아트 케이크',39000,'푸른 연못 위를 헤엄치는 비단잉어와 연꽃을 섬세하게 표현한 아트 케이크','/images/cakes/design_6.jpg',1,'2026-11-24 21:55:40'),(89,'CAKE','DESIGN','해그리드 HAPPEE BIRTHDAE HARRY 케이크',31000,'영화 속 감성을 그대로 재현한 핑크 크림과 초록 레터링 디자인 케이크','/images/cakes/design_7.jpg',0,'2026-11-24 21:55:40'),(90,'CAKE','DESIGN','우냐~~ 우사기 얼굴 입체 미니 케이크',27000,'쫑긋한 우사기 귀와 사랑스러운 표정이 돋보이는 입체 캐릭터 케이크','/images/cakes/design_8.jpg',0,'2026-11-24 21:55:40'),(91,'CAKE','DESIGN','핑크 피아노  하트 쉐입 케이크',31000,'트렌디한 핑크 피아노 디자인과 하트 쉐입이 어우러진 감각적인 케이크','/images/cakes/design_9.jpg',0,'2026-11-24 21:55:40'),(92,'CAKE','DESIGN','픽셀 하트 딸기 빈티지 크림 케이크',32000,'하트 시트 중앙에 아기자기한 픽셀 하트를 새긴 빈티지 디자인 케이크','/images/cakes/design_10.jpg',0,'2026-11-24 21:55:40'),(93,'CAKE','DESIGN','클래식 블랙 그랜드 오레오 피아노 입체 케이크',42000,'건반과 악보까지 정교하게 구현한 블랙 그랜드 피아노 입체 케이크','/images/cakes/design_11.jpg',0,'2026-11-24 21:55:40'),(94,'CAKE','DESIGN','고흐의 별이 빛나는 밤 유화 아트 케이크',39000,'깊은 밤하늘과 별빛의 붓터치를 크림으로 섬세하게 담아낸 명화 아트 케이크','/images/cakes/design_12.jpg',1,'2026-11-24 21:55:40'),(95,'CAKE','FLOWER','칠순 기념 숫자 70 플라워 타르트 케이크',48000,'숫자 70 모양 시트 위에 화사한 파스텔 생화를 가득 올린 기념일 케이크','/images/cakes/flower_1.jpg',1,'2026-11-24 22:04:26'),(96,'CAKE','FLOWER','알파벳 생화 가든 레터링 케이크',42000,'이니셜 A 모양 시트 한쪽을 내추럴한 생화 정원으로 꾸민 감성 케이크','/images/cakes/flower_2.jpg',0,'2026-11-24 22:04:26'),(97,'CAKE','FLOWER','블루·화이트 로즈 부케 앙금 플라워 케이크',45000,'우아한 네이비·화이트 톤의 앙금 꽃송이가 풍성하게 어우러진 부케 케이크','/images/cakes/flower_3.jpg',0,'2026-11-24 22:04:26'),(98,'CAKE','FLOWER','청초한 하늘빛 수국 한 송이 앙금 케이크',39000,'순백의 시트 위에 탐스러운 하늘색 수국 꽃다발을 표현한 앙금 케이크','/images/cakes/flower_4.jpg',1,'2026-11-24 22:04:26'),(99,'CAKE','FLOWER','터키블루 작약·수국 럭셔리 플라워 케이크',49000,'고급스러운 블루 톤의 작약과 수국 앙금 꽃이 입체적으로 피어난 케이크','/images/cakes/flower_5.jpg',0,'2026-11-24 22:04:26'),(100,'CAKE','FLOWER','알록달록 오색 생화 복주머니 케이크',44000,'다채로운 컬러의 미니 생화를 촘촘히 수놓은 화사한 복주머니 스타일 케이크','/images/cakes/flower_6.jpg',0,'2026-11-24 22:04:26'),(101,'CAKE','FLOWER','만개한 핑크·레드 미니 장미 돔 케이크',46000,'사랑스러운 핑크와 레드빛 앙금 장미가 가득 피어난 화려한 돔 케이크','/images/cakes/flower_7.jpg',1,'2026-11-24 22:04:26'),(102,'CAKE','FLOWER','코랄 피치 가든 로즈 생화 파티 케이크',43000,'따뜻한 코랄 피치 톤의 장미 생화와 그린 잎사귀가 어우러진 파티 케이크','/images/cakes/flower_8.jpg',0,'2026-11-24 22:04:26'),(103,'CAKE','FLOWER','핑크 그라데이션 로즈 페탈 하트 케이크',41000,'장미 꽃잎이 겹겹이 피어나는 듯한 핑크 그라데이션 하트 쉐입 케이크','/images/cakes/flower_9.jpg',0,'2026-11-24 22:04:26'),(104,'CAKE','FLOWER','파스텔 핑크 튤립 부케 하트 쉐입 케이크',38000,'은은한 핑크 하트 시트 위에 청순한 화이트 튤립 한 다발을 올린 케이크','/images/cakes/flower_10.jpg',0,'2026-11-24 22:04:26'),(105,'CAKE','BITE','미니 화이트 한입 케이크 & 커플 드로잉 보드',14000,'아기자기한 한입 크기 화이트 케이크와 귀여운 커플 드로잉 판 레터링 세트','/images/cakes/bite_1.jpg',0,'2026-11-24 22:15:57'),(106,'CAKE','BITE','핑크 하트 한입 케이크 & 손잡은 커플 보드',15000,'사랑스러운 핑크 하트 미니 케이크에 감성적인 커플 일러스트 보드를 더한 구성','/images/cakes/bite_2.jpg',1,'2026-11-24 22:15:57'),(107,'CAKE','BITE','블랙리본 한입 케이크 & 축하 메시지 보드',15000,'블랙리본 장식이 올라간 한입 케이크와 졸업 축하 드로잉 보드 세트','/images/cakes/bite_3.jpg',0,'2026-11-24 22:15:57'),(108,'CAKE','BITE','상큼 레몬 옐로우 오리 투피스 한입 케이크',16000,'화사한 레몬빛  컬러의 초미니 오리케이크 두 개가 나란히 놓인 귀여운 한입 세트','/images/cakes/bite_4.jpg',0,'2026-11-24 22:15:57'),(109,'CAKE','BITE','화이트·초코 짝꿍 커플 한입 케이크 세트',16000,'달콤한 화이트와 초코 한입 케이크가 나란히 어우러진 커플 기념 미니 세트','/images/cakes/bite_5.jpg',0,'2026-11-24 22:15:57'),(110,'CAKE','BITE','귀염뽀짝 시바견 얼굴 입체 한입 케이크',17000,'앙증맞은 시바견의 표정을 그대로 담아낸 입체 캐릭터 한입 케이크','/images/cakes/bite_6.jpg',1,'2026-11-24 22:15:57'),(111,'CAKE','BITE','미니 케이크 옆 회색 고양이 한입 케이크',17000,'조각 케이크 옆에 앙증맞게 앉은 고양이 피규어 스타일의 한입 케이크','/images/cakes/bite_7.jpg',0,'2026-11-24 22:15:57'),(112,'CAKE','BITE','사랑을 담은 맹구 한입 케이크',15000,'귀여운 맹구 얼굴 한입 케이크와 하트 드로잉 보드가 어우러진 미니 케이크','/images/cakes/bite_8.jpg',0,'2026-11-24 22:15:57'),(113,'CAKE','BITE','동글동글 칸쵸 생일 축하 한입 케이크',14000,'귀여운 칸쵸 생일 축하 문구 보드로 가볍게 선물하기 좋은 한입 케이크','/images/cakes/bite_9.jpg',0,'2026-11-24 22:15:57'),(114,'CAKE','BITE','멋쟁이 방울토마토 입체 한입 케이크',16000,'앙증맞은 방울토마토 모양을 그대로 재현한 상큼한 비주얼의 한입 케이크','/images/cakes/bite_10.jpg',0,'2026-11-24 22:15:57'),(115,'CAKE','BITE','사랑스러운 핑크 루피 입체 한입 케이크',17000,'인기 캐릭터 루피의 귀여운 표정을 그대로 담아낸 핑크 한입 케이크','/images/cakes/bite_11.jpg',1,'2026-11-24 22:15:57'),(116,'CAKE','SEASON_CHRISTMAS','진저브레드 과자집 입체 크리스마스 케이크',42000,'달콤한 과자집 지붕과 눈 내린 굴뚝을 정교하게 재현한 입체 크리스마스 케이크','/images/cakes/xmas_1.jpg',1,'2026-11-24 22:22:41'),(117,'CAKE','SEASON_CHRISTMAS','반짝이는 촛불 눈사람 커플 미니 케이크',27000,'옹기종기 모여 앉은 두 눈사람 위에 촛불을 밝힌 따뜻한 겨울 감성 미니 케이크','/images/cakes/xmas_2.jpg',0,'2026-11-24 22:22:41'),(118,'CAKE','SEASON_CHRISTMAS','별빛 트리를 입은 리본 키티 입체 케이크',36000,'초록빛 트리 장식과 사랑스러운 리본 키티 캐릭터가 어우러진 입체 케이크','/images/cakes/xmas_3.jpg',1,'2026-11-24 22:22:41'),(119,'CAKE','SEASON_CHRISTMAS','숲속 크리스마스 리스 빈티지 파이핑 케이크',35000,'순백의 시트 위에 푸른 전나무와 크리스마스 리스 장식을 올린 빈티지 케이크','/images/cakes/xmas_4.jpg',0,'2026-11-24 22:22:41'),(120,'CAKE','SEASON_CHRISTMAS','하늘빛 눈밭에 누운 눈사람 레터링 케이크',28000,'포근한 하늘색 크림 위 귀여운 눈사람과 성탄 축하 레터링을 담은 케이크','/images/cakes/xmas_5.jpg',0,'2026-11-24 22:22:41'),(121,'CAKE','SEASON_CHRISTMAS','산타 딸기와 미니 눈사람 숲속 파티 케이크',34000,'생딸기로 만든 꼬마 산타와 눈사람 피규어가 가득 올라간 연말 파티 케이크','/images/cakes/xmas_6.jpg',0,'2026-11-24 22:22:41'),(122,'CAKE','SEASON_CHRISTMAS','레드 벨벳 그린 트리 Merry Christmas 케이크',29000,'선명한 레드 시트 중앙에 반짝이는 초록 트리를 올린 클래식 성탄 케이크','/images/cakes/xmas_7.jpg',1,'2026-11-24 22:22:41'),(123,'CAKE','SEASON_CHRISTMAS','눈 덮인 겨울 트리 빈티지 리본 레이어 케이크',38000,'섬세한 빈티지 프릴 크림과 설원 위 미니 트리가 조화로운 겨울 한정판 케이크','/images/cakes/xmas_8.jpg',0,'2026-11-24 22:22:41'),(124,'CAKE','SEASON_TEACHER','레드 카네이션 가든 스승님 일러스트 케이크',36000,'화사한 빨간 카네이션 꽃밭 속에 스승님의 모습을 정성껏 담은 일러스트 케이크','/images/cakes/teacher_1.jpg',1,'2026-11-24 22:34:50'),(125,'CAKE','SEASON_TEACHER','선생님은 쫗겠다~ 우리같은제자가 있어서 케이크',35000,'단정한 정장 차림의 제자 그림의 스승의날 케이크','/images/cakes/teacher_2.jpg',0,'2026-11-24 22:34:50'),(126,'CAKE','SEASON_TEACHER','연핑크 카네이션 꽃다발 리본 미니 케이크',29000,'은은한 핑크빛 카네이션 꽃송이와 사랑스러운 리본 장식을 더한 미니 케이크','/images/cakes/teacher_3.jpg',0,'2026-11-24 22:34:50'),(127,'CAKE','SEASON_TEACHER','레드 카네이션 하트 링 감사 케이크',32000,'순백의 시트 위에 붉은 카네이션을 하트 모양으로 수놓은 감성 감사 케이크','/images/cakes/teacher_4.jpg',1,'2026-11-24 22:34:50'),(128,'CAKE','SEASON_TEACHER','스승의 은혜 감사합니다 레드 프릴 사각 케이크',33000,'클래식한 레드 프릴 테두리와 진심 어린 감사 레터링이 돋보이는 사각 케이크','/images/cakes/teacher_5.jpg',0,'2026-11-24 22:34:50'),(129,'CAKE','SEASON_TEACHER','초록 칠판 선생님 일러스트 & 카네이션 케이크',37000,'추억의 교실 칠판 메시지, 선생님 일러스트, 카네이션 화환을 모두 담은 케이크','/images/cakes/teacher_6.jpg',1,'2026-11-24 22:34:50'),(130,'CAKE','SEASON_TEACHER','파스텔 핑크 한 송이 카네이션 드로잉 케이크',27000,'부드러운 파스텔 핑크 바탕에 수채화 느낌의 카네이션 한 송이를 그린 케이크','/images/cakes/teacher_7.jpg',0,'2026-11-24 22:34:50'),(131,'CAKE','SEASON_TEACHER','카네이션 왕관을 쓴 리본 곰돌이 입체 케이크',34000,'붉은 카네이션 꽃을 머리에 올린 귀여운 리본 곰돌이 입체 스승의날 케이크','/images/cakes/teacher_8.jpg',0,'2026-11-24 22:34:50'),(132,'CAKE','SEASON_VALENTINE','체리 토핑 핑크·블랙 2단 미니 하트 케이크',32000,'강렬한 핑크와 블랙 하트 시트 위에 생체리를 올린 아담한 2단 발렌타인 케이크','/images/cakes/valentine_1.jpg',1,'2026-11-24 22:42:57'),(133,'CAKE','SEASON_VALENTINE','체리 아이보리 리본 핑크 하트 쉐입 케이크',34000,'부드러운 핑크 하트 시트에 아이보리 리본 크림과 체리 장식을 더한 로맨틱 케이크','/images/cakes/valentine_2.jpg',1,'2026-11-24 22:42:57'),(134,'CAKE','SEASON_VALENTINE','트윈 핑크 하트 커플 이니셜 쉐입 케이크',33000,'나란히 맞닿은 두 개의 핑크 하트 위에 커플의 마음을 담은 발렌타인 케이크','/images/cakes/valentine_3.jpg',0,'2026-11-24 22:42:57'),(135,'CAKE','SEASON_VALENTINE','진한 레드 로즈 한 다발 꽃다발 입체 케이크',42000,'풍성한 빨간 장미 꽃다발 모양을 그대로 구현해 설렘을 전하는 입체 케이크','/images/cakes/valentine_4.jpg',1,'2026-11-24 22:42:57'),(136,'CAKE','SEASON_VALENTINE','화이트 시트 레드 XO 패턴 파티 케이크',31000,'새하얀 크림 옆면에 앙증맞은 XO, 촘촘히 수놓은 감성 케이크','/images/cakes/valentine_5.jpg',0,'2026-11-24 22:42:57'),(137,'CAKE','SEASON_VALENTINE','로맨틱 핑크 프릴 레이스 2단 발렌타인 케이크',46000,'화려한 핑크빛 빈티지 프릴 파이핑으로 풍성하게 완성한 2단 파티 케이크','/images/cakes/valentine_6.jpg',0,'2026-11-24 22:42:57'),(138,'CAKE','SEASON_VALENTINE','로열 하트·스페이드 트럼프 카드 사각 커플 케이크',35000,'클래식한 트럼프 카드 디자인에 하트와 스페이드를 담은 유니크한 커플 케이크','/images/cakes/valentine_7.jpg',0,'2026-11-24 22:42:57'),(139,'CAKE','SEASON_VALENTINE','연핑크 크림 위 레드·핑크 하트 패턴 케이크',29000,'은은한 핑크 톤 바탕에 다양한 크기의 사랑스러운 하트를 채운 발렌타인 케이크','/images/cakes/valentine_8.jpg',0,'2026-11-24 22:42:57'),(140,'CAKE','SEASON_CHILDRENS','러블리 핑크 하츄핑 캐릭터 파티 케이크',34000,'아이들이 좋아하는 사랑스러운 하츄핑 캐릭터와 하트 데코가 가득한 어린이날 케이크','/images/cakes/childrens_1.jpg',1,'2026-11-24 22:51:23'),(141,'CAKE','SEASON_CHILDRENS','딸기 가득 호빵맨 마카롱 생크림 케이크',36000,'순백의 생크림 위에 귀여운 호빵맨 마카롱과 상큼한 생딸기를 올린 파티 케이크','/images/cakes/childrens_2.jpg',0,'2026-11-24 22:51:23'),(142,'CAKE','SEASON_CHILDRENS','파스텔 핑크 프릴 헬로키티 파티 케이크',33000,'화사한 핑크 프릴 파이핑 중앙에 깜찍한 헬로키티 일러스트를 담은 케이크','/images/cakes/childrens_3.jpg',0,'2026-11-24 22:51:23'),(143,'CAKE','SEASON_CHILDRENS','푸른 정글 공룡 월드 피규어 어드벤처 케이크',42000,'야자수와 다양한 공룡 피규어 장식으로 신나는 공룡 세상을 구현한 입체 케이크','/images/cakes/childrens_4.jpg',1,'2026-11-24 22:51:23'),(144,'CAKE','SEASON_CHILDRENS','알록달록 브래드이발소 2단 풍선 파티 케이크',52000,'인기 캐릭터 브래드이발소 피규어와 파스텔 풍선 장식이 풍성하게 올라간 2단 파티 케이크','/images/cakes/childrens_5.jpg',0,'2026-11-24 22:51:23'),(145,'CAKE','SEASON_CHILDRENS','시나모롤·쿠로미 산리오 캐슬 2단 파티 케이크',55000,'파스텔 성 장식과 산리오 친구들 피규어가 가득한 꿈같은 2단 어린이날 케이크','/images/cakes/childrens_6.jpg',1,'2026-11-24 22:51:23'),(146,'CAKE','SEASON_CHILDRENS','출동! 로보카 폴리·엠버·로이 구조대 파티 케이크',44000,'도로 위를 달리는 폴리·엠버·로이 구조대 피규어로 완성한 특별한 어린이 파티 케이크','/images/cakes/childrens_7.jpg',0,'2026-11-24 22:51:23'),(147,'CAKE','SEASON_CHILDRENS','피카츄와 친구들 포켓몬 2단 파티 케이크',54000,'귀여운 피카츄와 포켓몬 친구들이 풍성하게 올라간 화려한 2단 파티 케이크','/images/cakes/childrens_8.jpg',0,'2026-11-24 22:51:23'),(148,'CAKE','SEASON_HOLIDAY','보름달이 뜬 밤하늘 해피 추석 레터링 케이크',32000,'깊은 밤하늘 아래 둥근 보름달과 한가위 축하 인사를 담은 명절 케이크','/images/cakes/holiday_1.jpg',1,'2026-11-24 23:01:30'),(149,'CAKE','SEASON_HOLIDAY','복을 부르는 듬직한 황금 라이언 입체 케이크',38000,'새해와 명절의 복을 기원하는 귀여운 라이언 입체 디자인 케이크','/images/cakes/holiday_2.jpg',1,'2026-11-24 23:01:30'),(150,'CAKE','SEASON_HOLIDAY','달콤한 단호박 크림 펌킨 명절 케이크',35000,'부드러운 단호박 크림과 앙증맞은 호박 데코가 어우러진 건강한 명절 케이크','/images/cakes/holiday_3.jpg',0,'2026-11-24 23:01:30'),(151,'CAKE','SEASON_HOLIDAY','고소한 펌킨 파이 크림 케이크',36000,'달콤한 펌킨파이를 풍성하게 올린 트렌디한명절 케이크','/images/cakes/holiday_4.jpg',1,'2026-11-24 23:01:30'),(152,'CAKE','SEASON_HOLIDAY','보름달 아래 소원 성취 한가위 레터링 케이크',29000,'환한 보름달빛 바탕에 가족의 건강과 행복을 기원하는 문구를 담은 케이크','/images/cakes/holiday_5.jpg',0,'2026-11-24 23:01:30'),(153,'CAKE','SEASON_HOLIDAY','제철 무화과 가든 풍성한 추석 명절 케이크',39000,'신선한 제철 무화과와 따뜻한 명절 인사 레터링이 조화로운 프리미엄 케이크','/images/cakes/holiday_6.jpg',0,'2026-11-24 23:01:30'),(154,'CAKE','SEASON_HOLIDAY','추석 음식 가득 풍요 한가위 선물 케이크',34000,'가을 햇살을 머금은 추석음식 토핑으로 풍성한 명절 분위기를 담은 케이크','/images/cakes/holiday_7.jpg',0,'2026-11-24 23:01:30'),(155,'CAKE','SEASON_HOLIDAY','알록달록 오색 송편 한상차림 명절 케이크',35000,'알록달록한 오색 송편을 아기자기하게 올려 명절 정취를 가득 담은 케이크','/images/cakes/holiday_8.jpg',0,'2026-11-24 23:01:30'),(156,'CAKE','SEASON_NEWYEAR','골드 별빛 & 새해 2026 빈티지 크림 케이크',39000,'화사한 아이보리 크림 위에 골드 별 장식과 새해 숫자 레터링을 올린 연말 파티 케이크','/images/cakes/newyear_1.jpg',1,'2026-11-24 23:13:00'),(157,'CAKE','SEASON_NEWYEAR','밤하늘 화려한 불꽃놀이 연말 카운트다운 케이크',37000,'칠흑 같은 밤하늘 시트 위에 형형색색 불꽃놀이를 섬세하게 수놓은 연말 기념 케이크','/images/cakes/newyear_2.jpg',1,'2026-11-24 23:13:00'),(158,'CAKE','SEASON_NEWYEAR','자정 카운트다운 로마 숫자 시계 새해 케이크',38000,'12시를 가리키는 클래식 시계 디자인과 레드 베리 파이핑이 어우러진 새해 축하 케이크','/images/cakes/newyear_3.jpg',0,'2026-11-24 23:13:00'),(159,'CAKE','SEASON_NEWYEAR','버건디 샴페인 골드 버블 Happy New Year 케이크',43000,'고급스러운 버건디 시트 위에 터지는 골드 샴페인 버블을 표현한 럭셔리 파티 케이크','/images/cakes/newyear_4.jpg',1,'2026-11-24 23:13:00'),(160,'CAKE','SEASON_NEWYEAR','초콜릿 12시 자정 벨 & 시계바늘 모던 케이크',36000,'깔끔한 화이트 시트 위에 초콜릿 시계 프레임과 황금빛 종 장식을 더한 감성 케이크','/images/cakes/newyear_5.jpg',0,'2026-11-24 23:13:00'),(161,'CAKE','SEASON_NEWYEAR','순백의 설원 눈덩이 굴리는 꼬마 눈사람 케이크',33000,'새하얀 눈밭 위에서 큰 눈덩이를 굴리는 앙증맞은 눈사람 피규어 겨울 감성 케이크','/images/cakes/newyear_6.jpg',0,'2026-11-24 23:13:00'),(162,'CAKE','SEASON_NEWYEAR','핑크 프릴 리본 별빛 트리 입체 홀리데이 케이크',41000,'사랑스러운 연핑크 크림 프릴을 겹겹이 쌓아 올린 로맨틱 홀리데이 트리 입체 케이크','/images/cakes/newyear_7.jpg',0,'2026-11-24 23:13:00'),(163,'CAKE','SEASON_NEWYEAR','레드 벨벳 2026 골든벨 리본 미니 케이크',28000,'선명한 레드 새해 숫자와 앙증맞은 빨간 리본·황금 종 장식이 포인트인 미니 케이크','/images/cakes/newyear_8.jpg',0,'2026-11-24 23:13:00'),(164,'ADDON',NULL,'귀염뽀짝 화이트 토끼 캐릭터 입체 초',2500,'케이크 위에 꽂기만 해도 귀여움이 배가 되는 입체 토끼 디자인 파티 초','/images/addons/addon_1.jpg',1,'2026-11-24 23:19:59'),(165,'ADDON',NULL,'로즈골드 핑크 라인 숫자초 (0~9)',1500,'은은한 핑크빛 테두리로 기념일과 생일 케이크에 감성을 더하는 슬림 숫자초','/images/addons/addon_2.jpg',1,'2026-11-24 23:19:59'),(166,'ADDON',NULL,'알록달록 파스텔 레인보우 숫자초 (0~9)',1500,'화사한 무지개 컬러로 생일 파티 분위기를 한층 밝게 살려주는 도톰한 숫자초','/images/addons/addon_3.jpg',0,'2026-11-24 23:19:59'),(167,'ADDON',NULL,'프릴·글리터 파티 고깔모자 세트',3500,'사랑스러운 프릴 장식과 반짝이는 글리터로 인증샷을 완성하는 파티 고깔모자','/images/addons/addon_4.jpg',0,'2026-11-24 23:19:59'),(168,'ADDON',NULL,'레인보우 리본 태슬 생일 파티 뱃지',4000,'오늘의 주인공을 돋보이게 해주는 알록달록 리본 태슬 로제트 브로치','/images/addons/addon_5.jpg',0,'2026-11-24 23:19:59'),(169,'ADDON',NULL,'로즈핑크 호일 미니 숫자 풍선 세트 (0~9)',3000,'은은한 광택의 로즈핑크 컬러로 기념일 숫자를 연출할 수 있는 파티 풍선','/images/addons/addon_6.jpg',1,'2026-11-24 23:19:59'),(170,'ADDON',NULL,'Happy Birthday 가랜드 & 별빛 파티 데코 스티커',2500,'벽면과 케이크 주변을 아기자기하게 꾸밀 수 있는 생일 축하 레터링 데코 세트','/images/addons/addon_7.jpg',0,'2026-11-24 23:19:59');
/*!40000 ALTER TABLE `product` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_image`
--

DROP TABLE IF EXISTS `product_image`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_image` (
  `image_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `view_type` varchar(10) NOT NULL DEFAULT 'MAIN',
  `image_url` varchar(255) NOT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`image_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `product_image_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_image`
--

LOCK TABLES `product_image` WRITE;
/*!40000 ALTER TABLE `product_image` DISABLE KEYS */;
INSERT INTO `product_image` VALUES (1,1,'MAIN','/images/cakes/best1.jpg',1),(2,1,'SIDE','/images/cakes/1_side.jpg',2),(3,1,'TOP','/images/cakes/1_top.jpg',3),(4,2,'MAIN','/images/cakes/best2.jpg',1),(5,2,'SIDE','/images/cakes/2_side.jpg',2),(6,2,'TOP','/images/cakes/2_top.jpg',3),(7,3,'MAIN','/images/cakes/best3.jpg',1),(8,3,'SIDE','/images/cakes/3_side.jpg',2),(9,3,'TOP','/images/cakes/3_top.jpg',3),(10,4,'MAIN','/images/cakes/lunchbox1.jpg',1),(11,4,'SIDE','/images/cakes/4_side.jpg',2),(12,4,'TOP','/images/cakes/4_top.jpg',3),(13,5,'MAIN','/images/cakes/flower1.jpg',1),(14,5,'SIDE','/images/cakes/5_side.jpg',2),(15,5,'TOP','/images/cakes/5_top.jpg',3),(16,1,'MAIN','/images/cakes/best1.jpg',1),(17,1,'SIDE','/images/cakes/1_side.jpg',2),(18,1,'TOP','/images/cakes/1_top.jpg',3),(19,2,'MAIN','/images/cakes/best2.jpg',1),(20,2,'SIDE','/images/cakes/2_side.jpg',2),(21,2,'TOP','/images/cakes/2_top.jpg',3),(22,3,'MAIN','/images/cakes/best3.jpg',1),(23,3,'SIDE','/images/cakes/3_side.jpg',2),(24,3,'TOP','/images/cakes/3_top.jpg',3),(25,4,'MAIN','/images/cakes/lunchbox1.jpg',1),(26,4,'SIDE','/images/cakes/4_side.jpg',2),(27,4,'TOP','/images/cakes/4_top.jpg',3),(28,5,'MAIN','/images/cakes/flower1.jpg',1),(29,5,'SIDE','/images/cakes/5_side.jpg',2),(30,5,'TOP','/images/cakes/5_top.jpg',3);
/*!40000 ALTER TABLE `product_image` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_info`
--

DROP TABLE IF EXISTS `product_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_info` (
  `product_id` int NOT NULL,
  `ingredients` text,
  `allergens` varchar(100) DEFAULT NULL,
  `serving_basis` varchar(50) DEFAULT NULL,
  `kcal` int DEFAULT NULL,
  `sugar_g` decimal(5,1) DEFAULT NULL,
  `protein_g` decimal(5,1) DEFAULT NULL,
  `fat_g` decimal(5,1) DEFAULT NULL,
  `sat_fat_g` decimal(5,1) DEFAULT NULL,
  `sodium_mg` int DEFAULT NULL,
  `storage` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`product_id`),
  CONSTRAINT `product_info_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_info`
--

LOCK TABLES `product_info` WRITE;
/*!40000 ALTER TABLE `product_info` DISABLE KEYS */;
INSERT INTO `product_info` VALUES (1,'동물성 생크림|국산 1등급 원유 100%\n밀가루|국산 우리밀\n계란|국산 무항생제 동물복지란\n무염버터|프랑스산\n설탕|국산 비정제 원당\n바닐라빈|마다가스카르산\n캐릭터 장식|수제 앙금·천연 색소','우유, 계란, 밀','100g당',320,24.0,5.1,20.5,12.8,110,'냉장(0~5℃) 보관, 픽업 당일 드시는 걸 권장해요'),(2,'동물성 생크림|국산 1등급 원유 100%\n밀가루|국산 우리밀\n계란|국산 무항생제 동물복지란\n무염버터|프랑스산\n설탕|국산 비정제 원당\n레터링 크림|버터크림·천연 색소','우유, 계란, 밀','100g당',305,22.5,4.9,19.2,12.0,105,'냉장(0~5℃) 보관, 픽업 당일 드시는 걸 권장해요'),(3,'동물성 생크림|국산 1등급 원유 100%\n다크 초콜릿|벨기에산 카카오 54%\n코코아 파우더|네덜란드산\n밀가루|국산 우리밀\n계란|국산 무항생제 동물복지란\n딸기|국산 설향','우유, 계란, 밀, 대두','100g당',365,27.8,5.6,23.4,14.6,95,'냉장(0~5℃) 보관, 생딸기가 들어가 당일 섭취를 권장해요'),(4,'동물성 생크림|국산 1등급 원유 100%\n밀가루|국산 우리밀\n계란|국산 무항생제 동물복지란\n무염버터|프랑스산\n설탕|국산 비정제 원당','우유, 계란, 밀','100g당',298,21.6,4.8,18.7,11.6,100,'냉장(0~5℃) 보관, 픽업 당일 드시는 걸 권장해요'),(5,'앙금|국산 백앙금(흰강낭콩)\n쌀가루|국산 멥쌀\n동물성 생크림|국산 1등급 원유 100%\n설탕|국산 비정제 원당\n꽃 색소|천연 색소(비트·치자·단호박)','우유','100g당',270,30.2,4.2,9.8,6.1,60,'냉장(0~5℃) 보관, 앙금 꽃은 상온에 오래 두면 녹아요');
/*!40000 ALTER TABLE `product_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_option`
--

DROP TABLE IF EXISTS `product_option`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_option` (
  `option_id` int NOT NULL AUTO_INCREMENT,
  `option_type` varchar(20) NOT NULL,
  `name` varchar(30) NOT NULL,
  `extra_price` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`option_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_option`
--

LOCK TABLES `product_option` WRITE;
/*!40000 ALTER TABLE `product_option` DISABLE KEYS */;
INSERT INTO `product_option` VALUES (1,'SIZE','도시락 (1~2인)',0),(2,'SIZE','1호 (3~4인)',10000),(3,'SIZE','2호 (5~6인)',20000),(4,'FLAVOR','바닐라',0),(5,'FLAVOR','초코',2000),(6,'FLAVOR','얼그레이',2000),(7,'CREAM_COLOR','화이트',0),(8,'CREAM_COLOR','파스텔 핑크',0),(9,'CREAM_COLOR','파스텔 민트',0),(10,'DECO','구슬 테두리',0),(11,'DECO','조개 테두리',1000);
/*!40000 ALTER TABLE `product_option` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `review`
--

DROP TABLE IF EXISTS `review`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `review` (
  `review_id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `member_id` int NOT NULL,
  `product_id` int NOT NULL,
  `rating` tinyint NOT NULL,
  `content` text,
  `image_url` varchar(255) DEFAULT NULL,
  `is_hidden` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`review_id`),
  KEY `order_id` (`order_id`),
  KEY `member_id` (`member_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `review_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`),
  CONSTRAINT `review_ibfk_2` FOREIGN KEY (`member_id`) REFERENCES `member` (`member_id`),
  CONSTRAINT `review_ibfk_3` FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`),
  CONSTRAINT `review_chk_1` CHECK ((`rating` between 1 and 5))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `review`
--

LOCK TABLES `review` WRITE;
/*!40000 ALTER TABLE `review` DISABLE KEYS */;
/*!40000 ALTER TABLE `review` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-25  0:05:12

USE minecake;

INSERT IGNORE INTO product (product_id, type, category, name, price, description, image_url, is_best) VALUES
(171, 'ADDON', NULL, '파티 초 & 미니 캔들 모음 세트', 2500, '케이크 위에 꽂아 생일이나 기념일 분위기를 살리는 컬러 초와 소품 세트입니다.', '/images/addons/addon_8.jpg', 0),
(172, 'ADDON', NULL, '블랙 HBD 호일 풍선 & 리본 가랜드', 3500, '파티 벽면이나 테이블 연출에 어울리는 블랙 HBD 풍선과 리본 장식 세트입니다.', '/images/addons/addon_9.jpg', 0),
(173, 'ADDON', NULL, '네이비 골드 HAPPY BIRTHDAY 가랜드', 2500, '깔끔한 네이비와 골드 톤으로 생일 파티 분위기를 연출하는 배너 가랜드입니다.', '/images/addons/addon_10.jpg', 0),
(174, 'ADDON', NULL, '귀여운 고양이 HAPPY BIRTHDAY 가랜드', 3000, '알록달록한 고양이 일러스트가 들어간 생일 파티용 가랜드입니다.', '/images/addons/addon_11.jpg', 0),
(175, 'ADDON', NULL, '파스텔 별 스티커 & 메시지 봉투 세트', 2000, '케이크와 함께 선물할 때 마음을 전하기 좋은 봉투와 스티커 세트입니다.', '/images/addons/addon_12.jpg', 0),
(176, 'ADDON', NULL, '파티 포토부스 프레임 & 소품 세트', 4000, '기념일 사진 촬영에 활용할 수 있는 프레임과 핸드 소품 세트입니다.', '/images/addons/addon_13.jpg', 0),
(177, 'ADDON', NULL, '핑크 보석 실버 파티 왕관', 3500, '생일이나 브라이덜 샤워에서 포인트로 쓰기 좋은 실버 티아라 왕관입니다.', '/images/addons/addon_14.jpg', 0);