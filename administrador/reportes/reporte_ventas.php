<?php
// --- administrador/reportes/reporte_ventas.php (VERSIÓN REPORTE DE VENTAS) ---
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

$fecha_inicio = $_GET['inicio'] ?? '';
$fecha_fin = $_GET['fin'] ?? '';
$formato = $_GET['formato'] ?? 'excel';

if (empty($fecha_inicio) || empty($fecha_fin) || $fecha_inicio > $fecha_fin) {
    die("Error: Rango de fechas no válido.");
}

$fecha_fin_ajustada = date('Y-m-d 23:59:59', strtotime($fecha_fin));
$titulo_reporte = 'Reporte de Ventas del ' . date('d/m/Y', strtotime($fecha_inicio)) . ' al ' . date('d/m/Y', strtotime($fecha_fin));

// --- CONSULTA PRINCIPAL: Obtiene todas las ventas en el rango y sus detalles (venta_items) ---
// LEFT JOIN a mantenimientos -> motos para obtener placa cuando la venta viene asociada a un mantenimiento
$sql = "SELECT 
            v.id_venta, v.codigo_venta, v.fecha_venta, v.total,
            c.nombre AS nombre_cliente,
            mo.id_placa,
            vi.cantidad, vi.subtotal,
            p.nombre AS producto
        FROM ventas v
        LEFT JOIN clientes c ON v.id_documento_cli = c.id_documento_cli
        LEFT JOIN mantenimientos m ON v.id_mantenimiento = m.id_mantenimientos
        LEFT JOIN motos mo ON m.id_placa = mo.id_placa
        LEFT JOIN venta_items vi ON v.id_venta = vi.id_venta
        LEFT JOIN productos p ON vi.id_producto = p.id_producto
        WHERE v.fecha_venta BETWEEN :inicio AND :fin
        ORDER BY v.id_venta ASC, p.nombre ASC";
$stmt = $conexion->prepare($sql);
$stmt->execute([':inicio' => $fecha_inicio, ':fin' => $fecha_fin_ajustada]);
$resultados = $stmt->fetchAll(PDO::FETCH_ASSOC);

if (empty($resultados)) {
    ob_end_clean();
    echo "<h1>No hay ventas registradas para el rango de fechas seleccionado.</h1><button onclick='window.close();'>Cerrar</button>";
    exit;
}

// --- Agrupar resultados por venta ---
$ventas_agrupadas = [];
foreach ($resultados as $fila) {
    $id = $fila['id_venta'];
    if (!isset($ventas_agrupadas[$id])) {
        // Guardamos info base (primera fila encontrada por id_venta)
        $ventas_agrupadas[$id] = [
            'info' => $fila,
            'detalles' => []
        ];
    }
    // Añadir detalle si existe (producto puede ser NULL cuando no hay items)
    if (!empty($fila['producto']) || !empty($fila['cantidad']) || !empty($fila['subtotal'])) {
        $ventas_agrupadas[$id]['detalles'][] = $fila;
    }
}

