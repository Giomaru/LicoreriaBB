<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %><%
	// CatalogoServlet deja aquí la lista ya filtrada (por categoría o búsqueda).
	@SuppressWarnings("unchecked")
	ArrayList<Producto> productos = (ArrayList<Producto>) request.getAttribute("productos");
	if (productos == null) { response.sendRedirect("catalogo?btnAccion=listarTodo"); return; }
	String titulo = (String) request.getAttribute("tituloCatalogo");
	String seccionActual = (String) request.getAttribute("categoriaActual");
	boolean esBusqueda = request.getAttribute("busqueda") != null;
%><%@ include file="/WEB-INF/jspf/cabecera.jspf" %>
<div class="contenedor">
	<nav class="migas" aria-label="Estás en"><a href="Index.jsp">Inicio</a> / <a href="catalogo?btnAccion=listarTodo">Catálogo</a><% if (!"listarTodo".equals(seccionActual)) { %> / <span><%= esc(titulo) %></span><% } %></nav>
	<div class="titulo-pagina" style="padding-top: 8px">
		<h1><%= esc(titulo) %></h1>
		<p><%= esBusqueda ? "Buscamos en marcas, descripciones y categorías." : "Precios en soles, IGV incluido. Stock actualizado en tiempo real." %></p>
	</div>

	<% if (productos.isEmpty()) { %>
		<div class="vacio" style="margin-bottom: 56px">
			<%= icono("buscar") %>
			<h2>No encontramos productos</h2>
			<p><%= esBusqueda ? "Prueba con otra palabra, por ejemplo una marca (“Johnnie”) o un tipo (“vino”, “pisco”)." : "Esta categoría todavía no tiene productos disponibles." %></p>
			<a class="btn btn-primario" href="catalogo?btnAccion=listarTodo">Ver todo el catálogo</a>
		</div>
	<% } else { %>
		<div class="barra-catalogo">
			<span class="resultados"><%= productos.size() %> <%= productos.size() == 1 ? "producto" : "productos" %></span>
			<label>
				<span class="sr-only">Ordenar por</span>
				<select data-ordenar="lista-productos">
					<option value="relevancia">Ordenar: recomendados</option>
					<option value="precio-asc">Precio: de menor a mayor</option>
					<option value="precio-desc">Precio: de mayor a menor</option>
					<option value="nombre">Nombre: A–Z</option>
				</select>
			</label>
		</div>
		<div class="productos" id="lista-productos" style="margin-bottom: 56px">
			<% for (Producto p : productos) { %>
				<%@ include file="/WEB-INF/jspf/tarjeta-producto.jspf" %>
			<% } %>
		</div>
	<% } %>
</div>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
