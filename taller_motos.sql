-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 26-11-2025 a las 19:20:49
-- Versión del servidor: 10.4.28-MariaDB
-- Versión de PHP: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `taller_motos`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `administradores`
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
-- Volcado de datos para la tabla `administradores`
--

INSERT INTO `administradores` (`id_documento`, `nombre`, `email`, `telefono`, `password`, `token_password`, `token_expiracion`, `fecha_creacion`) VALUES
(123456789, 'Instructor Cesar', 'esquivel7809@gmail.com', 1234567890, '$2y$10$SwPuz7ToFjIeErRIFLKEKOJ633KN.YK7sslZN7yHavd1giWIYai7C', NULL, NULL, '2025-07-26 20:48:03'),
(987654321, 'Josman', 'josman@gmail.com', 3200000000, '$2y$10$Alvvxku0XcqLTv.BcjoqMuzy4.BrDJtC2JBpyfBsG0Os.A/g/xCYO', NULL, NULL, '2025-10-07 20:13:23');

--
-- Disparadores `administradores`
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
-- Estructura de tabla para la tabla `auditoria`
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
-- Volcado de datos para la tabla `auditoria`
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
(96, 'Motos', 'NUEVO REGISTRO', 'Se registró la moto con placa: HBB42E', '2025-11-26 17:47:22', '123456789');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cilindraje`
--

CREATE TABLE `cilindraje` (
  `id_cc` int(11) NOT NULL,
  `cilindraje` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `cilindraje`
--

INSERT INTO `cilindraje` (`id_cc`, `cilindraje`) VALUES
(1, 200),
(2, 150),
(3, 500),
(4, 90);

--
-- Disparadores `cilindraje`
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
-- Estructura de tabla para la tabla `clientes`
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
-- Volcado de datos para la tabla `clientes`
--

INSERT INTO `clientes` (`id_documento_cli`, `nombre`, `telefono`, `email`, `direccion`, `fecha_ingreso`, `fecha_creacion`) VALUES
(93444444, 'cesar', 1111111112, '', '', '2025-11-26 12:46:00', '2025-11-26 17:47:00');

--
-- Disparadores `clientes`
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
-- Estructura de tabla para la tabla `color`
--

CREATE TABLE `color` (
  `id_color` int(11) NOT NULL,
  `color` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `color`
--

INSERT INTO `color` (`id_color`, `color`) VALUES
(1, 'Azul'),
(2, 'Azul Champaña'),
(3, 'Negro');

--
-- Disparadores `color`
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
-- Estructura de tabla para la tabla `detalle_mantenimientos`
--

CREATE TABLE `detalle_mantenimientos` (
  `id_detalle` int(11) NOT NULL,
  `id_tipo_trabajo` int(11) NOT NULL,
  `cantidad` decimal(10,0) NOT NULL,
  `subtotal` decimal(10,0) NOT NULL,
  `id_mantenimiento` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `mantenimientos`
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
-- Disparadores `mantenimientos`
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
-- Estructura de tabla para la tabla `marcas`
--

CREATE TABLE `marcas` (
  `id_marca` int(11) NOT NULL,
  `marcas` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `marcas`
--

INSERT INTO `marcas` (`id_marca`, `marcas`) VALUES
(1, 'Yamaha'),
(2, 'Honda'),
(3, 'Suzuki'),
(4, 'KTM'),
(5, 'Kawasaki');

--
-- Disparadores `marcas`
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
-- Estructura de tabla para la tabla `modelos`
--

CREATE TABLE `modelos` (
  `id_modelo` int(11) NOT NULL,
  `anio` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `modelos`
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
-- Disparadores `modelos`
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
-- Estructura de tabla para la tabla `motos`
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
-- Volcado de datos para la tabla `motos`
--

INSERT INTO `motos` (`id_placa`, `id_cilindraje`, `id_referencia_marca`, `id_modelo`, `id_color`, `fecha_registro`, `id_documento_cli`) VALUES
('HBB42E', 4, 2, 19, 1, '2025-11-26 17:47:22', 93444444);

--
-- Disparadores `motos`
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
-- Estructura de tabla para la tabla `referencia_marca`
--

CREATE TABLE `referencia_marca` (
  `id_referencia` int(11) NOT NULL,
  `referencia_marca` text NOT NULL,
  `id_marcas` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `referencia_marca`
--

INSERT INTO `referencia_marca` (`id_referencia`, `referencia_marca`, `id_marcas`) VALUES
(2, 'Leads', 3);

--
-- Disparadores `referencia_marca`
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
-- Estructura de tabla para la tabla `tipo_trabajo`
--

CREATE TABLE `tipo_trabajo` (
  `id_tipo` int(11) NOT NULL,
  `cc_inicial` int(11) NOT NULL,
  `cc_final` int(11) NOT NULL,
  `detalle` text NOT NULL,
  `precio_unitario` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `tipo_trabajo`
--

INSERT INTO `tipo_trabajo` (`id_tipo`, `cc_inicial`, `cc_final`, `detalle`, `precio_unitario`) VALUES
(1, 90, 150, 'Cambio de aceite', 30000.00),
(2, 1200, 1200, 'Cambio de kit de arrastre', 120000.00);

--
-- Disparadores `tipo_trabajo`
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

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `administradores`
--
ALTER TABLE `administradores`
  ADD PRIMARY KEY (`id_documento`);

--
-- Indices de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  ADD PRIMARY KEY (`id_auditoria`);

--
-- Indices de la tabla `cilindraje`
--
ALTER TABLE `cilindraje`
  ADD PRIMARY KEY (`id_cc`);

--
-- Indices de la tabla `clientes`
--
ALTER TABLE `clientes`
  ADD PRIMARY KEY (`id_documento_cli`);

--
-- Indices de la tabla `color`
--
ALTER TABLE `color`
  ADD PRIMARY KEY (`id_color`);

--
-- Indices de la tabla `detalle_mantenimientos`
--
ALTER TABLE `detalle_mantenimientos`
  ADD PRIMARY KEY (`id_detalle`),
  ADD KEY `id_tipo_trabajo` (`id_tipo_trabajo`),
  ADD KEY `detalle_mantenimientos_ibfk_1` (`id_mantenimiento`);

--
-- Indices de la tabla `mantenimientos`
--
ALTER TABLE `mantenimientos`
  ADD PRIMARY KEY (`id_mantenimientos`),
  ADD KEY `mantenimientos_ibfk_1` (`id_placa`);

--
-- Indices de la tabla `marcas`
--
ALTER TABLE `marcas`
  ADD PRIMARY KEY (`id_marca`);

--
-- Indices de la tabla `modelos`
--
ALTER TABLE `modelos`
  ADD PRIMARY KEY (`id_modelo`);

--
-- Indices de la tabla `motos`
--
ALTER TABLE `motos`
  ADD PRIMARY KEY (`id_placa`),
  ADD KEY `id_color` (`id_color`),
  ADD KEY `id_modelo` (`id_modelo`),
  ADD KEY `id_referencia_marca` (`id_referencia_marca`),
  ADD KEY `motos_ibfk_1` (`id_documento_cli`),
  ADD KEY `motos_ibfk_2` (`id_cilindraje`);

--
-- Indices de la tabla `referencia_marca`
--
ALTER TABLE `referencia_marca`
  ADD PRIMARY KEY (`id_referencia`),
  ADD KEY `id_marcas` (`id_marcas`);

--
-- Indices de la tabla `tipo_trabajo`
--
ALTER TABLE `tipo_trabajo`
  ADD PRIMARY KEY (`id_tipo`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  MODIFY `id_auditoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=97;

