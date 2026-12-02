<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="mantenimiento.GestionReporte" %><%
	String titulo = "Resumen";
	String seccionAdmin = "resumen";
	GestionReporte reporte = new GestionReporte();
	Map<String, Number> kpi = reporte.indicadores();
	ArrayList<ResumenPedido> ultimos = reporte.ultimosPedidos(6);
	List<ResumenProducto> bajoStock = new ArrayList<>();
	for (ResumenProducto r : reporte.productos()) if (r.getStock() < 20) bajoStock.add(r);
	bajoStock.sort((a, b) -> a.getStock() - b.getStock());
	if (bajoStock.size() > 6) bajoStock = bajoStock.subList(0, 6);
%><%@ include file="/WEB-INF/jspf/panel-cabecera.jspf" %>
<div class="panel-encabezado">
	<div>
		<h2>Hola, <%= esc(admin.getNombre()) %></h2>
		<p>Así va la tienda hoy.</p>
	</div>
	<a class="btn btn-primario" href="manteProductos.jsp"><%= icono("mas") %> Nuevo producto</a>
</div>

<section class="kpis" aria-label="Indicadores">
	<div class="kpi"><span><%= icono("dinero") %> Ventas totales</span><strong><%= soles(kpi.getOrDefault("ventas", 0).doubleValue()) %></strong><small>Suma de todos los pedidos</small></div>
	<div class="kpi"><span><%= icono("recibo") %> Pedidos</span><strong><%= kpi.getOrDefault("pedidos", 0) %></strong><small>Registrados en la tienda</small></div>
	<div class="kpi"><span><%= icono("botella") %> Productos activos</span><strong><%= kpi.getOrDefault("productos", 0) %></strong><small>En <%= CATEGORIAS.length %> categorías</small></div>
	<div class="kpi"><span><%= icono("alerta") %> Stock bajo</span><strong style="color: var(--alerta)"><%= kpi.getOrDefault("stockBajo", 0) %></strong><small>Con menos de 20 unidades</small></div>
</section>

<section class="accesos" aria-label="Accesos rápidos">
	<a class="acceso-rapido" href="reportPedidos.jsp"><span class="icono"><%= icono("recibo") %></span><span><strong>Ver pedidos</strong><span>Filtra por fechas e imprime</span></span></a>
	<a class="acceso-rapido" href="manteUsuarios.jsp"><span class="icono"><%= icono("usuarios") %></span><span><strong>Usuarios</strong><span><%= kpi.getOrDefault("clientes", 0) %> <%= kpi.getOrDefault("clientes", 0).intValue() == 1 ? "cliente registrado" : "clientes registrados" %></span></span></a>
	<a class="acceso-rapido" href="manteDistritos.jsp"><span class="icono"><%= icono("mapa") %></span><span><strong>Distritos de delivery</strong><span><%= kpi.getOrDefault("distritos", 0) %> <%= kpi.getOrDefault("distritos", 0).intValue() == 1 ? "distrito activo" : "distritos activos" %></span></span></a>
</section>

<div style="display: grid; gap: 18px">
	<section class="tarjeta">
		<div class="tarjeta-cabeza"><h2>Últimos pedidos</h2><a class="btn btn-fantasma btn-chico" href="reportPedidos.jsp">Ver todos <%= icono("flecha") %></a></div>
		<% if (ultimos.isEmpty()) { %>
			<p class="sin-datos">Todavía no hay pedidos. Haz uno desde la tienda para verlo aquí.</p>
		<% } else { %>
		<div class="tabla-envoltura">
			<table class="tabla apilable">
				<thead><tr><th>N.º</th><th>Fecha</th><th>Cliente</th><th>Distrito</th><th>Pago</th><th class="num">Total</th></tr></thead>
				<tbody>
				<% for (ResumenPedido r : ultimos) { %>
					<tr>
						<td class="principal" data-etiqueta="N.º"><strong>#<%= String.format("%05d", r.getId()) %></strong></td>
						<td class="fecha" data-etiqueta="Fecha"><%= r.getFecha() %></td>
						<td data-etiqueta="Cliente"><%= esc(r.getCliente()) %></td>
						<td data-etiqueta="Distrito"><%= esc(r.getDistrito()) %></td>
						<td data-etiqueta="Pago"><span class="chip <%= "POS".equals(r.getMetodoPago()) ? "chip-vino" : "chip-gris" %>"><%= "POS".equals(r.getMetodoPago()) ? "POS" : "Efectivo" %></span></td>
						<td class="num" data-etiqueta="Total"><strong><%= soles(r.getTotal()) %></strong></td>
					</tr>
				<% } %>
				</tbody>
			</table>
		</div>
		<% } %>
	</section>

	<section class="tarjeta">
		<div class="tarjeta-cabeza"><h2>Reponer pronto</h2><a class="btn btn-fantasma btn-chico" href="reportProductos.jsp">Ver inventario <%= icono("flecha") %></a></div>
		<% if (bajoStock.isEmpty()) { %>
			<p class="sin-datos">Todo el inventario tiene 20 unidades o más.</p>
		<% } else { %>
		<div class="tabla-envoltura">
			<table class="tabla apilable">
				<thead><tr><th>Producto</th><th>Categoría</th><th class="num">Stock</th><th></th></tr></thead>
				<tbody>
				<% for (ResumenProducto r : bajoStock) { %>
					<tr>
						<td class="principal"><div class="producto-celda"><img src="<%= foto(r.getId()) %>" alt=""><div><strong><%= esc(r.getMarca()) %></strong><small><%= esc(r.getDescripcion()) %></small></div></div></td>
						<td data-etiqueta="Categoría"><%= esc(r.getCategoria()) %></td>
						<td class="num" data-etiqueta="Stock"><span class="chip chip-alerta"><%= r.getStock() %> u.</span></td>
						<td class="acciones-celda"><div class="acciones-fila"><a class="btn btn-claro btn-chico" href="crudProductos?btnAccion=q&id_producto=<%= r.getId() %>"><%= icono("editar") %><span class="txt">Reponer</span></a></div></td>
					</tr>
				<% } %>
				</tbody>
			</table>
		</div>
		<% } %>
	</section>
</div>
<%@ include file="/WEB-INF/jspf/panel-pie.jspf" %>
