<?php
// Endpoint AJAX para Productos: listar, deshabilitar, habilitar, crear
require_once __DIR__ . '/../../conecct/conex.php';

// Función reutilizable para generar EAN-13
function generarEAN13($conexion)
{
    // Leer prefijo y código empresa del .env o usar valores por defecto
    $prefijo_ean = getenv('PREFIJO_EAN_COLOMBIA') ?: '770';  // Colombia
    $codigo_empresa = getenv('CODIGO_EAN_EMPRESA') ?: '123'; // Código empresa

    // Obtener el último ID de producto para incremento secuencial
    $stmt = $conexion->query("SELECT MAX(id_producto) as max_id FROM productos");
    $row = $stmt->fetch(PDO::FETCH_ASSOC);
    $next_id = intval($row['max_id'] ?? 0) + 1;

    // Construir base del EAN: PREFIJO (3) + EMPRESA (3) + ID_SECUENCIAL (6) = 12 dígitos
    $base_ean = $prefijo_ean . $codigo_empresa . str_pad($next_id, 6, '0', STR_PAD_LEFT);

    // Calcular dígito verificador (EAN-13 usa módulo 10)
    $suma = 0;
    for ($i = 0; $i < 12; $i++) {
        $digito = intval($base_ean[$i]);
        $peso = ($i % 2 == 0) ? 1 : 3; // Pesos alternados 1,3,1,3...
        $suma += $digito * $peso;
    }
    $digito_verificador = (10 - ($suma % 10)) % 10;
    $ean13_completo = $base_ean . $digito_verificador;

    return $ean13_completo;
}

$db = new Database();
$conexion = $db->conectar();

$accion = $_REQUEST['accion'] ?? '';

header('Content-Type: application/json; charset=utf-8');

