<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %><%
	// Se llega por PedidoServlet (/checkout), que deja los distritos y, si hubo, los errores.
	@SuppressWarnings("unchecked")
	ArrayList<DistritoDelivery> distritos = (ArrayList<DistritoDelivery>) request.getAttribute("distritos");
	if (distritos == null) { response.sendRedirect("checkout"); return; }
	@SuppressWarnings("unchecked")
	Map<String, String> errores = (Map<String, String>) request.getAttribute("errores");
	if (errores == null) errores = new HashMap<>();
	@SuppressWarnings("unchecked")
	List<Carrito> items = (List<Carrito>) session.getAttribute("carrito");
	if (items == null) items = new ArrayList<>();
	double total = 0;
	for (Carrito item : items) total += item.getProducto().getPrecio() * item.getCantidad();

	// Si el cliente inició sesión, se completan su nombre y apellido.
	Usuario cliente = (Usuario) session.getAttribute("u");
	String vNombre = request.getParameter("nombre") != null ? request.getParameter("nombre") : cliente != null ? cliente.getNombre() : "";
	String vApellido = request.getParameter("apellido") != null ? request.getParameter("apellido") : cliente != null ? cliente.getApellidoPat() : "";
	String vEntrega = request.getParameter("metodoEntrega") == null ? "DELIVERY" : request.getParameter("metodoEntrega");
	String vPago = request.getParameter("metodoPago") == null ? "POS" : request.getParameter("metodoPago");
	String vDistrito = request.getParameter("distrito") == null ? "" : request.getParameter("distrito");

	String titulo = "Datos de envío";
	String seccionActual = null;
%><%@ include file="/WEB-INF/jspf/cabecera.jspf" %><%!
	/** Valor previo de un campo (para no perder lo escrito si hay errores). */
	static String previo(jakarta.servlet.http.HttpServletRequest r, String campo) {
		return r.getParameter(campo) == null ? "" : r.getParameter(campo);
	}
