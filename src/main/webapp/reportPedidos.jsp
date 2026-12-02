<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="mantenimiento.GestionReporte" %><%
	String titulo = "Pedidos";
	String seccionAdmin = "pedidos";
	java.sql.Date desde = null, hasta = null;
	try { if (request.getParameter("desde") != null && !request.getParameter("desde").isEmpty()) desde = java.sql.Date.valueOf(request.getParameter("desde")); } catch (IllegalArgumentException e) { }
	try { if (request.getParameter("hasta") != null && !request.getParameter("hasta").isEmpty()) hasta = java.sql.Date.valueOf(request.getParameter("hasta")); } catch (IllegalArgumentException e) { }
	ArrayList<ResumenPedido> pedidos = new GestionReporte().pedidos(desde, hasta);
	double total = 0;
	int unidades = 0;
	for (ResumenPedido r : pedidos) { total += r.getTotal(); unidades += r.getUnidades(); }
	double ticket = pedidos.isEmpty() ? 0 : total / pedidos.size();
%><%@ include file="/WEB-INF/jspf/panel-cabecera.jspf" %>
<div class="panel-encabezado">
	<div>
		<h2>Reporte de pedidos</h2>
		<p><%= desde == null && hasta == null ? "Todos los pedidos registrados." : "Pedidos " + (desde != null ? "desde el " + desde : "") + (hasta != null ? " hasta el " + hasta : "") + "." %></p>
	</div>
	<div class="herramientas no-imprimir">
		<button class="btn btn-claro" type="button" data-csv="tabla-pedidos" data-archivo="pedidos-big-bang.csv"><%= icono("recibo") %> Descargar CSV</button>
		<button class="btn btn-oscuro" type="button" data-imprimir><%= icono("imprimir") %> Imprimir</button>
	</div>
</div>

<form class="tarjeta tarjeta-cuerpo filtros no-imprimir" method="get" action="reportPedidos.jsp" style="margin-bottom: 18px">
	<div class="campo"><label for="desde">Desde</label><input type="date" id="desde" name="desde" value="<%= desde == null ? "" : desde %>"></div>
	<div class="campo"><label for="hasta">Hasta</label><input type="date" id="hasta" name="hasta" value="<%= hasta == null ? "" : hasta %>"></div>
	<button class="btn btn-primario" type="submit"><%= icono("buscar") %> Consultar</button>
	<% if (desde != null || hasta != null) { %><a class="btn btn-fantasma" href="reportPedidos.jsp">Quitar filtro</a><% } %>
</form>

<section class="kpis">
	<div class="kpi"><span><%= icono("recibo") %> Pedidos</span><strong><%= pedidos.size() %></strong></div>
	<div class="kpi"><span><%= icono("dinero") %> Total vendido</span><strong><%= soles(total) %></strong></div>
	<div class="kpi"><span><%= icono("caja") %> Unidades</span><strong><%= unidades %></strong></div>
	<div class="kpi"><span><%= icono("grafico") %> Ticket promedio</span><strong><%= soles(ticket) %></strong></div>
</section>

<section class="tarjeta">
	<div class="tarjeta-cabeza">
		<h2>Detalle</h2>
		<label class="buscador no-imprimir"><%= icono("buscar") %><span class="sr-only">Buscar</span><input type="search" data-filtrar="tabla-pedidos" placeholder="Buscar cliente o distrito…"></label>
	</div>
	<div class="tabla-envoltura">
		<table class="tabla apilable" id="tabla-pedidos">
			<thead><tr><th>N.º</th><th>Fecha</th><th>Cliente</th><th>Celular</th><th>Entrega</th><th>Pago</th><th class="num">Unid.</th><th class="num">Total</th></tr></thead>
			<tbody>
			<% if (pedidos.isEmpty()) { %><tr class="vacia"><td colspan="8" class="sin-datos">No hay pedidos en este rango de fechas.</td></tr><% } %>
			<% for (ResumenPedido r : pedidos) { boolean retiro = r.getObservaciones() != null && r.getObservaciones().startsWith("[Retiro en tienda]"); %>
				<tr>
					<td class="principal" data-etiqueta="N.º"><strong>#<%= String.format("%05d", r.getId()) %></strong></td>
					<td class="fecha" data-etiqueta="Fecha"><%= r.getFecha() %></td>
					<td data-etiqueta="Cliente"><%= esc(r.getCliente()) %></td>
					<td data-etiqueta="Celular"><%= esc(r.getCelular()) %></td>
					<td data-etiqueta="Entrega"><%= retiro ? "Retiro en tienda" : esc(r.getDistrito()) %></td>
					<td data-etiqueta="Pago"><span class="chip <%= "POS".equals(r.getMetodoPago()) ? "chip-vino" : "chip-gris" %>"><%= "POS".equals(r.getMetodoPago()) ? "POS" : "Efectivo" %></span></td>
					<td class="num" data-etiqueta="Unidades"><%= r.getUnidades() %></td>
					<td class="num" data-etiqueta="Total"><strong><%= soles(r.getTotal()) %></strong></td>
				</tr>
			<% } %>
			</tbody>
			<% if (!pedidos.isEmpty()) { %>
			<tfoot><tr><td colspan="6">Total</td><td class="num"><%= unidades %></td><td class="num"><%= soles(total) %></td></tr></tfoot>
			<% } %>
		</table>
	</div>
</section>
<%@ include file="/WEB-INF/jspf/panel-pie.jspf" %>
