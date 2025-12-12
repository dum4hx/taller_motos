<?php
include '../header.php';
$conexion = new mysqli('localhost', 'root', '', 'taller_motos');
if ($conexion->connect_error) {
    die("Error de conexión: " . $conexion->connect_error);
}

// Obtener ventas recientes (simple listado)
$sql = "SELECT v.id_venta, v.codigo_venta, v.fecha_venta, v.total, c.nombre AS cliente
        FROM ventas v
        LEFT JOIN clientes c ON v.id_documento_cli = c.id_documento_cli
        ORDER BY v.fecha_venta DESC LIMIT 100";
$resultado = $conexion->query($sql);
?>
<div class="container-fluid">
    <h1 class="h3 mb-4 text-gray-800">Registro de Ventas (Productos)</h1>

    <div class="card shadow mb-4">
        <div class="card-header py-3 d-flex justify-content-between align-items-center">
            <h6 class="m-0 font-weight-bold text-primary">Ventas recientes</h6>
            <button class="btn btn-success" data-toggle="modal" data-target="#modalVenta">Nueva Venta</button>
        </div>
        <div class="card-body">
            <div class="table-responsive">
                <table class="table table-bordered" id="dataTableVentas" width="100%" cellspacing="0">
                    <thead>
                        <tr>
                            <th>#</th>
                            <th>Código</th>
                            <th>Fecha</th>
                            <th>Cliente</th>
                            <th class="text-right">Total</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php while ($row = $resultado->fetch_assoc()): ?>
                            <tr>
                                <td><?php echo $row['id_venta']; ?></td>
                                <td><?php echo htmlspecialchars($row['codigo_venta']); ?></td>
                                <td><?php echo date('d/m/Y H:i', strtotime($row['fecha_venta'])); ?></td>
                                <td><?php echo htmlspecialchars($row['cliente'] ?? 'Consumidor'); ?></td>
                                <td class="text-right">$ <?php echo number_format($row['total'], 2, ',', '.'); ?></td>
                                <td>
                                    <div class="btn-group" role="group" aria-label="Acciones venta">
                                        <button type="button" class="btn btn-sm btn-info btn-ver-venta" data-id="<?php echo $row['id_venta']; ?>" title="Ver detalles">
                                            <i class="fas fa-eye"></i>
                                        </button>
                                        <button type="button" class="btn btn-sm btn-warning btn-editar-venta" data-id="<?php echo $row['id_venta']; ?>" title="Editar">
                                            <i class="fas fa-edit"></i>
                                        </button>
                                        <button type="button" class="btn btn-sm btn-danger btn-eliminar-venta" data-id="<?php echo $row['id_venta']; ?>" title="Eliminar">
                                            <i class="fas fa-trash"></i>
                                        </button>
                                        <a class="btn btn-sm btn-primary" href="<?php echo ADMIN_URL; ?>/facturas/factura_venta.php?id=<?php echo $row['id_venta']; ?>" target="_blank" title="Generar/Ver factura">
                                            <i class="fas fa-file-invoice"></i>
                                        </a>
                                    </div>
                                </td>
                            </tr>
                        <?php endwhile; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<!-- Modal: Registrar Venta -->
<div class="modal fade" id="modalVenta" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-xl" role="document">
        <div class="modal-content">
            <form id="formVenta" autocomplete="off" novalidate>
                <div class="modal-header">
                    <h5 class="modal-title">Registrar Venta de Productos</h5>
                    <button type="button" class="close" data-dismiss="modal">×</button>
                </div>
                <input type="hidden" name="id_venta" id="id_venta" value="">
                <div class="modal-body">
                    <div class="row">
                        <div class="col-lg-8">
                            <h6>1. Cliente</h6>
                            <div class="form-group">
                                <label for="inputBuscarCliente">Buscar Cliente por nombre o documento</label>
                                <input type="text" id="inputBuscarCliente" class="form-control" placeholder="Nombre o documento">
                                <input type="hidden" name="id_documento_cli" id="id_documento_cli">
                                <div id="resultadosBusquedaClientes" class="list-group mt-1 position-absolute w-100" style="z-index:1050;"></div>
                            </div>

                            <h6>2. Productos</h6>
                            <div class="card p-3 mb-3">
                                <div class="row align-items-end">
                                    <div class="col-md-7 form-group">
                                        <label>Buscar Producto (nombre o EAN)</label>
                                        <input type="text" id="inputBuscarProductoVenta" class="form-control" placeholder="Ej: Aceite, 7701234567890">
                                        <div id="resultadosBusquedaProductosVenta" class="list-group mt-1 position-absolute w-100" style="z-index:1050;"></div>
                                    </div>
                                    <div class="col-md-3 form-group">
                                        <label>Cantidad</label>
                                        <input type="number" id="inputCantidadProductoVenta" class="form-control" value="1" min="1">
                                    </div>
                                    <div class="col-md-2 form-group">
                                        <button type="button" id="btnAnadirProductoVenta" class="btn btn-info btn-block" disabled>Añadir</button>
                                    </div>
                                </div>

                                <table class="table table-sm mt-3">
                                    <thead>
                                        <tr>
                                            <th>Producto</th>
                                            <th>EAN-13</th>
                                            <th>Cant.</th>
                                            <th>P. Unitario</th>
                                            <th>Subtotal</th>
                                            <th></th>
                                        </tr>
                                    </thead>
                                    <tbody id="tablaProductosVenta"></tbody>
                                </table>
                            </div>
                        </div>

                        <div class="col-lg-4">
                            <h6>Observaciones</h6>
                            <div class="form-group">
                                <label>Observaciones</label>
                                <textarea name="observaciones" class="form-control" rows="4"></textarea>
                            </div>

                            <h6>Resumen de Pago</h6>
                            <div class="card p-3 bg-light">
                                <h3 class="text-right">Total: <span id="textoTotalVenta">$ 0.00</span></h3>
                                <input type="hidden" name="total" value="0">
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-success">Registrar Venta</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal para Confirmar Eliminación (mismo estilo que en mantenimientos.php) -->
<div class="modal fade" id="modalEliminarVenta" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Confirmar Eliminación</h5>
                <button type="button" class="close" data-dismiss="modal">×</button>
            </div>
            <div class="modal-body">
                <p>¿Estás seguro de que deseas eliminar esta venta? Esta acción revertirá el stock y no se puede deshacer.</p>
            </div>
            <div class="modal-footer">
                <input type="hidden" id="ventaAEliminar" value="">
                <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancelar</button>
                <!-- BOTÓN ELIMINAR: mismo color que en mantenimientos (btn-danger) -->
                <button type="button" id="btnConfirmarEliminarVenta" class="btn btn-danger">Eliminar</button>
            </div>
        </div>
    </div>
</div>

<?php include '../scripts.php';
$resultado->close();
$conexion->close(); ?>

<script src="../js/ventas.js"></script>

<!-- Script mínimo para abrir el modal y confirmar eliminación -->
<script>
    $(function() {

    });
</script>