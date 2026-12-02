package servlets;

import java.io.IOException;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Usuario;

/**
 * Protege el panel: las páginas y los servlets de administración solo
 * responden a un usuario con sesión iniciada y tipo 1 (administrador).
 * Antes cualquiera podía entrar escribiendo la URL.
 */
@WebFilter(urlPatterns = {
		"/Menuadministrador.jsp", "/manteProductos.jsp", "/manteUsuarios.jsp", "/manteDistritos.jsp",
		"/reportPedidos.jsp", "/reportProductos.jsp",
		"/crudProductos", "/crudUsuario", "/crudDistritoDelivery" })
public class FiltroAdmin implements Filter {

	@Override
	public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain) throws IOException, ServletException {
		HttpServletRequest request = (HttpServletRequest) req;
		HttpServletResponse response = (HttpServletResponse) res;
		HttpSession sesion = request.getSession(false);
		Object u = sesion == null ? null : sesion.getAttribute("u");

		if (u instanceof Usuario && ((Usuario) u).getTipo() == 1) {
			// Las páginas del panel no se guardan en caché: al cerrar sesión, "atrás" no las muestra.
			response.setHeader("Cache-Control", "no-store");
			chain.doFilter(req, res);
			return;
		}
		String destino = u == null ? "login.jsp?aviso=admin" : "Index.jsp";
		response.sendRedirect(request.getContextPath() + "/" + destino);
	}
}
