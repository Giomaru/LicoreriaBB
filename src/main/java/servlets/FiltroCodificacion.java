package servlets;

import java.io.IOException;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;

/** Lee todos los formularios en UTF-8: sin esto, tildes y ñ llegaban rotas a la base. */
@WebFilter("/*")
public class FiltroCodificacion implements Filter {
	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain) throws IOException, ServletException {
		if (request.getCharacterEncoding() == null) request.setCharacterEncoding("UTF-8");
		chain.doFilter(request, response);
	}
}
