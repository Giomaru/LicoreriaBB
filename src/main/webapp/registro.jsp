<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %><%
	String titulo = "Crear cuenta";
	String seccionActual = null;
	// Si el registro falla, LoginServlet deja el mensaje en la sesión y vuelve aquí.
	Object errorRegistro = session.getAttribute("mensaje");
	if (errorRegistro != null) session.removeAttribute("mensaje");
%><%@ include file="/WEB-INF/jspf/cabecera.jspf" %>
<div class="acceso">
	<div class="acceso-arte">
		<span class="chip" style="background: rgb(255 255 255 / 12%); color: #f3dfb4">Es gratis</span>
		<h2 style="margin-top: 16px">Crea tu cuenta en un minuto.</h2>
		<p>Guarda tus datos para pedir más rápido y entérate primero de las promociones.</p>
		<img src="productos/PRO1.jpg" alt="">
	</div>
	<div class="acceso-form">
		<div class="acceso-caja">
			<h1>Crear cuenta</h1>
			<p>Solo para mayores de 18 años.</p>
			<%= errorRegistro == null ? "" : errorRegistro %>

			<form action="crudUsu" method="post">
				<div class="campo">
					<label for="inputNombre">Nombre</label>
					<input name="txtNombre" id="inputNombre" required maxlength="50" autocomplete="given-name">
				</div>
				<div class="rejilla-form dos">
					<div class="campo"><label for="inputApellidoPaterno">Apellido paterno</label><input name="txtApellidoPat" id="inputApellidoPaterno" required maxlength="50"></div>
					<div class="campo"><label for="inputApellidoMaterno">Apellido materno</label><input name="txtApellidoMat" id="inputApellidoMaterno" required maxlength="50"></div>
				</div>
				<div class="campo">
					<label for="inputUsuario">Correo</label>
					<input type="email" name="txtUsuario" id="inputUsuario" required maxlength="30" autocomplete="email" placeholder="tucorreo@ejemplo.com">
				</div>
				<div class="campo">
					<label for="inputPassword">Contraseña</label>
					<input type="password" name="txtPassword" id="inputPassword" required minlength="8" maxlength="100" autocomplete="new-password" placeholder="Mínimo 8 caracteres">
				</div>
				<button class="btn btn-primario btn-bloque" name="btnAccion" value="registrar" type="submit">Crear mi cuenta</button>
			</form>
			<p class="cambiar">¿Ya tienes cuenta? <a href="login.jsp">Ingresa aquí</a></p>
		</div>
	</div>
</div>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
