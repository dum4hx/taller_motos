<?php
// Iniciar la sesión para acceder a las variables de sesión del administrador.
session_start();
// Definir la cabecera para asegurar que la respuesta siempre sea interpretada como JSON por el navegador.
header('Content-Type: application/json');

// Incluir el archivo de conexión a la base de datos y configuración.
require_once __DIR__ . '/../../conecct/conex.php';

// Instanciar la conexión a la base de datos (PDO).
$db = new Database();
$conexion = $db->conectar();

/**
 * --- Auditoría con Triggers ---
 * Establece una variable de sesión a nivel de la conexión de MySQL (@current_admin_id).
 * Esta variable es "visible" para los Triggers de la base de datos durante toda la ejecución de este script.
 * Permite que los triggers registren qué administrador realizó cada acción (INSERT, UPDATE, DELETE).
 */
$id_admin_actual = $_SESSION['id_documento'] ?? 'sistema';
$stmt_session_var = $conexion->prepare("SET @current_admin_id = ?");
$stmt_session_var->execute([$id_admin_actual]);

// antes del switch, inicializar variable de productos para garantizar que siempre exista en la respuesta
$productos = [];

// Determina la operación a realizar basándose en el parámetro 'accion' enviado por AJAX.
// Usa el operador de fusión de null (??) para evitar errores si el parámetro no se envía.
$accion = $_POST['accion'] ?? $_GET['accion'] ?? '';

