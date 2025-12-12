<?php
include '../header.php';
$db = new Database();
$conexion = $db->conectar();
?>
<div class="container-fluid">
    <h1 class="h3 mb-4 text-gray-800">Gestión de Productos</h1>

    <div class="card shadow mb-4">
        <div class="card-header py-3">
            <h6 class="m-0 font-weight-bold text-primary">Filtros y Búsqueda</h6>
            <button id="btnNuevoProducto" class="btn btn-primary btn-sm float-right">
                <i class="fas fa-plus"></i> Nuevo Producto
            </button>
        </div>
        <div class="card-body">
            <form id="formFiltrosProductos" class="mb-3" onsubmit="return false;">
                <div class="row">
                    <div class="col-md-4">
                        <label>Búsqueda (nombre o EAN):</label>
                        <input type="text" id="busquedaProducto" class="form-control" placeholder="Buscar en tiempo real...">
                    </div>
                    <div class="col-md-2">
                        <label>Fecha inicio (creación):</label>
                        <input type="date" id="filtro_fecha_inicio" class="form-control">
                    </div>
                    <div class="col-md-2">
                        <label>Fecha fin (creación):</label>
                        <input type="date" id="filtro_fecha_fin" class="form-control">
                    </div>
                    <div class="col-md-2">
                        <label>Precio min (COP):</label>
                        <input type="number" id="filtro_precio_min" class="form-control" step="0.01" min="0">
                    </div>
                    <div class="col-md-2">
                        <label>Precio max (COP):</label>
                        <input type="number" id="filtro_precio_max" class="form-control" step="0.01" min="0">
                    </div>
                </div>
                <div class="row mt-3">
                    <div class="col-md-12 d-flex">
                        <button id="btnAplicarFiltros" class="btn btn-success mr-2"><i class="fas fa-filter"></i> Aplicar</button>
                        <button id="btnLimpiarFiltros" class="btn btn-secondary"><i class="fas fa-times"></i> Limpiar</button>
                    </div>
                </div>
            </form>

            <div class="table-responsive">
                <table class="table table-bordered" id="dataTableProductos" width="100%" cellspacing="0">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Nombre</th>
                            <th>EAN-13</th>
                            <th>Precio (COP)</th>
                            <th>En Stock</th>
                            <th>Estado</th>
                            <th>Creado</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody></tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<!-- Modal Confirmar Deshabilitar -->
<div class="modal fade" id="modalDeshabilitarProducto" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Confirmar Deshabilitar Producto</h5>
                <button type="button" class="close" data-dismiss="modal">×</button>
            </div>
            <div class="modal-body">
                <p>¿Desea deshabilitar este producto? Esta acción lo marcará como deshabilitado y no podrá venderse.</p>
                <p id="productoNombreDeshabilitar" class="font-weight-bold"></p>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancelar</button>
                <button type="button" id="btnConfirmarDeshabilitar" class="btn btn-danger">Deshabilitar</button>
            </div>
        </div>
    </div>
</div>

<!-- Modal Editar Producto -->
<div class="modal fade" id="modalEditarProducto" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-md" role="document">
        <div class="modal-content">
            <form id="formEditarProducto" onsubmit="return false;">
                <div class="modal-header">
                    <h5 class="modal-title">Editar Producto</h5>
                    <button type="button" class="close" data-dismiss="modal">×</button>
                </div>
                <div class="modal-body">
                    <input type="hidden" id="editar_id_producto" value="">
                    <div class="form-group">
                        <label for="editar_nombre">Nombre</label>
                        <input type="text" id="editar_nombre" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label for="editar_precio">Precio venta (COP)</label>
                        <input type="number" id="editar_precio" class="form-control" min="0" step="0.01" required>
                    </div>
                    <div class="form-group">
                        <label for="editar_estado">Estado</label>
                        <select id="editar_estado" class="form-control" required>
                            <option value="">Cargando estados...</option>
                        </select>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancelar</button>
                    <button type="submit" id="btnGuardarEdicion" class="btn btn-primary">Guardar cambios</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Crear Producto -->
<div class="modal fade" id="modalCrearProducto" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-md" role="document">
        <div class="modal-content">
            <form id="formCrearProducto" onsubmit="return false;">
                <div class="modal-header">
                    <h5 class="modal-title">Crear Nuevo Producto</h5>
                    <button type="button" class="close" data-dismiss="modal">×</button>
                </div>
                <div class="modal-body">
                    <div class="form-group">
                        <label for="crear_nombre">Nombre</label>
                        <input type="text" id="crear_nombre" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label for="crear_ean">EAN-13 (opcional)</label>
                        <input type="text" id="crear_ean" class="form-control">
                    </div>
                    <div class="form-group">
                        <label for="crear_precio">Precio venta (COP)</label>
                        <input type="number" id="crear_precio" class="form-control" min="0" step="0.01" required>
                    </div>
                    <div class="form-group">
                        <label for="crear_stock">En stock (cantidad)</label>
                        <input type="number" id="crear_stock" class="form-control" min="0" step="1" value="0">
                    </div>
                    <div class="form-group">
                        <label for="crear_estado">Estado</label>
                        <select id="crear_estado" class="form-control" required>
                            <option value="">Cargando estados...</option>
                        </select>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancelar</button>
                    <button type="submit" id="btnGuardarCreacion" class="btn btn-primary">Crear Producto</button>
                </div>
            </form>
        </div>
    </div>
</div>

<?php include '../scripts.php'; ?>
<script src="../js/productos.js"></script>

<?php
$conexion = null;
?>