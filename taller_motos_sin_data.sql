-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 26, 2025 at 11:06 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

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

-- --------------------------------------------------------

--
-- Table structure for table `cilindraje`
--

CREATE TABLE `cilindraje` (
  `id_cc` int(11) NOT NULL,
  `cilindraje` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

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
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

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

-- --------------------------------------------------------

--
-- Table structure for table `estado_producto`
--

CREATE TABLE `estado_producto` (
  `id_estado` int(11) NOT NULL AUTO_INCREMENT,
  `nombre_estado` varchar(100) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_estado`),
  UNIQUE KEY `ux_estado_producto_nombre` (`nombre_estado`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Insertar estados iniciales (ajusta/añade según necesites)
INSERT INTO `estado_producto` (`nombre_estado`, `descripcion`) VALUES
  ('Disponible', 'Producto disponible para la venta'),
  ('Agotado', 'Producto sin stock'),
  ('Descontinuado', 'Producto descontinuado');

-- Añadir columna id_estado a productos (nullable primero para no romper datos existentes)
ALTER TABLE `productos`
  ADD COLUMN `id_estado` int(11) DEFAULT NULL AFTER `en_stock`;

-- Asignar estado por defecto ("Disponible") a los productos existentes
UPDATE `productos` p
JOIN `estado_producto` e ON e.`nombre_estado` = 'Disponible'
SET p.`id_estado` = e.`id_estado`
WHERE p.`id_estado` IS NULL;

-- Hacer la columna NOT NULL, añadir índice y la restricción FK
ALTER TABLE `productos`
  MODIFY COLUMN `id_estado` int(11) NOT NULL,
  ADD KEY `idx_productos_id_estado` (`id_estado`),
  ADD CONSTRAINT `fk_productos_estado` FOREIGN KEY (`id_estado`) REFERENCES `estado_producto` (`id_estado`)
    ON UPDATE CASCADE
    ON DELETE RESTRICT;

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
  ADD UNIQUE KEY `ux_productos_ean13` (`ean13`);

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
  MODIFY `id_auditoria` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `cilindraje`
--
ALTER TABLE `cilindraje`
  MODIFY `id_cc` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `clientes`
--
ALTER TABLE `clientes`
  MODIFY `id_documento_cli` bigint(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `color`
--
ALTER TABLE `color`
  MODIFY `id_color` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `detalle_mantenimientos`
--
ALTER TABLE `detalle_mantenimientos`
  MODIFY `id_detalle` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `mantenimientos`
--
ALTER TABLE `mantenimientos`
  MODIFY `id_mantenimientos` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `marcas`
--
ALTER TABLE `marcas`
  MODIFY `id_marca` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `modelos`
--
ALTER TABLE `modelos`
  MODIFY `id_modelo` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `productos`
--
ALTER TABLE `productos`
  MODIFY `id_producto` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `referencia_marca`
--
ALTER TABLE `referencia_marca`
  MODIFY `id_referencia` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `tipo_trabajo`
--
ALTER TABLE `tipo_trabajo`
  MODIFY `id_tipo` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `ventas`
--
ALTER TABLE `ventas`
  MODIFY `id_venta` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `venta_items`
--
ALTER TABLE `venta_items`
  MODIFY `id_item` int(11) NOT NULL AUTO_INCREMENT;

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
