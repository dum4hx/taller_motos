$(document).ready(function () {
  const $tabla = $("#dataTableProductos");
  const $busqueda = $("#busquedaProducto");
  const $fechaInicio = $("#filtro_fecha_inicio");
  const $fechaFin = $("#filtro_fecha_fin");
  const $precioMin = $("#filtro_precio_min");
  const $precioMax = $("#filtro_precio_max");

  let idParaDeshabilitar = null;
  let nombreParaDeshabilitar = "";

  // Inicializar DataTable
  const table = $tabla.DataTable({
    ajax: {
      url: "../ajax/procesar_producto.php",
      data: function (d) {
        // Añadir filtros personalizados
        d.accion = "listar";
        d.searchTerm = $busqueda.val().trim();
        d.fecha_inicio = $fechaInicio.val();
        d.fecha_fin = $fechaFin.val();
        d.precio_min = $precioMin.val();
        d.precio_max = $precioMax.val();
      },
      // Log de la respuesta del listado
      dataSrc: function (json) {
        return json;
      },
    },
    columns: [
      { data: "id_producto" },
      { data: "nombre" },
      { data: "ean13" },
      {
        data: "precio_venta_cop",
        render: function (data) {
          return "$ " + parseFloat(data || 0).toLocaleString("es-CO", { minimumFractionDigits: 2 });
        },
      },
      { data: "en_stock" },
      { data: "estado_texto" },
      { data: "fecha_creacion" },
      {
        data: null,
        orderable: false,
        searchable: false,
        render: function (data, type, row) {
          let btns = "";
          btns += `<button class="btn btn-sm btn-info btn-editar mr-1" data-id="${row.id_producto}" title="Editar"><i class="fas fa-edit"></i></button>`;
          // No boton de borrar; se reemplaza por deshabilitar
          if (row.estado_texto && row.estado_texto.toLowerCase().includes("deshabil")) {
            btns += `<button class="btn btn-sm btn-secondary btn-habilitar" data-id="${row.id_producto}" data-nombre="${encodeURIComponent(
              row.nombre
            )}" title="Habilitar"><i class="fas fa-toggle-on"></i></button>`;
          } else {
            btns += `<button class="btn btn-sm btn-danger btn-deshabilitar" data-id="${row.id_producto}" data-nombre="${encodeURIComponent(
              row.nombre
            )}" title="Deshabilitar"><i class="fas fa-toggle-off"></i></button>`;
          }
          return btns;
        },
      },
    ],
    responsive: true,
    pageLength: 10,
    order: [[1, "asc"]],
    language: {
      url: "../vendor/datatables/spanish.json",
    },
  });

  // Debounce helper
  function debounce(fn, delay) {
    let t;
    return function () {
      clearTimeout(t);
      t = setTimeout(() => fn.apply(this, arguments), delay);
    };
  }

  // Búsqueda en tiempo real
  $busqueda.on(
    "keyup",
    debounce(function () {
      table.ajax.reload();
    }, 350)
  );

  // Filtros aplicar/limpiar
  $("#btnAplicarFiltros").on("click", function (e) {
    e.preventDefault();
    table.ajax.reload();
  });
  $("#btnLimpiarFiltros").on("click", function (e) {
    e.preventDefault();
    $busqueda.val("");
    $fechaInicio.val("");
    $fechaFin.val("");
    $precioMin.val("");
    $precioMax.val("");
    table.ajax.reload();
  });

  // Abrir modal deshabilitar
  $tabla.on("click", ".btn-deshabilitar", function () {
    idParaDeshabilitar = $(this).data("id");
    nombreParaDeshabilitar = decodeURIComponent($(this).data("nombre") || "");
    $("#productoNombreDeshabilitar").text(nombreParaDeshabilitar);
    $("#modalDeshabilitarProducto").modal("show");
  });

  // Confirmar deshabilitar
  $("#btnConfirmarDeshabilitar").on("click", function () {
    if (!idParaDeshabilitar) return;
    $(this).prop("disabled", true).text("Procesando...");
    $.ajax({
      url: "../ajax/procesar_producto.php",
      method: "POST",
      data: { accion: "deshabilitar", id_producto: idParaDeshabilitar },
      dataType: "json",
    })
      .done(function (res) {
        $("#modalDeshabilitarProducto").modal("hide");
        Swal.fire(res.success ? "Hecho" : "Error", res.message, res.success ? "success" : "error").then(() => table.ajax.reload());
      })
      .fail(function (jqXHR, textStatus, errorThrown) {
        console.error("AJAX deshabilitar error:", textStatus, errorThrown);
        Swal.fire("Error", "No se pudo conectar con el servidor.", "error");
      })
      .always(function () {
        $("#btnConfirmarDeshabilitar").prop("disabled", false).text("Deshabilitar");
        idParaDeshabilitar = null;
      });
  });

  // Habilitar producto (si está deshabilitado)
  $tabla.on("click", ".btn-habilitar", function () {
    const id = $(this).data("id");
    Swal.fire({
      title: "Habilitar producto",
      text: "¿Desea volver a habilitar este producto?",
      icon: "question",
      showCancelButton: true,
      confirmButtonText: "Sí, habilitar",
    }).then((result) => {
      if (!result.isConfirmed) return;
      $.post(
        "../ajax/procesar_producto.php",
        { accion: "habilitar", id_producto: id },
        function (res) {
          Swal.fire(res.success ? "Hecho" : "Error", res.message, res.success ? "success" : "error").then(() => table.ajax.reload());
        },
        "json"
      ).fail(function (jqXHR, textStatus, errorThrown) {
        console.error("AJAX habilitar error:", textStatus, errorThrown);
        Swal.fire("Error", "No se pudo conectar con el servidor.", "error");
      });
    });
  });

  // Editar: abrir modal y cargar datos
  $tabla.on("click", ".btn-editar", function () {
    const id = $(this).data("id");
    $.getJSON("../ajax/procesar_producto.php", { accion: "obtener", id_producto: id })
      .done(function (res) {
        if (!res.success) {
          Swal.fire("Error", res.message || "Producto no encontrado", "error");
          return;
        }
        const p = res.producto;
        $("#editar_id_producto").val(p.id_producto);
        $("#editar_nombre").val(p.nombre);
        $("#editar_precio").val(p.precio_venta_cop);
        // rellenar select de estados (res.estados)
        const $sel = $("#editar_estado").empty();
        if (Array.isArray(res.estados)) {
          res.estados.forEach(function (e) {
            const sel = e.id_estado == p.estado_id ? "selected" : "";
            $sel.append(`<option value="${e.id_estado}" ${sel}>${e.nombre_estado}</option>`);
          });
        } else {
          $sel.append('<option value="">No hay estados</option>');
        }
        $("#modalEditarProducto").modal("show");
      })
      .fail(function (jqXHR, textStatus, errorThrown) {
        console.error("AJAX obtener producto error:", textStatus, errorThrown);
        Swal.fire("Error", "No se pudo cargar el producto.", "error");
      });
  });

  // Guardar edición
  $("#formEditarProducto").on("submit", function (e) {
    e.preventDefault();
    const id = $("#editar_id_producto").val();
    const nombre = $("#editar_nombre").val().trim();
    const precio = $("#editar_precio").val();
    const estado_id = $("#editar_estado").val();

    if (!nombre || precio === "" || estado_id === "") {
      Swal.fire("Error", "Completa todos los campos.", "warning");
      return;
    }

    $("#btnGuardarEdicion").prop("disabled", true).text("Guardando...");
    $.ajax({
      url: "../ajax/procesar_producto.php",
      method: "POST",
      dataType: "json",
      data: {
        accion: "editar",
        id_producto: id,
        nombre: nombre,
        precio_venta_cop: precio,
        estado_id: estado_id,
      },
    })
      .done(function (res) {
        if (res.success) {
          $("#modalEditarProducto").modal("hide");
          Swal.fire("Hecho", res.message, "success").then(() => table.ajax.reload());
        } else {
          Swal.fire("Error", res.message || "No se pudo actualizar", "error");
        }
      })
      .fail(function (jqXHR, textStatus, errorThrown) {
        console.error("AJAX editar producto error:", textStatus, errorThrown);
        Swal.fire("Error", "No se pudo conectar con el servidor.", "error");
      })
      .always(function () {
        $("#btnGuardarEdicion").prop("disabled", false).text("Guardar cambios");
      });
  });

  // ---------- CREAR PRODUCTO ----------
  // Abrir modal crear y cargar estados
  $("#btnNuevoProducto").on("click", function () {
    // limpiar formulario
    $("#formCrearProducto")[0].reset();
    $("#btnGuardarCreacion").prop("disabled", false).text("Crear Producto");
    // obtener estados
    $.getJSON("../ajax/procesar_producto.php", { accion: "estados" })
      .done(function (res) {
        const $sel = $("#crear_estado").empty();
        if (Array.isArray(res) && res.length) {
          $sel.append('<option value="">-- Seleccione --</option>');
          res.forEach(function (e) {
            $sel.append('<option value="' + e.id_estado + '">' + e.nombre_estado + "</option>");
          });
          // intentar seleccionar 'Disponible' si existe
          const opt = $sel
            .find("option")
            .filter(function () {
              return $(this).text().toLowerCase().includes("disponible");
            })
            .first();
          if (opt.length) $sel.val(opt.val());
        } else {
          $sel.append('<option value="">No hay estados</option>');
        }
        $("#modalCrearProducto").modal("show");
      })
      .fail(function (jqXHR, textStatus, errorThrown) {
        console.error("AJAX estados (crear) error:", textStatus, errorThrown);
        Swal.fire("Error", "No se pudieron cargar los estados.", "error");
      });
  });

  // Enviar creación
  $("#formCrearProducto").on("submit", function (e) {
    e.preventDefault();
    const nombre = $("#crear_nombre").val().trim();
    const ean = $("#crear_ean").val().trim();
    const precio = $("#crear_precio").val();
    const stock = $("#crear_stock").val() || 0;
    const estado_id = $("#crear_estado").val();

    if (!nombre || precio === "" || estado_id === "") {
      Swal.fire("Error", "Completa los campos obligatorios.", "warning");
      return;
    }

    $("#btnGuardarCreacion").prop("disabled", true).text("Creando...");
    $.ajax({
      url: "../ajax/procesar_producto.php",
      method: "POST",
      dataType: "json",
      data: {
        accion: "crear",
        nombre: nombre,
        ean13: ean,
        precio_venta_cop: precio,
        en_stock: stock,
        id_estado: estado_id,
      },
    })
      .done(function (res) {
        if (res.success) {
          $("#modalCrearProducto").modal("hide");
          Swal.fire("Hecho", res.message || "Producto creado.", "success").then(function () {
            table.ajax.reload();
          });
        } else {
          Swal.fire("Error", res.message || "No se pudo crear el producto.", "error");
        }
      })
      .fail(function (jqXHR, textStatus, errorThrown) {
        console.error("AJAX crear producto error:", textStatus, errorThrown);
        Swal.fire("Error", "No se pudo conectar con el servidor.", "error");
      })
      .always(function () {
        $("#btnGuardarCreacion").prop("disabled", false).text("Crear Producto");
      });
  });
});