--
-- AUTO_INCREMENT de la tabla `cilindraje`
--
ALTER TABLE `cilindraje`
  MODIFY `id_cc` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `clientes`
--
ALTER TABLE `clientes`
  MODIFY `id_documento_cli` bigint(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1109385179;

--
-- AUTO_INCREMENT de la tabla `color`
--
ALTER TABLE `color`
  MODIFY `id_color` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `detalle_mantenimientos`
--
ALTER TABLE `detalle_mantenimientos`
  MODIFY `id_detalle` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT de la tabla `mantenimientos`
--
ALTER TABLE `mantenimientos`
  MODIFY `id_mantenimientos` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `marcas`
--
ALTER TABLE `marcas`
  MODIFY `id_marca` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `modelos`
--
ALTER TABLE `modelos`
  MODIFY `id_modelo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT de la tabla `referencia_marca`
--
ALTER TABLE `referencia_marca`
  MODIFY `id_referencia` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `tipo_trabajo`
--
ALTER TABLE `tipo_trabajo`
  MODIFY `id_tipo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `detalle_mantenimientos`
--
ALTER TABLE `detalle_mantenimientos`
  ADD CONSTRAINT `detalle_mantenimientos_ibfk_1` FOREIGN KEY (`id_mantenimiento`) REFERENCES `mantenimientos` (`id_mantenimientos`) ON DELETE CASCADE,
  ADD CONSTRAINT `detalle_mantenimientos_ibfk_2` FOREIGN KEY (`id_tipo_trabajo`) REFERENCES `tipo_trabajo` (`id_tipo`);

--
-- Filtros para la tabla `mantenimientos`
--
ALTER TABLE `mantenimientos`
  ADD CONSTRAINT `mantenimientos_ibfk_1` FOREIGN KEY (`id_placa`) REFERENCES `motos` (`id_placa`) ON DELETE CASCADE;

--
-- Filtros para la tabla `motos`
--
ALTER TABLE `motos`
  ADD CONSTRAINT `motos_ibfk_1` FOREIGN KEY (`id_documento_cli`) REFERENCES `clientes` (`id_documento_cli`) ON DELETE CASCADE,
  ADD CONSTRAINT `motos_ibfk_2` FOREIGN KEY (`id_cilindraje`) REFERENCES `cilindraje` (`id_cc`),
  ADD CONSTRAINT `motos_ibfk_3` FOREIGN KEY (`id_color`) REFERENCES `color` (`id_color`),
  ADD CONSTRAINT `motos_ibfk_4` FOREIGN KEY (`id_modelo`) REFERENCES `modelos` (`id_modelo`),
  ADD CONSTRAINT `motos_ibfk_5` FOREIGN KEY (`id_referencia_marca`) REFERENCES `referencia_marca` (`id_referencia`);

--
-- Filtros para la tabla `referencia_marca`
--
ALTER TABLE `referencia_marca`
  ADD CONSTRAINT `referencia_marca_ibfk_1` FOREIGN KEY (`id_marcas`) REFERENCES `marcas` (`id_marca`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
