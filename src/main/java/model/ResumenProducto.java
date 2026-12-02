package model;

/** Una fila del reporte de productos: stock, unidades vendidas e ingresos. */
public class ResumenProducto {

	private int id;
	private String categoria;
	private String marca;
	private String descripcion;
	private double precio;
	private int stock;
	private int vendidos;
	private double ingresos;

	public int getId() { return id; }
	public void setId(int id) { this.id = id; }
	public String getCategoria() { return categoria; }
	public void setCategoria(String categoria) { this.categoria = categoria; }
	public String getMarca() { return marca; }
	public void setMarca(String marca) { this.marca = marca; }
	public String getDescripcion() { return descripcion; }
	public void setDescripcion(String descripcion) { this.descripcion = descripcion; }
	public double getPrecio() { return precio; }
	public void setPrecio(double precio) { this.precio = precio; }
	public int getStock() { return stock; }
	public void setStock(int stock) { this.stock = stock; }
	public int getVendidos() { return vendidos; }
	public void setVendidos(int vendidos) { this.vendidos = vendidos; }
	public double getIngresos() { return ingresos; }
	public void setIngresos(double ingresos) { this.ingresos = ingresos; }
}