try {
    if ($accion === 'listar') {
        $search = $_GET['searchTerm'] ?? '';
        $fecha_inicio = $_GET['fecha_inicio'] ?? '';
        $fecha_fin = $_GET['fecha_fin'] ?? '';
        $precio_min = $_GET['precio_min'] ?? '';
        $precio_max = $_GET['precio_max'] ?? '';

        // Usar nombre_estado (según tu esquema)
        $sql = "SELECT p.id_producto, p.nombre, p.ean13, p.precio_venta_cop, p.en_stock, p.fecha_creacion, ep.nombre_estado AS estado_texto, p.id_estado
                FROM productos p
                LEFT JOIN estado_producto ep ON p.id_estado = ep.id_estado
                WHERE 1=1";
        $params = [];

        if ($search !== '') {
            $sql .= " AND (p.nombre LIKE :term OR p.ean13 LIKE :term_ean)";
            $params[':term'] = "%$search%";
            $params[':term_ean'] = "%$search%";
        }
        if ($fecha_inicio) {
            $sql .= " AND DATE(p.fecha_creacion) >= :fi";
            $params[':fi'] = $fecha_inicio;
        }
        if ($fecha_fin) {
            $sql .= " AND DATE(p.fecha_creacion) <= :ff";
            $params[':ff'] = $fecha_fin;
        }
        if ($precio_min !== '') {
            $sql .= " AND p.precio_venta_cop >= :pmin";
            $params[':pmin'] = $precio_min;
        }
        if ($precio_max !== '') {
            $sql .= " AND p.precio_venta_cop <= :pmax";
            $params[':pmax'] = $precio_max;
        }

        $sql .= " ORDER BY p.nombre ASC LIMIT 1000";
        $stmt = $conexion->prepare($sql);
        $stmt->execute($params);
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

        foreach ($rows as &$r) {
            $r['fecha_creacion'] = isset($r['fecha_creacion']) ? date('Y-m-d', strtotime($r['fecha_creacion'])) : '';
            // Normalizar valores que DataTable espera
            if (!isset($r['estado_texto']) || $r['estado_texto'] === null) $r['estado_texto'] = 'Sin estado';
            if (!isset($r['en_stock'])) $r['en_stock'] = '-';
        }
        echo json_encode($rows);
        exit;
    }

    if ($accion === 'obtener') {
        $id = intval($_GET['id_producto'] ?? $_POST['id_producto'] ?? 0);
        if ($id <= 0) throw new Exception('ID inválido.');
        $stmt = $conexion->prepare("SELECT id_producto, nombre, ean13, precio_venta_cop, en_stock, fecha_creacion, id_estado FROM productos WHERE id_producto = :id LIMIT 1");
        $stmt->execute([':id' => $id]);
        $producto = $stmt->fetch(PDO::FETCH_ASSOC);
        if (!$producto) {
            echo json_encode(['success' => false, 'message' => 'Producto no encontrado.']);
            exit;
        }
        // Obtener lista de estados
        $stmt2 = $conexion->query("SELECT id_estado, nombre_estado FROM estado_producto ORDER BY nombre_estado ASC");
        $estados = $stmt2->fetchAll(PDO::FETCH_ASSOC);
        echo json_encode(['success' => true, 'producto' => $producto, 'estados' => $estados]);
        exit;
    }

    if ($accion === 'editar') {
        $id = intval($_POST['id_producto'] ?? 0);
        $nombre_in = isset($_POST['nombre']) ? trim($_POST['nombre']) : null;
        // aceptar ambos nombres de campo que puede enviar el frontend
        $precio_in = isset($_POST['precio_venta_cop']) ? $_POST['precio_venta_cop'] : (isset($_POST['precio']) ? $_POST['precio'] : null);
        $estado_in = isset($_POST['estado_id']) ? intval($_POST['estado_id']) : (isset($_POST['id_estado']) ? intval($_POST['id_estado']) : null);

        if ($id <= 0) throw new Exception('ID inválido.');

        // Obtener datos actuales del producto
        $stmt0 = $conexion->prepare("SELECT id_producto, nombre, precio_venta_cop, id_estado FROM productos WHERE id_producto = :id LIMIT 1");
        $stmt0->execute([':id' => $id]);
        $producto_actual = $stmt0->fetch(PDO::FETCH_ASSOC);
        if (!$producto_actual) throw new Exception('Producto no encontrado.');

        // Decidir nuevos valores: si el campo viene nulo => mantener actual
        $nuevo_nombre = ($nombre_in !== null && $nombre_in !== '') ? $nombre_in : $producto_actual['nombre'];
        $nuevo_precio = ($precio_in !== null && $precio_in !== '') ? $precio_in : $producto_actual['precio_venta_cop'];
        $nuevo_estado = ($estado_in !== null && intval($estado_in) > 0) ? intval($estado_in) : intval($producto_actual['id_estado']);

        // Si no hay cambios reales, retornar ok indicando que no se realizaron cambios
        if (
            $nuevo_nombre === $producto_actual['nombre'] &&
            (string)$nuevo_precio === (string)$producto_actual['precio_venta_cop'] &&
            $nuevo_estado === intval($producto_actual['id_estado'])
        ) {
            echo json_encode(['success' => true, 'message' => 'No se realizaron cambios.']);
            exit;
        }

        // Ejecutar update con los valores decididos
        $stmt = $conexion->prepare("UPDATE productos SET nombre = :nombre, precio_venta_cop = :precio, id_estado = :estado WHERE id_producto = :id");
        $stmt->execute([
            ':nombre' => $nuevo_nombre,
            ':precio' => $nuevo_precio,
            ':estado' => $nuevo_estado,
            ':id' => $id
        ]);

        echo json_encode(['success' => true, 'message' => 'Producto actualizado correctamente.']);
        exit;
    }

    if ($accion === 'deshabilitar' || $accion === 'habilitar') {
        $id = intval($_POST['id_producto'] ?? 0);
        if ($id <= 0) throw new Exception('ID inválido.');

        // Buscar nombre_estado correcto según acción
        $targetEstado = $accion === 'deshabilitar' ? 'Deshabilitado' : 'Disponible';

        // Buscar id_estado por nombre_estado (case-insensitive)
        $stmt = $conexion->prepare("SELECT id_estado FROM estado_producto WHERE LOWER(nombre_estado) = LOWER(:estado) LIMIT 1");
        $stmt->execute([':estado' => $targetEstado]);
        $fila = $stmt->fetch(PDO::FETCH_ASSOC);
        $id_estado = $fila ? intval($fila['id_estado']) : null;

        if ($id_estado === null) {
            // Crear estado si no existe (solo nombre_estado requerido)
            $stmtIns = $conexion->prepare("INSERT INTO estado_producto (nombre_estado, descripcion, fecha_creacion) VALUES (:nombre, :desc, NOW())");
            $desc = $accion === 'deshabilitar' ? 'Estado creado automáticamente: Deshabilitado' : 'Estado creado automáticamente: Disponible';
            $stmtIns->execute([':nombre' => $targetEstado, ':desc' => $desc]);
            $id_estado = $conexion->lastInsertId();
        }

        $stmtUpd = $conexion->prepare("UPDATE productos SET id_estado = :id_estado WHERE id_producto = :id");
        $stmtUpd->execute([':id_estado' => $id_estado, ':id' => $id]);

        echo json_encode(['success' => true, 'message' => $accion === 'deshabilitar' ? 'Producto deshabilitado correctamente.' : 'Producto habilitado correctamente.']);
        exit;
    }

    if ($accion === 'estados') {
        // Devuelve arreglo simple de estados para poblar selects
        $stmt = $conexion->query("SELECT id_estado, nombre_estado FROM estado_producto ORDER BY nombre_estado ASC");
        $estados = $stmt->fetchAll(PDO::FETCH_ASSOC);
        echo json_encode($estados);
        exit;
    }

    if ($accion === 'crear') {
        // Crear nuevo producto
        $nombre = isset($_POST['nombre']) ? trim($_POST['nombre']) : '';
        $ean = isset($_POST['ean13']) ? trim($_POST['ean13']) : '';
        $precio = isset($_POST['precio_venta_cop']) ? $_POST['precio_venta_cop'] : null;
        $en_stock = isset($_POST['en_stock']) ? intval($_POST['en_stock']) : 0;
        $estado_id = isset($_POST['id_estado']) ? intval($_POST['id_estado']) : null;

        if ($nombre === '' || $precio === null || $precio === '') {
            echo json_encode(['success' => false, 'message' => 'Nombre y precio son obligatorios.']);
            exit;
        }

        // === GENERAR EAN AUTOMÁTICAMENTE SI NO SE PROPORCIONA ===
        if ($ean === '' || $ean === null) {
            $ean = generarEAN13($conexion);
        } else {
            // Validar que el EAN no exista ya
            $stmtCheck = $conexion->prepare("SELECT id_producto FROM productos WHERE ean13 = :ean LIMIT 1");
            $stmtCheck->execute([':ean' => $ean]);
            if ($stmtCheck->fetch()) {
                echo json_encode(['success' => false, 'message' => 'El EAN-13 proporcionado ya existe en el sistema.']);
                exit;
            }
        }

        // Si no se envió estado, intentar usar 'Disponible' o crearla
        if (!$estado_id || $estado_id <= 0) {
            $stmt = $conexion->prepare("SELECT id_estado FROM estado_producto WHERE LOWER(nombre_estado) = LOWER(:n) LIMIT 1");
            $stmt->execute([':n' => 'Disponible']);
            $f = $stmt->fetch(PDO::FETCH_ASSOC);
            if ($f && isset($f['id_estado'])) $estado_id = intval($f['id_estado']);
            else {
                $stmtIns = $conexion->prepare("INSERT INTO estado_producto (nombre_estado, descripcion, fecha_creacion) VALUES (:n, :d, NOW())");
                $stmtIns->execute([':n' => 'Disponible', ':d' => 'Estado por defecto creado automáticamente']);
                $estado_id = $conexion->lastInsertId();
            }
        }

        $stmt = $conexion->prepare("INSERT INTO productos (nombre, ean13, precio_venta_cop, en_stock, fecha_creacion, id_estado) VALUES (:nombre, :ean, :precio, :stock, NOW(), :estado)");
        $stmt->execute([
            ':nombre' => $nombre,
            ':ean' => $ean,
            ':precio' => $precio,
            ':stock' => $en_stock,
            ':estado' => $estado_id
        ]);

        $newId = $conexion->lastInsertId();
        echo json_encode(['success' => true, 'message' => 'Producto creado correctamente.', 'id_producto' => $newId, 'ean13_generado' => $ean]);
        exit;
    }

    if ($accion === 'reporte') {
        // Listar productos para reportes (igual que 'listar' pero sin DataTables)
        $search = $_POST['busqueda'] ?? $_GET['busqueda'] ?? '';
        $fecha_inicio = $_POST['inicio'] ?? $_GET['inicio'] ?? '';
        $fecha_fin = $_POST['fin'] ?? $_GET['fin'] ?? '';
        $precio_min = $_POST['rango_inicio'] ?? $_GET['rango_inicio'] ?? '';
        $precio_max = $_POST['rango_fin'] ?? $_GET['rango_fin'] ?? '';

        $sql = "SELECT p.id_producto, p.nombre, p.ean13, p.precio_venta_cop, p.en_stock, p.fecha_creacion, ep.nombre_estado AS estado_texto, p.id_estado
                FROM productos p
                LEFT JOIN estado_producto ep ON p.id_estado = ep.id_estado
                WHERE 1=1";
        $params = [];

        if ($search !== '') {
            $sql .= " AND (p.nombre LIKE :term OR p.ean13 LIKE :term_ean)";
            $params[':term'] = "%$search%";
            $params[':term_ean'] = "%$search%";
        }
        if ($fecha_inicio) {
            $sql .= " AND DATE(p.fecha_creacion) >= :fi";
            $params[':fi'] = $fecha_inicio;
        }
        if ($fecha_fin) {
            $sql .= " AND DATE(p.fecha_creacion) <= :ff";
            $params[':ff'] = $fecha_fin;
        }
        if ($precio_min !== '') {
            $sql .= " AND p.precio_venta_cop >= :pmin";
            $params[':pmin'] = $precio_min;
        }
        if ($precio_max !== '') {
            $sql .= " AND p.precio_venta_cop <= :pmax";
            $params[':pmax'] = $precio_max;
        }

        $sql .= " ORDER BY p.fecha_creacion DESC LIMIT 5000";
        $stmt = $conexion->prepare($sql);
        $stmt->execute($params);
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

        foreach ($rows as &$r) {
            $r['fecha_creacion'] = isset($r['fecha_creacion']) ? date('Y-m-d', strtotime($r['fecha_creacion'])) : '';
            if (!isset($r['estado_texto']) || $r['estado_texto'] === null) $r['estado_texto'] = 'Sin estado';
            if (!isset($r['en_stock'])) $r['en_stock'] = 0;
        }
        echo json_encode($rows);
        exit;
    }

    echo json_encode(['success' => false, 'message' => 'Acción no reconocida.']);
} catch (Exception $e) {
    error_log("procesar_producto error: " . $e->getMessage());
    echo json_encode(['success' => false, 'message' => 'Error: ' . $e->getMessage()]);
}
