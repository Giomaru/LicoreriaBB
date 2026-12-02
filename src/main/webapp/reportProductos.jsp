<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="mantenimiento.GestionReporte" %><%
	String titulo = "Ventas por producto";
	String seccionAdmin = "reporte-productos";
	ArrayList<ResumenProducto> filas = new GestionReporte().productos();
	double ingresos = 0, valorInventario = 0;
	int vendidos = 0, stock = 0;
	for (ResumenProducto r : filas) { ingresos += r.getIngresos(); vendidos += r.getVendidos(); stock += r.getStock(); valorInventario += r.getStock() * r.getPrecio(); }
%><%@ include file="/WEB-INF/jspf/panel-cabecera.jspf" %>
<div class="panel-encabezado">
	<div>
		<h2>Ventas por producto</h2>
		<p>Qué se vende más, cuánto deja y cuánto stock queda. Ordenado de más a menos vendido.</p>
	</div>
	<div class="herramientas no-imprimir">
		<button class="btn btn-claro" type="button" data-csv="tabla-ventas" data-archivo="ventas-por-producto.csv"><%= icono("recibo") %> Descargar CSV</button>
		<button class="btn btn-oscuro" type="button" data-imprimir><%= icono("imprimir") %> Imprimir</button>
	</div>
</div>

<section class="kpis">
	<div class="kpi"><span><%= icono("dinero") %> Ingresos</span><strong><%= soles(ingresos) %></strong></div>
	<div class="kpi"><span><%= icono("caja") %> Unidades vendidas</span><strong><%= vendidos %></strong></div>
	<div class="kpi"><span><%= icono("botella") %> Unidades en stock</span><strong><%= stock %></strong></div>
	<div class="kpi"><span><%= icono("grafico") %> Valor del inventario</span><strong><%= soles(valorInventario) %></strong></div>
</section>

<section class="tarjeta">
	<div class="tarjeta-cabeza">
		<h2>Inventario y ventas <span class="chip chip-gris" data-contador="tabla-ventas"><%= filas.size() %> registros</span></h2>
		<label class="buscador no-imprimir"><%= icono("buscar") %><span class="sr-only">Buscar</span><input type="search" data-filtrar="tabla-ventas" placeholder="Buscar producto o categoría…"></label>
	</div>
	<div class="tabla-envoltura">
		<table class="tabla apilable" id="tabla-ventas">
			<thead><tr><th>Producto</th><th>Categoría</th><th class="num">Precio</th><th class="num">Stock</th><th class="num">Vendidos</th><th class="num">Ingresos</th></tr></thead>
			<tbody>
			<% if (filas.isEmpty()) { %><tr class="vacia"><td colspan="6" class="sin-datos">No hay productos activos.</td></tr><% } %>
			<% for (ResumenProducto r : filas) { %>
				<tr>
					<td class="principal"><div class="producto-celda"><img src="<%= foto(r.getId()) %>" alt="" loading="lazy"><div><strong><%= esc(r.getMarca()) %></strong><small><%= esc(r.getDescripcion()) %></small></div></div></td>
					<td data-etiqueta="Categoría"><%= esc(r.getCategoria()) %></td>
					<td class="num" data-etiqueta="Precio"><%= soles(r.getPrecio()) %></td>
					<td class="num" data-etiqueta="Stock"><span class="chip <%= r.getStock() < 20 ? "chip-alerta" : "chip-exito" %>"><%= r.getStock() %></span></td>
					<td class="num" data-etiqueta="Vendidos"><%= r.getVendidos() %></td>
					<td class="num" data-etiqueta="Ingresos"><strong><%= soles(r.getIngresos()) %></strong></td>
				</tr>
			<% } %>
			</tbody>
			<% if (!filas.isEmpty()) { %>
			<tfoot><tr><td colspan="3">Total</td><td class="num"><%= stock %></td><td class="num"><%= vendidos %></td><td class="num"><%= soles(ingresos) %></td></tr></tfoot>
			<% } %>
		</table>
	</div>
</section>
<%@ include file="/WEB-INF/jspf/panel-pie.jspf" %>
