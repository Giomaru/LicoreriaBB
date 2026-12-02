<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %><%
	String titulo = "Algo salió mal";
	String seccionActual = null;
	Object detalle = request.getAttribute("mensaje");
	Object codigo = request.getAttribute("jakarta.servlet.error.status_code");
	boolean noEncontrada = Integer.valueOf(404).equals(codigo);
	if (noEncontrada) titulo = "Página no encontrada";
%><%@ include file="/WEB-INF/jspf/cabecera.jspf" %>
<div class="contenedor">
	<div class="vacio" style="margin: 40px 0 64px">
		<%= icono("alerta") %>
		<h2><%= noEncontrada ? "Esta página no existe" : "Algo salió mal" %></h2>
		<p><%= noEncontrada ? "Puede que el enlace esté mal escrito o que la página se haya movido." : detalle == null ? "No pudimos completar la acción. Vuelve a intentarlo en un momento." : esc(detalle) %></p>
		<a class="btn btn-primario" href="Index.jsp">Volver al inicio</a>
	</div>
</div>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
