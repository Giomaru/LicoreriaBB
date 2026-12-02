<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="mantenimiento.GestionUsuario" %><%
	String titulo = "Usuarios";
	String seccionAdmin = "usuarios";
	// UsuarioServlet deja el usuario a editar en el request como "u". Se lee del request a
	// propósito: en la sesión también hay una "u" (el administrador conectado).
	Usuario editar = (Usuario) request.getAttribute("u");
	boolean editando = editar != null;
	ArrayList<Usuario> listado = new GestionUsuario().listado();
	if (listado == null) listado = new ArrayList<>();
%><%@ include file="/WEB-INF/jspf/panel-cabecera.jspf" %>
<div class="panel-encabezado">
	<div>
		<h2>Usuarios</h2>
		<p>Clientes y administradores con acceso a la tienda. Eliminar es un borrado lógico: el usuario queda inactivo.</p>
		<% if (!editando) { %><a class="btn btn-primario solo-angosto" href="#formulario"><%= icono("mas") %> Nuevo usuario</a><% } %>
</div>
</div>
${mensaje}

<div class="dos-columnas">
	<section class="tarjeta<%= editando ? " editando" : "" %>" id="formulario">
		<div class="tarjeta-cabeza">
			<h2><%= editando ? "Editar usuario" : "Nuevo usuario" %></h2>
			<% if (editando) { %><a class="btn btn-fantasma btn-chico" href="manteUsuarios.jsp"><%= icono("cerrar") %> Cancelar</a><% } %>
		</div>
		<form class="tarjeta-cuerpo rejilla-form" action="crudUsuario" method="post">
			<% if (editando) { %>
				<input type="hidden" name="txtCodigo" value="<%= editar.getIdUsuario() %>">
				<span class="chip chip-vino" style="justify-self: start">Editando el usuario N.º <%= editar.getIdUsuario() %></span>
			<% } %>
			<div class="campo"><label for="inputNombre">Nombre</label><input name="txtNombre" id="inputNombre" value="<%= editando ? esc(editar.getNombre()) : "" %>" required maxlength="50"></div>
			<div class="rejilla-form dos">
				<div class="campo"><label for="inputApellidoPaterno">Apellido paterno</label><input name="txtApellidoPat" id="inputApellidoPaterno" value="<%= editando ? esc(editar.getApellidoPat()) : "" %>" required maxlength="50"></div>
				<div class="campo"><label for="inputApellidoMaterno">Apellido materno</label><input name="txtApellidoMat" id="inputApellidoMaterno" value="<%= editando ? esc(editar.getApellidoMat()) : "" %>" required maxlength="50"></div>
			</div>
			<div class="campo"><label for="inputUsuario">Correo (usuario)</label><input type="email" name="txtUsuario" id="inputUsuario" value="<%= editando ? esc(editar.getUsuario()) : "" %>" required maxlength="30"></div>
			<div class="rejilla-form dos">
				<div class="campo"><label for="inputPassword">Contraseña</label><input type="password" name="txtPassword" id="inputPassword" value="<%= editando ? esc(editar.getClave()) : "" %>" required minlength="8" maxlength="100" autocomplete="new-password"><small>Mínimo 8 caracteres.</small></div>
				<div class="campo">
					<label for="cboTipo">Rol</label>
					<select name="cboTipo" id="cboTipo" required>
						<option value="2" <%= editando && editar.getTipo() == 2 ? "selected" : "" %>>Cliente</option>
						<option value="1" <%= editando && editar.getTipo() == 1 ? "selected" : "" %>>Administrador</option>
					</select>
				</div>
			</div>
			<div class="botonera">
				<% if (editando) { %>
					<button class="btn btn-primario" type="submit" name="btnAccion" value="actualizar"><%= icono("check") %> Guardar cambios</button>
					<% if (editar.getIdUsuario() != admin.getIdUsuario()) { %>
						<button class="btn btn-peligro" type="submit" name="btnAccion" value="eliminar" formnovalidate data-confirmar="¿Desactivar a este usuario? Ya no podrá ingresar."><%= icono("eliminar") %> Eliminar</button>
					<% } %>
				<% } else { %>
					<button class="btn btn-primario" type="submit" name="btnAccion" value="registrar"><%= icono("mas") %> Registrar usuario</button>
				<% } %>
			</div>
		</form>
	</section>

	<section class="tarjeta">
		<div class="tarjeta-cabeza">
			<h2>Usuarios activos <span class="chip chip-gris" data-contador="tabla-usuarios"><%= listado.size() %> registros</span></h2>
			<div class="herramientas">
				<label class="buscador"><%= icono("buscar") %><span class="sr-only">Buscar</span><input type="search" data-filtrar="tabla-usuarios" placeholder="Buscar por nombre o correo…"></label>
			</div>
		</div>
		<div class="tabla-envoltura">
			<table class="tabla apilable" id="tabla-usuarios">
				<thead><tr><th>N.º</th><th>Nombre</th><th>Correo</th><th>Rol</th><th class="num">Acciones</th></tr></thead>
				<tbody>
				<% if (listado.isEmpty()) { %><tr class="vacia"><td colspan="5" class="sin-datos">No hay usuarios activos.</td></tr><% } %>
				<% for (Usuario u : listado) { boolean soyYo = u.getIdUsuario() == admin.getIdUsuario(); %>
					<tr class="<%= editando && editar.getIdUsuario() == u.getIdUsuario() ? "seleccionada" : "" %>">
						<td data-etiqueta="N.º"><%= u.getIdUsuario() %></td>
						<td class="principal"><strong><%= esc(u.getNombre()) %> <%= esc(u.getApellidoPat()) %> <%= esc(u.getApellidoMat()) %></strong><% if (soyYo) { %> <span class="chip chip-gris">Tú</span><% } %></td>
						<td data-etiqueta="Correo"><%= esc(u.getUsuario()) %></td>
						<td data-etiqueta="Rol"><span class="chip <%= u.getTipo() == 1 ? "chip-vino" : "chip-gris" %>"><%= u.getTipo() == 1 ? "Administrador" : "Cliente" %></span></td>
						<td class="acciones-celda">
							<div class="acciones-fila">
								<a class="btn btn-claro btn-chico" href="crudUsuario?btnAccion=q&txtCodigo=<%= u.getIdUsuario() %>#formulario"><%= icono("editar") %><span class="txt">Editar</span></a>
								<% if (!soyYo) { %>
								<form action="crudUsuario" method="post" data-confirmar="¿Desactivar a <%= esc(u.getNombre()) %>? Ya no podrá ingresar.">
									<input type="hidden" name="btnAccion" value="eliminar">
									<input type="hidden" name="txtCodigo" value="<%= u.getIdUsuario() %>">
									<button class="btn btn-peligro btn-chico btn-icono" type="submit" aria-label="Eliminar a <%= esc(u.getNombre()) %>" title="Eliminar"><%= icono("eliminar") %></button>
								</form>
								<% } %>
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
