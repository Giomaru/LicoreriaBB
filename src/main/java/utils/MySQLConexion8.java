package utils;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Conexión a MySQL. Los datos se leen de variables de entorno
 * (DB_URL, DB_USER, DB_PASSWORD) para no dejar credenciales en el código.
 * Si no existen, se usan valores de desarrollo local.
 */
public class MySQLConexion8 {

	private static final String URL = env("DB_URL",
			"jdbc:mysql://localhost:3306/BD_LICORERIA_BB?allowPublicKeyRetrieval=true&useSSL=false&serverTimezone=America/Lima&characterEncoding=UTF-8");
	private static final String USER = env("DB_USER", "root");
	private static final String PASSWORD = env("DB_PASSWORD", "");

	private static String env(String name, String fallback) {
		String value = System.getenv(name);
		return (value == null || value.isBlank()) ? fallback : value;
	}

	public static Connection getConexion() {
		Connection con = null;
		try {
			Class.forName(URL.startsWith("jdbc:postgresql:") ? "org.postgresql.Driver" : "com.mysql.cj.jdbc.Driver");
			con = DriverManager.getConnection(URL, USER, PASSWORD);
		} catch (ClassNotFoundException e) {
			System.out.println("Error >> Driver no instalado: " + e.getMessage());
		} catch (SQLException e) {
			System.out.println("Error de conexión con la BD >> " + e.getMessage());
		}
		return con;
	}

	public static void closeConexion(Connection con) {
		try {
			if (con != null) {
				con.close();
			}
		} catch (SQLException e) {
			System.out.println("Problemas al cerrar la conexión");
		}
	}

}
