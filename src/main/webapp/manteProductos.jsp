<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="mantenimiento.GestionProducto,mantenimiento.GestionReporte" %><%
	String titulo = "Productos";
	String seccionAdmin = "productos";
	// ProductosServlet deja el producto a editar en "p" (btnAccion=q) y el resultado en "mensaje".
	Producto editar = (Producto) request.getAttribute("p");
	boolean editando = editar != null;
	int codigo = editando ? editar.getId_producto() : new GestionReporte().siguienteId("tb_productos", "id_producto");
	ArrayList<Producto> listado = new GestionProducto().listado();
	if (listado == null) listado = new ArrayList<>();
%><%@ include file="/WEB-INF/jspf/panel-cabecera.jspf" %>
<div class="panel-encabezado">
	<div>
		<h2>Productos</h2>
		<p>Registra, edita y da de baja productos del catálogo. Los cambios se ven al instante en la tienda.</p>
		<% if (!editando) { %><a class="btn btn-primario solo-angosto" href="#formulario"><%= icono("mas") %> Nuevo producto</a><% } %>
</div>
</div>
${mensaje}

<div class="dos-columnas">
	<section class="tarjeta<%= editando ? " editando" : "" %>" id="formulario">
		<div class="tarjeta-cabeza">
			<h2><%= editando ? "Editar producto" : "Nuevo producto" %></h2>
			<% if (editando) { %><a class="btn btn-fantasma btn-chico" href="manteProductos.jsp"><%= icono("cerrar") %> Cancelar</a><% } %>
		</div>
		<form class="tarjeta-cuerpo rejilla-form" action="crudProductos" method="post">
			<% if (editando) { %>
				<div style="display: flex; gap: 12px; align-items: center"><img src="<%= foto(codigo) %>" alt="" style="width: 56px; height: 56px; object-fit: contain; border: 1px solid var(--borde); border-radius: 10px; background: #fff"><span class="chip chip-vino">Editando el código <%= codigo %></span></div>
			<% } %>
			<div class="rejilla-form dos">
				<div class="campo">
					<label for="inputCodigo">Código</label>
					<input name="txtCodigo" id="inputCodigo" type="number" min="1" value="<%= codigo %>" <%= editando ? "readonly" : "" %> required>
					<% if (!editando) { %><small>Sugerido: el siguiente libre.</small><% } %>
				</div>
				<div class="campo">
					<label for="cboCategoria">Categoría</label>
					<select name="cboCategoria" id="cboCategoria" required>
						<option value="">Elige…</option>
						<% for (int i = 1; i <= 9; i++) { %>
							<option value="<%= i %>" <%= editando && editar.getId_categoria() == i ? "selected" : "" %>><%= nombreCategoria(i) %></option>
						<% } %>
					</select>
				</div>
			</div>
			<div class="campo"><label for="inputMarca">Marca</label><input name="txtMarca" id="inputMarca" value="<%= editando ? esc(editar.getMarca_prod()) : "" %>" required maxlength="80" placeholder="Ej.: Johnnie Walker"></div>
			<div class="campo"><label for="inputDescripcion">Descripción</label><input name="txtDescripcion" id="inputDescripcion" value="<%= editando ? esc(editar.getDescripcion()) : "" %>" required maxlength="255" placeholder="Ej.: Black Label botella 750 ml"></div>
			<div class="rejilla-form dos">
				<div class="campo"><label for="inputPrecio">Precio (S/)</label><input type="number" name="txtPrecio" id="inputPrecio" value="<%= editando ? editar.getPrecio() : "" %>" min="0.10" step="0.01" required placeholder="0.00"></div>
				<div class="campo"><label for="inputStock">Stock</label><input type="number" name="txtStock" id="inputStock" value="<%= editando ? editar.getStock() : "" %>" min="0" step="1" required placeholder="0"></div>
			</div>
			<input type="hidden" name="cboEstado" value="1">
			<div class="botonera">
				<% if (editando) { %>
					<button class="btn btn-primario" type="submit" name="btnAccion" value="actualizar"><%= icono("check") %> Guardar cambios</button>
					<button class="btn btn-peligro" type="submit" name="btnAccion" value="eliminar" formnovalidate data-confirmar="¿Dar de baja este producto? Dejará de verse en la tienda."><%= icono("eliminar") %> Eliminar</button>
				<% } else { %>
					<button class="btn btn-primario" type="submit" name="btnAccion" value="registrar"><%= icono("mas") %> Registrar producto</button>
				<% } %>
			</div>
		</form>
	</section>

	<section class="tarjeta">
		<div class="tarjeta-cabeza">
			<h2>Catálogo <span class="chip chip-gris" data-contador="tabla-productos"><%= listado.size() %> registros</span></h2>
			<div class="herramientas">
				<label class="buscador"><%= icono("buscar") %><span class="sr-only">Buscar</span><input type="search" data-filtrar="tabla-productos" placeholder="Buscar producto…"></label>
			</div>
		</div>
		<div class="tabla-envoltura">
			<table class="tabla apilable" id="tabla-productos">
				<thead><tr><th class="col-opcional">Cód.</th><th>Producto</th><th class="col-opcional">Categoría</th><th class="num">Precio</th><th class="num">Stock</th><th class="num">Acciones</th></tr></thead>
				<tbody>
				<% if (listado.isEmpty()) { %><tr class="vacia"><td colspan="6" class="sin-datos">No hay productos activos.</td></tr><% } %>
				<% for (Producto p : listado) { %>
					<tr class="<%= editando && editar.getId_producto() == p.getId_producto() ? "seleccionada" : "" %>">
						<td class="col-opcional" data-etiqueta="Código"><%= p.getId_producto() %></td>
						<td class="principal"><div class="producto-celda"><img src="<%= foto(p.getId_producto()) %>" alt="" loading="lazy"><div><strong><%= esc(p.getMarca_prod()) %></strong><small><%= esc(p.getDescripcion()) %></small></div></div></td>
						<td class="col-opcional" data-etiqueta="Categoría"><%= nombreCategoria(p.getId_categoria()) %></td>
						<td class="num" data-etiqueta="Precio"><%= soles(p.getPrecio()) %></td>
						<td class="num" data-etiqueta="Stock"><span class="chip <%= p.getStock() < 20 ? "chip-alerta" : "chip-exito" %>"><%= p.getStock() %></span></td>
						<td class="acciones-celda">
							<div class="acciones-fila">
								<a class="btn btn-claro btn-chico" href="crudProductos?btnAccion=q&id_producto=<%= p.getId_producto() %>#formulario"><%= icono("editar") %><span class="txt">Editar</span></a>
								<form action="crudProductos" method="post" data-confirmar="¿Dar de baja <%= esc(p.getMarca_prod()) %>? Dejará de verse en la tienda.">
									<input type="hidden" name="btnAccion" value="eliminar">
									<input type="hidden" name="txtCodigo" value="<%= p.getId_producto() %>">
									<button class="btn btn-peligro btn-chico btn-icono" type="submit" aria-label="Eliminar <%= esc(p.getMarca_prod()) %>" title="Eliminar"><%= icono("eliminar") %></button>
								</form>
							</div>
						</td>
					</tr>
				<% } %>
				</tbody>
			</table>
		</div>
	</section>
</div>
<%@ include file="/WEB-INF/jspf/panel-pie.jspf" %>
