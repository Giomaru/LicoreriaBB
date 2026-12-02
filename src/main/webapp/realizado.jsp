<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="mantenimiento.GestionReporte" %><%
	// Solo se muestra el detalle del pedido que hizo esta misma sesión.
	ResumenPedido pedido = null;
	Object ultimo = session.getAttribute("ultimoPedido");
	if (ultimo != null && String.valueOf(ultimo).equals(request.getParameter("pedido"))) {
		pedido = new GestionReporte().pedido((Integer) ultimo);
	}
	if (pedido == null) { response.sendRedirect("Index.jsp"); return; }
	String titulo = "Pedido confirmado";
	String seccionActual = null;
	boolean retiro = pedido.getObservaciones() != null && pedido.getObservaciones().startsWith("[Retiro en tienda]");
%><%@ include file="/WEB-INF/jspf/cabecera.jspf" %>
<div class="contenedor">
	<div class="exito-pedido">
		<div class="sello"><%= icono("check") %></div>
		<h1>¡Pedido confirmado!</h1>
		<p>Gracias, <%= esc(pedido.getCliente()) %>. Te llamaremos al <strong><%= esc(pedido.getCelular()) %></strong> para coordinar <%= retiro ? "el recojo" : "la entrega" %>.</p>

		<div class="tarjeta">
			<div class="tarjeta-cabeza"><h2>Pedido N.º <%= String.format("%05d", pedido.getId()) %></h2><span class="chip chip-exito">Registrado</span></div>
			<div class="tarjeta-cuerpo resumen">
				<div class="linea"><span>Productos</span><strong><%= pedido.getUnidades() %> unidades</strong></div>
				<div class="linea"><span><%= retiro ? "Entrega" : "Entrega en" %></span><strong><%= retiro ? "Retiro en tienda" : esc(pedido.getDireccion()) + ", " + esc(pedido.getDistrito()) %></strong></div>
				<div class="linea"><span>Pago al recibir</span><strong><%= "POS".equals(pedido.getMetodoPago()) ? "Tarjeta (POS)" : "Efectivo" %></strong></div>
				<div class="linea total"><span>Total</span><strong><%= soles(pedido.getTotal()) %></strong></div>
			</div>
		</div>

		<div class="botones">
			<a class="btn btn-primario" href="catalogo?btnAccion=listarTodo">Seguir comprando</a>
			<a class="btn btn-claro" href="Index.jsp">Volver al inicio</a>
		</div>
	</div>
</div>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
