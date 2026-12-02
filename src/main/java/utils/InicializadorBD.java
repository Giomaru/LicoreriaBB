package utils;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/**
 * Al arrancar, si la base indicada en DB_URL está vacía (sin tablas), crea el
 * esquema y los datos de ejemplo con database/bd_licoreria_bb.sql.
 *
 * Sirve para publicar la demo con un MySQL administrado (por ejemplo Aiven) sin
 * cargar el script a mano: basta con apuntar DB_URL a una base vacía. Si la
 * base ya tiene tablas (como en Docker Compose, que carga el script por su
 * cuenta) no hace nada.
 */
@WebListener
public class InicializadorBD implements ServletContextListener {


	@Override
	public void contextInitialized(ServletContextEvent evento) {
		try (Connection con = MySQLConexion8.getConexion()) {
			if (con == null) {
				System.out.println("InicializadorBD >> sin conexión a la base; se omite.");
				return;
			}
			if (tieneTablas(con)) return;
			boolean postgres = con.getMetaData().getDatabaseProductName().toLowerCase().contains("postgres");
			String script = postgres ? "bd_licoreria_bb_postgres.sql" : "bd_licoreria_bb.sql";
			System.out.println("InicializadorBD >> base vacía: creando esquema y datos con " + script + "...");
			ejecutarScript(con, script);
			System.out.println("InicializadorBD >> listo.");
		} catch (Exception e) {
			System.out.println("InicializadorBD >> no se pudo inicializar la base: " + e.getMessage());
		}
	}

	private boolean tieneTablas(Connection con) throws Exception {
		// tb_productos en minúsculas (PostgreSQL) o como venga (MySQL): basta con que exista.
		for (String nombre : new String[] { "tb_productos", "TB_PRODUCTOS" }) {
			try (ResultSet rs = con.getMetaData().getTables(con.getCatalog(), null, nombre, new String[] { "TABLE" })) {
				if (rs.next()) return true;
			}
		}
		return false;
	}

	/**
	 * Ejecuta el script sentencia por sentencia. Entiende los cambios de
	 * DELIMITER del procedimiento almacenado y se salta CREATE DATABASE / USE,
	 * porque la base ya viene elegida en DB_URL.
	 */
	private void ejecutarScript(Connection con, String script) throws Exception {
		InputStream entrada = InicializadorBD.class.getClassLoader().getResourceAsStream(script);
		if (entrada == null) throw new IllegalStateException("No se encontró " + script + " dentro de la aplicación");

		try (BufferedReader lector = new BufferedReader(new InputStreamReader(entrada, StandardCharsets.UTF_8));
				Statement st = con.createStatement()) {
			String delimitador = ";";
			StringBuilder sentencia = new StringBuilder();
			String linea;
			while ((linea = lector.readLine()) != null) {
				String limpia = linea.trim();
				if (sentencia.length() == 0 && (limpia.isEmpty() || limpia.startsWith("--"))) continue;
				if (limpia.toUpperCase().startsWith("DELIMITER ")) {
					delimitador = limpia.substring(10).trim();
					continue;
				}
				sentencia.append(linea).append('\n');
				if (limpia.endsWith(delimitador)) {
					String sql = sentencia.toString().trim();
					sql = sql.substring(0, sql.length() - delimitador.length()).trim();
					sentencia.setLength(0);
					String mayus = sql.toUpperCase();
					if (mayus.startsWith("CREATE DATABASE") || mayus.startsWith("USE ")) continue;
					st.execute(sql);
				}
			}
		}
	}
}
