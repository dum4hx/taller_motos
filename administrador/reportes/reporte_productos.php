<?php
// filepath: c:\xampp\htdocs\Taller_motos\administrador\reportes\reporte_productos.php
ob_start();
require_once __DIR__ . '/../../vendor/autoload.php';
require_once __DIR__ . '/../../conecct/conex.php';

use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;
use PhpOffice\PhpSpreadsheet\Style\Alignment;
use PhpOffice\PhpSpreadsheet\Style\Fill;

date_default_timezone_set('America/Bogota');
$db = new Database();
$conexion = $db->conectar();

$busqueda = $_GET['busqueda'] ?? '';
$fecha_inicio = $_GET['inicio'] ?? '';
$fecha_fin = $_GET['fin'] ?? '';
$rango_inicio = $_GET['rango_inicio'] ?? '';
$rango_fin = $_GET['rango_fin'] ?? '';
$formato = $_GET['formato'] ?? 'excel';

// Construir título del reporte
$titulo_partes = ['Reporte de Productos'];
if ($fecha_inicio && $fecha_fin) {
    $titulo_partes[] = 'del ' . date('d/m/Y', strtotime($fecha_inicio)) . ' al ' . date('d/m/Y', strtotime($fecha_fin));
}
if ($busqueda) {
    $titulo_partes[] = '(Búsqueda: ' . htmlspecialchars($busqueda) . ')';
}
$titulo_reporte = implode(' ', $titulo_partes);

// --- CONSULTA PRINCIPAL: Obtiene productos con los filtros aplicados ---
$sql = "SELECT p.id_producto, p.nombre, p.ean13, p.precio_venta_cop, p.en_stock, 
               ep.nombre_estado AS estado_texto, p.fecha_creacion
        FROM productos p
        LEFT JOIN estado_producto ep ON p.id_estado = ep.id_estado
        WHERE 1=1";
$params = [];

if ($busqueda !== '') {
    $sql .= " AND (p.nombre LIKE :busqueda OR p.ean13 LIKE :busqueda_ean)";
    $params[':busqueda'] = "%$busqueda%";
    $params[':busqueda_ean'] = "%$busqueda%";
}

if ($fecha_inicio) {
    $sql .= " AND DATE(p.fecha_creacion) >= :fecha_inicio";
    $params[':fecha_inicio'] = $fecha_inicio;
}

if ($fecha_fin) {
    $sql .= " AND DATE(p.fecha_creacion) <= :fecha_fin";
    $params[':fecha_fin'] = $fecha_fin;
}

if ($rango_inicio !== '') {
    $sql .= " AND p.precio_venta_cop >= :rango_inicio";
    $params[':rango_inicio'] = $rango_inicio;
}

if ($rango_fin !== '') {
    $sql .= " AND p.precio_venta_cop <= :rango_fin";
    $params[':rango_fin'] = $rango_fin;
}

$sql .= " ORDER BY p.nombre ASC";

$stmt = $conexion->prepare($sql);
$stmt->execute($params);
$resultados = $stmt->fetchAll(PDO::FETCH_ASSOC);

if (empty($resultados)) {
    ob_end_clean();
    echo "<h1>No hay productos registrados para los criterios seleccionados.</h1><button onclick='window.close();'>Cerrar</button>";
    exit;
}

