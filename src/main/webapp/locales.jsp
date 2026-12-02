<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %><%
	String titulo = "Nuestros locales";
	String seccionActual = null;
	String[][] locales = {
		{ "Abancay", "Av. Abancay N.º 252, Cercado de Lima", "613 5025" },
		{ "Miraflores", "Av. Larco N.º 252, Miraflores", "613 5058" },
		{ "San Isidro", "Av. Tijuana N.º 295, San Isidro", "857 6942" },
		{ "Ancón", "Av. Conchitas N.º 821, Ancón", "749 5826" },
	};
%><%@ include file="/WEB-INF/jspf/cabecera.jspf" %>
<div class="contenedor">
	<div class="titulo-pagina">
		<span class="sobretitulo">Visítanos</span>
		<h1>Nuestros locales</h1>
		<p>Retira tu pedido en cualquiera de nuestras tiendas o pasa a conocer la selección completa.</p>
	</div>
	<div class="locales">
		<% for (String[] l : locales) { %>
		<article class="local">
			<span class="chip chip-vino"><%= icono("tienda") %> Tienda</span>
			<h2 style="margin-top: 10px"><%= l[0] %></h2>
			<dl>
				<div><dt>Dirección</dt><dd><%= l[1] %></dd></div>
				<div><dt>Horario</dt><dd>Domingo a jueves: 11:00 a. m. – 11:30 p. m.<br>Viernes y sábado: 11:00 a. m. – 12:30 a. m.</dd></div>
				<div><dt>Teléfono</dt><dd><%= l[2] %></dd></div>
			</dl>
			<a class="btn btn-claro btn-chico" style="margin-top: 16px" href="https://www.google.com/maps/search/?api=1&query=<%= java.net.URLEncoder.encode(l[1] + ", Lima, Perú", "UTF-8") %>" target="_blank" rel="noopener"><%= icono("ubicacion") %> Ver en el mapa</a>
		</article>
		<% } %>
	</div>
</div>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
