$(function () {
  let productosSeleccionados = [];
  let precioUnitarioActual = 0;
  let clienteSeleccionado = null;

  // Buscar productos
  $("#inputBuscarProductoVenta").on("keyup", function () {
    const termino = $(this).val().trim();
    if (termino.length < 2) {
      $("#resultadosBusquedaProductosVenta").empty().hide();
      return;
    }
    $.getJSON(
      "../ajax/procesar_venta.php",
      {
        accion: "buscar_productos",
        termino: termino,
      },
      function (data) {
        const cont = $("#resultadosBusquedaProductosVenta").empty().show();
        if (!data.length) {
          return cont.html('<div class="list-group-item text-muted">No hay resultados</div>');
        }
        data.forEach((prod) => {
          const stock = prod.en_stock > 0 ? `Stock: ${prod.en_stock}` : "Sin stock";
          const clasStock = prod.en_stock > 0 ? "" : "text-danger";
          cont.append(`
            <a href="#" class="list-group-item list-group-item-action producto-item-venta" 
               data-id="${prod.id_producto}" 
               data-nombre="${prod.nombre}" 
               data-ean="${prod.ean13}" 
               data-precio="${prod.precio_venta_cop}" 
               data-stock="${prod.en_stock}">
               <div class="d-flex justify-content-between align-items-center">
                 <div>
                   <strong>${prod.nombre}</strong><br>
                   <small class="text-muted">EAN: ${prod.ean13}</small>
                 </div>
                 <div class="text-right">
                   <strong>$ ${parseFloat(prod.precio_venta_cop).toLocaleString("es-CO", { minimumFractionDigits: 2 })}</strong><br>
                   <small class="${clasStock}">${stock}</small>
                 </div>
               </div>
            </a>
          `);
        });
      }
    );
  });

  // Seleccionar producto
  $(document).on("click", ".producto-item-venta", function (e) {
    e.preventDefault();
    const id = $(this).data("id");
    const nombre = $(this).data("nombre");
    const ean = $(this).data("ean");
    precioUnitarioActual = parseFloat($(this).data("precio")) || 0;
    const stock = parseInt($(this).data("stock")) || 0;
    $("#inputBuscarProductoVenta").val(nombre);
    $("#resultadosBusquedaProductosVenta").empty().hide();
    $("#btnAnadirProductoVenta").prop("disabled", false).data("id", id).data("ean", ean).data("stock", stock);
  });

  // Añadir producto
  $("#btnAnadirProductoVenta").click(function () {
    const id = $(this).data("id");
    const ean = $(this).data("ean");
    const nombre = $("#inputBuscarProductoVenta").val();
    const cantidad = parseInt($("#inputCantidadProductoVenta").val()) || 1;
    const stock = parseInt($(this).data("stock")) || 0;

    if (!id || !nombre) {
      Swal.fire("Error", "Selecciona un producto válido", "error");
      return;
    }
    if (cantidad > stock) {
      Swal.fire("Error", `Stock insuficiente. Disponible: ${stock}`, "error");
      return;
    }
    if (productosSeleccionados.some((p) => p.id_producto == id)) {
      Swal.fire("Advertencia", "Este producto ya está agregado", "warning");
      return;
    }

    const subtotal = precioUnitarioActual * cantidad;
    productosSeleccionados.push({
      id_producto: id,
      nombre: nombre,
      ean: ean,
      cantidad: cantidad,
      precio_unitario: precioUnitarioActual,
      subtotal: subtotal,
    });

    const fila = `
      <tr data-id="${id}">
        <td>${nombre}</td>
        <td><small>${ean}</small></td>
        <td>
          <input type="number" class="form-control form-control-sm cantidad-edit" value="${cantidad}" min="1" style="width:70px;" data-id="${id}">
        </td>
        <td>$ ${precioUnitarioActual.toLocaleString("es-CO", { minimumFractionDigits: 2 })}</td>
        <td class="subtotal-prod">$ ${subtotal.toLocaleString("es-CO", { minimumFractionDigits: 2 })}</td>
        <td>
          <button type="button" class="btn btn-sm btn-danger btn-quitar-prod" data-id="${id}">
            <i class="fas fa-trash"></i>
          </button>
        </td>
      </tr>
    `;
    $("#tablaProductosVenta").append(fila);
    $("#mensajeProductosVacios").hide();

    $("#inputBuscarProductoVenta").val("");
    $("#inputCantidadProductoVenta").val(1);
    $("#btnAnadirProductoVenta").prop("disabled", true).removeData();
    actualizarTotalVenta();
  });

  // Editar cantidad de producto
  $(document).on("change", ".cantidad-edit", function () {
    const id = $(this).data("id");
    const nuevaCant = parseInt($(this).val()) || 1;
    const prod = productosSeleccionados.find((p) => p.id_producto == id);
    if (prod) {
      prod.cantidad = nuevaCant;
      prod.subtotal = prod.precio_unitario * nuevaCant;
      $(this)
        .closest("tr")
        .find(".subtotal-prod")
        .text(
          "$ " +
            prod.subtotal.toLocaleString("es-CO", {
              minimumFractionDigits: 2,
            })
        );
      actualizarTotalVenta();
    }
  });

  // Eliminar producto
  $(document).on("click", ".btn-quitar-prod", function () {
    const id = $(this).data("id");
    productosSeleccionados = productosSeleccionados.filter((p) => p.id_producto != id);
    $(this).closest("tr").remove();
    if (productosSeleccionados.length === 0) {
      $("#mensajeProductosVacios").show();
    }
    actualizarTotalVenta();
  });

  function actualizarTotalVenta() {
    const total = productosSeleccionados.reduce((s, p) => s + parseFloat(p.subtotal), 0);
    $("#textoTotalVenta").text(`$ ${total.toLocaleString("es-CO", { minimumFractionDigits: 2 })}`);
    $('input[name="total"]').val(total.toFixed(2));
  }

  // === BÚSQUEDA DE CLIENTES (OBLIGATORIO) ===
  $("#inputBuscarCliente").on("keyup", function () {
    const termino = $(this).val().trim();
    if (termino.length < 2) {
      $("#resultadosBusquedaClientes").empty().hide();
      return;
    }
    $.getJSON(
      "../ajax/procesar_venta.php",
      {
        accion: "buscar_clientes",
        termino: termino,
      },
      function (data) {
        const cont = $("#resultadosBusquedaClientes").empty().show();
        if (!data.length) {
          console.log(data);

          return cont.html('<div class="list-group-item text-muted">No se encontraron clientes</div>');
        }
        data.forEach((cli) =>
          cont.append(`
            <a href="#" class="list-group-item list-group-item-action cliente-item" 
               data-id="${cli.id_documento_cli}" 
               data-nombre="${cli.nombre}">
               <div class="d-flex justify-content-between">
                 <div>
                   <strong>${cli.nombre}</strong><br>
                   <small class="text-muted">Doc: ${cli.id_documento_cli}</small>
                 </div>
                 <small class="text-muted">${cli.telefono || ""}</small>
               </div>
            </a>
          `)
        );
      }
    );
  });

  // Seleccionar cliente
  $(document).on("click", ".cliente-item", function (e) {
    e.preventDefault();
    const id = $(this).data("id");
    const nombre = $(this).data("nombre");
    clienteSeleccionado = { id_documento_cli: id, nombre: nombre };
    $("#inputBuscarCliente").val(nombre);
    $("#id_documento_cli").val(id);
    $("#resultadosBusquedaClientes").empty().hide();
  });

  // --- NUEVOS HANDLERS: Ver / Editar / Eliminar Venta ---
  $(document).on("click", ".btn-ver-venta", function (e) {
    e.preventDefault();
    const id = $(this).data("id");
    $.getJSON("../ajax/procesar_venta.php", { accion: "obtener_venta", id: id }, function (resp) {
      if (!resp || !resp.main) {
        return Swal.fire("Error", "No se pudo obtener la venta", "error");
      }
      const m = resp.main;
      let html = `<p><strong>Código:</strong> ${m.codigo_venta} <br><strong>Fecha:</strong> ${m.fecha_venta} <br><strong>Cliente:</strong> ${m.cliente}</p>`;
      html += '<table class="table table-sm"><thead><tr><th>Producto</th><th>Cant.</th><th>P.Unit</th><th>Subtotal</th></tr></thead><tbody>';
      (resp.items || []).forEach((it) => {
        html += `<tr><td>${it.nombre}</td><td>${it.cantidad}</td><td>$ ${parseFloat(it.precio_unitario).toLocaleString("es-CO", { minimumFractionDigits: 2 })}</td><td>$ ${parseFloat(
          it.subtotal
        ).toLocaleString("es-CO", { minimumFractionDigits: 2 })}</td></tr>`;
      });
      html += "</tbody></table>";
      Swal.fire({ title: `Venta #${m.id_venta}`, html: html, width: "800px" });
    }).fail(function (xhr) {
      console.error(xhr.responseText);
      Swal.fire("Error", "Error al obtener la venta", "error");
    });
  });

  $(document).on("click", ".btn-editar-venta", function (e) {
    e.preventDefault();
    const id = $(this).data("id");
    $.getJSON("../ajax/procesar_venta.php", { accion: "obtener_venta", id: id }, function (resp) {
      if (!resp || !resp.main) return Swal.fire("Error", "No se pudo obtener la venta", "error");
      // Preparar modal para edición
      const m = resp.main;
      const items = resp.items || [];

      // Llenar campos del modal
      $("#modalVenta").modal("show");
      $("#id_venta").val(m.id_venta);
      $("#inputBuscarCliente").val(m.cliente).prop("disabled", true); // cliente no editable en esta versión
      $("#hiddenIdDocumento").val(m.id_documento_cli);
      $("textarea[name='observaciones']").val(m.observaciones || "");
      $("input[name='total']").val(m.total);
      // limpiar tabla y estado
      productosSeleccionados = [];
      $("#tablaProductosVenta").empty();
      $("#mensajeProductosVacios").hide();

      items.forEach((it) => {
        const subtotal = parseFloat(it.subtotal);
        productosSeleccionados.push({
          id_producto: it.id_producto,
          nombre: it.nombre,
          ean: it.ean13 || "",
          cantidad: parseInt(it.cantidad),
          precio_unitario: parseFloat(it.precio_unitario),
          subtotal: subtotal,
        });
        const fila = `<tr data-id="${it.id_producto}">
            <td>${it.nombre}</td>
            <td><small>${it.ean13 || ""}</small></td>
            <td><input type="number" class="form-control form-control-sm cantidad-edit" value="${it.cantidad}" min="1" style="width:70px;" data-id="${it.id_producto}"></td>
            <td>$ ${parseFloat(it.precio_unitario).toLocaleString("es-CO", { minimumFractionDigits: 2 })}</td>
            <td class="subtotal-prod">$ ${parseFloat(it.subtotal).toLocaleString("es-CO", { minimumFractionDigits: 2 })}</td>
            <td><button type="button" class="btn btn-sm btn-danger btn-quitar-prod" data-id="${it.id_producto}"><i class="fas fa-trash"></i></button></td>
          </tr>`;
        $("#tablaProductosVenta").append(fila);
      });

      actualizarTotalVenta();
    }).fail(function (xhr) {
      console.error(xhr.responseText);
      Swal.fire("Error", "Error al obtener la venta", "error");
    });
  });

  // Abrir modal de confirmación al presionar el botón eliminar de la fila
  $(document).on("click", ".btn-eliminar-venta", function (e) {
    e.preventDefault();
    const id = $(this).data("id");
    $("#ventaAEliminar").val(id);
    $("#modalEliminarVenta").modal("show");
  });

  // Confirmar eliminación: llamada AJAX
  $("#btnConfirmarEliminarVenta").on("click", function () {
    const id = $("#ventaAEliminar").val();
    if (!id) return;
    const $btn = $(this).prop("disabled", true);
    $.post(
      "../ajax/procesar_venta.php",
      {
        accion: "eliminar_venta",
        id: id,
      },
      function (resp) {
        $btn.prop("disabled", false);
        $("#modalEliminarVenta").modal("hide");
        if (resp && resp.success) {
          Swal.fire("Eliminado", resp.message || "Venta eliminada", "success").then(() => location.reload());
        } else {
          Swal.fire("Error", resp?.message || "No se pudo eliminar la venta", "error");
        }
      },
      "json"
    ).fail(function (xhr) {
      $btn.prop("disabled", false);
      $("#modalEliminarVenta").modal("hide");
      console.error(xhr.responseText);
      Swal.fire("Error", "Error en la solicitud. Revisa la consola.", "error");
    });
  });

  // --- Ajuste en envío: crear o actualizar según id_venta ---
  $("#formVenta")
    .off("submit")
    .on("submit", function (e) {
      e.preventDefault();
      const idVenta = $("#id_venta").val() || null;
      const id_cliente = $("#hiddenIdDocumento").val();
      if (!id_cliente) {
        Swal.fire("Error", "Selecciona un cliente", "error");
        return;
      }
      if (productosSeleccionados.length === 0) {
        Swal.fire("Error", "Agrega productos", "error");
        return;
      }

      const payload = {
        id_documento_cli: id_cliente,
        observaciones: $('textarea[name="observaciones"]').val() || null,
        total: parseFloat($('input[name="total"]').val()) || 0,
        productos: productosSeleccionados,
      };

      const url = idVenta ? `../ajax/procesar_venta.php?accion=actualizar_venta&id=${idVenta}` : "../ajax/procesar_venta.php?accion=guardar_venta";
      const method = idVenta ? "POST" : "POST";
      const $btn = $(this).find('button[type="submit"]').prop("disabled", true);

      $.ajax({
        url: url,
        method: method,
        data: JSON.stringify(payload),
        contentType: "application/json",
        dataType: "json",
        success: function (resp) {
          $btn.prop("disabled", false);
          if (resp.success) {
            Swal.fire("¡Éxito!", resp.message || "Operación completada", "success").then(() => {
              $("#modalVenta").modal("hide");
              location.reload();
            });
          } else {
            Swal.fire("Error", resp.message || "Error al procesar", "error");
          }
        },
        error: function (xhr) {
          $btn.prop("disabled", false);
          console.error(xhr.responseText);
          Swal.fire("Error", "Error en la solicitud", "error");
        },
      });
    });
});