%>
<div class="contenedor">
	<div class="titulo-pagina">
		<div class="pasos"><span class="hecho"><b>1</b> Carrito</span> › <span class="actual"><b>2</b> Envío y pago</span> › <span><b>3</b> Confirmación</span></div>
		<h1>Datos de envío</h1>
		<p>Completa tus datos y elige cómo pagar. Te llamamos para coordinar la entrega.</p>
	</div>

	${mensaje}
	<% if (!errores.isEmpty()) { %>
		<div class="alert alert-danger"><%= icono("alerta") %> Revisa los campos marcados: <%= esc(String.join(" ", errores.values())) %></div>
	<% } %>

	<form class="compra-grid" action="checkout" method="post">
		<section class="tarjeta">
			<div class="tarjeta-cuerpo">
				<div class="bloque-form">
					<div class="aviso aviso-info demo-pedido">
						<span>¿Solo quieres probar? Llena el formulario con datos ficticios.</span>
						<button class="btn btn-claro btn-chico" type="button" data-autocompletar-pedido><%= icono("editar") %> Autocompletar datos de prueba</button>
					</div>
					<h3>¿Quién recibe?</h3>
					<div class="rejilla-form dos">
						<div class="campo"><label for="nombre">Nombre</label><input id="nombre" name="nombre" value="<%= esc(vNombre) %>" required maxlength="50" autocomplete="given-name"></div>
						<div class="campo"><label for="apellido">Apellido</label><input id="apellido" name="apellido" value="<%= esc(vApellido) %>" required maxlength="50" autocomplete="family-name"></div>
						<div class="campo"><label for="celular">Celular</label><input id="celular" name="celular" value="<%= esc(previo(request, "celular")) %>" required inputmode="numeric" pattern="9[0-9]{8}" maxlength="9" placeholder="9XXXXXXXX" autocomplete="tel"><small>9 dígitos. Te llamamos para coordinar.</small></div>
						<div class="campo"><label for="dni">DNI</label><input id="dni" name="dni" value="<%= esc(previo(request, "dni")) %>" required inputmode="numeric" pattern="[0-9]{8}" maxlength="8" placeholder="8 dígitos"><small>Lo pedimos al entregar: solo mayores de 18.</small></div>
					</div>
				</div>

				<div class="bloque-form">
					<h3>Entrega</h3>
					<div class="opciones">
						<label class="opcion"><input type="radio" name="metodoEntrega" value="DELIVERY" <%= "DELIVERY".equals(vEntrega) ? "checked" : "" %>><span><strong>Delivery a domicilio</strong><span>Gratis · el mismo día</span></span></label>
						<label class="opcion"><input type="radio" name="metodoEntrega" value="RETIRO" <%= "RETIRO".equals(vEntrega) ? "checked" : "" %>><span><strong>Retiro en tienda</strong><span>Listo en 1 hora</span></span></label>
					</div>
					<div class="rejilla-form dos" style="margin-top: 16px">
						<div class="campo">
							<label for="distrito">Distrito</label>
							<select id="distrito" name="distrito" required>
								<option value="">Elige tu distrito</option>
								<% for (DistritoDelivery d : distritos) { %>
									<option value="<%= d.getIdDistrito() %>" <%= String.valueOf(d.getIdDistrito()).equals(vDistrito) ? "selected" : "" %>><%= esc(d.getNombreDistrito()) %></option>
								<% } %>
							</select>
						</div>
						<div class="campo" id="bloque-direccion"><label for="direccion">Dirección</label><input id="direccion" name="direccion" value="<%= esc(previo(request, "direccion")) %>" maxlength="200" placeholder="Av. / Calle, número, referencia" autocomplete="street-address"></div>
						<div class="campo completo"><label for="observaciones">Indicaciones (opcional)</label><textarea id="observaciones" name="observaciones" maxlength="180" placeholder="Ej.: tocar el timbre del 2.º piso"><%= esc(previo(request, "observaciones")) %></textarea></div>
					</div>
				</div>

				<div class="bloque-form">
					<h3>Pago al recibir</h3>
					<div class="opciones">
						<label class="opcion"><input type="radio" name="metodoPago" value="POS" <%= "POS".equals(vPago) ? "checked" : "" %>><%= icono("tarjeta") %><span><strong>Tarjeta (POS)</strong><span>Débito o crédito</span></span></label>
						<label class="opcion"><input type="radio" name="metodoPago" value="EFECTIVO" <%= "EFECTIVO".equals(vPago) ? "checked" : "" %>><%= icono("billete") %><span><strong>Efectivo</strong><span>Lleva sencillo, por favor</span></span></label>
					</div>
				</div>
			</div>
		</section>

		<aside class="tarjeta resumen">
			<div class="tarjeta-cabeza"><h2>Tu pedido</h2><a class="btn btn-fantasma btn-chico" href="carritoCompras.jsp">Editar</a></div>
			<div class="tarjeta-cuerpo">
				<% for (Carrito item : items) { %>
					<div class="mini"><img src="<%= foto(item.getProducto().getId_producto()) %>" alt=""><span><%= item.getCantidad() %> × <%= esc(item.getProducto().getMarca_prod()) %></span><strong><%= soles(item.getProducto().getPrecio() * item.getCantidad()) %></strong></div>
				<% } %>
				<div class="linea" style="margin-top: 8px"><span>Delivery</span><strong style="color: var(--exito)">Gratis</strong></div>
				<div class="linea total"><span>Total a pagar</span><strong><%= soles(total) %></strong></div>
				<button class="btn btn-primario btn-bloque" type="submit"><%= icono("check") %> Confirmar pedido</button>
				<p class="nota">Al confirmar, reservamos el stock y registramos tu pedido.</p>
			</div>
		</aside>
	</form>
</div>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
