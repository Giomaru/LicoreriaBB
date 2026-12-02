package servlets;

import java.io.IOException;
import java.sql.Date;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import mantenimiento.GestionDistritoDelivery;
import mantenimiento.GestionPedido;
import model.Carrito;
import model.Venta;

/**
 * Checkout. GET muestra el formulario de envío (Pedido.jsp) con los distritos
 * activos; POST valida, registra el pedido en una transacción, vacía el
 * carrito y redirige a la confirmación (patrón Post/Redirect/Get: recargar la
 * página no duplica el pedido).
 */
@WebServlet(name = "checkout", urlPatterns = { "/checkout" })
public class PedidoServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		if (carrito(request.getSession()).isEmpty()) {
			response.sendRedirect("carritoCompras.jsp");
			return;
		}
		mostrarFormulario(request, response);
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		request.setCharacterEncoding("UTF-8");
		HttpSession sesion = request.getSession();
		ArrayList<Carrito> carrito = carrito(sesion);
		if (carrito.isEmpty()) {
			response.sendRedirect("carritoCompras.jsp");
			return;
		}

		String nombre = texto(request, "nombre", 50);
		String apellido = texto(request, "apellido", 50);
		String celular = texto(request, "celular", 15);
		String dni = texto(request, "dni", 8);
		String direccion = texto(request, "direccion", 200);
		String observaciones = texto(request, "observaciones", 200);
		String metodoPago = texto(request, "metodoPago", 20);
		String entrega = texto(request, "metodoEntrega", 20);
		int idDistrito;
		try {
			idDistrito = Integer.parseInt(request.getParameter("distrito"));
		} catch (NumberFormatException e) {
			idDistrito = -1;
		}

		Map<String, String> errores = new LinkedHashMap<>();
		if (nombre.length() < 2) errores.put("nombre", "Escribe tu nombre.");
		if (apellido.length() < 2) errores.put("apellido", "Escribe tu apellido.");
		if (!celular.matches("9\\d{8}")) errores.put("celular", "El celular debe tener 9 dígitos y empezar con 9.");
		if (!dni.matches("\\d{8}")) errores.put("dni", "El DNI debe tener 8 dígitos.");
		if (idDistrito <= 0) errores.put("distrito", "Elige un distrito.");
		if (!"POS".equals(metodoPago) && !"EFECTIVO".equals(metodoPago)) errores.put("metodoPago", "Elige cómo vas a pagar.");
		if (!"DELIVERY".equals(entrega) && !"RETIRO".equals(entrega)) errores.put("metodoEntrega", "Elige delivery o retiro en tienda.");
		if ("DELIVERY".equals(entrega) && direccion.length() < 5) errores.put("direccion", "Escribe la dirección de entrega.");

		if (!errores.isEmpty()) {
			request.setAttribute("errores", errores);
			mostrarFormulario(request, response);
			return;
		}

		// tb_venta no tiene columna de entrega: se deja indicada en las observaciones.
		String nota = "RETIRO".equals(entrega) ? "[Retiro en tienda] " + observaciones : observaciones;
		if ("RETIRO".equals(entrega) && direccion.isEmpty()) direccion = "Retiro en tienda";
		Date hoy = Date.valueOf(LocalDate.now(ZoneId.of("America/Lima")));
		Venta venta = new Venta(hoy, nombre, apellido, celular, dni, direccion, nota.trim(), idDistrito, metodoPago);

		try {
			int numero = new GestionPedido().registrar(venta, carrito);
			sesion.removeAttribute("carrito");
			sesion.setAttribute("ultimoPedido", numero);
			response.sendRedirect("realizado.jsp?pedido=" + numero);
		} catch (GestionPedido.SinStock e) {
			request.setAttribute("mensaje", "<div class='alert alert-danger'>" + e.getMessage() + "</div>");
			mostrarFormulario(request, response);
		} catch (Exception e) {
			System.out.println("Error al registrar el pedido: " + e.getMessage());
			request.setAttribute("mensaje", "<div class='alert alert-danger'>No pudimos registrar tu pedido. Inténtalo de nuevo en un momento.</div>");
			mostrarFormulario(request, response);
		}
	}

	private void mostrarFormulario(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		request.setAttribute("distritos", new GestionDistritoDelivery().listado());
		request.getRequestDispatcher("Pedido.jsp").forward(request, response);
	}

	@SuppressWarnings("unchecked")
	static ArrayList<Carrito> carrito(HttpSession sesion) {
		Object c = sesion.getAttribute("carrito");
		return c instanceof ArrayList ? (ArrayList<Carrito>) c : new ArrayList<>();
	}

	private static String texto(HttpServletRequest request, String nombre, int max) {
		String valor = request.getParameter(nombre);
		valor = valor == null ? "" : valor.trim();
		return valor.length() > max ? valor.substring(0, max) : valor;
	}
}
