<?php
session_start();
header('Content-Type: application/json');
require_once __DIR__ . '/../../conecct/conex.php';
$db = new Database();
$conexion = $db->conectar();

// Establecer variable para triggers
$id_admin_actual = $_SESSION['id_documento'] ?? 'sistema';
$stmt_sv = $conexion->prepare("SET @current_admin_id = ?");
$stmt_sv->execute([$id_admin_actual]);

$accion = $_GET['accion'] ?? $_POST['accion'] ?? '';
try {
    if ($accion === 'buscar_productos') {
        $termino = $_GET['termino'] ?? '';
        $like = '%' . $termino . '%';
        $stmt = $conexion->prepare("SELECT id_producto, nombre, ean13, precio_venta_cop, en_stock FROM productos WHERE nombre LIKE :t OR ean13 LIKE :e ORDER BY nombre LIMIT 20");
        $stmt->execute([':t' => $like, ':e' => $termino . '%']);
        echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));
        exit;
    }

    if ($accion === 'buscar_clientes') {
        $termino = $_GET['termino'] ?? '';
        if (strlen($termino) < 2) {
            echo json_encode([]);
            exit;
        }
        $like = '%' . $termino . '%';
        $stmt = $conexion->prepare("SELECT id_documento_cli, nombre, telefono FROM clientes WHERE nombre LIKE ? OR CAST(id_documento_cli AS CHAR) LIKE ? ORDER BY nombre ASC LIMIT 20");
        $stmt->execute([$like, $like]);
        echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));
        exit;
    }

    // Obtener venta + items (para ver o editar)
    if ($accion === 'obtener_venta') {
        $id = intval($_GET['id'] ?? 0);
        if ($id <= 0) {
            echo json_encode([]);
            exit;
        }
        $stmt = $conexion->prepare("SELECT v.*, c.nombre AS cliente FROM ventas v LEFT JOIN clientes c ON v.id_documento_cli = c.id_documento_cli WHERE v.id_venta = :id LIMIT 1");
        $stmt->execute([':id' => $id]);
        $main = $stmt->fetch(PDO::FETCH_ASSOC);
        $stmt2 = $conexion->prepare("SELECT vi.*, p.nombre, p.ean13 FROM venta_items vi LEFT JOIN productos p ON vi.id_producto = p.id_producto WHERE vi.id_venta = :id");
        $stmt2->execute([':id' => $id]);
        $items = $stmt2->fetchAll(PDO::FETCH_ASSOC);
        echo json_encode(['main' => $main, 'items' => $items]);
        exit;
    }

    if ($accion === 'guardar_venta') {
        $raw = file_get_contents('php://input');
        $data = json_decode($raw, true) ?: $_POST;
        $productos = $data['productos'] ?? [];

        // Validar que el cliente sea obligatorio
        if (empty($data['id_documento_cli'])) {
            throw new Exception('El cliente es obligatorio para registrar una venta.');
        }

        if (empty($productos)) throw new Exception('No hay productos para procesar.');

        $conexion->beginTransaction();

        // calcular total si no viene
        $total = isset($data['total']) ? floatval($data['total']) : 0;
        if ($total <= 0) {
            $total = 0;
            foreach ($productos as $p) $total += floatval($p['subtotal'] ?? ($p['cantidad'] * $p['precio_unitario']));
        }

        // generar codigo venta
        $codigo = 'V-' . date('YmdHis') . '-' . substr(uniqid(), -5);

        // Verificar que el cliente existe en la BD
        $stmtCheckCliente = $conexion->prepare("SELECT id_documento_cli FROM clientes WHERE id_documento_cli = :id_doc");
        $stmtCheckCliente->execute([':id_doc' => $data['id_documento_cli']]);
        if (!$stmtCheckCliente->fetch()) {
            throw new Exception('El cliente seleccionado no existe.');
        }

        // insertar venta (con id_documento_cli obligatorio)
        $stmtIns = $conexion->prepare("INSERT INTO ventas (codigo_venta, fecha_venta, total, id_admin, id_documento_cli) VALUES (:codigo, NOW(), :total, :id_admin, :id_documento_cli)");
        $id_admin = $_SESSION['id_documento'] ?? null;
        $stmtIns->execute([
            ':codigo' => $codigo,
            ':total' => $total,
            ':id_admin' => $id_admin,
            ':id_documento_cli' => $data['id_documento_cli']
        ]);
        $id_venta = $conexion->lastInsertId();
        if (!$id_venta) throw new Exception('No se pudo crear la venta.');

        // preparar statements
        $stmtItem = $conexion->prepare("INSERT INTO venta_items (id_venta, id_producto, cantidad, precio_unitario, subtotal) VALUES (:id_venta, :id_producto, :cantidad, :precio_unitario, :subtotal)");
        $stmtStock = $conexion->prepare("SELECT en_stock FROM productos WHERE id_producto = :id_producto FOR UPDATE");
        $stmtUpdate = $conexion->prepare("UPDATE productos SET en_stock = en_stock - :cantidad WHERE id_producto = :id_producto");

        foreach ($productos as $p) {
            $id_prod = intval($p['id_producto']);
            $cant = intval($p['cantidad']);
            $precio_unit = floatval($p['precio_unitario']);
            $subtotal = floatval($p['subtotal'] ?? ($cant * $precio_unit));

            // lock + verificar stock
            $stmtStock->execute([':id_producto' => $id_prod]);
            $row = $stmtStock->fetch(PDO::FETCH_ASSOC);
            if ($row === false) throw new Exception("Producto ID {$id_prod} no existe.");
            $stock_actual = intval($row['en_stock']);
            if ($stock_actual < $cant) throw new Exception("Stock insuficiente para producto ID {$id_prod}.");

            // insertar item y actualizar stock
            $stmtItem->execute([
                ':id_venta' => $id_venta,
                ':id_producto' => $id_prod,
                ':cantidad' => $cant,
                ':precio_unitario' => $precio_unit,
                ':subtotal' => $subtotal
            ]);
            $stmtUpdate->execute([':cantidad' => $cant, ':id_producto' => $id_prod]);
        }

        $conexion->commit();
        echo json_encode(['success' => true, 'message' => 'Venta registrada exitosamente', 'id_venta' => $id_venta]);
        exit;
    }

    // Actualizar venta: sólo fecha/observaciones/productos (ajusta stock)
    if ($accion === 'actualizar_venta') {
        $id = intval($_GET['id'] ?? 0);
        $raw = file_get_contents('php://input');
        $data = json_decode($raw, true) ?: $_POST;
        if ($id <= 0) throw new Exception('ID de venta inválido.');
        $productos = $data['productos'] ?? [];
        if (empty($productos)) throw new Exception('No hay productos.');

        $conexion->beginTransaction();
        // Obtener items actuales para revertir stock
        $stmtOld = $conexion->prepare("SELECT id_producto, cantidad FROM venta_items WHERE id_venta = :id");
        $stmtOld->execute([':id' => $id]);
        $oldItems = $stmtOld->fetchAll(PDO::FETCH_ASSOC);
        $stmtInc = $conexion->prepare("UPDATE productos SET en_stock = en_stock + :cantidad WHERE id_producto = :id_producto");
        foreach ($oldItems as $oi) {
            $stmtInc->execute([':cantidad' => intval($oi['cantidad']), ':id_producto' => $oi['id_producto']]);
        }
        // Borrar items antiguos
        $stmtDel = $conexion->prepare("DELETE FROM venta_items WHERE id_venta = :id");
        $stmtDel->execute([':id' => $id]);

        // Calcular total y reinsertar items validando stock
        $total = 0;
        $stmtStock = $conexion->prepare("SELECT en_stock FROM productos WHERE id_producto = :id_producto FOR UPDATE");
        $stmtInsItem = $conexion->prepare("INSERT INTO venta_items (id_venta, id_producto, cantidad, precio_unitario, subtotal) VALUES (:id_venta, :id_producto, :cantidad, :precio_unitario, :subtotal)");
        $stmtDec = $conexion->prepare("UPDATE productos SET en_stock = en_stock - :cantidad WHERE id_producto = :id_producto");
        foreach ($productos as $p) {
            $id_prod = intval($p['id_producto']);
            $cant = intval($p['cantidad']);
            $precio = floatval($p['precio_unitario']);
            $subtotal = floatval($p['subtotal'] ?? $precio * $cant);
            $stmtStock->execute([':id_producto' => $id_prod]);
            $row = $stmtStock->fetch(PDO::FETCH_ASSOC);
            if ($row === false) throw new Exception("Producto ID $id_prod no existe.");
            $stock_actual = intval($row['en_stock']);
            if ($stock_actual < $cant) throw new Exception("Stock insuficiente para producto ID $id_prod.");
            $stmtInsItem->execute([':id_venta' => $id, ':id_producto' => $id_prod, ':cantidad' => $cant, ':precio_unitario' => $precio, ':subtotal' => $subtotal]);
            $stmtDec->execute([':cantidad' => $cant, ':id_producto' => $id_prod]);
            $total += $subtotal;
        }
        // Actualizar datos de la venta (total / observaciones si vienen)
        $stmtUpd = $conexion->prepare("UPDATE ventas SET total = :total, observaciones = :obs, fecha_venta = NOW() WHERE id_venta = :id");
        $stmtUpd->execute([':total' => $total, ':obs' => $data['observaciones'] ?? null, ':id' => $id]);
        $conexion->commit();
        echo json_encode(['success' => true, 'message' => 'Venta actualizada', 'id_venta' => $id]);
        exit;
    }

    // Eliminar venta (revertir stock y borrar)
    if ($accion === 'eliminar_venta') {
        $id = intval($_POST['id'] ?? $_GET['id'] ?? 0);
        if ($id <= 0) throw new Exception('ID inválido.');
        $conexion->beginTransaction();
        // revertir stock
        $stmtItems = $conexion->prepare("SELECT id_producto, cantidad FROM venta_items WHERE id_venta = :id");
        $stmtItems->execute([':id' => $id]);
        $items = $stmtItems->fetchAll(PDO::FETCH_ASSOC);
        $stmtInc = $conexion->prepare("UPDATE productos SET en_stock = en_stock + :cantidad WHERE id_producto = :id_producto");
        foreach ($items as $it) {
            $stmtInc->execute([':cantidad' => intval($it['cantidad']), ':id_producto' => $it['id_producto']]);
        }
        // borrar items y venta
        $stmtDelItems = $conexion->prepare("DELETE FROM venta_items WHERE id_venta = :id");
        $stmtDelItems->execute([':id' => $id]);
        $stmtDelVenta = $conexion->prepare("DELETE FROM ventas WHERE id_venta = :id");
        $stmtDelVenta->execute([':id' => $id]);
        $conexion->commit();
        echo json_encode(['success' => true, 'message' => 'Venta eliminada.']);
        exit;
    }

    if ($accion === 'reporte') {
        // Listar ventas para reportes
        $busqueda = $_POST['busqueda'] ?? $_GET['busqueda'] ?? '';
        $fecha_inicio = $_POST['inicio'] ?? $_GET['inicio'] ?? '';
        $fecha_fin = $_POST['fin'] ?? $_GET['fin'] ?? '';

        $sql = "SELECT v.id_venta, v.codigo_venta, v.fecha_venta, v.total, c.nombre AS cliente
                FROM ventas v
                LEFT JOIN clientes c ON v.id_documento_cli = c.id_documento_cli
                WHERE 1=1";
        $params = [];

        if ($busqueda !== '') {
            $sql .= " AND (v.codigo_venta LIKE :busqueda OR c.nombre LIKE :busqueda_cliente)";
            $params[':busqueda'] = "%$busqueda%";
            $params[':busqueda_cliente'] = "%$busqueda%";
        }

        if ($fecha_inicio) {
            $sql .= " AND DATE(v.fecha_venta) >= :fecha_inicio";
            $params[':fecha_inicio'] = $fecha_inicio;
        }

        if ($fecha_fin) {
            $sql .= " AND DATE(v.fecha_venta) <= :fecha_fin";
            $params[':fecha_fin'] = $fecha_fin;
        }

        $sql .= " ORDER BY v.fecha_venta DESC LIMIT 5000";
        $stmt = $conexion->prepare($sql);
        $stmt->execute($params);
        $datos = $stmt->fetchAll(PDO::FETCH_ASSOC);

        foreach ($datos as &$row) {
            $row['fecha_venta'] = isset($row['fecha_venta']) ? date('Y-m-d H:i', strtotime($row['fecha_venta'])) : '-';
            $row['cliente'] = $row['cliente'] ?? 'Consumidor';
            $row['total'] = floatval($row['total'] ?? 0);
        }

        echo json_encode($datos);
        exit;
    }

    echo json_encode(['success' => false, 'message' => 'Acción inválida.']);
} catch (Exception $e) {
    if ($conexion->inTransaction()) $conexion->rollBack();
    echo json_encode(['success' => false, 'message' => $e->getMessage()]);
}