// --- Generación del reporte ---
if ($formato === 'excel') {
    $spreadsheet = new Spreadsheet();
    $sheet = $spreadsheet->getActiveSheet();
    $sheet->setTitle('Ventas');

    $sheet->setCellValue('A1', $titulo_reporte)->mergeCells('A1:F1')->getStyle('A1')->getFont()->setBold(true)->setSize(16);

    $row = 3;
    foreach ($ventas_agrupadas as $id => $data) {
        $info = $data['info'];
        // Fila principal de la venta
        $sheet->setCellValue('A' . $row, 'Venta ID: ' . $id)->mergeCells('A' . $row . ':F' . $row)->getStyle('A' . $row)->getFill()->setFillType(Fill::FILL_SOLID)->getStartColor()->setARGB('1CC88A');
        $sheet->getStyle('A' . $row)->getFont()->getColor()->setARGB('FFFFFF');
        $row++;

        $sheet->setCellValue('A' . $row, 'Fecha:')->getStyle('A' . $row)->getFont()->setBold(true);
        $sheet->setCellValue('B' . $row, !empty($info['fecha_venta']) ? date('d/m/Y H:i', strtotime($info['fecha_venta'])) : '');
        $sheet->setCellValue('C' . $row, 'Placa:')->getStyle('C' . $row)->getFont()->setBold(true);
        $sheet->setCellValue('D' . $row, $info['id_placa'] ?? '-');
        $sheet->setCellValue('E' . $row, 'Cliente:')->getStyle('E' . $row)->getFont()->setBold(true);
        $sheet->setCellValue('F' . $row, $info['nombre_cliente'] ?? 'Cliente no registrado');
        $row++;

        // Cabecera de detalles
        $sheet->setCellValue('B' . $row, 'Producto/Servicio')->getStyle('B' . $row)->getFont()->setBold(true);
        $sheet->setCellValue('C' . $row, 'Cantidad')->getStyle('C' . $row)->getFont()->setBold(true);
        $sheet->setCellValue('D' . $row, 'Subtotal')->getStyle('D' . $row)->getFont()->setBold(true);
        $row++;

        if (!empty($data['detalles'])) {
            foreach ($data['detalles'] as $detalle) {
                $sheet->setCellValue('B' . $row, $detalle['producto'] ?? '--');
                $sheet->setCellValue('C' . $row, $detalle['cantidad'] ?? 1);
                $sheet->setCellValue('D' . $row, $detalle['subtotal'] ?? 0);
                $sheet->getStyle('D' . $row)->getNumberFormat()->setFormatCode('"$"#,##0.00');
                $row++;
            }
        } else {
            $sheet->setCellValue('B' . $row, 'Sin detalles registrados')->mergeCells('B' . $row . ':D' . $row);
            $row++;
        }

        // Fila del Total
        $sheet->setCellValue('C' . $row, 'Total Venta:')->getStyle('C' . $row)->getFont()->setBold(true);
        $sheet->getStyle('C' . $row)->getAlignment()->setHorizontal(Alignment::HORIZONTAL_RIGHT);
        $sheet->setCellValue('D' . $row, $info['total'] ?? 0)->getStyle('D' . $row)->getFont()->setBold(true);
        $sheet->getStyle('D' . $row)->getNumberFormat()->setFormatCode('"$"#,##0.00');
        $row += 2; // Espacio entre ventas
    }

    foreach (range('A', 'F') as $columnID) {
        $sheet->getColumnDimension($columnID)->setAutoSize(true);
    }

    ob_end_clean();
    header('Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    header('Content-Disposition: attachment;filename="reporte_ventas_' . $fecha_inicio . '_al_' . $fecha_fin . '.xlsx"');
    $writer = new Xlsx($spreadsheet);
    $writer->save('php://output');
    exit;
} else { // ==========================================================
    // GENERACIÓN DE REPORTE PDF
    // ==========================================================
    $pdf = new FPDF('P', 'mm', 'A4');
    $pdf->AddPage();
    $pdf->SetFont('Arial', 'B', 14);
    $pdf->Cell(0, 10, utf8_decode($titulo_reporte), 0, 1, 'C');
    $pdf->SetFont('Arial', '', 10);
    $pdf->Cell(0, 5, 'Generado el ' . date('d/m/Y H:i:s'), 0, 1, 'C');
    $pdf->Ln(5);

    foreach ($ventas_agrupadas as $id => $data) {
        $info = $data['info'];
        $pdf->SetFillColor(28, 200, 138); // color verde similar al botón
        $pdf->SetTextColor(255, 255, 255);
        $pdf->SetFont('Arial', 'B', 12);
        $clienteTxt = $info['nombre_cliente'] ?? 'Cliente no registrado';
        $placaTxt = $info['id_placa'] ?? '-';
        $pdf->Cell(0, 8, 'Venta ID: ' . $id . ' | Placa: ' . $placaTxt . ' | Cliente: ' . utf8_decode($clienteTxt), 1, 1, 'L', true);

        $pdf->SetTextColor(0, 0, 0);
        $pdf->SetFont('Arial', '', 10);
        $pdf->Cell(0, 6, 'Fecha: ' . (!empty($info['fecha_venta']) ? date('d/m/Y H:i', strtotime($info['fecha_venta'])) : ''), 'LR', 1);

        // Tabla de detalles
        $pdf->SetFont('Arial', 'B', 10);
        $pdf->Cell(110, 7, 'Producto/Servicio', 1, 0, 'C');
        $pdf->Cell(30, 7, 'Cantidad', 1, 0, 'C');
        $pdf->Cell(40, 7, 'Subtotal', 1, 1, 'C');

        $pdf->SetFont('Arial', '', 10);
        if (!empty($data['detalles'])) {
            foreach ($data['detalles'] as $detalle) {
                $pdf->Cell(110, 6, utf8_decode($detalle['producto'] ?? '--'), 1);
                $pdf->Cell(30, 6, $detalle['cantidad'] ?? 1, 1, 0, 'C');
                $pdf->Cell(40, 6, '$ ' . number_format($detalle['subtotal'] ?? 0, 2, ',', '.'), 1, 1, 'R');
            }
        } else {
            $pdf->Cell(110, 6, utf8_decode('Sin detalles registrados'), 1);
            $pdf->Cell(30, 6, '-', 1, 0, 'C');
            $pdf->Cell(40, 6, '$ ' . number_format($info['total'] ?? 0, 2, ',', '.'), 1, 1, 'R');
        }

        // Total
        $pdf->SetFont('Arial', 'B', 11);
        $pdf->Cell(140, 8, 'Total Venta:', 1, 0, 'R');
        $pdf->Cell(40, 8, '$ ' . number_format($info['total'] ?? 0, 2, ',', '.'), 1, 1, 'R');
        $pdf->Ln(8); // Espacio entre ventas
    }

    ob_end_clean();
    $pdf->Output('D', 'reporte_ventas_' . $fecha_inicio . '_al_' . $fecha_fin . '.pdf');
    exit;
}