switch ($accion) {
    /**
     * --- Caso para Agregar y Actualizar Mantenimientos ---
     * Se agrupan porque comparten gran parte de la lógica, como la validación y la inserción de detalles.
     * Se utiliza una transacción de base de datos para garantizar la atomicidad de la operación:
     * o se guardan todos los datos (en 'mantenimientos' y 'detalle_mantenimientos'), o no se guarda nada.
     */


    case 'agregar':
    case 'actualizar':
        // Inicia una transacción. Desactiva el autocommit de la base de datos.
        $conexion->beginTransaction();
        try {
            // Validación de datos principales del formulario. Si falta alguno, se lanza una excepción.
            if (empty($_POST['id_placa']) || empty($_POST['fecha_realizo']) || !isset($_POST['kilometraje'])) {
                throw new Exception('Faltan datos generales (placa, fecha, kilometraje).');
            }
            // Los detalles de los trabajos vienen como una cadena JSON desde JavaScript.
            // json_decode la convierte en un array asociativo de PHP.
            $detalles = json_decode($_POST['detalles'] ?? '[]', true);
            if (empty($detalles)) {
                throw new Exception('Debe agregar al menos un trabajo realizado.');
            }

            // Decodificar productos si vienen por FormData (campo 'productos')
            $productos_json = $_POST['productos'] ?? '[]';
            $decoded_productos = json_decode($productos_json, true);
            if (is_array($decoded_productos)) $productos = $decoded_productos;

            if ($accion === 'agregar') {
                // Si es un nuevo registro, se prepara un INSERT en la tabla principal 'mantenimientos'.
                $stmt = $conexion->prepare("INSERT INTO mantenimientos (fecha_realizo, kilometraje, total, observaciones_entrada, observaciones_salida, id_placa) VALUES (:fecha, :km, :total, :obs_in, :obs_out, :placa)");
                $stmt->execute([
                    ':fecha' => $_POST['fecha_realizo'],
                    ':km' => $_POST['kilometraje'],
                    ':total' => $_POST['total'],
                    ':obs_in' => $_POST['observaciones_entrada'],
                    ':obs_out' => $_POST['observaciones_salida'],
                    ':placa' => $_POST['id_placa']
                ]);
                // Se recupera el ID auto-generado del mantenimiento que acabamos de crear.
                $id_mantenimiento = $conexion->lastInsertId();
            } else { // Si la acción es 'actualizar'
                // Se prepara un UPDATE en la tabla principal.
                $id_mantenimiento = intval($_POST['id_mantenimientos']);
                $stmt = $conexion->prepare("UPDATE mantenimientos SET fecha_realizo=:fecha, kilometraje=:km, total=:total, observaciones_entrada=:obs_in, observaciones_salida=:obs_out, id_placa=:placa WHERE id_mantenimientos=:id");
                $stmt->execute([
                    ':fecha' => $_POST['fecha_realizo'],
                    ':km' => $_POST['kilometraje'],
                    ':total' => $_POST['total'],
                    ':obs_in' => $_POST['observaciones_entrada'],
                    ':obs_out' => $_POST['observaciones_salida'],
                    ':placa' => $_POST['id_placa'],
                    ':id' => $id_mantenimiento
                ]);

                // CRUCIAL para editar: Antes de insertar los nuevos detalles,
                // borramos todos los detalles antiguos asociados a este mantenimiento para evitar duplicados.
                $stmt_delete = $conexion->prepare("DELETE FROM detalle_mantenimientos WHERE id_mantenimiento = :id");
                $stmt_delete->execute([':id' => $id_mantenimiento]);
            }

            // Si el ID es 0, significa que la operación anterior falló. Lanzamos una excepción para activar el rollback.
            if ($id_mantenimiento == 0) throw new Exception('No se pudo procesar el registro de mantenimiento.');


            // Bucle para insertar cada uno de los detalles en la tabla 'detalle_mantenimientos'.
            // Esta tabla une el mantenimiento con los tipos de trabajo.
            $stmt_detail = $conexion->prepare("INSERT INTO detalle_mantenimientos (id_tipo_trabajo, cantidad, subtotal, id_mantenimiento) VALUES (:id_tipo, :cant, :subtotal, :id_mant)");
            foreach ($detalles as $detalle) {
                $stmt_detail->execute([
                    ':id_tipo' => $detalle['id_tipo'],
                    ':cant' => $detalle['cantidad'],
                    ':subtotal' => $detalle['subtotal'],
                    ':id_mant' => $id_mantenimiento
                ]);
            }

            // Si todas las consultas (INSERT/UPDATE y los INSERT de detalles) se ejecutaron sin errores,
            // se confirman permanentemente los cambios en la base de datos.
            $conexion->commit();
            $message = $accion === 'agregar' ? 'registrado' : 'actualizado';
            // Incluir siempre 'productos' en la respuesta
            echo json_encode(['status' => 'success', 'message' => "Mantenimiento $message con éxito.", 'productos' => $productos]);
        } catch (Exception $e) {
            // Si cualquier consulta dentro del bloque 'try' falla, se revierte toda la transacción.
            // Ningún cambio se guardará en la base de datos. 
            $conexion->rollBack();
            // Se devuelve un mensaje de error claro al frontend.
            echo json_encode(['status' => 'error', 'message' => 'Error al procesar: ' . $e->getMessage(), 'productos' => $productos]);
        }
        break;

    /**
     * --- Caso para Obtener un Mantenimiento Completo ---
     * Utilizado al abrir el modal de "Editar". Devuelve los datos principales del mantenimiento
     * y un array con todos sus detalles para poder poblar el formulario.
     */
    case 'obtener_mantenimiento':
        $id = intval($_GET['id'] ?? 0);

        if ($id <= 0) {
            echo json_encode(['error' => 'ID de mantenimiento inválido']);
            break;
        }

        // CONSULTA 1: Datos principales del mantenimiento con joins necesarios
        $stmt_main = $conexion->prepare("
            SELECT 
                m.id_mantenimientos,
                m.id_placa,
                m.fecha_realizo,
                m.kilometraje,
                m.total,
                m.observaciones_entrada,
                m.observaciones_salida,
                c.nombre AS nombre_cliente,
                ci.cilindraje
            FROM mantenimientos m
            INNER JOIN motos mo ON m.id_placa = mo.id_placa
            INNER JOIN clientes c ON mo.id_documento_cli = c.id_documento_cli
            INNER JOIN cilindraje ci ON mo.id_cilindraje = ci.id_cc
            WHERE m.id_mantenimientos = :id
            LIMIT 1
        ");
        $stmt_main->execute([':id' => $id]);
        $mantenimiento = $stmt_main->fetch(PDO::FETCH_ASSOC);

        if (!$mantenimiento) {
            echo json_encode(['error' => 'Mantenimiento no encontrado']);
            break;
        }

        // CONSULTA 2: Detalles (trabajos realizados)
        $stmt_details = $conexion->prepare("
            SELECT 
                dm.id_detalle,
                dm.cantidad,
                dm.id_tipo_trabajo AS id_tipo,
                dm.subtotal,
                tt.detalle,
                tt.precio_unitario
            FROM detalle_mantenimientos dm
            INNER JOIN tipo_trabajo tt ON dm.id_tipo_trabajo = tt.id_tipo
            WHERE dm.id_mantenimiento = :id
            ORDER BY dm.id_detalle ASC
        ");
        $stmt_details->execute([':id' => $id]);
        $detalles = $stmt_details->fetchAll(PDO::FETCH_ASSOC);

        // CONSULTA 3: Productos (a través de venta_items relacionados con la venta del mantenimiento)
        $productos = [];

        $stmt_venta = $conexion->prepare("
            SELECT v.id_venta
            FROM ventas v
            WHERE v.id_mantenimiento = :id
            ORDER BY v.fecha_venta DESC
            LIMIT 1
        ");

        $stmt_venta->execute([':id' => $id]);
        $venta_row = $stmt_venta->fetch(PDO::FETCH_ASSOC);

        if ($venta_row && !empty($venta_row['id_venta'])) {
            $stmt_productos = $conexion->prepare("
                SELECT 
                    vi.id_item,
                    vi.id_producto,
                    vi.cantidad,
                    vi.precio_unitario,
                    vi.subtotal,
                    p.nombre,
                    p.ean13,
                    p.precio_venta_cop,
                    p.en_stock
                FROM venta_items vi
                INNER JOIN productos p ON vi.id_producto = p.id_producto
                WHERE vi.id_venta = :id_venta
                ORDER BY vi.id_item ASC
            ");

            $stmt_productos->execute([':id_venta' => $venta_row['id_venta']]);
            $productos = $stmt_productos->fetchAll(PDO::FETCH_ASSOC);
        }

        echo json_encode([
            'main' => $mantenimiento,
            'details' => $detalles,
            'productos' => $productos
        ]);
        break;

    /**
     * --- Caso para Obtener SOLO los Productos (para modal Ver Detalles) ---
     * Utilizado por el modal "Ver Detalles" para mostrar la lista de productos utilizados.
     */
    case 'obtener_productos':
        $id = intval($_GET['id'] ?? 0);

        if ($id <= 0) {
            echo json_encode(['error' => 'ID de mantenimiento inválido']);
            break;
        }

        // Obtener la venta asociada al mantenimiento (la más reciente por si hay múltiples)
        $stmt_venta = $conexion->prepare("
            SELECT v.id_venta
            FROM ventas v
            WHERE v.id_mantenimiento = :id
            ORDER BY v.fecha_venta DESC
            LIMIT 1
        ");
        $stmt_venta->execute([':id' => $id]);
        $venta_row = $stmt_venta->fetch(PDO::FETCH_ASSOC);

        $productos = [];

        if ($venta_row && !empty($venta_row['id_venta'])) {
            $stmt = $conexion->prepare("
                SELECT 
                    vi.id_item,
                    vi.id_producto,
                    vi.cantidad,
                    vi.precio_unitario,
                    vi.subtotal,
                    p.nombre,
                    p.ean13,
                    p.precio_venta_cop,
                    p.en_stock
                FROM venta_items vi
                INNER JOIN productos p ON vi.id_producto = p.id_producto
                WHERE vi.id_venta = :id_venta
                ORDER BY vi.id_item ASC
            ");
            $stmt->execute([':id_venta' => $venta_row['id_venta']]);
            $productos = $stmt->fetchAll(PDO::FETCH_ASSOC);
        }

        echo json_encode($productos);
        break;

    /**
     * --- Caso para el Buscador Dinámico de Motos ---
     * Busca en la tabla 'motos' por placa o por nombre de cliente.
     * Utiliza JOINs para devolver también el nombre del cliente y el cilindraje de la moto,
     * datos necesarios para el frontend.
     */
    case 'buscar_motos':
        $term = $_GET['term'] ?? '';
        $stmt = $conexion->prepare("
            SELECT mo.id_placa, cli.nombre, ci.cilindraje 
            FROM motos mo
            JOIN clientes cli ON mo.id_documento_cli = cli.id_documento_cli
            JOIN cilindraje ci ON mo.id_cilindraje = ci.id_cc
            WHERE mo.id_placa LIKE :term_placa OR cli.nombre LIKE :term_nombre
            LIMIT 10
        ");
        $like_term = "%" . $term . "%";
        $stmt->execute([':term_placa' => $like_term, ':term_nombre' => $like_term]);
        echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));
        break;

    /**
     * --- Caso para el Buscador Dinámico de Trabajos (con filtro de CC) ---
     * Busca en 'tipo_trabajo' por el nombre del trabajo ('detalle').
     * Si el frontend envía el cilindraje de la moto seleccionada, la consulta
     * se modifica dinámicamente para filtrar solo los trabajos cuyo rango
     * [cc_inicial, cc_final] sea compatible.
     */
    case 'buscar_trabajos':
        $term = $_GET['term'] ?? '';
        $cilindraje_moto = intval($_GET['cilindraje'] ?? 0); // Recibimos el CC de la moto

        $sql = "SELECT id_tipo, detalle, cc_inicial, cc_final, precio_unitario 
                FROM tipo_trabajo 
                WHERE detalle LIKE :term";
        $params = [':term' => "%" . $term . "%"];

        // Si se proporcionó un cilindraje, añadimos el filtro
        if ($cilindraje_moto > 0) {
            $sql .= " AND :cilindraje_moto BETWEEN cc_inicial AND cc_final";
            $params[':cilindraje_moto'] = $cilindraje_moto;
        }
        $sql .= " LIMIT 10";

        $stmt = $conexion->prepare($sql);
        $stmt->execute($params);
        echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));
        break;


    /**
     * --- Caso para Eliminar un Mantenimiento y sus Detalles ---
     * Utiliza una transacción para asegurar que se borren los registros de ambas tablas
     * ('mantenimientos' y 'detalle_mantenimientos') de forma atómica.
     */
    case 'eliminar':
        $conexion->beginTransaction();
        try {
            $id = $_POST['id'] ?? 0;
            if ($id <= 0) throw new Exception('ID no válido.');

            $stmt1 = $conexion->prepare("DELETE FROM detalle_mantenimientos WHERE id_mantenimiento = :id");
            $stmt1->execute([':id' => $id]);

            $stmt2 = $conexion->prepare("DELETE FROM mantenimientos WHERE id_mantenimientos = :id");
            $stmt2->execute([':id' => $id]);

            if ($stmt2->rowCount() > 0) {
                $conexion->commit();
                echo json_encode(['status' => 'success', 'message' => 'Mantenimiento y sus detalles eliminados.']);
            } else {
                throw new Exception('No se encontró el mantenimiento para eliminar.');
            }
        } catch (Exception $e) {
            $conexion->rollBack();
            echo json_encode(['status' => 'error', 'message' => 'Error al eliminar: ' . $e->getMessage()]);
        }
        break;

    /**
     * --- BÚSQUEDA DE PRODUCTOS PARA AUTOCOMPLETE (USADO POR mantenimientos.js) ---
     * Método: GET
     * Parámetro: termino
     * Respuesta: JSON array de productos {id_producto,nombre,ean13,precio_venta_cop,en_stock}
     */
    case 'buscar_productos':
        $termino = $_GET['termino'] ?? '';
        $termino_like = '%' . $termino . '%';

        $stmt = $conexion->prepare("
            SELECT id_producto, nombre, ean13, precio_venta_cop, en_stock
            FROM productos
            WHERE nombre LIKE :term OR ean13 LIKE :term_ean
            ORDER BY nombre ASC
            LIMIT 15
        ");
        $stmt->execute([
            ':term' => $termino_like,
            ':term_ean' => $termino . '%'
        ]);
        echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));
        break;

    /**
     * --- GUARDAR MANTENIMIENTO CON TRABAJOS Y PRODUCTOS (usa ventas/venta_items para los productos) ---
     * Método: POST (body JSON cuando viene desde mantenimientos.js)
     * JSON esperado:
     * {
     *   id_placa, fecha_realizo, kilometraje, total, observaciones_entrada, observaciones_salida,
     *   trabajos: [{id_tipo, cantidad, subtotal}, ...],
     *   productos: [{id_producto, cantidad, precio_unitario, subtotal}, ...]
     * }
     */
    case 'guardar_mantenimiento':
        // Leer body JSON (compatible con application/json)
        $raw = file_get_contents('php://input');
        $data = json_decode($raw, true) ?: $_POST;

        // Asegurar array de productos desde payload JSON o fallback
        $productos = $data['productos'] ?? $productos;

        try {
            // Validaciones mínimas
            if (empty($data['id_placa']) || empty($data['fecha_realizo']) || !isset($data['kilometraje'])) {
                throw new Exception('Faltan datos generales (placa, fecha, kilometraje).');
            }

            $trabajos = $data['trabajos'] ?? [];
            $productos = $data['productos'] ?? [];


            $conexion->beginTransaction();

            // Insertar mantenimiento
            $stmtIns = $conexion->prepare("INSERT INTO mantenimientos (fecha_realizo, kilometraje, total, observaciones_entrada, observaciones_salida, id_placa) VALUES (:fecha, :km, :total, :obs_in, :obs_out, :placa)");
            $stmtIns->execute([
                ':fecha' => $data['fecha_realizo'],
                ':km' => $data['kilometraje'],
                ':total' => $data['total'] ?? 0,
                ':obs_in' => $data['observaciones_entrada'] ?? null,
                ':obs_out' => $data['observaciones_salida'] ?? null,
                ':placa' => $data['id_placa']
            ]);

            $id_mantenimiento = $conexion->lastInsertId();
            if (!$id_mantenimiento) throw new Exception('No se pudo crear el mantenimiento.');

            // Insertar detalles (trabajos)
            if (!empty($trabajos)) {
                $stmtDet = $conexion->prepare("INSERT INTO detalle_mantenimientos (id_tipo_trabajo, cantidad, subtotal, id_mantenimiento) VALUES (:id_tipo, :cant, :subtotal, :id_mant)");
                foreach ($trabajos as $t) {
                    $stmtDet->execute([
                        ':id_tipo' => $t['id_tipo'],
                        ':cant' => $t['cantidad'],
                        ':subtotal' => $t['subtotal'],
                        ':id_mant' => $id_mantenimiento
                    ]);
                }
            }

            // Si hay productos, crear una venta vinculada y los items
            if (!empty($productos)) {
                // Calcular total productos (si no viene)
                $total_productos = 0;
                foreach ($productos as $p) $total_productos += floatval($p['subtotal'] ?? ($p['cantidad'] * $p['precio_unitario']));

                // Generar código de venta único
                $codigo_venta = 'V-' . date('YmdHis') . '-' . substr(uniqid(), -5);

                // --- OBTENER DOCUMENTO DEL CLIENTE A PARTIR DE LA PLACA ---
                $stmtCliente = $conexion->prepare("SELECT id_documento_cli FROM motos WHERE id_placa = :placa LIMIT 1");
                $stmtCliente->execute([':placa' => $data['id_placa']]);
                $cliente_row = $stmtCliente->fetch(PDO::FETCH_ASSOC);
                if ($cliente_row === false || empty($cliente_row['id_documento_cli'])) {
                    throw new Exception('No se encontró el cliente asociado a la placa proporcionada.');
                }
                $id_documento_cli = $cliente_row['id_documento_cli'];

                // Insertar venta vinculada al mantenimiento (ahora con id_documento_cli)
                $stmtVenta = $conexion->prepare("INSERT INTO ventas (codigo_venta, id_mantenimiento, fecha_venta, total, id_admin, id_documento_cli) VALUES (:codigo, :id_mant, NOW(), :total, :id_admin, :id_documento_cli)");
                $id_admin_session = $_SESSION['id_documento'] ?? null;
                $stmtVenta->execute([
                    ':codigo' => $codigo_venta,
                    ':id_mant' => $id_mantenimiento,
                    ':total' => $total_productos,
                    ':id_admin' => $id_admin_session,
                    ':id_documento_cli' => $id_documento_cli
                ]);
                $id_venta = $conexion->lastInsertId();
                if (!$id_venta) throw new Exception('No se pudo crear la venta asociada a los productos.');

                // Preparar statements para items y control de stock
                $stmtItem = $conexion->prepare("INSERT INTO venta_items (id_venta, id_producto, cantidad, precio_unitario, subtotal) VALUES (:id_venta, :id_producto, :cantidad, :precio_unitario, :subtotal)");
                $stmtStock = $conexion->prepare("SELECT en_stock FROM productos WHERE id_producto = :id_producto FOR UPDATE");
                $stmtUpdateStock = $conexion->prepare("UPDATE productos SET en_stock = en_stock - :cantidad WHERE id_producto = :id_producto");

                // Por cada producto validar stock, insertar item y descontar stock
                foreach ($productos as $p) {
                    $id_prod = intval($p['id_producto']);
                    $cant = intval($p['cantidad']);
                    $precio_unit = floatval($p['precio_unitario']);
                    $subtotal = floatval($p['subtotal'] ?? ($cant * $precio_unit));

                    // Lock y verificar stock
                    $stmtStock->execute([':id_producto' => $id_prod]);
                    $row = $stmtStock->fetch(PDO::FETCH_ASSOC);
                    if ($row === false) throw new Exception("Producto ID {$id_prod} no existe.");
                    $stock_actual = intval($row['en_stock']);
                    if ($stock_actual < $cant) {
                        throw new Exception("Stock insuficiente para el producto ID {$id_prod}. Disponible: {$stock_actual}, requerido: {$cant}.");
                    }

                    // Insertar item de venta
                    $stmtItem->execute([
                        ':id_venta' => $id_venta,
                        ':id_producto' => $id_prod,
                        ':cantidad' => $cant,
                        ':precio_unitario' => $precio_unit,
                        ':subtotal' => $subtotal
                    ]);

                    // Actualizar stock
                    $stmtUpdateStock->execute([
                        ':cantidad' => $cant,
                        ':id_producto' => $id_prod
                    ]);
                }
            }

            // Confirmar todo
            $conexion->commit();

            echo json_encode(['success' => true, 'message' => 'Mantenimiento y productos guardados correctamente', 'id_mantenimiento' => $id_mantenimiento]);
        } catch (Exception $e) {
            if ($conexion->inTransaction()) $conexion->rollBack();
            throw new Error("Error al procesar el mantenimiento. Por favor intentar de nuevo");
        }
        break;

    default:
        echo json_encode(['status' => 'error', 'message' => 'Acción no válida.', 'productos' => $productos]);
        break;
}
