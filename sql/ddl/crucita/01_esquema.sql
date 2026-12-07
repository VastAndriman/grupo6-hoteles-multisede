-- MySQL dump 10.13  Distrib 8.4.13, for Linux (x86_64)
--
-- Host: localhost    Database: hotel_crucita
-- ------------------------------------------------------
-- Server version	8.4.13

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
-- Table structure for table `habitaciones`
--

DROP TABLE IF EXISTS `habitaciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `habitaciones` (
  `habitacion_id` int NOT NULL,
  `hotel_id` smallint NOT NULL DEFAULT '2',
  `tipo` varchar(50) NOT NULL,
  `tarifa_noche` decimal(10,2) NOT NULL,
  `activa` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`habitacion_id`),
  CONSTRAINT `ck_habitaciones_hotel_crucita` CHECK ((`hotel_id` = 2)),
  CONSTRAINT `habitaciones_chk_1` CHECK (((`hotel_id` = 2) and (`tarifa_noche` >= 0)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `hoteles`
--

DROP TABLE IF EXISTS `hoteles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `hoteles` (
  `hotel_id` smallint NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `ciudad` varchar(80) NOT NULL,
  PRIMARY KEY (`hotel_id`),
  CONSTRAINT `hoteles_chk_1` CHECK ((`hotel_id` = 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `reservas`
--

DROP TABLE IF EXISTS `reservas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reservas` (
  `reserva_id` int NOT NULL AUTO_INCREMENT,
  `hotel_id` smallint NOT NULL DEFAULT '2',
  `habitacion_id` int NOT NULL,
  `huesped_nombre` varchar(120) NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date NOT NULL,
  `estado` varchar(15) NOT NULL DEFAULT 'CONFIRMADA',
  PRIMARY KEY (`reserva_id`),
  KEY `habitacion_id` (`habitacion_id`),
  CONSTRAINT `reservas_ibfk_1` FOREIGN KEY (`habitacion_id`) REFERENCES `habitaciones` (`habitacion_id`),
  CONSTRAINT `ck_reservas_hotel_crucita` CHECK ((`hotel_id` = 2)),
  CONSTRAINT `reservas_chk_1` CHECK ((`hotel_id` = 2)),
  CONSTRAINT `reservas_chk_2` CHECK ((`fecha_fin` > `fecha_inicio`)),
  CONSTRAINT `reservas_chk_3` CHECK ((`estado` in (_utf8mb4'CONFIRMADA',_utf8mb4'CANCELADA')))
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `socios_vip`
--

DROP TABLE IF EXISTS `socios_vip`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `socios_vip` (
  `socio_id` int NOT NULL,
  `nombre` varchar(120) NOT NULL,
  `nivel` varchar(30) NOT NULL,
  `descuento_pct` decimal(5,2) NOT NULL,
  PRIMARY KEY (`socio_id`),
  CONSTRAINT `socios_vip_chk_1` CHECK ((`descuento_pct` between 0 and 100))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `v_habitaciones_crucita`
--

DROP TABLE IF EXISTS `v_habitaciones_crucita`;
/*!50001 DROP VIEW IF EXISTS `v_habitaciones_crucita`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_habitaciones_crucita` AS SELECT
 1 AS `habitacion_id`,
 1 AS `hotel_id`,
 1 AS `tipo`,
 1 AS `tarifa_noche`,
 1 AS `activa`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_reservas_crucita`
--

DROP TABLE IF EXISTS `v_reservas_crucita`;
/*!50001 DROP VIEW IF EXISTS `v_reservas_crucita`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_reservas_crucita` AS SELECT
 1 AS `reserva_id`,
 1 AS `hotel_id`,
 1 AS `habitacion_id`,
 1 AS `huesped_nombre`,
 1 AS `fecha_inicio`,
 1 AS `fecha_fin`,
 1 AS `estado`*/;
SET character_set_client = @saved_cs_client;

--
-- Final view structure for view `v_habitaciones_crucita`
--

/*!50001 DROP VIEW IF EXISTS `v_habitaciones_crucita`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = latin1 */;
/*!50001 SET character_set_results     = latin1 */;
/*!50001 SET collation_connection      = latin1_swedish_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_habitaciones_crucita` AS select `habitaciones`.`habitacion_id` AS `habitacion_id`,`habitaciones`.`hotel_id` AS `hotel_id`,`habitaciones`.`tipo` AS `tipo`,`habitaciones`.`tarifa_noche` AS `tarifa_noche`,`habitaciones`.`activa` AS `activa` from `habitaciones` where (`habitaciones`.`hotel_id` = 2) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_reservas_crucita`
--

/*!50001 DROP VIEW IF EXISTS `v_reservas_crucita`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = latin1 */;
/*!50001 SET character_set_results     = latin1 */;
/*!50001 SET collation_connection      = latin1_swedish_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_reservas_crucita` AS select `reservas`.`reserva_id` AS `reserva_id`,`reservas`.`hotel_id` AS `hotel_id`,`reservas`.`habitacion_id` AS `habitacion_id`,`reservas`.`huesped_nombre` AS `huesped_nombre`,`reservas`.`fecha_inicio` AS `fecha_inicio`,`reservas`.`fecha_fin` AS `fecha_fin`,`reservas`.`estado` AS `estado` from `reservas` where (`reservas`.`hotel_id` = 2) */;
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

-- Dump completed on 2026-12-05 21:39:06
