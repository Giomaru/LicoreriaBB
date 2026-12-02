<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="mantenimiento.GestionCatalogo" %><%
	String titulo = "Vinos, whisky y pisco con delivery en Lima";
	String seccionActual = null;

	// Destacados: el producto más caro de cada categoría, sacado de la base.
	ArrayList<Producto> todos = new GestionCatalogo().listaProducto();
	Map<String, Producto> masCaro = new LinkedHashMap<>();
	if (todos != null) {
		for (Producto p : todos) {
			Producto actual = masCaro.get(p.getCategoria());
			if (actual == null || p.getPrecio() > actual.getPrecio()) masCaro.put(p.getCategoria(), p);
		}
	}
	List<Producto> destacados = new ArrayList<>(masCaro.values());
	if (destacados.size() > 8) destacados = destacados.subList(0, 8);
	int totalProductos = todos == null ? 0 : todos.size();
%><%@ include file="/WEB-INF/jspf/cabecera.jspf" %><%
	boolean heroConFoto = existe(application, "/imagenes/hero-licoreria.jpg");
%>
<section class="hero<%= heroConFoto ? " con-foto" : "" %>"<% if (heroConFoto) { %> style="--foto-hero: url('<%= request.getContextPath() %>/imagenes/hero-licoreria.jpg')"<% } %>>
	<div class="contenedor hero-grid">
		<div>
			<span class="chip">Delivery en Lima Norte</span>
			<h1>Tus licores favoritos, <em>a la puerta de tu casa.</em></h1>
			<p class="bajada">Vinos, whisky, pisco, ron y más. Elige, paga con POS o efectivo al recibir y celebra sin salir.</p>
			<div class="botones">
				<a class="btn btn-dorado" href="catalogo?btnAccion=listarTodo">Ver el catálogo <%= icono("flecha") %></a>
				<a class="btn btn-claro" href="catalogo?btnAccion=listarPisco">Pisco peruano</a>
			</div>
			<div class="hero-datos">
				<div><strong><%= totalProductos %>+</strong>productos</div>
				<div><strong>9</strong>categorías</div>
				<div><strong>12–22 h</strong>delivery diario</div>
			</div>
		</div>
		<% if (!heroConFoto) { %>
		<div class="botellas" aria-hidden="true">
			<div class="botella"><img src="productos/PRO47.jpg" alt=""></div>
			<div class="botella"><img src="productos/PRO46.jpg" alt=""></div>
			<div class="botella"><img src="productos/PRO53.jpg" alt=""></div>
		</div>
		<% } %>
	</div>
</section>

<div class="contenedor ventajas">
	<div class="ventaja"><span class="icono"><%= icono("camion") %></span><div><strong>Delivery el mismo día</strong><span>De 12:00 p. m. a 10:00 p. m.</span></div></div>
	<div class="ventaja"><span class="icono"><%= icono("tarjeta") %></span><div><strong>Paga al recibir</strong><span>Con POS o en efectivo</span></div></div>
	<div class="ventaja"><span class="icono"><%= icono("escudo") %></span><div><strong>Productos originales</strong><span>Directo de distribuidores</span></div></div>
</div>

<section class="seccion contenedor">
	<div class="seccion-cabeza">
		<div><span class="sobretitulo">Categorías</span><h2>¿Qué se te antoja hoy?</h2></div>
		<a class="btn btn-claro btn-chico" href="catalogo?btnAccion=listarTodo">Ver todo <%= icono("flecha") %></a>
	</div>
	<div class="cat-grid">
		<% for (String[] cat : CATEGORIAS) { boolean conFoto = existe(application, "/imagenes/" + cat[2]); %>
			<a class="cat-card" href="catalogo?btnAccion=<%= cat[0] %>">
				<% if (conFoto) { %><img src="imagenes/<%= cat[2] %>" alt="" loading="lazy"><% } %>
				<strong><%= cat[1] %></strong>
				<span><%= cat[3] %></span>
			</a>
		<% } %>
		<a class="cat-card cat-todo" href="catalogo?btnAccion=listarTodo">
			<% if (heroConFoto) { %><img src="imagenes/hero-licoreria.jpg" alt="" loading="lazy"><% } %>
			<strong>Ver todo</strong>
			<span><%= totalProductos %> productos <%= icono("flecha") %></span>
		</a>
	</div>
</section>

<section class="seccion contenedor" style="padding-top: 0">
	<div class="seccion-cabeza">
		<div><span class="sobretitulo">Selección de la casa</span><h2>Lo más premium de cada categoría</h2></div>
	</div>
	<div class="productos">
		<% for (Producto p : destacados) { %>
			<%@ include file="/WEB-INF/jspf/tarjeta-producto.jspf" %>
		<% } %>
	</div>
</section>

<section class="seccion contenedor" style="padding-top: 0">
	<div class="promo">
		<div>
			<span class="chip" style="background: rgb(255 255 255 / 15%); color: #fff">Edición especial</span>
			<h2 style="margin-top: 12px">Johnnie Walker Blue Label</h2>
			<p>Uno de los whiskies más raros de Escocia, para los momentos que no se repiten.</p>
			<div class="botones" style="display: flex; flex-wrap: wrap; gap: 10px; margin-top: 20px">
				<a class="btn btn-dorado" href="catalogo?btnAccion=buscarIDS&id=46">Comprar ahora</a>
				<a class="btn btn-claro" style="background: transparent; color: #fff; border-color: rgb(255 255 255 / 40%)" href="catalogo?btnAccion=listarWhisky">Ver más whisky</a>
			</div>
		</div>
		<img src="productos/PRO46.jpg" alt="Botella de Johnnie Walker Blue Label" loading="lazy">
	</div>
</section>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