// --- Generación del reporte en Excel ---
if ($formato === 'excel') {
    $spreadsheet = new Spreadsheet();
    $sheet = $spreadsheet->getActiveSheet();
    $sheet->setTitle('Productos');

    // Título principal
    $sheet->setCellValue('A1', $titulo_reporte)->mergeCells('A1:G1');
    $sheet->getStyle('A1')->getFont()->setBold(true)->setSize(16);
    $sheet->getStyle('A1')->getAlignment()->setHorizontal(Alignment::HORIZONTAL_CENTER);

    // Fecha de generación
    $sheet->setCellValue('A2', 'Generado el: ' . date('d/m/Y H:i:s'))->mergeCells('A2:G2');
    $sheet->getStyle('A2')->getFont()->setItalic(true)->setSize(10);
    $sheet->getStyle('A2')->getAlignment()->setHorizontal(Alignment::HORIZONTAL_CENTER);

    // Encabezados de tabla
    $row = 4;
    $headers = ['ID', 'Nombre', 'EAN-13', 'Precio (COP)', 'En Stock', 'Estado', 'Fecha Creación'];
    $headerCols = ['A', 'B', 'C', 'D', 'E', 'F', 'G'];

    foreach ($headerCols as $idx => $col) {
        $sheet->setCellValue($col . $row, $headers[$idx]);
        $sheet->getStyle($col . $row)->getFont()->setBold(true)->getColor()->setARGB('FFFFFFFF');
        $sheet->getStyle($col . $row)->getFill()->setFillType(Fill::FILL_SOLID)->getStartColor()->setARGB('1CC88A');
        $sheet->getStyle($col . $row)->getAlignment()->setHorizontal(Alignment::HORIZONTAL_CENTER);
    }

    // Datos de productos
    $row = 5;
    $total_productos = count($resultados);
    $total_inventario = 0;

    foreach ($resultados as $producto) {
        $sheet->setCellValue('A' . $row, $producto['id_producto']);
        $sheet->getStyle('A' . $row)->getAlignment()->setHorizontal(Alignment::HORIZONTAL_CENTER);

        $sheet->setCellValue('B' . $row, $producto['nombre']);

        $sheet->setCellValue('C' . $row, $producto['ean13'] ?? '-');
        $sheet->getStyle('C' . $row)->getAlignment()->setHorizontal(Alignment::HORIZONTAL_CENTER);

        $sheet->setCellValue('D' . $row, $producto['precio_venta_cop']);
        $sheet->getStyle('D' . $row)->getNumberFormat()->setFormatCode('"$"#,##0.00');
        $sheet->getStyle('D' . $row)->getAlignment()->setHorizontal(Alignment::HORIZONTAL_RIGHT);

        $en_stock = intval($producto['en_stock']);
        $sheet->setCellValue('E' . $row, $en_stock);
        $sheet->getStyle('E' . $row)->getAlignment()->setHorizontal(Alignment::HORIZONTAL_CENTER);
        $total_inventario += $en_stock;

        $sheet->setCellValue('F' . $row, $producto['estado_texto'] ?? 'Sin estado');
        $sheet->getStyle('F' . $row)->getAlignment()->setHorizontal(Alignment::HORIZONTAL_CENTER);

        $sheet->setCellValue('G' . $row, date('d/m/Y', strtotime($producto['fecha_creacion'])));
        $sheet->getStyle('G' . $row)->getAlignment()->setHorizontal(Alignment::HORIZONTAL_CENTER);

        $row++;
    }

    // Resumen al final
    $row += 1;
    $sheet->setCellValue('A' . $row, 'RESUMEN')->mergeCells('A' . $row . ':B' . $row)->getStyle('A' . $row)->getFont()->setBold(true)->setSize(11);
    $sheet->getStyle('A' . $row . ':B' . $row)->getFill()->setFillType(Fill::FILL_SOLID)->getStartColor()->setARGB('E7E6E6');

    $row++;
    $sheet->setCellValue('A' . $row, 'Total de Productos:')->getStyle('A' . $row)->getFont()->setBold(true);
    $sheet->setCellValue('B' . $row, $total_productos);

    $row++;
    $sheet->setCellValue('A' . $row, 'Total en Inventario:')->getStyle('A' . $row)->getFont()->setBold(true);
    $sheet->setCellValue('B' . $row, $total_inventario);

    // Ajustar ancho de columnas
    foreach ($headerCols as $col) {
        $sheet->getColumnDimension($col)->setAutoSize(true);
    }

    ob_end_clean();
    header('Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    header('Content-Disposition: attachment;filename="reporte_productos_' . date('Y-m-d_His') . '.xlsx"');
    $writer = new Xlsx($spreadsheet);
    $writer->save('php://output');
    exit;
} else {
    // ==========================================================
    // GENERACIÓN DE REPORTE PDF
    // ==========================================================

    $pdf = new FPDF('P', 'mm', 'A4');
    $pdf->AddPage();
    $pdf->SetFont('Arial', 'B', 14);
    $pdf->Cell(0, 10, utf8_decode($titulo_reporte), 0, 1, 'C');

    $pdf->SetFont('Arial', '', 10);
    $pdf->Cell(0, 5, 'Generado el ' . date('d/m/Y H:i:s'), 0, 1, 'C');
    $pdf->Ln(5);

    // Tabla de productos
    $pdf->SetFont('Arial', 'B', 11);
    $pdf->SetFillColor(28, 200, 138);
    $pdf->SetTextColor(255, 255, 255);

    $pdf->Cell(12, 7, 'ID', 1, 0, 'C', true);
    $pdf->Cell(50, 7, 'Nombre', 1, 0, 'L', true);
    $pdf->Cell(28, 7, 'EAN-13', 1, 0, 'C', true);
    $pdf->Cell(30, 7, 'Precio', 1, 0, 'R', true);
    $pdf->Cell(18, 7, 'Stock', 1, 0, 'C', true);
    $pdf->Cell(25, 7, 'Estado', 1, 1, 'L', true);

    $pdf->SetFont('Arial', '', 9);
    $pdf->SetTextColor(0, 0, 0);

    $total_productos = count($resultados);
    $total_inventario = 0;

    foreach ($resultados as $producto) {
        $en_stock = intval($producto['en_stock']);
        $total_inventario += $en_stock;

        $pdf->Cell(12, 6, $producto['id_producto'], 1, 0, 'C');
        $pdf->Cell(50, 6, utf8_decode(substr($producto['nombre'], 0, 30)), 1, 0, 'L');
        $pdf->Cell(28, 6, $producto['ean13'] ?? '-', 1, 0, 'C');
        $pdf->Cell(30, 6, '$ ' . number_format($producto['precio_venta_cop'], 2, ',', '.'), 1, 0, 'R');
        $pdf->Cell(18, 6, $en_stock, 1, 0, 'C');
        $pdf->Cell(25, 6, utf8_decode(substr($producto['estado_texto'] ?? 'Sin estado', 0, 15)), 1, 1, 'L');
    }

    // Resumen al final
    $pdf->Ln(3);
    $pdf->SetFont('Arial', 'B', 10);
    $pdf->SetFillColor(231, 230, 230);
    $pdf->SetTextColor(0, 0, 0);
    $pdf->Cell(90, 6, 'RESUMEN', 0, 1);

    $pdf->SetFont('Arial', '', 10);
    $pdf->Cell(90, 6, 'Total de Productos: ' . $total_productos, 0, 1);
    $pdf->Cell(90, 6, 'Total en Inventario: ' . $total_inventario, 0, 1);

    ob_end_clean();
    $pdf->Output('D', 'reporte_productos_' . date('Y-m-d_His') . '.pdf');
    exit;
}
