$(document).ready(function () {
  // ==========================================================
  // SECCIÓN 1: REFERENCIAS Y ESTADO GLOBAL
  // ==========================================================
  const modal = $("#modalMantenimiento");
  const form = $("#formMantenimiento");
  const modalLabel = $("#modalMantenimientoLabel");
  const tablaDetalles = $("#tablaDetallesAgregados");
  const tablaProductos = $("#tablaProductosAgregados");
  const textoTotal = $("#textoTotal");
  const textoTotalTrabajos = $("#textoTotalTrabajos");
  const textoTotalProductos = $("#textoTotalProductos");
  const inputBuscarMoto = $("#inputBuscarMoto");
  const resultadosBusquedaMoto = $("#resultadosBusquedaMoto");
  const inputBuscarTrabajo = $("#inputBuscarTrabajo");
  const resultadosBusquedaTrabajo = $("#resultadosBusqueda");
  const btnAnadirTrabajo = $("#btnAnadirTrabajo");
  const formFiltros = $("#formFiltros");
  const fechaInicioInput = formFiltros.find('[name="filtro_inicio"]');
  const fechaFinInput = formFiltros.find('[name="filtro_fin"]');

  let detallesAgregados = [];
  let productosSeleccionados = [];
  let trabajoSeleccionado = null;
  let productoSeleccionado = null;
  let motoSeleccionada = null;
  let precioUnitarioProductoActual = 0;

  // ==========================================================
  // SECCIÓN 2: FUNCIONES REUTILIZABLES (VALIDACIÓN Y RENDERIZADO)
  // ==========================================================

  const calcularTotal = () => {
    const totalTrabajos = detallesAgregados.reduce((sum, item) => sum + item.subtotal, 0);
    const totalProductos = productosSeleccionados.reduce((sum, item) => sum + item.subtotal, 0);
    const totalGeneral = totalTrabajos + totalProductos;

    textoTotalTrabajos.text(`$ ${totalTrabajos.toLocaleString("es-CO", { minimumFractionDigits: 2 })}`);
    textoTotalProductos.text(`$ ${totalProductos.toLocaleString("es-CO", { minimumFractionDigits: 2 })}`);
    textoTotal.text(`$ ${totalGeneral.toLocaleString("es-CO", { minimumFractionDigits: 2 })}`);
    form.find('[name="total"]').val(totalGeneral);
  };

  const renderizarTablaDetalles = () => {
    tablaDetalles.empty();
    detallesAgregados.forEach((item, index) => {
      const fila = `
                <tr>
                    <td>${item.detalle}</td>
                    <td>${item.cantidad}</td>
                    <td>$ ${parseFloat(item.precio_unitario).toLocaleString("es-CO")}</td>
                    <td>$ ${parseFloat(item.subtotal).toLocaleString("es-CO")}</td>
                    <td><button type="button" class="btn btn-danger btn-sm btn-quitar-detalle" data-index="${index}">×</button></td>
                </tr>`;
      tablaDetalles.append(fila);
    });
    calcularTotal();
  };

  const renderizarTablaProductos = () => {
    tablaProductos.empty();
    productosSeleccionados.forEach((item, index) => {
      const fila = `
                <tr>
                    <td>${item.nombre}</td>
                    <td>${item.ean}</td>
                    <td><input type="number" class="form-control form-control-sm input-cantidad-producto" value="${item.cantidad}" min="1" data-index="${index}"></td>
                    <td>$ ${parseFloat(item.precio_unitario).toLocaleString("es-CO")}</td>
                    <td>$ ${parseFloat(item.subtotal).toLocaleString("es-CO")}</td>
                    <td><button type="button" class="btn btn-danger btn-sm btn-quitar-producto" data-index="${index}">×</button></td>
                </tr>`;
      tablaProductos.append(fila);
    });
    calcularTotal();
  };

  const validarFechaNoFutura = (input) => {
    const feedback = input.next(".invalid-feedback");
    const fechaSeleccionadaStr = input.val();

    if (!fechaSeleccionadaStr) {
      input.addClass("is-invalid");
      feedback.text("La fecha y hora son obligatorias.");
      return false;
    }

    if (new Date(fechaSeleccionadaStr) > new Date()) {
      input.addClass("is-invalid");
      feedback.text("La fecha y hora no pueden ser futuras.");
      return false;
    }

    input.removeClass("is-invalid").addClass("is-valid");
    return true;
  };

  const validarKilometraje = (input) => {
    const feedback = input.next(".invalid-feedback");
    const valorStr = input.val();

    if (!valorStr) {
      input.addClass("is-invalid");
      feedback.text("El kilometraje es obligatorio.");
      return false;
    }

    const valor = parseInt(valorStr, 10);
    const regex = /^\d{1,6}$/;

    if (isNaN(valor) || !regex.test(valorStr) || valor < 0) {
      input.addClass("is-invalid");
      feedback.text("Debe ser un número de hasta 6 dígitos.");
      return false;
    }

    input.removeClass("is-invalid").addClass("is-valid");
    return true;
  };

  const validarMotoSeleccionada = () => {
    const inputGroup = inputBuscarMoto.closest(".form-group");
    if (motoSeleccionada && form.find('[name="id_placa"]').val()) {
      inputBuscarMoto.removeClass("is-invalid").addClass("is-valid");
      inputGroup.find(".invalid-feedback").text("");
      return true;
    }
    inputBuscarMoto.removeClass("is-valid").addClass("is-invalid");
    inputGroup.find(".invalid-feedback").text("Debe seleccionar una moto de la lista.");
    return false;
  };

  // ==========================================================
  // SECCIÓN 3: LÓGICA DE LOS BUSCADORES Y DETALLES (TRABAJOS)
  // ==========================================================

  // --- Buscador de Motos ---
  inputBuscarMoto.on("keyup", function () {
    motoSeleccionada = null;
    form.find('[name="id_placa"]').val("");
    detallesAgregados = [];
    productosSeleccionados = [];
    renderizarTablaDetalles();
    renderizarTablaProductos();
    inputBuscarTrabajo.val("");
    $("#inputBuscarProducto").val("");
    inputBuscarMoto.removeClass("is-valid is-invalid");

    const searchTerm = $(this).val();
    if (searchTerm.length < 2) {
      resultadosBusquedaMoto.empty().hide();
      return;
    }
    $.ajax({
      url: "../ajax/procesar_mantenimiento.php",
      type: "GET",
      data: { accion: "buscar_motos", term: searchTerm },
      dataType: "json",
      success: (data) => {
        resultadosBusquedaMoto.empty().show();
        data.forEach((moto) => {
          const texto = `${moto.id_placa} - ${moto.nombre}`;
          resultadosBusquedaMoto.append(`<a href="#" class="list-group-item list-group-item-action resultado-moto" 
                        data-placa="${moto.id_placa}" data-cilindraje="${moto.cilindraje}" data-texto="${texto}">
                        ${texto}
                    </a>`);
        });
      },
    });
  });

  // Evento al seleccionar una moto de la lista
  $(document).on("click", ".resultado-moto", function (e) {
    e.preventDefault();
    motoSeleccionada = { placa: $(this).data("placa"), cilindraje: $(this).data("cilindraje") };
    inputBuscarMoto.val($(this).data("texto"));
    form.find('[name="id_placa"]').val(motoSeleccionada.placa);
    resultadosBusquedaMoto.hide();
    validarMotoSeleccionada(); // Validar inmediatamente
  });

  // --- Buscador de Trabajos (con validación de CC) ---
  inputBuscarTrabajo.on("keyup", function () {
    if (!motoSeleccionada) {
      Swal.fire("Atención", "Primero debes seleccionar una moto.", "warning");
      $(this).val("");
      return;
    }
    const searchTerm = $(this).val();
    trabajoSeleccionado = null;
    btnAnadirTrabajo.prop("disabled", true);
    if (searchTerm.length < 2) {
      resultadosBusquedaTrabajo.empty().hide();
      return;
    }
    $.ajax({
      url: "../ajax/procesar_mantenimiento.php",
      type: "GET",
      data: {
        accion: "buscar_trabajos",
        term: searchTerm,
        cilindraje: motoSeleccionada.cilindraje, // ¡Enviamos el CC!
      },
      dataType: "json",
      success: (data) => {
        resultadosBusquedaTrabajo.empty().show();
        if (data.length > 0) {
          data.forEach((trabajo) => {
            resultadosBusquedaTrabajo.append(
              `<a href="#" class="list-group-item list-group-item-action resultado-trabajo" data-id="${trabajo.id_tipo}" data-precio="${trabajo.precio_unitario}" data-detalle="${trabajo.detalle}">${trabajo.detalle}</a>`
            );
          });
        } else {
          resultadosBusquedaTrabajo.html('<div class="list-group-item text-muted">No se encontraron trabajos para este cilindraje.</div>');
        }
      },
    });
  });

  // Evento al seleccionar un trabajo de la lista
  $(document).on("click", ".resultado-trabajo", function (e) {
    e.preventDefault();
    trabajoSeleccionado = {
      id: $(this).data("id"),
      precio: $(this).data("precio"),
      detalle: $(this).data("detalle"),
    };
    inputBuscarTrabajo.val($(this).data("detalle"));
    btnAnadirTrabajo.prop("disabled", false);
    resultadosBusquedaTrabajo.empty().hide(); // Ocultamos y vaciamos la lista
  });

  btnAnadirTrabajo.on("click", function () {
    if (!trabajoSeleccionado) return;
    const cantidad = parseInt($("#inputCantidad").val());
    if (isNaN(cantidad) || cantidad < 1) {
      Swal.fire("Error", "La cantidad debe ser un número válido mayor a cero.", "warning");
      return;
    }

    detallesAgregados.push({
      id_tipo: trabajoSeleccionado.id,
      detalle: trabajoSeleccionado.detalle,
      cantidad: cantidad,
      precio_unitario: trabajoSeleccionado.precio,
      subtotal: trabajoSeleccionado.precio * cantidad,
    });

    renderizarTablaDetalles();
    trabajoSeleccionado = null;
    inputBuscarTrabajo.val(""); // Limpiamos el input de búsqueda
    $("#inputCantidad").val(1);
    $(this).prop("disabled", true); // Deshabilitamos el botón de añadir
  });

  tablaDetalles.on("click", ".btn-quitar-detalle", function () {
    detallesAgregados.splice($(this).data("index"), 1);
    renderizarTablaDetalles();
  });

  // ==========================================================
  // SECCIÓN 3.5: LÓGICA DE PRODUCTOS (NUEVA)
  // ==========================================================

  // --- Búsqueda de Productos ---
  $("#inputBuscarProducto").on("keyup", function () {
    const termino = $(this).val().trim();

    if (termino.length < 2) {
      $("#resultadosBusquedaProductos").empty().hide();
      return;
    }

    $.ajax({
      url: "../ajax/procesar_mantenimiento.php",
      method: "GET",
      data: {
        accion: "buscar_productos",
        termino: termino,
      },
      dataType: "json",
      success: function (productos) {
        const resultados = $("#resultadosBusquedaProductos");
        resultados.empty().show();

        if (productos.length === 0) {
          resultados.html('<div class="list-group-item">No se encontraron productos</div>');
          return;
        }

        productos.forEach(function (prod) {
          const stock = prod.en_stock > 0 ? `(Stock: ${prod.en_stock})` : "(Sin stock)";
          const item = `
                        <a href="#" class="list-group-item list-group-item-action producto-item" 
                           data-id="${prod.id_producto}" 
                           data-nombre="${prod.nombre}" 
                           data-ean="${prod.ean13}"
                           data-precio="${prod.precio_venta_cop}"
                           data-stock="${prod.en_stock}">
                            <strong>${prod.nombre}</strong><br>
                            <small>EAN: ${prod.ean13} | Precio: $${parseFloat(prod.precio_venta_cop).toLocaleString("es-CO", { minimumFractionDigits: 2 })} ${stock}</small>
                        </a>
                    `;
          resultados.append(item);
        });
      },
    });
  });

  $(document).on("click", ".producto-item", function (e) {
    e.preventDefault();

    const id = $(this).data("id");
    const nombre = $(this).data("nombre");
    const ean = $(this).data("ean");
    const precio = parseFloat($(this).data("precio"));
    const stock = parseInt($(this).data("stock"));

    precioUnitarioProductoActual = precio;

    $("#inputBuscarProducto").val(nombre);
    $("#resultadosBusquedaProductos").empty().hide();
    $("#btnAnadirProducto").prop("disabled", false).data("id", id).data("ean", ean).data("stock", stock);
  });

  $("#btnAnadirProducto").on("click", function () {
    const placaVal = form.find('[name="id_placa"]').val();
    if (!motoSeleccionada || !placaVal) {
      Swal.fire({
        icon: "error",
        title: "Placa no seleccionada",
        text: "Debe seleccionar una moto (placa) antes de añadir productos.",
      });
      return;
    }

    const id_producto = $(this).data("id");
    const ean = $(this).data("ean");
    const nombre = $("#inputBuscarProducto").val();
    const cantidad = parseInt($("#inputCantidadProducto").val()) || 1;
    const stock = parseInt($(this).data("stock"));

    if (!id_producto || !nombre) {
      Swal.fire("Error", "Selecciona un producto válido", "error");
      return;
    }

    if (cantidad > stock) {
      Swal.fire("Error", `No hay suficiente stock. Disponible: ${stock}`, "warning");
      return;
    }

    if (productosSeleccionados.some((p) => p.id_producto === id_producto)) {
      Swal.fire("Advertencia", "Este producto ya está agregado", "warning");
      return;
    }

    const subtotal = precioUnitarioProductoActual * cantidad;

    productosSeleccionados.push({
      id_producto: id_producto,
      nombre: nombre,
      ean: ean,
      cantidad: cantidad,
      precio_unitario: precioUnitarioProductoActual,
      subtotal: subtotal,
    });

    renderizarTablaProductos();
    $("#inputBuscarProducto").val("");
    $("#inputCantidadProducto").val(1);
    $("#btnAnadirProducto").prop("disabled", true).removeData();
  });

  tablaProductos.on("click", ".btn-quitar-producto", function () {
    productosSeleccionados.splice($(this).data("index"), 1);
    renderizarTablaProductos();
  });

  tablaProductos.on("change", ".input-cantidad-producto", function () {
    const index = $(this).data("index");
    const nuevaCantidad = parseInt($(this).val()) || 1;
    productosSeleccionados[index].cantidad = nuevaCantidad;
    productosSeleccionados[index].subtotal = productosSeleccionados[index].precio_unitario * nuevaCantidad;
    renderizarTablaProductos();
  });

  // ==========================================================
  // SECCIÓN 4: MANEJO DE MODALES (ABRIR, ENVIAR)
  // ==========================================================

  // --- Abrir modal para AGREGAR ---
  $('[data-target="#modalMantenimiento"]').on("click", function () {
    form[0].reset();
    form.find(".is-valid, .is-invalid").removeClass("is-valid is-invalid");
    detallesAgregados = [];
    productosSeleccionados = [];
    renderizarTablaDetalles();
    renderizarTablaProductos();
    motoSeleccionada = null;
    modalLabel.text("Registrar Nuevo Mantenimiento");
    form.find('[name="accion"]').val("agregar");
    form.find('[name="id_mantenimientos"]').val("0");
    inputBuscarMoto.prop("disabled", false); // El buscador de moto está HABILITADO
    modal.modal("show");
  });

  // --- Abrir modal para EDITAR ---
  $("#dataTableMantenimientos tbody").on("click", ".btn-editar", function () {
    const id = $(this).data("id");
    $.ajax({
      url: "../ajax/procesar_mantenimiento.php",
      type: "GET",
      data: { accion: "obtener_mantenimiento", id: id },
      dataType: "json",
      success: (data) => {
        if (data && data.main) {
          form[0].reset();
          form.find(".is-valid, .is-invalid").removeClass("is-valid is-invalid");

          modalLabel.text("Editar Mantenimiento #" + data.main.id_mantenimientos);
          form.find('[name="accion"]').val("actualizar");
          form.find('[name="id_mantenimientos"]').val(data.main.id_mantenimientos);

          // --- ¡LÓGICA MEJORADA PARA MODO EDICIÓN! ---
          const textoMoto = `${data.main.id_placa} - ${data.main.nombre_cliente}`;
          motoSeleccionada = { placa: data.main.id_placa, cilindraje: data.main.cilindraje };

          // Llenamos el input de búsqueda y lo deshabilitamos
          inputBuscarMoto.val(textoMoto).prop("disabled", true);
          // Llenamos el campo oculto con la placa
          form.find('[name="id_placa"]').val(data.main.id_placa);
          form.find('[name="fecha_realizo"]').val(data.main.fecha_realizo.replace(" ", "T"));
          form.find('[name="kilometraje"]').val(data.main.kilometraje);
          form.find('[name="observaciones_entrada"]').val(data.main.observaciones_entrada);
          form.find('[name="observaciones_salida"]').val(data.main.observaciones_salida);

          detallesAgregados = data.details.map((d) => ({
            id_tipo: d.id_tipo,
            detalle: d.detalle,
            cantidad: d.cantidad,
            precio_unitario: parseFloat(d.precio_unitario),
            subtotal: d.cantidad * parseFloat(d.precio_unitario),
          }));
          renderizarTablaDetalles();

          // Cargar productos del mantenimiento
          productosSeleccionados = (data.productos || []).map((p) => ({
            id_producto: p.id_producto,
            nombre: p.nombre,
            ean: p.ean13 || "",
            cantidad: parseInt(p.cantidad),
            precio_unitario: parseFloat(p.precio_venta_cop),
            subtotal: parseFloat(p.precio_venta_cop) * parseInt(p.cantidad),
          }));
          renderizarTablaProductos();

          modal.modal("show");
        }
      },
    });
  });

  // --- ENVÍO DEL FORMULARIO (Agregar y Editar) ---
  form.off("submit").on("submit", function (e) {
    e.preventDefault();

    const esMotoValida = validarMotoSeleccionada();
    const esFechaValida = validarFechaNoFutura(form.find('[name="fecha_realizo"]'));
    const esKmValido = validarKilometraje(form.find('[name="kilometraje"]'));

    const hayDetalles = detallesAgregados.length > 0;
    if (!hayDetalles) Swal.fire("Error", "Debe añadir al menos un trabajo realizado.", "warning");

    if (!(esMotoValida && esFechaValida && esKmValido && hayDetalles)) return;

    const datos = {
      id_placa: form.find('input[name="id_placa"]').val() || null,
      fecha_realizo: form.find('input[name="fecha_realizo"]').val() || null,
      kilometraje: parseInt(form.find('input[name="kilometraje"]').val()) || 0,
      total: parseFloat(form.find('input[name="total"]').val()) || 0,
      observaciones_entrada: form.find('textarea[name="observaciones_entrada"]').val() || null,
      observaciones_salida: form.find('textarea[name="observaciones_salida"]').val() || null,
      trabajos: detallesAgregados,
      productos: productosSeleccionados,
      accion_form: form.find('[name="accion"]').val() || null,
      id_mantenimientos: form.find('[name="id_mantenimientos"]').val() || null,
    };

    const $btnSubmit = form.find('button[type="submit"]');
    $btnSubmit.prop("disabled", true);

    $.ajax({
      url: "../ajax/procesar_mantenimiento.php?accion=guardar_mantenimiento",
      method: "POST",
      data: JSON.stringify(datos),
      contentType: "application/json",
      dataType: "json",
      success: function (response) {
        $btnSubmit.prop("disabled", false);
        modal.modal("hide");

        const titulo = response.success || response.status === "success" ? "¡Éxito!" : "Error";
        const tipo = response.success || response.status === "success" ? "success" : "error";
        const mensaje = response.message || response.msg || "Respuesta desconocida del servidor";

        Swal.fire(titulo, mensaje, tipo).then(() => {
          if (response.success || response.status === "success") location.reload();
        });
      },
      error: function (xhr, status, error) {
        $btnSubmit.prop("disabled", false);
        Swal.fire("Error", "Error en la solicitud. Revisa la consola para más detalles.", "error");
      },
    });
  });

  // ==========================================================
  // SECCIÓN 5: VER DETALLES Y ELIMINAR
  // ==========================================================

  $("#dataTableMantenimientos tbody").on("click", ".btn-ver-detalles", function () {
    const id = $(this).data("id");
    const fila = $(this).closest("tr");
    const info = `<strong>Placa:</strong> ${fila.find("td:eq(1)").text()} | <strong>Cliente:</strong> ${fila.find("td:eq(2)").text()} | <strong>Fecha:</strong> ${fila.find("td:eq(3)").text()}`;
    $("#obsEntrada").text(fila.data("obs-entrada") || "N/A");
    $("#obsSalida").text(fila.data("obs-salida") || "N/A");

    $("#infoGeneralMantenimiento").html(info);
    $("#detallesBody").html('<tr><td colspan="3" class="text-center">Cargando...</td></tr>');
    $("#productosDetallesBody").html('<tr><td colspan="5" class="text-center">Cargando...</td></tr>');

    $.ajax({
      url: "../ajax/procesar_mantenimiento.php",
      type: "GET",
      data: { accion: "obtener_detalles", id: id },
      dataType: "json",
      success: (data) => {
        $("#detallesBody").empty();
        if (data.length > 0) {
          data.forEach((item) => {
            const filaDetalle = `<tr><td>${item.detalle}</td><td>${item.cantidad}</td><td>$ ${parseFloat(item.subtotal).toLocaleString("es-CO")}</td></tr>`;
            $("#detallesBody").append(filaDetalle);
          });
        } else {
          $("#detallesBody").html('<tr><td colspan="3" class="text-center">No se encontraron detalles.</td></tr>');
        }
      },
    });

    $.ajax({
      url: "../ajax/procesar_mantenimiento.php",
      type: "GET",
      data: { accion: "obtener_productos", id: id },
      dataType: "json",
      success: (data) => {
        $("#productosDetallesBody").empty();
        if (data && data.length > 0) {
          data.forEach((item) => {
            const filaProducto = `<tr><td>${item.nombre}</td><td>${item.ean13 || "-"}</td><td>${item.cantidad}</td><td>$ ${parseFloat(item.precio_venta_cop).toLocaleString("es-CO")}</td><td>$ ${(
              parseFloat(item.precio_venta_cop) * item.cantidad
            ).toLocaleString("es-CO")}</td></tr>`;
            $("#productosDetallesBody").append(filaProducto);
          });
        } else {
          $("#productosDetallesBody").html('<tr><td colspan="5" class="text-center">No se encontraron productos.</td></tr>');
        }
      },
    });

    let idParaEliminar;
    $("#dataTableMantenimientos tbody").on("click", ".btn-eliminar", function () {
      idParaEliminar = $(this).data("id");
      $("#modalEliminarMantenimiento").modal("show");
    });

    $("#btnConfirmarEliminar").on("click", function () {
      $.ajax({
        url: "../ajax/procesar_mantenimiento.php",
        type: "POST",
        data: { accion: "eliminar", id: idParaEliminar },
        dataType: "json",
        success: (response) => {
          $("#modalEliminarMantenimiento").modal("hide");
          Swal.fire(response.status === "success" ? "¡Eliminado!" : "Error", response.message, response.status).then(() => {
            if (response.status === "success") location.reload();
          });
        },
      });
    });

    // ==========================================================
    // SECCIÓN 6: VALIDACIONES DE FILTROS
    // ==========================================================

    formFiltros.on("submit", function (e) {
      const fechaInicio = fechaInicioInput.val();
      const fechaFin = fechaFinInput.val();
      const hoy = new Date().toISOString().split("T")[0];

      if (fechaInicio && fechaInicio > hoy) {
        e.preventDefault();
        Swal.fire({
          icon: "error",
          title: "Fecha incorrecta",
          text: 'La "Fecha Inicio" no puede ser una fecha futura.',
        });
        return;
      }

      if (fechaFin && fechaFin > hoy) {
        e.preventDefault();
        Swal.fire({
          icon: "error",
          title: "Fecha incorrecta",
          text: 'La "Fecha Fin" no puede ser una fecha futura.',
        });
        return;
      }

      if (fechaInicio && fechaFin && fechaFin < fechaInicio) {
        e.preventDefault();
        Swal.fire({
          icon: "error",
          title: "Rango incorrecto",
          text: 'La "Fecha Fin" no puede ser anterior a la "Fecha Inicio".',
        });
      }
    });

    // === DataTable ===
    if ($.fn.DataTable.isDataTable("#dataTableMantenimientos")) {
      $("#dataTableMantenimientos").DataTable().destroy();
    }

    $("#dataTableMantenimientos").DataTable({
      "language": {
        "sProcessing": "Procesando...",
        "sLengthMenu": "Mostrar _MENU_ mantenimientos",
        "sZeroRecords": "No se encontraron mantenimientos",
        "sEmptyTable": "No hay mantenimientos registrados",
        "sInfo": "Mostrando mantenimientos del _START_ al _END_ de un total de _TOTAL_",
        "sInfoEmpty": "Mostrando 0 mantenimientos",
        "sInfoFiltered": "(filtrado de un total de _MAX_ mantenimientos)",
        "sLoadingRecords": "Cargando...",
        "oPaginate": {
          "sFirst": "Primero",
          "sLast": "Último",
          "sNext": "Siguiente",
          "sPrevious": "Anterior",
        },
      },
      "pageLength": 10,
      "order": [[3, "desc"]],
      "columnDefs": [
        {
          "targets": -1,
          "orderable": false,
          "searchable": false,
        },
      ],
      "responsive": true,
      "autoWidth": false,
    });
  });
});
