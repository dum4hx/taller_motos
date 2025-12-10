<?php
$conexion = new mysqli('localhost', 'root', '', 'taller_motos');
if ($conexion->connect_error) {
    die("Error de conexión");
}

$id_venta = intval($_GET['id'] ?? 0);
if ($id_venta === 0) {
    die("ID de venta no válido.");
}

// Obtener datos de la venta y cliente
$sql_main = "SELECT v.*, c.nombre AS cliente_nombre, c.id_documento_cli, c.telefono
             FROM ventas v
             LEFT JOIN clientes c ON v.id_documento_cli = c.id_documento_cli
             WHERE v.id_venta = ? LIMIT 1";

$stmt_main = $conexion->prepare($sql_main);
$stmt_main->bind_param("i", $id_venta);
$stmt_main->execute();
$venta = $stmt_main->get_result()->fetch_assoc();

if (!$venta) {
    die("No se encontró la venta.");
}

// Obtener items de la venta (productos)
$sql_items = "SELECT vi.*, p.nombre AS producto_nombre, p.ean13
              FROM venta_items vi
              LEFT JOIN productos p ON vi.id_producto = p.id_producto
              WHERE vi.id_venta = ?";
$stmt_items = $conexion->prepare($sql_items);
$stmt_items->bind_param("i", $id_venta);
$stmt_items->execute();
$items = $stmt_items->get_result()->fetch_all(MYSQLI_ASSOC);

$protocolo = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off' || $_SERVER['SERVER_PORT'] == 443) ? "https://" : "http://";
$nombre_dominio = $_SERVER['HTTP_HOST'];
$ruta_script = $_SERVER['REQUEST_URI'];
$url_publica = $protocolo . $nombre_dominio . $ruta_script;
?>
<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">
    <title>Factura Venta #<?php echo $id_venta; ?></title>
    <link rel="shortcut icon" href="../../img/logo.png" type="image/x-icon">
    <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css">
    <style>
        body {
            background-color: #f8f9fa;
        }

        .invoice-container {
            margin-top: 80px;
        }

        .invoice-box {
            max-width: 900px;
            margin: 20px auto;
            padding: 30px;
            border: 1px solid #eee;
            box-shadow: 0 0 10px rgba(0, 0, 0, .15);
            background-color: #fff;
        }

        .invoice-header {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            background-color: #343a40;
            padding: 10px;
            z-index: 1000;
            box-shadow: 0 2px 5px rgba(0, 0, 0, 0.2);
        }

        .observaciones {
            background-color: #f9f9f9;
            border: 1px solid #eee;
            padding: 15px;
            margin-top: 20px;
            border-radius: 5px;
        }

        @media print {
            body {
                background-color: white;
                margin-top: 0;
            }

            .invoice-header {
                display: none !important;
            }

            .invoice-container {
                margin-top: 0;
            }

            .invoice-box {
                box-shadow: none;
                border: none;
                margin: 0;
                padding: 0;
                max-width: 100%;
            }
        }
    </style>
</head>

<body>
    <div class="invoice-header text-center">
        <button class="btn btn-light" onclick="window.print();"><i class="fas fa-print"></i> Imprimir</button>
        <button class="btn btn-danger" id="btnDescargarPdf"><i class="fas fa-file-pdf"></i> Descargar PDF</button>
    </div>

    <div class="invoice-container">
        <div class="invoice-box" id="contenidoFactura">
            <h2 class="text-center">Factura de Venta #<?php echo $venta['codigo_venta'] ?? $venta['id_venta']; ?></h2>
            <p class="text-center"><strong>Fecha:</strong> <?php echo date('d/m/Y H:i', strtotime($venta['fecha_venta'])); ?></p>
            <hr>

            <div class="row">
                <div class="col-6">
                    <h4>Cliente</h4>
                    <p>
                        <strong>Nombre:</strong> <?php echo htmlspecialchars($venta['cliente_nombre'] ?? 'Consumidor'); ?><br>
                        <strong>Documento:</strong> <?php echo htmlspecialchars($venta['id_documento_cli'] ?? ''); ?><br>
                        <strong>Teléfono:</strong> <?php echo htmlspecialchars($venta['telefono'] ?? ''); ?>
                    </p>
                </div>
                <div class="col-6">
                    <h4>Venta</h4>
                    <p>
                        <strong>Código:</strong> <?php echo htmlspecialchars($venta['codigo_venta'] ?? '-'); ?><br>
                        <strong>ID Venta:</strong> <?php echo intval($venta['id_venta']); ?><br>
                        <strong>Total:</strong> $ <?php echo number_format($venta['total'] ?? 0, 2, ',', '.'); ?>
                    </p>
                </div>
            </div>

            <?php if (!empty($venta['observaciones'])): ?>
                <div class="observaciones">
                    <h5>Observaciones</h5>
                    <p><?php echo nl2br(htmlspecialchars($venta['observaciones'])); ?></p>
                </div>
            <?php endif; ?>

            <h4 class="mt-4">Productos</h4>
            <table class="table table-bordered">
                <thead class="thead-light">
                    <tr>
                        <th>Producto</th>
                        <th>EAN</th>
                        <th class="text-center">Cantidad</th>
                        <th class="text-right">P. Unitario</th>
                        <th class="text-right">Subtotal</th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach ($items as $it): ?>
                        <tr>
                            <td><?php echo htmlspecialchars($it['producto_nombre'] ?? ('ID ' . $it['id_producto'])); ?></td>
                            <td><small><?php echo htmlspecialchars($it['ean13'] ?? ''); ?></small></td>
                            <td class="text-center"><?php echo intval($it['cantidad']); ?></td>
                            <td class="text-right">$ <?php echo number_format($it['precio_unitario'], 2, ',', '.'); ?></td>
                            <td class="text-right">$ <?php echo number_format($it['subtotal'], 2, ',', '.'); ?></td>
                        </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>

            <div class="text-right mt-4">
                <h3>Total: $ <?php echo number_format($venta['total'] ?? 0, 2, ',', '.'); ?></h3>
            </div>
        </div>

        <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
        <script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>
        <script>
            document.addEventListener('DOMContentLoaded', function() {
                document.getElementById('btnDescargarPdf').addEventListener('click', function() {
                    const {
                        jsPDF
                    } = window.jspdf;
                    const factura = document.getElementById('contenidoFactura');
                    const nombreArchivo = `Factura_Venta_#<?php echo $venta['codigo_venta'] ?? $id_venta; ?>.pdf`;

                    html2canvas(factura, {
                        scale: 2
                    }).then(canvas => {
                        const imgData = canvas.toDataURL('image/png');
                        const pdf = new jsPDF('p', 'mm', 'a4');
                        const imgWidth = 210;
                        const pageHeight = 295;
                        const imgHeight = canvas.height * imgWidth / canvas.width;
                        let heightLeft = imgHeight;
                        let position = 0;

                        pdf.addImage(imgData, 'PNG', 0, position, imgWidth, imgHeight);
                        heightLeft -= pageHeight;

                        while (heightLeft >= 0) {
                            position = heightLeft - imgHeight;
                            pdf.addPage();
                            pdf.addImage(imgData, 'PNG', 0, position, imgWidth, imgHeight);
                            heightLeft -= pageHeight;
                        }
                        pdf.save(nombreArchivo);
                    });
                });
            });
        </script>
    </div>
</body>

</html>