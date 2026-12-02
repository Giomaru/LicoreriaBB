package servlets;

import java.io.IOException;
import java.text.Normalizer;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.function.Supplier;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import mantenimiento.GestionCatalogo;
import model.Carrito;
import model.Producto;

/**
 * Catálogo y carrito de la tienda.
 *
 * Listados: ?btnAccion=listarVino, listarWhisky… o listarTodo. Todos dejan la
 * lista en el atributo "productos" para que catalogo.jsp la pinte con un solo
 * bucle. Búsqueda: ?btnAccion=buscar&q=texto. Detalle: ?btnAccion=buscarIDS&id=N.
 * Carrito (POST): añadirProductos, actualizarCantidad, eliminarProducto.
 */
@WebServlet(name = "catalogo", description = "Catálogo de productos y carrito", urlPatterns = { "/catalogo" })
public class CatalogoServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	/** Acción → [nombre visible, fuente de datos]. El orden es el del menú. */
	private static final Map<String, Object[]> LISTADOS = new LinkedHashMap<>();
	static {
		GestionCatalogo g = new GestionCatalogo();
		LISTADOS.put("listarTodo", new Object[] { "Todos los productos", (Supplier<ArrayList<Producto>>) g::listaProducto });
		LISTADOS.put("listarVino", new Object[] { "Vinos", (Supplier<ArrayList<Producto>>) g::listarVino });
		LISTADOS.put("listarWhisky", new Object[] { "Whisky", (Supplier<ArrayList<Producto>>) g::listarWhisky });
		LISTADOS.put("listarTequila", new Object[] { "Tequila", (Supplier<ArrayList<Producto>>) g::listarTequila });
		LISTADOS.put("listarRon", new Object[] { "Ron", (Supplier<ArrayList<Producto>>) g::listarRon });
		LISTADOS.put("listarChampange", new Object[] { "Champagne", (Supplier<ArrayList<Producto>>) g::listarChampange });
		LISTADOS.put("listarVodka", new Object[] { "Vodka", (Supplier<ArrayList<Producto>>) g::listarVodka });
		LISTADOS.put("listarGin", new Object[] { "Gin", (Supplier<ArrayList<Producto>>) g::listarGin });
		LISTADOS.put("listarPisco", new Object[] { "Pisco", (Supplier<ArrayList<Producto>>) g::listarPisco });
		LISTADOS.put("listarOtros", new Object[] { "Otros licores", (Supplier<ArrayList<Producto>>) g::listarOtros });
	}

	@Override
	protected void service(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		request.setCharacterEncoding("UTF-8");
		String accion = request.getParameter("btnAccion");
		if (accion == null) accion = "listarTodo";

		switch (accion) {
		case "buscar":
			buscar(request, response);
			break;
		case "buscarIDS":
			detalle(request, response);
			break;
		case "añadirProductos":
		case "anadirProductos":
			anadir(request, response);
			break;
		case "actualizarCantidad":
			actualizarCantidad(request, response);
			break;
		case "eliminarProducto":
			eliminar(request, response);
			break;
		default:
			listar(request, response, LISTADOS.containsKey(accion) ? accion : "listarTodo");
		}
	}

	@SuppressWarnings("unchecked")
	private void listar(HttpServletRequest request, HttpServletResponse response, String accion) throws ServletException, IOException {
		Object[] listado = LISTADOS.get(accion);
		ArrayList<Producto> productos = ((Supplier<ArrayList<Producto>>) listado[1]).get();
		request.setAttribute("productos", productos == null ? new ArrayList<Producto>() : productos);
		request.setAttribute("tituloCatalogo", listado[0]);
		request.setAttribute("categoriaActual", accion);
		request.getRequestDispatcher("catalogo.jsp").forward(request, response);
	}

	/** Busca por marca, descripción o categoría, sin importar tildes ni mayúsculas. */
	private void buscar(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		String q = request.getParameter("q") == null ? "" : request.getParameter("q").trim();
		if (q.length() > 60) q = q.substring(0, 60);
		ArrayList<Producto> todos = new GestionCatalogo().listaProducto();
		ArrayList<Producto> encontrados = new ArrayList<>();
		String buscado = normalizar(q);
		if (todos != null) {
			for (Producto p : todos) {
				String texto = normalizar(p.getMarca_prod() + " " + p.getDescripcion() + " " + p.getCategoria());
				if (buscado.isEmpty() || texto.contains(buscado)) encontrados.add(p);
			}
		}
		request.setAttribute("productos", encontrados);
		request.setAttribute("tituloCatalogo", q.isEmpty() ? "Todos los productos" : "Resultados para “" + q + "”");
		request.setAttribute("busqueda", q);
		request.getRequestDispatcher("catalogo.jsp").forward(request, response);
	}

	private void detalle(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		Producto p = null;
		try {
			p = new GestionCatalogo().buscarIDS(Integer.parseInt(request.getParameter("id")));
		} catch (NumberFormatException e) {
			// id inválido: se muestra "producto no encontrado"
		}
		request.setAttribute("pro", p);
		request.getRequestDispatcher("detalleProducto.jsp").forward(request, response);
	}

	private void anadir(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		int id, cantidad;
		try {
			id = Integer.parseInt(request.getParameter("id"));
			cantidad = Integer.parseInt(request.getParameter("cantidad"));
		} catch (NumberFormatException e) {
			error(request, response, "La cantidad no es válida.");
			return;
		}
		Producto producto = new GestionCatalogo().buscarIDS(id);
		if (producto == null) {
			error(request, response, "El producto no existe o ya no está disponible.");
			return;
		}
		HttpSession sesion = request.getSession();
		ArrayList<Carrito> carrito = PedidoServlet.carrito(sesion);
		Carrito existente = null;
		for (Carrito item : carrito) if (item.getProducto().getId_producto() == id) existente = item;

		int enCarrito = existente == null ? 0 : existente.getCantidad();
		int pedido = Math.max(cantidad, 1) + enCarrito;
		int total = Math.min(pedido, producto.getStock());
		if (total <= 0) {
			sesion.setAttribute("toast", "Este producto está agotado.");
			response.sendRedirect("catalogo?btnAccion=buscarIDS&id=" + id);
			return;
		}
		if (existente == null) {
			existente = new Carrito();
			carrito.add(existente);
		}
		existente.setProducto(producto); // precio y stock al día
		existente.setCantidad(total);
		sesion.setAttribute("carrito", carrito);
		sesion.setAttribute("toast", total < pedido
				? "Agregamos el máximo disponible: " + producto.getStock() + " unidades."
				: "Agregado al carrito: " + producto.getMarca_prod());
		response.sendRedirect("carritoCompras.jsp");
	}

	private void actualizarCantidad(HttpServletRequest request, HttpServletResponse response) throws IOException {
		HttpSession sesion = request.getSession();
		try {
			int id = Integer.parseInt(request.getParameter("productoId"));
			int cantidad = Integer.parseInt(request.getParameter("cantidad"));
			ArrayList<Carrito> carrito = PedidoServlet.carrito(sesion);
			for (int i = 0; i < carrito.size(); i++) {
				Carrito item = carrito.get(i);
				if (item.getProducto().getId_producto() != id) continue;
				if (cantidad <= 0) carrito.remove(i);
				else item.setCantidad(Math.min(cantidad, Math.max(item.getProducto().getStock(), 1)));
				break;
			}
			sesion.setAttribute("carrito", carrito);
		} catch (NumberFormatException e) {
			// se ignora: el carrito queda igual
		}
		response.sendRedirect("carritoCompras.jsp");
	}

	private void eliminar(HttpServletRequest request, HttpServletResponse response) throws IOException {
		HttpSession sesion = request.getSession();
		try {
			int id = Integer.parseInt(request.getParameter("productoId"));
			PedidoServlet.carrito(sesion).removeIf(item -> item.getProducto().getId_producto() == id);
			sesion.setAttribute("toast", "Producto quitado del carrito.");
		} catch (NumberFormatException e) {
			// se ignora
		}
		response.sendRedirect("carritoCompras.jsp");
	}

	private void error(HttpServletRequest request, HttpServletResponse response, String mensaje) throws ServletException, IOException {
		request.setAttribute("mensaje", mensaje);
		request.getRequestDispatcher("error.jsp").forward(request, response);
	}

	private static String normalizar(String texto) {
		return Normalizer.normalize(texto == null ? "" : texto, Normalizer.Form.NFD).replaceAll("\\p{M}", "").toLowerCase();
	}
}
