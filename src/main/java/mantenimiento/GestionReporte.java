package mantenimiento;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.Map;

import model.ResumenPedido;
import model.ResumenProducto;
import utils.MySQLConexion8;

/** Consultas de solo lectura para el panel: indicadores y reportes. */
public class GestionReporte {

	private static final String SQL_PEDIDOS =
			"SELECT v.id_venta, v.fecha, CONCAT(v.nombre, ' ', v.apellido) AS cliente, v.celular, v.direccion, "
			+ "v.observaciones, v.metodo_pago, d.nom_distrito, "
			+ "COUNT(dv.id_detalleVenta) AS lineas, COALESCE(SUM(dv.cantidad), 0) AS unidades, COALESCE(SUM(dv.subtotal), 0) AS total "
			+ "FROM tb_venta v "
			+ "JOIN tb_distritos d ON d.id_distrito = v.id_distrito "
			+ "LEFT JOIN tb_detalle_venta dv ON dv.id_venta = v.id_venta ";

	/** Pedidos entre dos fechas (inclusive). Si alguna es null, no se filtra por ese lado. */
	public ArrayList<ResumenPedido> pedidos(Date desde, Date hasta) {
		StringBuilder sql = new StringBuilder(SQL_PEDIDOS).append("WHERE 1=1 ");
		if (desde != null) sql.append("AND v.fecha >= ? ");
		if (hasta != null) sql.append("AND v.fecha <= ? ");
		sql.append("GROUP BY v.id_venta, d.nom_distrito ORDER BY v.id_venta DESC");
		ArrayList<ResumenPedido> lista = new ArrayList<>();
		try (Connection con = MySQLConexion8.getConexion(); PreparedStatement pst = con.prepareStatement(sql.toString())) {
			int i = 1;
			if (desde != null) pst.setDate(i++, desde);
			if (hasta != null) pst.setDate(i++, hasta);
			try (ResultSet rs = pst.executeQuery()) {
				while (rs.next()) lista.add(pedido(rs));
			}
		} catch (Exception e) {
			System.out.println("Error en reporte de pedidos: " + e.getMessage());
		}
		return lista;
	}

	public ArrayList<ResumenPedido> ultimosPedidos(int cantidad) {
		ArrayList<ResumenPedido> lista = new ArrayList<>();
		String sql = SQL_PEDIDOS + "GROUP BY v.id_venta, d.nom_distrito ORDER BY v.id_venta DESC LIMIT ?";
		try (Connection con = MySQLConexion8.getConexion(); PreparedStatement pst = con.prepareStatement(sql)) {
			pst.setInt(1, cantidad);
			try (ResultSet rs = pst.executeQuery()) {
				while (rs.next()) lista.add(pedido(rs));
			}
		} catch (Exception e) {
			System.out.println("Error en últimos pedidos: " + e.getMessage());
		}
		return lista;
	}

	/** Un pedido con sus líneas, para la página de confirmación. */
	public ResumenPedido pedido(int idVenta) {
		String sql = SQL_PEDIDOS + "WHERE v.id_venta = ? GROUP BY v.id_venta, d.nom_distrito";
		try (Connection con = MySQLConexion8.getConexion(); PreparedStatement pst = con.prepareStatement(sql)) {
			pst.setInt(1, idVenta);
			try (ResultSet rs = pst.executeQuery()) {
				if (rs.next()) return pedido(rs);
			}
		} catch (Exception e) {
			System.out.println("Error al leer el pedido: " + e.getMessage());
		}
		return null;
	}

