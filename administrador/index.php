<?php include 'header.php'; ?>

<div class="container-fluid">
    <!-- Encabezado de la página -->
    <div class="d-sm-flex align-items-center justify-content-between mb-4">
        <h1 class="h3 mb-0 text-gray-800">Dashboard</h1>
        <!-- Menú desplegable para generar reportes -->
        <div class="dropdown">
            <button class="btn btn-primary btn-sm" data-toggle="modal" data-target="#modalReporte">
                <i class="fas fa-download fa-sm text-white-50"></i> Generar Reporte de Mantenimientos
            </button>
            <div class="dropdown-menu" aria-labelledby="dropdownMenuButton">
                <a class="dropdown-item" href="reportes/reporte_dia.php?formato=excel"><i class="fas fa-file-excel"></i> Exportar a Excel</a>
                <a class="dropdown-item" href="reportes/reporte_dia.php?formato=pdf" target="_blank"><i class="fas fa-file-pdf"></i> Exportar a PDF</a>
            </div>
        </div>

        <!-- Nuevo: Menú desplegable para generar reportes de VENTAS (mismo estilo) -->
        <div class="dropdown ml-2">
            <button class="btn btn-success btn-sm" data-toggle="modal" data-target="#modalReporteVentas">
                <i class="fas fa-chart-line fa-sm text-white-50"></i> Generar Reporte de Ventas
            </button>
            <div class="dropdown-menu" aria-labelledby="dropdownMenuButton">
                <a class="dropdown-item" href="reportes/reporte_ventas.php?formato=excel"><i class="fas fa-file-excel"></i> Exportar a Excel</a>
                <a class="dropdown-item" href="reportes/reporte_ventas.php?formato=pdf" target="_blank"><i class="fas fa-file-pdf"></i> Exportar a PDF</a>
            </div>
        </div>
    </div>

    <!-- Fila de Tarjetas -->
    <div class="row">
        <div class="col-xl-3 col-md-6 mb-4">
            <div class="card border-left-primary shadow h-100 py-2">
                <div class="card-body">
                    <div class="row no-gutters align-items-center">
                        <div class="col mr-2">
                            <div class="text-xs font-weight-bold text-primary text-uppercase mb-1">Ganancias (Mensual)</div>
                            <div id="ganancias-mes" class="h5 mb-0 font-weight-bold text-gray-800">Cargando...</div>
                        </div>
                        <div class="col-auto"><i class="fas fa-calendar fa-2x text-gray-300"></i></div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-xl-3 col-md-6 mb-4">
            <div class="card border-left-success shadow h-100 py-2">
                <div class="card-body">
                    <div class="row no-gutters align-items-center">
                        <div class="col mr-2">
                            <div class="text-xs font-weight-bold text-success text-uppercase mb-1">Ganancias (Anual)</div>
                            <div id="ganancias-anio" class="h5 mb-0 font-weight-bold text-gray-800">Cargando...</div>
                        </div>
                        <div class="col-auto"><i class="fas fa-dollar-sign fa-2x text-gray-300"></i></div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-xl-3 col-md-6 mb-4">
            <div class="card border-left-info shadow h-100 py-2">
                <div class="card-body">
                    <div class="row no-gutters align-items-center">
                        <div class="col mr-2">
                            <div class="text-xs font-weight-bold text-info text-uppercase mb-1">Mantenimientos (Mes)</div>
                            <div id="mantenimientos-mes" class="h5 mb-0 font-weight-bold text-gray-800">Cargando...</div>
                        </div>
                        <div class="col-auto"><i class="fas fa-tools fa-2x text-gray-300"></i></div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-xl-3 col-md-6 mb-4">
            <div class="card border-left-warning shadow h-100 py-2">
                <div class="card-body">
                    <div class="row no-gutters align-items-center">
                        <div class="col mr-2">
                            <div class="text-xs font-weight-bold text-warning text-uppercase mb-1">Nuevos Clientes (Mes)</div>
                            <div id="clientes-mes" class="h5 mb-0 font-weight-bold text-gray-800">Cargando...</div>
                        </div>
                        <div class="col-auto"><i class="fas fa-users fa-2x text-gray-300"></i></div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-xl-3 col-md-6 mb-4">
            <div class="card border-left-secondary shadow h-100 py-2">
                <div class="card-body">
                    <div class="row no-gutters align-items-center">
                        <div class="col mr-2">
                            <div class="text-xs font-weight-bold text-secondary text-uppercase mb-1">Nuevas Motos (Mes)</div>
                            <div id="motos-mes" class="h5 mb-0 font-weight-bold text-gray-800">Cargando...</div>
                        </div>
                        <div class="col-auto">
                            <i class="fas fa-motorcycle fa-2x text-gray-300"></i>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Fila de Gráficas -->
    <div class="row">
        <div class="col-xl-8 col-lg-7">
            <div class="card shadow mb-4">
                <div class="card-header py-3">
                    <h6 class="m-0 font-weight-bold text-primary">Resumen de Ingresos Anuales</h6>
                </div>
                <div class="card-body">
                    <div class="chart-area"><canvas id="myAreaChart"></canvas></div>
                </div>
            </div>
        </div>
        <div class="col-xl-4 col-lg-5">
            <div class="card shadow mb-4">
                <div class="card-header py-3">
                    <h6 class="m-0 font-weight-bold text-primary">Top 5 Clientes por Cantidad de Motos</h6>
                </div>
                <div class="card-body">
                    <div class="chart-pie pt-4 pb-2"><canvas id="myPieChart"></canvas></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Fila de mantenimientos diarios -->
    <div class="row">
        <div class="col-lg-12">
            <div class="card shadow mb-4">
                <div class="card-header py-3">
                    <h6 class="m-0 font-weight-bold text-primary">Mantenimientos Realizados Hoy</h6>
                </div>
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-striped" id="tablaMantenimientosDia" width="100%" cellspacing="0">
                            <thead>
                                <tr>
                                    <th>Hora</th>
                                    <th>Placa</th>
                                    <th>Cliente</th>
                                    <th>Detalles de Trabajos</th>
                                    <th class="text-right">Total</th>
                                </tr>
                            </thead>
                            <tbody>
                                <!-- Contenido se llenará con JS -->
                            </tbody>
                            <tfoot>
                                <tr>
                                    <th colspan="4" style="text-align:right">Total del Día:</th>
                                    <th class="text-right" id="totalMantenimientosDia"></th>
                                </tr>
                            </tfoot>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- === MODAL PARA SELECCIONAR FECHA DE REPORTE === -->
    <div class="modal fade" id="modalReporte" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">Generar Reporte de Actividad</h5>
                    <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                        <span aria-hidden="true">×</span>
                    </button>
                </div>
                <div class="modal-body">
                    <p>Seleccione el rango de fechas para generar el reporte de actividad.</p>
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label for="reporte_fecha_inicio">Fecha Inicio:</label>
                                <input type="date" class="form-control" id="reporte_fecha_inicio">
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-group">
                                <label for="reporte_fecha_fin">Fecha Fin:</label>
                                <input type="date" class="form-control" id="reporte_fecha_fin">
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancelar</button>
                    <button type="button" class="btn btn-success" id="btnGenerarExcel"><i class="fas fa-file-excel"></i> Generar Excel</button>
                    <button type="button" class="btn btn-danger" id="btnGenerarPdf"><i class="fas fa-file-pdf"></i> Generar PDF</button>
                </div>
            </div>
        </div>
    </div>

    <!-- NUEVO: Modal para Reportes de Ventas (mismo formato que modalReporte) -->
    <div class="modal fade" id="modalReporteVentas" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">Generar Reporte de Ventas</h5>
                    <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                        <span aria-hidden="true">×</span>
                    </button>
                </div>
                <div class="modal-body">
                    <p>Seleccione el rango de fechas para generar el reporte de ventas.</p>
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label for="reporte_ventas_fecha_inicio">Fecha Inicio:</label>
                                <input type="date" class="form-control" id="reporte_ventas_fecha_inicio">
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-group">
                                <label for="reporte_ventas_fecha_fin">Fecha Fin:</label>
                                <input type="date" class="form-control" id="reporte_ventas_fecha_fin">
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancelar</button>
                    <button type="button" class="btn btn-success" id="btnGenerarVentasExcel"><i class="fas fa-file-excel"></i> Generar Excel</button>
                    <button type="button" class="btn btn-danger" id="btnGenerarVentasPdf"><i class="fas fa-file-pdf"></i> Generar PDF</button>
                </div>
            </div>
        </div>
    </div>

    <?php include 'scripts.php'; ?>
    <script>
        (function($) {
            $(document).ready(function() {

                // Reutilizable: validar fechas del modal
                function validarFechas(inicio, fin) {
                    const hoy = new Date().toISOString().split('T')[0];
                    if (!inicio || !fin) {
                        Swal.fire('Error', 'Debes seleccionar ambas fechas, "Inicio" y "Fin".', 'warning');
                        return false;
                    }
                    if (inicio > hoy || fin > hoy) {
                        Swal.fire('Error', 'Las fechas no pueden ser futuras al día de hoy.', 'warning');
                        return false;
                    }
                    if (fin < inicio) {
                        Swal.fire('Error', 'La "Fecha Fin" no puede ser anterior a la "Fecha Inicio".', 'warning');
                        return false;
                    }
                    return true;
                }

                // Reutilizable: comprueba existencia de registros llamando a generar_reporte.php (formato=json)
                function existeRegistros(tipo, inicio, fin) {
                    const url = `reportes/generar_reporte.php?tipo=${encodeURIComponent(tipo)}&formato=json&inicio=${encodeURIComponent(inicio)}&fin=${encodeURIComponent(fin)}`;
                    return $.getJSON(url).then(function(resp) {
                        // Respuesta esperada: { status: 'success', data: [...] } o { status: 'error', message: '...' }
                        if (resp && resp.status === 'success' && Array.isArray(resp.data) && resp.data.length > 0) {
                            return true;
                        }
                        return false;
                    }).catch(function() {
                        // En caso de error de conexión asumimos que hay datos (para no bloquear la exportación por falsos positivos)
                        return true;
                    });
                }

                // Función principal: valida, comprueba y exporta
                async function checkAndExport(tipoReporte, exportBaseUrl, inicioSelector, finSelector, formato) {
                    const inicio = $(inicioSelector).val();
                    const fin = $(finSelector).val();
                    if (!validarFechas(inicio, fin)) return;

                    const $btn = (formato === 'excel') ? ($('#btnGenerarExcel, #btnGenerarVentasExcel').filter(function() {
                        return $(this).is(':visible');
                    })) : ($('#btnGenerarPdf, #btnGenerarVentasPdf').filter(function() {
                        return $(this).is(':visible');
                    }));

                    $btn.prop('disabled', true).data('orig-text', $btn.html()).html('<i class="fas fa-spinner fa-spin"></i> Procesando...');

                    const hay = await existeRegistros(tipoReporte, inicio, fin);
                    if (!hay) {
                        Swal.fire('Información', 'No hay registros para los filtros seleccionados', 'info');
                        $btn.prop('disabled', false).html($btn.data('orig-text'));
                        return;
                    }

                    // Proceder a exportar: excel descarga directa, pdf abre en nueva pestaña
                    const exportUrl = `${exportBaseUrl}?formato=${encodeURIComponent(formato)}&inicio=${encodeURIComponent(inicio)}&fin=${encodeURIComponent(fin)}`;
                    if (formato === 'pdf') {
                        window.open(exportUrl, '_blank');
                    } else {
                        window.location.href = exportUrl;
                    }

                    // Cerrar modales si existen
                    $('#modalReporte, #modalReporteVentas').modal('hide');
                    $btn.prop('disabled', false).html($btn.data('orig-text'));
                }

                // Mantener comportamiento original de poner hoy como fecha por defecto
                $('#modalReporte').on('show.bs.modal', function() {
                    const hoy = new Date().toISOString().split('T')[0];
                    $('#reporte_fecha_inicio').val(hoy);
                    $('#reporte_fecha_fin').val(hoy);
                });
                $('#modalReporteVentas').on('show.bs.modal', function() {
                    const hoy = new Date().toISOString().split('T')[0];
                    $('#reporte_ventas_fecha_inicio').val(hoy);
                    $('#reporte_ventas_fecha_fin').val(hoy);
                });

                // Botones de MANTENIMIENTOS
                $('#btnGenerarExcel').on('click', function() {
                    checkAndExport('mantenimientos', 'reportes/reporte_dia.php', '#reporte_fecha_inicio', '#reporte_fecha_fin', 'excel');
                });
                $('#btnGenerarPdf').on('click', function() {
                    checkAndExport('mantenimientos', 'reportes/reporte_dia.php', '#reporte_fecha_inicio', '#reporte_fecha_fin', 'pdf');
                });

                // Botones de VENTAS
                $('#btnGenerarVentasExcel').on('click', function() {
                    checkAndExport('ventas', 'reportes/reporte_ventas.php', '#reporte_ventas_fecha_inicio', '#reporte_ventas_fecha_fin', 'excel');
                });
                $('#btnGenerarVentasPdf').on('click', function() {
                    checkAndExport('ventas', 'reportes/reporte_ventas.php', '#reporte_ventas_fecha_inicio', '#reporte_ventas_fecha_fin', 'pdf');
                });

            });
        })(jQuery);
    </script>
    <!-- Script específico para el Dashboard -->
    <script src="js/dashboard.js"></script>
</div>