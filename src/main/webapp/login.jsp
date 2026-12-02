<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %><%
	String titulo = "Ingresar";
	String seccionActual = null;
	String siguiente = request.getParameter("siguiente");
	if (siguiente != null && !siguiente.matches("[A-Za-z]+(\\.jsp)?")) siguiente = null;
%><%@ include file="/WEB-INF/jspf/cabecera.jspf" %><%
	String arte = existe(application, "/imagenes/acceso-licoreria.jpg") ? "imagenes/acceso-licoreria.jpg" : null;
%>
<div class="acceso">
	<div class="acceso-arte"<% if (arte != null) { %> style="background: linear-gradient(160deg, rgb(20 14 12 / 80%), rgb(59 18 25 / 75%)), url('<%= arte %>') center / cover"<% } %>>
		<span class="chip" style="background: rgb(255 255 255 / 12%); color: #f3dfb4">Clientes Big Bang</span>
		<h2 style="margin-top: 16px">Bienvenido de vuelta.</h2>
		<p>Ingresa para completar tus datos más rápido al pedir. Si eres administrador, entrarás directo al panel.</p>
		<% if (arte == null) { %><img src="productos/PRO47.jpg" alt=""><% } %>
	</div>
	<div class="acceso-form">
		<div class="acceso-caja">
			<h1>Ingresar</h1>
			<p>Usa el correo y la contraseña con los que te registraste.</p>

			<% if ("admin".equals(request.getParameter("aviso"))) { %>
				<div class="alert alert-warning"><%= icono("alerta") %> Para entrar al panel, inicia sesión como administrador.</div>
			<% } %>
			<% if (request.getParameter("registrado") != null) { %>
				<div class="alert alert-success"><%= icono("check") %> ¡Cuenta creada! Ya puedes ingresar.</div>
			<% } %>
			${mensaje}

			<form action="crudUsu" method="post">
				<% if (siguiente != null) { %><input type="hidden" name="siguiente" value="<%= esc(siguiente) %>"><% } %>
				<div class="campo">
					<label for="inputUsuario">Correo</label>
					<input type="email" name="txtUsuario" id="inputUsuario" placeholder="tucorreo@ejemplo.com" required autocomplete="username" autofocus>
				</div>
				<div class="campo">
					<label for="inputPassword">Contraseña</label>
					<input type="password" name="txtPassword" id="inputPassword" placeholder="Mínimo 8 caracteres" required minlength="8" autocomplete="current-password">
				</div>
				<button class="btn btn-primario btn-bloque" name="btnAccion" value="login" type="submit">Ingresar</button>
			</form>

			<div class="demo-datos">
				<strong>Cuentas de prueba</strong> · pulsa un botón y luego "Ingresar"
				<div class="demo-botones">
					<button class="btn btn-claro btn-chico" type="button" data-autocompletar-login data-usuario="admin@licoreriabb.pe" data-clave="admin123"><%= icono("panel") %> Autocompletar administrador</button>
					<button class="btn btn-claro btn-chico" type="button" data-autocompletar-login data-usuario="cliente@licoreriabb.pe" data-clave="cliente1"><%= icono("usuario") %> Autocompletar cliente</button>
				</div>
				Administrador: <code>admin@licoreriabb.pe</code> / <code>admin123</code><br>
				Cliente: <code>cliente@licoreriabb.pe</code> / <code>cliente1</code>
			</div>
			<p class="cambiar">¿No tienes cuenta? <a href="registro.jsp">Regístrate gratis</a></p>
		</div>
	</div>
</div>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
