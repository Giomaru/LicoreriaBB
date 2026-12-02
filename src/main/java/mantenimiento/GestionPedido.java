package mantenimiento;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.List;

import model.Carrito;
import model.Venta;
import utils.MySQLConexion8;

/**
 * Registra un pedido completo en una sola transacción: la venta, cada línea
 * del detalle y el descuento de stock. Si un producto ya no tiene stock
 * suficiente, o falla cualquier paso, no se guarda nada.
 */
public class GestionPedido {

	/** El stock cambió mientras el cliente compraba. */
	public static class SinStock extends Exception {
		private static final long serialVersionUID = 1L;
		public SinStock(String producto) {
			super("Ya no hay stock suficiente de " + producto + ". Ajusta la cantidad en tu carrito.");
		}
	}

	/** @return el número de pedido (id_venta). */
	public int registrar(Venta venta, List<Carrito> carrito) throws Exception {
		Connection con = MySQLConexion8.getConexion();
		if (con == null) throw new Exception("No hay conexión con la base de datos.");
		try {
			con.setAutoCommit(false);

			int idVenta;
			String sqlVenta = "INSERT INTO tb_venta (fecha, nombre, apellido, celular, dni, direccion, observaciones, id_distrito, metodo_pago) VALUES (?,?,?,?,?,?,?,?,?)";
			try (PreparedStatement pst = con.prepareStatement(sqlVenta, Statement.RETURN_GENERATED_KEYS)) {
				pst.setDate(1, venta.getFecha());
				pst.setString(2, venta.getNombre());
				pst.setString(3, venta.getApellido());
				pst.setString(4, venta.getCelular());
				pst.setString(5, venta.getDni());
				pst.setString(6, venta.getDireccion());
				pst.setString(7, venta.getObservaciones());
				pst.setInt(8, venta.getIdDistrito());
				pst.setString(9, venta.getMetodo_pago());
				pst.executeUpdate();
				try (ResultSet rs = pst.getGeneratedKeys()) {
					rs.next();
					idVenta = rs.getInt(1);
				}
			}

			String sqlStock = "UPDATE tb_productos SET stock = stock - ? WHERE id_producto = ? AND estado = 1 AND stock >= ?";
			String sqlDetalle = "INSERT INTO tb_detalle_venta (id_venta, id_producto, cantidad, subtotal) VALUES (?,?,?,?)";
			try (PreparedStatement stock = con.prepareStatement(sqlStock);
					PreparedStatement detalle = con.prepareStatement(sqlDetalle)) {
				for (Carrito item : carrito) {
					int id = item.getProducto().getId_producto();
					int cantidad = item.getCantidad();
					stock.setInt(1, cantidad);
					stock.setInt(2, id);
					stock.setInt(3, cantidad);
					if (stock.executeUpdate() == 0) throw new SinStock(item.getProducto().getMarca_prod());

					detalle.setInt(1, idVenta);
					detalle.setInt(2, id);
					detalle.setInt(3, cantidad);
					detalle.setDouble(4, Math.round(item.getProducto().getPrecio() * cantidad * 100) / 100.0);
					detalle.executeUpdate();
				}
			}

			con.commit();
			return idVenta;
		} catch (Exception e) {
			con.rollback();
			throw e;
		} finally {
			con.setAutoCommit(true);
			MySQLConexion8.closeConexion(con);
		}
	}
}
