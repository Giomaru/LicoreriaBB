<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="mantenimiento.GestionDistritoDelivery,mantenimiento.GestionReporte" %><%
	String titulo = "Distritos de delivery";
	String seccionAdmin = "distritos";
	// DistritoDeliveryServlet deja el distrito a editar en "d" (btnAccion=q).
	DistritoDelivery editar = (DistritoDelivery) request.getAttribute("d");
	boolean editando = editar != null;
	int codigo = editando ? editar.getIdDistrito() : new GestionReporte().siguienteId("tb_distritos", "id_distrito");
	ArrayList<DistritoDelivery> listado = new GestionDistritoDelivery().listado();
	if (listado == null) listado = new ArrayList<>();
%><%@ include file="/WEB-INF/jspf/panel-cabecera.jspf" %>
<div class="panel-encabezado">
	<div>
		<h2>Distritos de delivery</h2>
		<p>Zonas donde la tienda entrega. Aparecen como opciones en el formulario de pedido.</p>
		<% if (!editando) { %><a class="btn btn-primario solo-angosto" href="#formulario"><%= icono("mas") %> Nuevo distrito</a><% } %>
</div>
</div>
${mensaje}

<div class="dos-columnas">
	<section class="tarjeta<%= editando ? " editando" : "" %>" id="formulario">
		<div class="tarjeta-cabeza">
			<h2><%= editando ? "Editar distrito" : "Nuevo distrito" %></h2>
			<% if (editando) { %><a class="btn btn-fantasma btn-chico" href="manteDistritos.jsp"><%= icono("cerrar") %> Cancelar</a><% } %>
		</div>
		<form class="tarjeta-cuerpo rejilla-form" action="crudDistritoDelivery" method="post">
			<div class="campo">
				<label for="inputCodigo">Código</label>
				<input name="txtCodigo" id="inputCodigo" type="number" min="1" value="<%= codigo %>" <%= editando ? "readonly" : "" %> required>
			</div>
			<div class="campo"><label for="inputNombreDistrito">Nombre del distrito</label><input name="txtNombre" id="inputNombreDistrito" value="<%= editando ? esc(editar.getNombreDistrito()) : "" %>" required maxlength="60" placeholder="Ej.: Comas"></div>
			<input type="hidden" name="cboEstado" value="1">
			<div class="botonera">
				<% if (editando) { %>
					<button class="btn btn-primario" type="submit" name="btnAccion" value="actualizar"><%= icono("check") %> Guardar cambios</button>
					<button class="btn btn-peligro" type="submit" name="btnAccion" value="eliminar" formnovalidate data-confirmar="¿Quitar este distrito de las zonas de delivery?"><%= icono("eliminar") %> Eliminar</button>
				<% } else { %>
					<button class="btn btn-primario" type="submit" name="btnAccion" value="registrar"><%= icono("mas") %> Registrar distrito</button>
				<% } %>
			</div>
		</form>
	</section>

	<section class="tarjeta">
		<div class="tarjeta-cabeza">
			<h2>Zonas activas <span class="chip chip-gris" data-contador="tabla-distritos"><%= listado.size() %> registros</span></h2>
			<div class="herramientas">
				<label class="buscador"><%= icono("buscar") %><span class="sr-only">Buscar</span><input type="search" data-filtrar="tabla-distritos" placeholder="Buscar distrito…"></label>
			</div>
		</div>
		<div class="tabla-envoltura">
			<table class="tabla apilable" id="tabla-distritos">
				<thead><tr><th>Código</th><th>Distrito</th><th class="num">Acciones</th></tr></thead>
				<tbody>
				<% if (listado.isEmpty()) { %><tr class="vacia"><td colspan="3" class="sin-datos">No hay distritos activos.</td></tr><% } %>
				<% for (DistritoDelivery d : listado) { %>
					<tr class="<%= editando && editar.getIdDistrito() == d.getIdDistrito() ? "seleccionada" : "" %>">
						<td data-etiqueta="Código"><%= d.getIdDistrito() %></td>
						<td class="principal"><strong><%= esc(d.getNombreDistrito()) %></strong></td>
						<td class="acciones-celda">
							<div class="acciones-fila">
								<a class="btn btn-claro btn-chico" href="crudDistritoDelivery?btnAccion=q&txtCodigo=<%= d.getIdDistrito() %>#formulario"><%= icono("editar") %><span class="txt">Editar</span></a>
								<form action="crudDistritoDelivery" method="post" data-confirmar="¿Quitar <%= esc(d.getNombreDistrito()) %> de las zonas de delivery?">
									<input type="hidden" name="btnAccion" value="eliminar">
									<input type="hidden" name="txtCodigo" value="<%= d.getIdDistrito() %>">
									<button class="btn btn-peligro btn-chico btn-icono" type="submit" aria-label="Eliminar <%= esc(d.getNombreDistrito()) %>" title="Eliminar"><%= icono("eliminar") %></button>
								</form>
							</div>
						</td>
					</tr>
				<% } %>
				</tbody>
			</table>
		</div>
	</section>
</div>
<%@ include file="/WEB-INF/jspf/panel-pie.jspf" %>
