package model;

import java.sql.Date;

/** Una fila del reporte de pedidos: la venta con su total. */
public class ResumenPedido {

	private int id;
	private Date fecha;
	private String cliente;
	private String celular;
	private String direccion;
	private String observaciones;
	private String metodoPago;
	private String distrito;
	private int lineas;
	private int unidades;
	private double total;

	public int getId() { return id; }
	public void setId(int id) { this.id = id; }
	public Date getFecha() { return fecha; }
	public void setFecha(Date fecha) { this.fecha = fecha; }
	public String getCliente() { return cliente; }
	public void setCliente(String cliente) { this.cliente = cliente; }
	public String getCelular() { return celular; }
	public void setCelular(String celular) { this.celular = celular; }
	public String getDireccion() { return direccion; }
	public void setDireccion(String direccion) { this.direccion = direccion; }
	public String getObservaciones() { return observaciones; }
	public void setObservaciones(String observaciones) { this.observaciones = observaciones; }
	public String getMetodoPago() { return metodoPago; }
	public void setMetodoPago(String metodoPago) { this.metodoPago = metodoPago; }
	public String getDistrito() { return distrito; }
	public void setDistrito(String distrito) { this.distrito = distrito; }
	public int getLineas() { return lineas; }
	public void setLineas(int lineas) { this.lineas = lineas; }
	public int getUnidades() { return unidades; }
	public void setUnidades(int unidades) { this.unidades = unidades; }
	public double getTotal() { return total; }
	public void setTotal(double total) { this.total = total; }
}
