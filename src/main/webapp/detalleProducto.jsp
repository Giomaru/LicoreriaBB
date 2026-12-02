<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="mantenimiento.GestionCatalogo" %><%
	Producto pro = (Producto) request.getAttribute("pro");
	if (pro == null && request.getParameter("id") != null) {
		// Se abrió detalleProducto.jsp directo: se busca igual.
		try { pro = new GestionCatalogo().buscarIDS(Integer.parseInt(request.getParameter("id"))); } catch (NumberFormatException e) { }
	}
	String titulo = pro == null ? "Producto no encontrado" : pro.getMarca_prod() + " " + pro.getDescripcion();
	String seccionActual = null;
%><%@ include file="/WEB-INF/jspf/cabecera.jspf" %>
<div class="contenedor">
<% if (pro == null) { %>
	<div class="vacio" style="margin: 40px 0 64px">
		<%= icono("botella") %>
		<h2>No encontramos este producto</h2>
		<p>Puede que ya no esté a la venta. Mira otras opciones en el catálogo.</p>
		<a class="btn btn-primario" href="catalogo?btnAccion=listarTodo">Ir al catálogo</a>
	</div>
<% } else {
	String accionCategoria = "listarTodo";
	for (String[] cat : CATEGORIAS) if (cat[1].toLowerCase().startsWith(pro.getCategoria().toLowerCase().substring(0, 3))) accionCategoria = cat[0];
	boolean agotado = pro.getStock() <= 0;
%>
	<nav class="migas" aria-label="Estás en">
		<a href="Index.jsp">Inicio</a> / <a href="catalogo?btnAccion=<%= accionCategoria %>"><%= esc(pro.getCategoria()) %></a> / <span><%= esc(pro.getMarca_prod()) %></span>
	</nav>
	<div class="detalle">
		<div class="detalle-foto"><img src="<%= foto(pro.getId_producto()) %>" alt="<%= esc(pro.getMarca_prod() + " " + pro.getDescripcion()) %>" width="500" height="500"></div>
		<div>
			<span class="chip chip-vino"><%= esc(pro.getCategoria()) %></span>
			<h1><%= esc(pro.getMarca_prod()) %></h1>
			<p class="descripcion"><%= esc(pro.getDescripcion()) %></p>
			<p class="precio"><%= soles(pro.getPrecio()) %></p>
			<p class="disponible<%= agotado ? " agotado" : "" %>">
				<%= icono(agotado ? "alerta" : "check") %>
				<%= agotado ? "Agotado por ahora" : pro.getStock() <= 10 ? "¡Quedan solo " + pro.getStock() + " unidades!" : "En stock · " + pro.getStock() + " unidades" %>
			</p>

			<% if (!agotado) { %>
			<form class="compra" action="catalogo" method="post">
				<input type="hidden" name="btnAccion" value="anadirProductos">
				<input type="hidden" name="id" value="<%= pro.getId_producto() %>">
				<div class="fila-compra">
					<div>
						<span class="etiqueta">Cantidad</span>
						<div class="cantidad" data-cantidad style="margin-top: 6px">
							<button type="button" data-menos aria-label="Quitar uno">−</button>
							<input type="number" name="cantidad" value="1" min="1" max="<%= pro.getStock() %>" inputmode="numeric" aria-label="Cantidad">
							<button type="button" data-mas aria-label="Agregar uno">+</button>
						</div>
					</div>
					<p class="subtotal">Subtotal<br><strong data-subtotal data-precio="<%= pro.getPrecio() %>"><%= soles(pro.getPrecio()) %></strong></p>
				</div>
				<button class="btn btn-primario btn-bloque" type="submit"><%= icono("carrito") %> Agregar al carrito</button>
			</form>
			<% } else { %>
			<a class="btn btn-claro btn-bloque" style="margin-top: 24px" href="catalogo?btnAccion=<%= accionCategoria %>">Ver otros productos de <%= esc(pro.getCategoria()) %></a>
			<% } %>

			<div class="garantias">
				<div><%= icono("camion") %> Delivery en Lima Norte de 12:00 p. m. a 10:00 p. m.</div>
				<div><%= icono("tarjeta") %> Pagas al recibir, con POS o en efectivo.</div>
				<div><%= icono("escudo") %> Venta solo a mayores de 18 años. Se pide DNI al entregar.</div>
			</div>
		</div>
	</div>
<% } %>
</div>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
