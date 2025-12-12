-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 12, 2025 at 03:21 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.3.28

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `taller_motos`
--

-- --------------------------------------------------------

--
-- Table structure for table `administradores`
--

CREATE TABLE `administradores` (
  `id_documento` bigint(11) NOT NULL,
  `nombre` text NOT NULL,
  `email` varchar(150) NOT NULL,
  `telefono` bigint(11) NOT NULL,
  `password` varchar(500) NOT NULL,
  `token_password` varchar(255) DEFAULT NULL,
  `token_expiracion` datetime DEFAULT NULL,
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `administradores`
--

INSERT INTO `administradores` (`id_documento`, `nombre`, `email`, `telefono`, `password`, `token_password`, `token_expiracion`, `fecha_creacion`) VALUES
(123456789, 'Instructor Cesar', 'esquivel7809@gmail.com', 1234567890, '$2y$10$SwPuz7ToFjIeErRIFLKEKOJ633KN.YK7sslZN7yHavd1giWIYai7C', NULL, NULL, '2025-07-26 20:48:03'),
(987654321, 'Josman', 'josman@gmail.com', 3200000000, '$2y$10$Alvvxku0XcqLTv.BcjoqMuzy4.BrDJtC2JBpyfBsG0Os.A/g/xCYO', NULL, NULL, '2025-10-07 20:13:23');

--
-- Triggers `administradores`
--
DELIMITER $$
CREATE TRIGGER `delete_administradores` AFTER DELETE ON `administradores` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Administradores', 'ELIMINACIÓN', CONCAT('Se eliminó al administrador: ', OLD.nombre, ' (Doc: ', OLD.id_documento, ')'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_administradores` AFTER INSERT ON `administradores` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Administradores', 'NUEVO REGISTRO', CONCAT('Se agregó al administrador: ', NEW.nombre, ' (Doc: ', NEW.id_documento, ')'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_administradores` AFTER UPDATE ON `administradores` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Administradores', 'ACTUALIZACIÓN', CONCAT('Se actualizó al administrador: ', OLD.nombre, ' (Doc: ', OLD.id_documento, ')'), @current_admin_id);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `auditoria`
--

CREATE TABLE `auditoria` (
  `id_auditoria` int(11) NOT NULL,
  `tabla_afectada` varchar(50) NOT NULL,
  `accion_realizada` varchar(50) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `fecha_hora` timestamp NOT NULL DEFAULT current_timestamp(),
  `id_admin` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `auditoria`
--

INSERT INTO `auditoria` (`id_auditoria`, `tabla_afectada`, `accion_realizada`, `descripcion`, `fecha_hora`, `id_admin`) VALUES
(65, 'Mantenimientos', 'ELIMINACIÓN', 'Se eliminó el mantenimiento (ID: 1) de la moto con placa: GZM57D. Valor total registrado: 150000.', '2025-07-28 15:55:10', NULL),
(66, 'Mantenimientos', 'ELIMINACIÓN', 'Se eliminó el mantenimiento (ID: 2) de la moto con placa: GZM57D. Valor total registrado: 120000.', '2025-07-28 15:55:10', NULL),
(67, 'Mantenimientos', 'ELIMINACIÓN', 'Se eliminó el mantenimiento (ID: 3) de la moto con placa: GZM59D. Valor total registrado: 960000.', '2025-07-28 15:55:10', NULL),
(68, 'Mantenimientos', 'ELIMINACIÓN', 'Se eliminó el mantenimiento (ID: 4) de la moto con placa: GZM57D. Valor total registrado: 90000.', '2025-07-28 15:55:10', NULL),
(69, 'Mantenimientos', 'ELIMINACIÓN', 'Se eliminó el mantenimiento (ID: 5) de la moto con placa: GZM59D. Valor total registrado: 1200000.', '2025-07-28 15:55:10', NULL),
(70, 'Motos', 'ELIMINACIÓN', 'Se eliminó la moto con placa: GZM57D', '2025-07-28 15:55:28', NULL),
(71, 'Motos', 'ELIMINACIÓN', 'Se eliminó la moto con placa: GZM59D', '2025-07-28 15:55:28', NULL),
(72, 'Referencias', 'ELIMINACIÓN', 'Se eliminó la referencia: \"Fz150\" (ID: 1)', '2025-07-28 15:55:36', NULL),
(73, 'Clientes', 'NUEVO REGISTRO', 'Se agregó al cliente: Diana Sofia Perdomo (Doc: 40326150)', '2025-07-28 15:56:31', '123456789'),
(74, 'Cilindrajes', 'ACTUALIZACIÓN', 'Se actualizó el cilindraje (ID: 1) de 1200cc a 200cc', '2025-07-28 15:58:55', '123456789'),
(75, 'Cilindrajes', 'NUEVO REGISTRO', 'Se agregó el cilindraje: 500cc', '2025-07-28 15:59:03', '123456789'),
(76, 'Referencias', 'NUEVO REGISTRO', 'Se agregó la referencia: \"Leads\"', '2025-07-28 15:59:25', '123456789'),
(77, 'Colores', 'NUEVO REGISTRO', 'Se agregó el color: \"Negro\"', '2025-07-28 15:59:37', '123456789'),
(78, 'Cilindrajes', 'NUEVO REGISTRO', 'Se agregó el cilindraje: 90cc', '2025-07-28 16:00:04', '123456789'),
(79, 'Motos', 'NUEVO REGISTRO', 'Se registró la moto con placa: HBB42E', '2025-07-28 16:00:23', '123456789'),
(80, 'Tipos de Trabajo', 'ACTUALIZACIÓN', 'Se actualizó el trabajo (ID: 1) de \"Cambio de aceite\" a \"Cambio de aceite\"', '2025-07-28 16:05:15', '123456789'),
(81, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 6) para la moto con placa: HBB42E), con un valor de: 30000', '2025-07-28 16:06:51', '123456789'),
(82, 'Administradores', 'ACTUALIZACIÓN', 'Se actualizó al administrador: Instructor Cesar (Doc: 123456789)', '2025-10-03 16:23:55', NULL),
(83, 'Administradores', 'ACTUALIZACIÓN', 'Se actualizó al administrador: Instructor Cesar (Doc: 123456789)', '2025-10-03 16:24:01', NULL),
(84, 'Administradores', 'ACTUALIZACIÓN', 'Se actualizó al administrador: Instructor Cesar (Doc: 123456789)', '2025-10-03 16:25:26', NULL),
(85, 'Clientes', 'ELIMINACIÓN', 'Se eliminó al cliente: Diana Sofia Perdomo (Doc: 40326150)', '2025-10-03 16:26:22', '123456789'),
(86, 'Clientes', 'ELIMINACIÓN', 'Se eliminó al cliente: Taira Sofia Rubio (Doc: 1109385178)', '2025-10-03 16:26:27', '123456789'),
(87, 'Administradores', 'ELIMINACIÓN', 'Se eliminó al administrador: Adrian Camargo (Doc: 1104941185)', '2025-10-03 16:26:38', NULL),
(88, 'Administradores', 'ELIMINACIÓN', 'Se eliminó al administrador: Adrian Camargo Rodrigu (Doc: 1104941188)', '2025-10-03 16:26:40', NULL),
(89, 'Administradores', 'ACTUALIZACIÓN', 'Se actualizó al administrador: Instructor Cesar (Doc: 123456789)', '2025-10-03 16:28:02', NULL),
(90, 'Administradores', 'NUEVO REGISTRO', 'Se agregó al administrador: Josman  (Doc: 987654321)', '2025-10-03 16:30:23', '123456789'),
(91, 'Administradores', 'ELIMINACIÓN', 'Se eliminó al administrador: Josman  (Doc: 987654321)', '2025-10-07 20:12:55', '123456789'),
(92, 'Administradores', 'NUEVO REGISTRO', 'Se agregó al administrador: Josman (Doc: 987654321)', '2025-10-07 20:13:23', '123456789'),
(93, 'Administradores', 'ACTUALIZACIÓN', 'Se actualizó al administrador: Instructor Cesar (Doc: 123456789)', '2025-11-26 17:42:22', NULL),
(94, 'Administradores', 'ACTUALIZACIÓN', 'Se actualizó al administrador: Instructor Cesar (Doc: 123456789)', '2025-11-26 17:42:46', NULL),
(95, 'Clientes', 'NUEVO REGISTRO', 'Se agregó al cliente: cesar (Doc: 93444444)', '2025-11-26 17:47:00', '123456789'),
(96, 'Motos', 'NUEVO REGISTRO', 'Se registró la moto con placa: HBB42E', '2025-11-26 17:47:22', '123456789'),
(97, 'Productos', 'NUEVO REGISTRO', 'Producto: Aceite 200ml (EAN: 7701234123456, ID: 1)', '2025-11-28 18:35:03', NULL),
(98, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 7) para la moto con placa: HBB42E), con un valor de: 30000', '2025-11-28 18:36:08', '123456789'),
(99, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 8) para la moto con placa: HBB42E), con un valor de: 30000', '2025-11-28 19:00:35', '123456789'),
(100, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 9) para la moto con placa: HBB42E), con un valor de: 30000', '2025-11-28 19:36:31', '123456789'),
(101, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 10) para la moto con placa: HBB42E), con un valor de: 31500', '2025-11-28 20:42:14', '123456789'),
(102, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 11) para la moto con placa: HBB42E), con un valor de: 31500', '2025-11-28 21:25:19', '123456789'),
(103, 'Mantenimientos', 'ELIMINACIÓN', 'Se eliminó el mantenimiento (ID: 11) de la moto con placa: HBB42E. Valor total registrado: 31500.', '2025-12-01 18:19:43', '123456789'),
(104, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 12) para la moto con placa: HBB42E), con un valor de: 31500', '2025-12-01 18:25:02', '123456789'),
(105, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 13) para la moto con placa: HBB42E), con un valor de: 30000', '2025-12-01 18:28:49', '123456789'),
(106, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 14) para la moto con placa: HBB42E), con un valor de: 31500', '2025-12-01 18:30:14', '123456789'),
(107, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 15) para la moto con placa: HBB42E), con un valor de: 31500', '2025-12-01 18:34:03', '123456789'),
(114, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 22) para la moto con placa: HBB42E), con un valor de: 31500', '2025-12-01 19:11:51', '123456789'),
(115, 'Ventas', 'NUEVO REGISTRO', 'Venta registrada (ID: 7, codigo: V-20251201201151-2d3b9)', '2025-12-01 19:11:51', '123456789'),
(116, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-01 19:11:51', '123456789'),
(117, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 23) para la moto con placa: HBB42E), con un valor de: 31500', '2025-12-01 19:11:51', '123456789'),
(118, 'Ventas', 'NUEVO REGISTRO', 'Venta registrada (ID: 8, codigo: V-20251201201151-2f71f)', '2025-12-01 19:11:51', '123456789'),
(119, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-01 19:11:51', '123456789'),
(120, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 24) para la moto con placa: HBB42E), con un valor de: 31500', '2025-12-01 19:18:13', '123456789'),
(121, 'Ventas', 'NUEVO REGISTRO', 'Venta registrada (ID: 9, codigo: V-20251201201813-c178d)', '2025-12-01 19:18:13', '123456789'),
(122, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-01 19:18:13', '123456789'),
(123, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 25) para la moto con placa: HBB42E), con un valor de: 31500', '2025-12-01 19:18:13', '123456789'),
(124, 'Ventas', 'NUEVO REGISTRO', 'Venta registrada (ID: 10, codigo: V-20251201201813-c53f6)', '2025-12-01 19:18:13', '123456789'),
(125, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-01 19:18:13', '123456789'),
(126, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 26) para la moto con placa: HBB42E), con un valor de: 31500', '2025-12-01 19:27:37', '123456789'),
(127, 'Ventas', 'NUEVO REGISTRO', 'Venta registrada (ID: 11, codigo: V-20251201202737-22e59)', '2025-12-01 19:27:37', '123456789'),
(128, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-01 19:27:37', '123456789'),
(129, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 27) para la moto con placa: HBB42E), con un valor de: 31500', '2025-12-01 19:27:37', '123456789'),
(130, 'Ventas', 'NUEVO REGISTRO', 'Venta registrada (ID: 12, codigo: V-20251201202737-25075)', '2025-12-01 19:27:37', '123456789'),
(131, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-01 19:27:37', '123456789'),
(132, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 28) para la moto con placa: HBB42E), con un valor de: 30000', '2025-12-01 19:28:49', '123456789'),
(133, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 29) para la moto con placa: HBB42E), con un valor de: 30000', '2025-12-01 19:28:49', '123456789'),
(134, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 30) para la moto con placa: HBB42E), con un valor de: 31500', '2025-12-01 19:32:02', '123456789'),
(135, 'Ventas', 'NUEVO REGISTRO', 'Venta registrada (ID: 13, codigo: V-20251201203202-60ead)', '2025-12-01 19:32:02', '123456789'),
(136, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-01 19:32:02', '123456789'),
(137, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 31) para la moto con placa: HBB42E), con un valor de: 31500', '2025-12-01 19:32:02', '123456789'),
(138, 'Ventas', 'NUEVO REGISTRO', 'Venta registrada (ID: 14, codigo: V-20251201203202-630c2)', '2025-12-01 19:32:02', '123456789'),
(139, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-01 19:32:02', '123456789'),
(140, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 32) para la moto con placa: HBB42E), con un valor de: 30000', '2025-12-01 19:39:14', '123456789'),
(141, 'Ventas', 'NUEVO REGISTRO', 'Venta registrada (ID: 15, codigo: V-20251201203914-2cc0f)', '2025-12-01 19:39:14', '123456789'),
(142, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-01 19:39:14', '123456789'),
(143, 'Ventas', 'NUEVO REGISTRO', 'Venta registrada (ID: 16, codigo: V-20251202194839-281ea)', '2025-12-02 18:48:39', '123456789'),
(144, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-02 18:48:39', '123456789'),
(145, 'Mantenimientos', 'ELIMINACIÓN', 'Se eliminó el mantenimiento (ID: 8) de la moto con placa: HBB42E. Valor total registrado: 30000.', '2025-12-02 19:39:38', '123456789'),
(146, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-02 19:40:15', '123456789'),
(147, 'Ventas', 'ELIMINACI?N', 'Venta eliminada (ID: 16, codigo: V-20251202194839-281ea)', '2025-12-02 19:40:15', '123456789'),
(148, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-02 19:44:51', '123456789'),
(149, 'Ventas', 'ELIMINACI?N', 'Venta eliminada (ID: 15, codigo: V-20251201203914-2cc0f)', '2025-12-02 19:44:51', '123456789'),
(150, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-02 19:44:58', '123456789'),
(151, 'Ventas', 'ELIMINACI?N', 'Venta eliminada (ID: 13, codigo: V-20251201203202-60ead)', '2025-12-02 19:44:58', '123456789'),
(152, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-02 19:54:07', '123456789'),
(153, 'Ventas', 'ELIMINACI?N', 'Venta eliminada (ID: 14, codigo: V-20251201203202-630c2)', '2025-12-02 19:54:07', '123456789'),
(154, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-10 16:09:09', NULL),
(155, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-10 16:38:22', NULL),
(156, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 200ml', '2025-12-10 16:49:07', NULL),
(157, 'Productos', 'ACTUALIZACI?N', 'Producto actualizado (ID: 1): Aceite 200ml -> Aceite 400ml', '2025-12-10 16:49:15', NULL),
(158, 'Productos', 'NUEVO REGISTRO', 'Producto: Bateria 600 wats (EAN: , ID: 2)', '2025-12-10 16:54:22', NULL),
(159, 'Productos', 'ELIMINACI?N', 'Producto eliminado (ID: 2, EAN: )', '2025-12-10 16:58:30', NULL),
(160, 'Productos', 'NUEVO REGISTRO', 'Producto: Bateria 600 wats (EAN: 7701230000022, ID: 3)', '2025-12-10 16:58:45', NULL),
(161, 'Mantenimientos', 'NUEVO REGISTRO', 'Se registró un nuevo mantenimiento (ID: 33) para la moto con placa: HBB42E), con un valor de: 30000', '2025-12-11 22:50:02', '123456789'),
(162, 'Mantenimientos', 'ELIMINACIÓN', 'Se eliminó el mantenimiento (ID: 27) de la moto con placa: HBB42E. Valor total registrado: 31500.', '2025-12-12 00:30:28', '123456789'),
(163, 'Mantenimientos', 'ELIMINACIÓN', 'Se eliminó el mantenimiento (ID: 10) de la moto con placa: HBB42E. Valor total registrado: 31500.', '2025-12-12 00:30:32', '123456789'),
(164, 'Mantenimientos', 'ELIMINACIÓN', 'Se eliminó el mantenimiento (ID: 9) de la moto con placa: HBB42E. Valor total registrado: 30000.', '2025-12-12 00:30:35', '123456789');

-- --------------------------------------------------------

--
-- Table structure for table `cilindraje`
--

CREATE TABLE `cilindraje` (
  `id_cc` int(11) NOT NULL,
  `cilindraje` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `cilindraje`
--

INSERT INTO `cilindraje` (`id_cc`, `cilindraje`) VALUES
(1, 200),
(2, 150),
(3, 500),
(4, 90);

--
-- Triggers `cilindraje`
--
DELIMITER $$
CREATE TRIGGER `delete_cilindraje` AFTER DELETE ON `cilindraje` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Cilindrajes', 'ELIMINACIÓN', CONCAT('Se eliminó el cilindraje: ', OLD.cilindraje, 'cc (ID: ', OLD.id_cc, ')'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_cilindraje` AFTER INSERT ON `cilindraje` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Cilindrajes', 'NUEVO REGISTRO', CONCAT('Se agregó el cilindraje: ', NEW.cilindraje, 'cc'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_cilindraje` AFTER UPDATE ON `cilindraje` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Cilindrajes', 'ACTUALIZACIÓN', CONCAT('Se actualizó el cilindraje (ID: ', OLD.id_cc, ') de ', OLD.cilindraje, 'cc a ', NEW.cilindraje, 'cc'), @current_admin_id);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `clientes`
--

CREATE TABLE `clientes` (
  `id_documento_cli` bigint(11) NOT NULL,
  `nombre` text NOT NULL,
  `telefono` bigint(11) NOT NULL,
  `email` varchar(100) NOT NULL,
  `direccion` varchar(100) NOT NULL,
  `fecha_ingreso` datetime NOT NULL,
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `clientes`
--

INSERT INTO `clientes` (`id_documento_cli`, `nombre`, `telefono`, `email`, `direccion`, `fecha_ingreso`, `fecha_creacion`) VALUES
(93444444, 'cesar', 1111111112, '', '', '2025-11-26 12:46:00', '2025-11-26 17:47:00');

--
-- Triggers `clientes`
--
DELIMITER $$
CREATE TRIGGER `delete_clientes` AFTER DELETE ON `clientes` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Clientes', 'ELIMINACIÓN', CONCAT('Se eliminó al cliente: ', OLD.nombre, ' (Doc: ', OLD.id_documento_cli, ')'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_clientes` AFTER INSERT ON `clientes` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Clientes', 'NUEVO REGISTRO', CONCAT('Se agregó al cliente: ', NEW.nombre, ' (Doc: ', NEW.id_documento_cli, ')'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_clientes` AFTER UPDATE ON `clientes` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Clientes', 'ACTUALIZACIÓN', CONCAT('Se actualizó el cliente con documento: ', OLD.id_documento_cli), @current_admin_id);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `color`
--

CREATE TABLE `color` (
  `id_color` int(11) NOT NULL,
  `color` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `color`
--

INSERT INTO `color` (`id_color`, `color`) VALUES
(1, 'Azul'),
(2, 'Azul Champaña'),
(3, 'Negro');

--
-- Triggers `color`
--
DELIMITER $$
CREATE TRIGGER `delete_color` AFTER DELETE ON `color` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Colores', 'ELIMINACIÓN', CONCAT('Se eliminó el color: "', OLD.color, '" (ID: ', OLD.id_color, ')'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_color` AFTER INSERT ON `color` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Colores', 'NUEVO REGISTRO', CONCAT('Se agregó el color: "', NEW.color, '"'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_color` AFTER UPDATE ON `color` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Colores', 'ACTUALIZACIÓN', CONCAT('Se actualizó el color (ID: ', OLD.id_color, ') de "', OLD.color, '" a "', NEW.color, '"'), @current_admin_id);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `detalle_mantenimientos`
--

CREATE TABLE `detalle_mantenimientos` (
  `id_detalle` int(11) NOT NULL,
  `id_tipo_trabajo` int(11) NOT NULL,
  `cantidad` decimal(10,0) NOT NULL,
  `subtotal` decimal(10,0) NOT NULL,
  `id_mantenimiento` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `detalle_mantenimientos`
--

INSERT INTO `detalle_mantenimientos` (`id_detalle`, `id_tipo_trabajo`, `cantidad`, `subtotal`, `id_mantenimiento`) VALUES
(15, 1, 1, 30000, 7),
(20, 1, 1, 30000, 12),
(21, 1, 1, 30000, 13),
(22, 1, 1, 30000, 14),
(23, 1, 1, 30000, 15),
(30, 1, 1, 30000, 22),
(31, 1, 1, 30000, 23),
(32, 1, 1, 30000, 24),
(33, 1, 1, 30000, 25),
(34, 1, 1, 30000, 26),
(36, 1, 1, 30000, 28),
(37, 1, 1, 30000, 29),
(38, 1, 1, 30000, 30),
(39, 1, 1, 30000, 31),
(40, 1, 1, 30000, 32),
(41, 1, 1, 30000, 33);

-- --------------------------------------------------------

--
-- Table structure for table `estado_producto`
--

CREATE TABLE `estado_producto` (
  `id_estado` int(11) NOT NULL,
  `nombre_estado` varchar(100) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `estado_producto`
--

INSERT INTO `estado_producto` (`id_estado`, `nombre_estado`, `descripcion`, `fecha_creacion`) VALUES
(1, 'Disponible', 'Producto disponible para la venta', '2025-12-10 16:09:09'),
(2, 'Agotado', 'Producto sin stock', '2025-12-10 16:09:09'),
(3, 'Descontinuado', 'Producto descontinuado', '2025-12-10 16:09:09'),
(4, 'Deshabilitado', 'Estado creado automáticamente: Deshabilitado', '2025-12-10 16:38:22');

-- --------------------------------------------------------

--
-- Table structure for table `mantenimientos`
--

CREATE TABLE `mantenimientos` (
  `id_mantenimientos` int(11) NOT NULL,
  `fecha_realizo` datetime NOT NULL,
  `kilometraje` bigint(7) NOT NULL,
  `total` decimal(10,0) NOT NULL,
  `observaciones_entrada` varchar(500) NOT NULL,
  `observaciones_salida` varchar(500) NOT NULL,
  `id_placa` varchar(7) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `mantenimientos`
--

INSERT INTO `mantenimientos` (`id_mantenimientos`, `fecha_realizo`, `kilometraje`, `total`, `observaciones_entrada`, `observaciones_salida`, `id_placa`) VALUES
(7, '2025-11-28 13:35:00', 2500, 30000, '', '', 'HBB42E'),
(12, '2025-12-01 13:24:00', 122, 31500, '', '', 'HBB42E'),
(13, '2025-12-01 13:28:00', 1222, 30000, '', '', 'HBB42E'),
(14, '2025-12-01 13:29:00', 123, 31500, '', '', 'HBB42E'),
(15, '2025-12-01 13:33:00', 123, 31500, '', '', 'HBB42E'),
(22, '2025-12-01 14:11:00', 123, 31500, '', '', 'HBB42E'),
(23, '2025-12-01 14:11:00', 123, 31500, '', '', 'HBB42E'),
(24, '2025-12-01 14:17:00', 123, 31500, '', '', 'HBB42E'),
(25, '2025-12-01 14:17:00', 123, 31500, '', '', 'HBB42E'),
(26, '2025-12-01 14:27:00', 123, 31500, '', '', 'HBB42E'),
(28, '2025-12-01 14:28:00', 1234, 30000, '', '', 'HBB42E'),
(29, '2025-12-01 14:28:00', 1234, 30000, '', '', 'HBB42E'),
(30, '2025-12-01 14:30:00', 124, 31500, '', '', 'HBB42E'),
(31, '2025-12-01 14:30:00', 124, 31500, '', '', 'HBB42E'),
(32, '2025-12-01 14:39:00', 1234, 30000, 'Bonito', 'Barato', 'HBB42E'),
(33, '2025-12-11 17:49:00', 234, 30000, 'ejemplo', 'ejemplo', 'HBB42E');

--
-- Triggers `mantenimientos`
--
DELIMITER $$
CREATE TRIGGER `delete_mantenimientos` AFTER DELETE ON `mantenimientos` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES (
        'Mantenimientos', 
        'ELIMINACIÓN', 
        CONCAT(
            'Se eliminó el mantenimiento (ID: ', OLD.id_mantenimientos, 
            ') de la moto con placa: ', OLD.id_placa, 
            '. Valor total registrado: ', OLD.total, '.'
        ),
        @current_admin_id
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_mantenimientos` AFTER INSERT ON `mantenimientos` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES (
        'Mantenimientos', 
        'NUEVO REGISTRO', 
        CONCAT('Se registró un nuevo mantenimiento (ID: ', NEW.id_mantenimientos, ') para la moto con placa: ', NEW.id_placa, '), con un valor de: ', NEW.total),
        @current_admin_id
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_mantenimientos` AFTER UPDATE ON `mantenimientos` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES (
        'Mantenimientos', 
        'ACTUALIZACIÓN', 
        CONCAT('Se actualizó el mantenimiento (ID: ', OLD.id_mantenimientos, ') de la moto con placa: ', OLD.id_placa, 
               '. Valor anterior: ', OLD.total, ', nuevo valor: ', NEW.total, '.'),
        @current_admin_id
    );
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `marcas`
--

CREATE TABLE `marcas` (
  `id_marca` int(11) NOT NULL,
  `marcas` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `marcas`
--

INSERT INTO `marcas` (`id_marca`, `marcas`) VALUES
(1, 'Yamaha'),
(2, 'Honda'),
(3, 'Suzuki'),
(4, 'KTM'),
(5, 'Kawasaki');

--
-- Triggers `marcas`
--
DELIMITER $$
CREATE TRIGGER `insert_marcas` AFTER INSERT ON `marcas` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Marcas', 'NUEVO REGISTRO', CONCAT('Se agregó la marca: "', NEW.marcas, '"'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_after_delete_marcas` AFTER DELETE ON `marcas` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Marcas', 'ELIMINACIÓN', CONCAT('Se eliminó la marca: "', OLD.marcas, '" (ID: ', OLD.id_marca, ')'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_marcas` AFTER UPDATE ON `marcas` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Marcas', 'ACTUALIZACIÓN', CONCAT('Se actualizó la marca (ID: ', OLD.id_marca, ') de "', OLD.marcas, '" a "', NEW.marcas, '"'), @current_admin_id);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `modelos`
--

CREATE TABLE `modelos` (
  `id_modelo` int(11) NOT NULL,
  `anio` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `modelos`
--

INSERT INTO `modelos` (`id_modelo`, `anio`) VALUES
(1, '2000'),
(2, '2001'),
(3, '2002'),
(4, '2003'),
(5, '2004'),
(6, '2005'),
(7, '2006'),
(8, '2007'),
(9, '2008'),
(10, '2009'),
(11, '2010'),
(12, '2011'),
(13, '2012'),
(14, '2013'),
(15, '2014'),
(16, '2015'),
(17, '2016'),
(18, '2017'),
(19, '2018'),
(20, '2019'),
(21, '2020'),
(22, '2021'),
(23, '2022'),
(24, '2023'),
(25, '2024'),
(26, '2025'),
(27, '2026');

--
-- Triggers `modelos`
--
DELIMITER $$
CREATE TRIGGER `delete_modelos` AFTER DELETE ON `modelos` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Modelos (Años)', 'ELIMINACIÓN', CONCAT('Se eliminó el modelo (año): ', OLD.anio, ' (ID: ', OLD.id_modelo, ')'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_modelos` AFTER INSERT ON `modelos` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Modelos (Años)', 'NUEVO REGISTRO', CONCAT('Se agregó el año: ', NEW.anio), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_modelos` AFTER UPDATE ON `modelos` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Modelos (Años)', 'ACTUALIZACIÓN', CONCAT('Se actualizó el modelo (ID: ', OLD.id_modelo, ') del año ', OLD.anio, ' al año ', NEW.anio), @current_admin_id);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `motos`
--

CREATE TABLE `motos` (
  `id_placa` varchar(6) NOT NULL,
  `id_cilindraje` int(11) NOT NULL,
  `id_referencia_marca` int(11) NOT NULL,
  `id_modelo` int(11) NOT NULL,
  `id_color` int(11) NOT NULL,
  `fecha_registro` timestamp NOT NULL DEFAULT current_timestamp(),
  `id_documento_cli` bigint(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `motos`
--

INSERT INTO `motos` (`id_placa`, `id_cilindraje`, `id_referencia_marca`, `id_modelo`, `id_color`, `fecha_registro`, `id_documento_cli`) VALUES
('HBB42E', 4, 2, 19, 1, '2025-11-26 17:47:22', 93444444);

--
-- Triggers `motos`
--
DELIMITER $$
CREATE TRIGGER `delete_motos` AFTER DELETE ON `motos` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Motos', 'ELIMINACIÓN', CONCAT('Se eliminó la moto con placa: ', OLD.id_placa), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_motos` AFTER INSERT ON `motos` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Motos', 'NUEVO REGISTRO', CONCAT('Se registró la moto con placa: ', NEW.id_placa), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_motos` AFTER UPDATE ON `motos` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Motos', 'ACTUALIZACIÓN', CONCAT('Se actualizó la moto con placa: ', OLD.id_placa), @current_admin_id);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `productos`
--

CREATE TABLE `productos` (
  `id_producto` int(11) NOT NULL,
  `ean13` char(13) NOT NULL,
  `nombre` varchar(200) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `precio_compra_cop` decimal(12,2) NOT NULL DEFAULT 0.00,
  `precio_venta_cop` decimal(12,2) NOT NULL DEFAULT 0.00,
  `en_stock` int(11) NOT NULL DEFAULT 0,
  `id_estado` int(11) NOT NULL,
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `productos`
--

INSERT INTO `productos` (`id_producto`, `ean13`, `nombre`, `descripcion`, `precio_compra_cop`, `precio_venta_cop`, `en_stock`, `id_estado`, `fecha_creacion`) VALUES
(1, '7701234123456', 'Aceite 400ml', NULL, 10.00, 15.00, 4, 2, '2025-11-28 18:35:03'),
(3, '7701230000022', 'Bateria 600 wats', NULL, 0.00, 123.00, 30, 1, '2025-12-10 16:58:45');

--
-- Triggers `productos`
--
DELIMITER $$
CREATE TRIGGER `delete_productos` AFTER DELETE ON `productos` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Productos', 'ELIMINACI?N', CONCAT('Producto eliminado (ID: ', OLD.id_producto, ', EAN: ', OLD.ean13, ')'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_productos` AFTER INSERT ON `productos` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Productos', 'NUEVO REGISTRO', CONCAT('Producto: ', NEW.nombre, ' (EAN: ', NEW.ean13, ', ID: ', NEW.id_producto, ')'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_productos` AFTER UPDATE ON `productos` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Productos', 'ACTUALIZACI?N', CONCAT('Producto actualizado (ID: ', OLD.id_producto, '): ', OLD.nombre, ' -> ', NEW.nombre), @current_admin_id);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `referencia_marca`
--

CREATE TABLE `referencia_marca` (
  `id_referencia` int(11) NOT NULL,
  `referencia_marca` text NOT NULL,
  `id_marcas` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `referencia_marca`
--

INSERT INTO `referencia_marca` (`id_referencia`, `referencia_marca`, `id_marcas`) VALUES
(2, 'Leads', 3);

--
-- Triggers `referencia_marca`
--
DELIMITER $$
CREATE TRIGGER `delete_referencia` AFTER DELETE ON `referencia_marca` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Referencias', 'ELIMINACIÓN', CONCAT('Se eliminó la referencia: "', OLD.referencia_marca, '" (ID: ', OLD.id_referencia, ')'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_referencia` AFTER INSERT ON `referencia_marca` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Referencias', 'NUEVO REGISTRO', CONCAT('Se agregó la referencia: "', NEW.referencia_marca, '"'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_referencia` AFTER UPDATE ON `referencia_marca` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Referencias', 'ACTUALIZACIÓN', CONCAT('Se actualizó la referencia (ID: ', OLD.id_referencia, ') de "', OLD.referencia_marca, '" a "', NEW.referencia_marca, '"'), @current_admin_id);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `tipo_trabajo`
--

CREATE TABLE `tipo_trabajo` (
  `id_tipo` int(11) NOT NULL,
  `cc_inicial` int(11) NOT NULL,
  `cc_final` int(11) NOT NULL,
  `detalle` text NOT NULL,
  `precio_unitario` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tipo_trabajo`
--

INSERT INTO `tipo_trabajo` (`id_tipo`, `cc_inicial`, `cc_final`, `detalle`, `precio_unitario`) VALUES
(1, 90, 150, 'Cambio de aceite', 30000.00),
(2, 1200, 1200, 'Cambio de kit de arrastre', 120000.00);

--
-- Triggers `tipo_trabajo`
--
DELIMITER $$
CREATE TRIGGER `delete_tipo_trabajo` AFTER DELETE ON `tipo_trabajo` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Tipos de Trabajo', 'ELIMINACIÓN', CONCAT('Se eliminó el trabajo: "', OLD.detalle, '" (ID: ', OLD.id_tipo, ')'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_tipo_trabajo` AFTER INSERT ON `tipo_trabajo` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Tipos de Trabajo', 'NUEVO REGISTRO', CONCAT('Se agregó el trabajo: "', NEW.detalle, '" (Rango: ', NEW.cc_inicial, '-', NEW.cc_final, 'cc)'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_tipo_trabajo` AFTER UPDATE ON `tipo_trabajo` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Tipos de Trabajo', 'ACTUALIZACIÓN', CONCAT('Se actualizó el trabajo (ID: ', OLD.id_tipo, ') de "', OLD.detalle, '" a "', NEW.detalle, '"'), @current_admin_id);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `ventas`
--

CREATE TABLE `ventas` (
  `id_venta` int(11) NOT NULL,
  `codigo_venta` varchar(50) NOT NULL,
  `id_mantenimiento` int(11) DEFAULT NULL,
  `fecha_venta` datetime NOT NULL DEFAULT current_timestamp(),
  `total` decimal(12,2) NOT NULL DEFAULT 0.00,
  `id_admin` bigint(20) DEFAULT NULL,
  `id_documento_cli` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ventas`
--

INSERT INTO `ventas` (`id_venta`, `codigo_venta`, `id_mantenimiento`, `fecha_venta`, `total`, `id_admin`, `id_documento_cli`) VALUES
(7, 'V-20251201201151-2d3b9', 22, '2025-12-01 14:11:51', 15.00, 123456789, 93444444),
(8, 'V-20251201201151-2f71f', 23, '2025-12-01 14:11:51', 15.00, 123456789, 93444444),
(9, 'V-20251201201813-c178d', 24, '2025-12-01 14:18:13', 15.00, 123456789, 93444444),
(10, 'V-20251201201813-c53f6', 25, '2025-12-01 14:18:13', 15.00, 123456789, 93444444),
(11, 'V-20251201202737-22e59', 26, '2025-12-01 14:27:37', 15.00, 123456789, 93444444),
(12, 'V-20251201202737-25075', NULL, '2025-12-01 14:27:37', 15.00, 123456789, 93444444);

--
-- Triggers `ventas`
--
DELIMITER $$
CREATE TRIGGER `delete_ventas` AFTER DELETE ON `ventas` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Ventas', 'ELIMINACI?N', CONCAT('Venta eliminada (ID: ', OLD.id_venta, ', codigo: ', OLD.codigo_venta, ')'), @current_admin_id);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `insert_ventas` AFTER INSERT ON `ventas` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla_afectada, accion_realizada, descripcion, id_admin)
    VALUES ('Ventas', 'NUEVO REGISTRO', CONCAT('Venta registrada (ID: ', NEW.id_venta, ', codigo: ', NEW.codigo_venta, ')'), @current_admin_id);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `venta_items`
--

CREATE TABLE `venta_items` (
  `id_item` int(11) NOT NULL,
  `id_venta` int(11) NOT NULL,
  `id_producto` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL DEFAULT 1,
  `precio_unitario` decimal(12,2) NOT NULL,
  `subtotal` decimal(12,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `venta_items`
--

INSERT INTO `venta_items` (`id_item`, `id_venta`, `id_producto`, `cantidad`, `precio_unitario`, `subtotal`) VALUES
(1, 7, 1, 1, 15.00, 15.00),
(2, 8, 1, 1, 15.00, 15.00),
(3, 9, 1, 1, 15.00, 15.00),
(4, 10, 1, 1, 15.00, 15.00),
(5, 11, 1, 1, 15.00, 15.00),
(6, 12, 1, 1, 15.00, 15.00);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `administradores`
--
ALTER TABLE `administradores`
  ADD PRIMARY KEY (`id_documento`);

--
-- Indexes for table `auditoria`
--
ALTER TABLE `auditoria`
  ADD PRIMARY KEY (`id_auditoria`);

--
-- Indexes for table `cilindraje`
--
ALTER TABLE `cilindraje`
  ADD PRIMARY KEY (`id_cc`);

--
-- Indexes for table `clientes`
--
ALTER TABLE `clientes`
  ADD PRIMARY KEY (`id_documento_cli`);

--
-- Indexes for table `color`
--
ALTER TABLE `color`
  ADD PRIMARY KEY (`id_color`);

--
-- Indexes for table `detalle_mantenimientos`
--
ALTER TABLE `detalle_mantenimientos`
  ADD PRIMARY KEY (`id_detalle`),
  ADD KEY `id_tipo_trabajo` (`id_tipo_trabajo`),
  ADD KEY `detalle_mantenimientos_ibfk_1` (`id_mantenimiento`);

--
-- Indexes for table `estado_producto`
--
ALTER TABLE `estado_producto`
  ADD PRIMARY KEY (`id_estado`),
  ADD UNIQUE KEY `ux_estado_producto_nombre` (`nombre_estado`);

--
-- Indexes for table `mantenimientos`
--
ALTER TABLE `mantenimientos`
  ADD PRIMARY KEY (`id_mantenimientos`),
  ADD KEY `mantenimientos_ibfk_1` (`id_placa`);

--
-- Indexes for table `marcas`
--
ALTER TABLE `marcas`
  ADD PRIMARY KEY (`id_marca`);

--
-- Indexes for table `modelos`
--
ALTER TABLE `modelos`
  ADD PRIMARY KEY (`id_modelo`);

--
-- Indexes for table `motos`
--
ALTER TABLE `motos`
  ADD PRIMARY KEY (`id_placa`),
  ADD KEY `id_color` (`id_color`),
  ADD KEY `id_modelo` (`id_modelo`),
  ADD KEY `id_referencia_marca` (`id_referencia_marca`),
  ADD KEY `motos_ibfk_1` (`id_documento_cli`),
  ADD KEY `motos_ibfk_2` (`id_cilindraje`);

--
-- Indexes for table `productos`
--
ALTER TABLE `productos`
  ADD PRIMARY KEY (`id_producto`),
  ADD UNIQUE KEY `ux_productos_ean13` (`ean13`),
  ADD KEY `idx_productos_id_estado` (`id_estado`);

--
-- Indexes for table `referencia_marca`
--
ALTER TABLE `referencia_marca`
  ADD PRIMARY KEY (`id_referencia`),
  ADD KEY `id_marcas` (`id_marcas`);

--
-- Indexes for table `tipo_trabajo`
--
ALTER TABLE `tipo_trabajo`
  ADD PRIMARY KEY (`id_tipo`);

--
-- Indexes for table `ventas`
--
ALTER TABLE `ventas`
  ADD PRIMARY KEY (`id_venta`),
  ADD UNIQUE KEY `ux_ventas_codigo` (`codigo_venta`),
  ADD KEY `idx_ventas_mantenimiento` (`id_mantenimiento`),
  ADD KEY `idx_ventas_admin` (`id_admin`),
  ADD KEY `idx_ventas_cliente` (`id_documento_cli`);

--
-- Indexes for table `venta_items`
--
ALTER TABLE `venta_items`
  ADD PRIMARY KEY (`id_item`),
  ADD KEY `idx_venta_items_venta` (`id_venta`),
  ADD KEY `idx_venta_items_producto` (`id_producto`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `auditoria`
--
ALTER TABLE `auditoria`
  MODIFY `id_auditoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=165;

--
-- AUTO_INCREMENT for table `cilindraje`
--
ALTER TABLE `cilindraje`
  MODIFY `id_cc` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `clientes`
--
ALTER TABLE `clientes`
  MODIFY `id_documento_cli` bigint(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1109385179;

--
-- AUTO_INCREMENT for table `color`
--
ALTER TABLE `color`
  MODIFY `id_color` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `detalle_mantenimientos`
--
ALTER TABLE `detalle_mantenimientos`
  MODIFY `id_detalle` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=42;

--
-- AUTO_INCREMENT for table `estado_producto`
--
ALTER TABLE `estado_producto`
  MODIFY `id_estado` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `mantenimientos`
--
ALTER TABLE `mantenimientos`
  MODIFY `id_mantenimientos` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=34;

--
-- AUTO_INCREMENT for table `marcas`
--
ALTER TABLE `marcas`
  MODIFY `id_marca` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `modelos`
--
ALTER TABLE `modelos`
  MODIFY `id_modelo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `productos`
--
ALTER TABLE `productos`
  MODIFY `id_producto` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `referencia_marca`
--
ALTER TABLE `referencia_marca`
  MODIFY `id_referencia` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `tipo_trabajo`
--
ALTER TABLE `tipo_trabajo`
  MODIFY `id_tipo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `ventas`
--
ALTER TABLE `ventas`
  MODIFY `id_venta` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `venta_items`
--
ALTER TABLE `venta_items`
  MODIFY `id_item` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `detalle_mantenimientos`
--
ALTER TABLE `detalle_mantenimientos`
  ADD CONSTRAINT `detalle_mantenimientos_ibfk_1` FOREIGN KEY (`id_mantenimiento`) REFERENCES `mantenimientos` (`id_mantenimientos`) ON DELETE CASCADE,
  ADD CONSTRAINT `detalle_mantenimientos_ibfk_2` FOREIGN KEY (`id_tipo_trabajo`) REFERENCES `tipo_trabajo` (`id_tipo`);

--
-- Constraints for table `mantenimientos`
--
ALTER TABLE `mantenimientos`
  ADD CONSTRAINT `mantenimientos_ibfk_1` FOREIGN KEY (`id_placa`) REFERENCES `motos` (`id_placa`) ON DELETE CASCADE;

--
-- Constraints for table `motos`
--
ALTER TABLE `motos`
  ADD CONSTRAINT `motos_ibfk_1` FOREIGN KEY (`id_documento_cli`) REFERENCES `clientes` (`id_documento_cli`) ON DELETE CASCADE,
  ADD CONSTRAINT `motos_ibfk_2` FOREIGN KEY (`id_cilindraje`) REFERENCES `cilindraje` (`id_cc`),
  ADD CONSTRAINT `motos_ibfk_3` FOREIGN KEY (`id_color`) REFERENCES `color` (`id_color`),
  ADD CONSTRAINT `motos_ibfk_4` FOREIGN KEY (`id_modelo`) REFERENCES `modelos` (`id_modelo`),
  ADD CONSTRAINT `motos_ibfk_5` FOREIGN KEY (`id_referencia_marca`) REFERENCES `referencia_marca` (`id_referencia`);

--
-- Constraints for table `productos`
--
ALTER TABLE `productos`
  ADD CONSTRAINT `fk_productos_estado` FOREIGN KEY (`id_estado`) REFERENCES `estado_producto` (`id_estado`) ON UPDATE CASCADE;

--
-- Constraints for table `referencia_marca`
--
ALTER TABLE `referencia_marca`
  ADD CONSTRAINT `referencia_marca_ibfk_1` FOREIGN KEY (`id_marcas`) REFERENCES `marcas` (`id_marca`);

--
-- Constraints for table `ventas`
--
ALTER TABLE `ventas`
  ADD CONSTRAINT `ventas_ibfk_admin` FOREIGN KEY (`id_admin`) REFERENCES `administradores` (`id_documento`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `ventas_ibfk_cliente` FOREIGN KEY (`id_documento_cli`) REFERENCES `clientes` (`id_documento_cli`) ON UPDATE CASCADE,
  ADD CONSTRAINT `ventas_ibfk_mantenimiento` FOREIGN KEY (`id_mantenimiento`) REFERENCES `mantenimientos` (`id_mantenimientos`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `venta_items`
--
ALTER TABLE `venta_items`
  ADD CONSTRAINT `venta_items_ibfk_producto` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`) ON UPDATE CASCADE,
  ADD CONSTRAINT `venta_items_ibfk_venta` FOREIGN KEY (`id_venta`) REFERENCES `ventas` (`id_venta`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