	/** Productos con unidades vendidas e ingresos, de más a menos vendido. */
	public ArrayList<ResumenProducto> productos() {
		String sql = "SELECT p.id_producto, c.nom_categoria, p.marca_prod, p.descripcion, p.precio, p.stock, "
				+ "COALESCE(SUM(dv.cantidad), 0) AS vendidos, COALESCE(SUM(dv.subtotal), 0) AS ingresos "
				+ "FROM tb_productos p JOIN tb_categorias c ON c.id_categoria = p.id_categoria "
				+ "LEFT JOIN tb_detalle_venta dv ON dv.id_producto = p.id_producto "
				+ "WHERE p.estado = 1 GROUP BY p.id_producto, c.nom_categoria ORDER BY vendidos DESC, p.stock ASC";
		ArrayList<ResumenProducto> lista = new ArrayList<>();
		try (Connection con = MySQLConexion8.getConexion(); PreparedStatement pst = con.prepareStatement(sql); ResultSet rs = pst.executeQuery()) {
			while (rs.next()) {
				ResumenProducto r = new ResumenProducto();
				r.setId(rs.getInt("id_producto"));
				r.setCategoria(rs.getString("nom_categoria"));
				r.setMarca(rs.getString("marca_prod"));
				r.setDescripcion(rs.getString("descripcion"));
				r.setPrecio(rs.getDouble("precio"));
				r.setStock(rs.getInt("stock"));
				r.setVendidos(rs.getInt("vendidos"));
				r.setIngresos(rs.getDouble("ingresos"));
				lista.add(r);
			}
		} catch (Exception e) {
			System.out.println("Error en reporte de productos: " + e.getMessage());
		}
		return lista;
	}

	/** Números del tablero: productos, stock bajo, pedidos, ventas, clientes. */
	public Map<String, Number> indicadores() {
		Map<String, Number> datos = new LinkedHashMap<>();
		String sql = "SELECT "
				+ "(SELECT COUNT(*) FROM tb_productos WHERE estado = 1) AS productos, "
				+ "(SELECT COUNT(*) FROM tb_productos WHERE estado = 1 AND stock < 20) AS stockBajo, "
				+ "(SELECT COUNT(*) FROM tb_venta) AS pedidos, "
				+ "(SELECT COALESCE(SUM(subtotal), 0) FROM tb_detalle_venta) AS ventas, "
				+ "(SELECT COUNT(*) FROM tb_usuarios WHERE estado = 1 AND tipoid = 2) AS clientes, "
				+ "(SELECT COUNT(*) FROM tb_distritos WHERE estado = 1) AS distritos";
		try (Connection con = MySQLConexion8.getConexion(); PreparedStatement pst = con.prepareStatement(sql); ResultSet rs = pst.executeQuery()) {
			if (rs.next()) {
				datos.put("productos", rs.getInt("productos"));
				datos.put("stockBajo", rs.getInt("stockBajo"));
				datos.put("pedidos", rs.getInt("pedidos"));
				datos.put("ventas", rs.getDouble("ventas"));
				datos.put("clientes", rs.getInt("clientes"));
				datos.put("distritos", rs.getInt("distritos"));
			}
		} catch (Exception e) {
			System.out.println("Error en indicadores: " + e.getMessage());
		}
		return datos;
	}

	/** Siguiente código libre para una tabla con id manual (productos, distritos). */
	public int siguienteId(String tabla, String columna) {
		if (!tabla.matches("tb_\\w+") || !columna.matches("\\w+")) return 1;
		try (Connection con = MySQLConexion8.getConexion();
				PreparedStatement pst = con.prepareStatement("SELECT COALESCE(MAX(" + columna + "), 0) + 1 FROM " + tabla);
				ResultSet rs = pst.executeQuery()) {
			if (rs.next()) return rs.getInt(1);
		} catch (Exception e) {
			System.out.println("Error al calcular el siguiente código: " + e.getMessage());
		}
		return 1;
	}

	private ResumenPedido pedido(ResultSet rs) throws Exception {
		ResumenPedido r = new ResumenPedido();
		r.setId(rs.getInt("id_venta"));
		r.setFecha(rs.getDate("fecha"));
		r.setCliente(rs.getString("cliente"));
		r.setCelular(rs.getString("celular"));
		r.setDireccion(rs.getString("direccion"));
		r.setObservaciones(rs.getString("observaciones"));
		r.setMetodoPago(rs.getString("metodo_pago"));
		r.setDistrito(rs.getString("nom_distrito"));
		r.setLineas(rs.getInt("lineas"));
		r.setUnidades(rs.getInt("unidades"));
		r.setTotal(rs.getDouble("total"));
		return r;
	}
}
