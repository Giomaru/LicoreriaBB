<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %><%
	String titulo = "Tu carrito";
	String seccionActual = null;
	@SuppressWarnings("unchecked")
	List<Carrito> carrito = (List<Carrito>) session.getAttribute("carrito");
	if (carrito == null) carrito = new ArrayList<>();
	double total = 0;
	int unidades = 0;
	for (Carrito item : carrito) { total += item.getProducto().getPrecio() * item.getCantidad(); unidades += item.getCantidad(); }
%><%@ include file="/WEB-INF/jspf/cabecera.jspf" %>
<div class="contenedor">
	<div class="titulo-pagina">
		<h1>Tu carrito</h1>
		<p><%= carrito.isEmpty() ? "Todavía no agregaste productos." : unidades + (unidades == 1 ? " unidad" : " unidades") + " en " + carrito.size() + (carrito.size() == 1 ? " producto" : " productos") %></p>
	</div>

	<% if (carrito.isEmpty()) { %>
		<div class="vacio" style="margin-bottom: 64px">
			<%= icono("carrito") %>
			<h2>Tu carrito está vacío</h2>
			<p>Explora el catálogo y agrega tus favoritos. El delivery es gratis en Lima Norte.</p>
			<a class="btn btn-primario" href="catalogo?btnAccion=listarTodo">Explorar productos</a>
		</div>
	<% } else { %>
	<div class="compra-grid">
		<section class="tarjeta" aria-label="Productos en el carrito">
			<ul class="items">
			<% for (Carrito item : carrito) {
				Producto p = item.getProducto();
				int maximo = Math.max(p.getStock(), item.getCantidad()); %>
				<li class="item">
					<a href="catalogo?btnAccion=buscarIDS&id=<%= p.getId_producto() %>"><img src="<%= foto(p.getId_producto()) %>" alt="" width="76" height="76"></a>
					<div>
						<span class="meta"><%= esc(p.getCategoria()) %></span>
						<h3><a href="catalogo?btnAccion=buscarIDS&id=<%= p.getId_producto() %>"><%= esc(p.getMarca_prod()) %></a></h3>
						<span class="meta"><%= esc(p.getDescripcion()) %> · <%= soles(p.getPrecio()) %> c/u</span>
						<div class="controles">
							<form action="catalogo" method="post" data-autoenviar>
								<input type="hidden" name="btnAccion" value="actualizarCantidad">
								<input type="hidden" name="productoId" value="<%= p.getId_producto() %>">
								<div class="cantidad" data-cantidad>
									<button type="button" data-menos aria-label="Quitar uno">−</button>
									<input type="number" name="cantidad" value="<%= item.getCantidad() %>" min="1" max="<%= maximo %>" inputmode="numeric" aria-label="Cantidad de <%= esc(p.getMarca_prod()) %>">
									<button type="button" data-mas aria-label="Agregar uno">+</button>
								</div>
							</form>
							<span class="importe"><%= soles(p.getPrecio() * item.getCantidad()) %></span>
							<form action="catalogo" method="post">
								<input type="hidden" name="btnAccion" value="eliminarProducto">
								<input type="hidden" name="productoId" value="<%= p.getId_producto() %>">
								<button class="btn btn-fantasma btn-chico" type="submit"><%= icono("eliminar") %> Quitar</button>
							</form>
						</div>
					</div>
				</li>
			<% } %>
			</ul>
		</section>

		<aside class="tarjeta resumen">
			<div class="tarjeta-cabeza"><h2>Resumen del pedido</h2></div>
			<div class="tarjeta-cuerpo">
				<div class="linea"><span>Subtotal (<%= unidades %> u.)</span><strong><%= soles(total) %></strong></div>
				<div class="linea"><span>Delivery</span><strong style="color: var(--exito)">Gratis</strong></div>
				<div class="linea total"><span>Total</span><strong><%= soles(total) %></strong></div>
				<a class="btn btn-primario btn-bloque" href="checkout">Continuar con el pedido <%= icono("flecha") %></a>
				<a class="btn btn-fantasma btn-bloque" style="margin-top: 6px" href="catalogo?btnAccion=listarTodo">Seguir comprando</a>
				<p class="nota">Pagas al recibir. Se pide DNI al entregar: venta solo a mayores de 18.</p>
			</div>
		</aside>
	</div>
	<% } %>
</div>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
