$(document).ready(function () {
  const tipoReporteSelect = $("#tipo_reporte");
  const contenedorFiltros = $("#contenedor-filtros");
  const cardResultados = $("#cardResultados");
  let dataTableInstance = null;

  // ¡CONFIGURACIÓN!
  const configFiltros = {
    "actividad": ["fechas", "texto"],
    "mantenimiento_de_hoy": [],
    "mantenimientos": ["fechas", "texto"],
    "clientes": ["texto"],
    "motos": ["texto"],
    "marcas": ["texto"],
    "referencias": ["texto"],
    "modelos": ["number"],
    "cilindrajes": ["number"],
    "colores": ["texto"],
    "tipos_trabajos": ["texto"],
    "productos": ["fechas", "texto", "number"],
    "ventas": ["fechas", "texto"],
  };

  // Mapeo de tipos de reporte a archivos de exportación
  const exportConfig = {
    "ventas": "../reportes/reporte_ventas.php",
    "productos": "../reportes/reporte_productos.php",
  };

  // Mostrar/ocultar filtros dinámicamente
  tipoReporteSelect.on("change", function () {
    const tipo = $(this).val();

    // Ocultar todos los filtros
    contenedorFiltros.find(".filtro-dinamico").hide();
    cardResultados.fadeOut();

    if (tipo && configFiltros[tipo]) {
      const filtrosRequeridos = configFiltros[tipo];

      if (filtrosRequeridos.length === 0) {
        $("#placeholder-filtros").html('<p class="text-muted">Este reporte no requiere filtros.</p>').show();
      } else {
        $("#placeholder-filtros").hide();
        // Mostrar solo los filtros necesarios
        filtrosRequeridos.forEach((filtro) => {
          $("#filtro_" + filtro).show();
        });
      }
    } else {
      $("#placeholder-filtros").html('<p class="text-muted">Seleccione un tipo de reporte.</p>').show();
    }
  });

  function validarYConstruirParametros() {
    const tipo = tipoReporteSelect.val();
    if (!tipo) {
      Swal.fire("Error", "Debes seleccionar un tipo de reporte.", "warning");
      return null;
    }

    let params = new FormData();
    params.append("tipo", tipo);
    params.append("accion", "reporte");

    // --- VALIDACIÓN DE FECHAS ---
    if ($("#filtro_fechas").is(":visible")) {
      const inicio = $('[name="inicio"]').val();
      const fin = $('[name="fin"]').val();
      const hoy = new Date().toISOString().split("T")[0];

      if (!inicio || !fin) {
        Swal.fire("Error", "Debes seleccionar una fecha de inicio y una de fin.", "warning");
        return null;
      }

      if (inicio > hoy || fin > hoy) {
        Swal.fire("Error", "Las fechas no pueden ser futuras al día de hoy.", "warning");
        return null;
      }

      if (fin < inicio) {
        Swal.fire("Error", "La fecha de fin no puede ser anterior a la de inicio.", "warning");
        return null;
      }

      params.append("inicio", inicio);
      params.append("fin", fin);
    }

    // --- FILTRO DE BÚSQUEDA DE TEXTO ---
    if ($("#filtro_texto").is(":visible")) {
      const busqueda = $('[name="busqueda"]').val().trim();
      if (busqueda) {
        params.append("busqueda", busqueda);
      }
    }

    // --- VALIDACIÓN PARA FILTROS NUMÉRICOS (PRECIO) ---
    if ($("#filtro_number").is(":visible")) {
      const inicio = $('[name="rango_inicio"]').val();
      const fin = $('[name="rango_fin"]').val();

      if ((inicio && !fin) || (!inicio && fin)) {
        Swal.fire("Error", 'Debes completar ambos campos del rango ("Desde" y "Hasta").', "warning");
        return null;
      }

      if (inicio && fin) {
        const numInicio = parseFloat(inicio);
        const numFin = parseFloat(fin);
        if (isNaN(numInicio) || isNaN(numFin)) {
          Swal.fire("Error", "Los valores del rango deben ser números.", "warning");
          return null;
        }
        if (numFin < numInicio) {
          Swal.fire("Error", 'El valor "Hasta" no puede ser menor que "Desde".', "warning");
          return null;
        }
        params.append("rango_inicio", numInicio);
        params.append("rango_fin", numFin);
      }
    }

    return params;
  }

  // --- VISUALIZAR EL REPORTE ---
  $("#btnVisualizarReporte").on("click", function () {
    const btn = $(this);
    const params = validarYConstruirParametros();
    if (!params) {
      console.error("Validación fallida");
      return;
    }

    const tipo = tipoReporteSelect.val();
    let endpoint = "../ajax/procesar_venta.php";
    let procesarFn = procesarVentas;

    if (tipo === "productos") {
      endpoint = "../ajax/procesar_producto.php";
      procesarFn = procesarProductos;
    }

    $.ajax({
      url: endpoint,
      type: "POST",
      data: params,
      processData: false,
      contentType: false,
      dataType: "json",
      beforeSend: () => btn.prop("disabled", true).html('<i class="fas fa-spinner fa-spin"></i> Cargando...'),
      success: function (response) {
        if (response && Array.isArray(response) && response.length > 0) {
          const resultado = procesarFn(response, tipo);
          mostrarResultados(resultado.datos, resultado.encabezados, resultado.titulo);
        } else {
          Swal.fire("Sin resultados", "No se encontraron datos para los filtros seleccionados.", "info");
          cardResultados.fadeOut();
        }
      },
      error: function (jqXHR, textStatus, errorThrown) {
        console.error("Error AJAX - Status:", jqXHR.status);
        console.error("Error AJAX - Response:", jqXHR.responseText);
        console.error("Error AJAX - Text:", textStatus);
        Swal.fire("Error", "No se pudo conectar con el servidor. Verifica la consola para más detalles.", "error");
      },
      complete: () => btn.prop("disabled", false).html('<i class="fas fa-search"></i> Visualizar Reporte'),
    });
  });

  // Procesar respuesta de Ventas
  function procesarVentas(datos, tipo) {
    const encabezados = ["id_venta", "codigo_venta", "fecha_venta", "cliente", "total"];
    const datosFormateados = datos.map((row) => ({
      "id_venta": row.id_venta || "-",
      "codigo_venta": row.codigo_venta || "-",
      "fecha_venta": row.fecha_venta ? new Date(row.fecha_venta).toLocaleDateString("es-CO") : "-",
      "cliente": row.cliente || "Consumidor",
      "total": "$ " + parseFloat(row.total || 0).toLocaleString("es-CO", { minimumFractionDigits: 2 }),
    }));
    return {
      datos: datosFormateados,
      encabezados: ["ID Venta", "Código Venta", "Fecha Venta", "Cliente", "Total (COP)"],
      encabezadosKeys: encabezados,
      titulo: "Reporte de Ventas Realizadas",
    };
  }

  // Procesar respuesta de Productos
  function procesarProductos(datos, tipo) {
    const encabezados = ["id_producto", "nombre", "ean13", "precio_venta_cop", "en_stock", "estado_texto", "fecha_creacion"];
    const datosFormateados = datos.map((row) => ({
      "id_producto": row.id_producto || "-",
      "nombre": row.nombre || "-",
      "ean13": row.ean13 || "-",
      "precio_venta_cop": "$ " + parseFloat(row.precio_venta_cop || 0).toLocaleString("es-CO", { minimumFractionDigits: 2 }),
      "en_stock": row.en_stock || 0,
      "estado_texto": row.estado_texto || "Sin estado",
      "fecha_creacion": row.fecha_creacion ? new Date(row.fecha_creacion).toLocaleDateString("es-CO") : "-",
    }));
    return {
      datos: datosFormateados,
      encabezados: ["ID", "Nombre", "EAN-13", "Precio (COP)", "En Stock", "Estado", "Fecha Creación"],
      encabezadosKeys: encabezados,
      titulo: "Reporte de Productos",
    };
  }

  // Mostrar resultados en tabla
  function mostrarResultados(datos, encabezados, titulo, encabezadosKeys) {
    if (dataTableInstance) {
      dataTableInstance.destroy();
    }
    const tablaResultados = $("#tablaResultados").empty();

    let thead = "<thead><tr>";
    encabezados.forEach((enc) => (thead += `<th>${enc}</th>`));
    thead += "</tr></thead>";

    let tbody = "<tbody>";
    datos.forEach((fila) => {
      tbody += "<tr>";
      encabezados.forEach((enc) => {
        // Buscar el key correspondiente en el objeto
        let valor = "-";

        // Intentar encontrar la clave en el objeto de varias formas
        for (let key in fila) {
          if (fila.hasOwnProperty(key)) {
            valor = fila[key];
            break;
          }
        }

        // Si la fila es un objeto, buscar por la columna actual
        const nombreSinEspacios = enc
          .toLowerCase()
          .replace(/\s+/g, "_")
          .replace(/[\(\)]/g, "");
        if (fila[nombreSinEspacios] !== undefined) {
          valor = fila[nombreSinEspacios];
        }

        tbody += `<td>${valor}</td>`;
      });
      tbody += "</tr>";
    });
    tbody += "</tbody>";

    tablaResultados.append(thead).append(tbody);

    dataTableInstance = $("#tablaResultados").DataTable({
      language: {
        sProcessing: "Procesando...",
        sLengthMenu: "Mostrar _MENU_ registros",
        sZeroRecords: "No se encontraron resultados",
        sEmptyTable: "No hay datos disponibles",
        sInfo: "Mostrando registros del _START_ al _END_ de un total de _TOTAL_ registros",
        sInfoEmpty: "Mostrando registros del 0 al 0 de un total de 0 registros",
        sInfoFiltered: "(filtrado de un total de _MAX_ registros)",
        sLoadingRecords: "Cargando...",
        oPaginate: {
          sFirst: "Primero",
          sLast: "Último",
          sNext: "Siguiente",
          sPrevious: "Anterior",
        },
      },
      responsive: true,
      pageLength: 10,
      order: [[0, "desc"]],
      autoWidth: false,
    });

    $("#tituloResultado").text(titulo);
    cardResultados.fadeIn();
  }

  // --- EXPORTAR ---
  function generarExportacion(formato) {
    const tipo = tipoReporteSelect.val();

    // Validar que haya un reporte visualizado
    if (!tipo || !cardResultados.is(":visible")) {
      Swal.fire("Atención", "Debes visualizar un reporte antes de exportar.", "info");
      return;
    }

    // Obtener parámetros base
    let queryParams = new URLSearchParams();

    // Añadir parámetros según el tipo de reporte
    if ($("#filtro_fechas").is(":visible")) {
      const inicio = $('[name="inicio"]').val();
      const fin = $('[name="fin"]').val();
      if (inicio && fin) {
        queryParams.append("inicio", inicio);
        queryParams.append("fin", fin);
      }
    }

    if ($("#filtro_texto").is(":visible")) {
      const busqueda = $('[name="busqueda"]').val().trim();
      if (busqueda) {
        queryParams.append("busqueda", busqueda);
      }
    }

    if ($("#filtro_number").is(":visible")) {
      const rango_inicio = $('[name="rango_inicio"]').val();
      const rango_fin = $('[name="rango_fin"]').val();
      if (rango_inicio) queryParams.append("rango_inicio", rango_inicio);
      if (rango_fin) queryParams.append("rango_fin", rango_fin);
    }

    queryParams.append("formato", formato);

    // Determinar el endpoint de exportación
    let endpoint;

    if (tipo === "ventas") {
      // Usar reporte_ventas.php para exportación de ventas
      endpoint = "../reportes/reporte_ventas.php?" + queryParams.toString();
    } else if (tipo === "productos") {
      // Usar reporte_productos.php para exportación de productos
      endpoint = "../reportes/reporte_productos.php?" + queryParams.toString();
    } else {
      // Para otros reportes, podría implementarse más adelante
      Swal.fire("Info", "La exportación para este reporte aún no está disponible.", "info");
      return;
    }

    if (formato === "pdf") {
      window.open(endpoint, "_blank");
    } else {
      window.location.href = endpoint;
    }
  }

  $(document).on("click", ".btn-exportar", function () {
    generarExportacion($(this).data("formato"));
  });
});
