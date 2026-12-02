<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %><%
	String titulo = "Sobre nosotros";
	String seccionActual = "nosotros";
%><%@ include file="/WEB-INF/jspf/cabecera.jspf" %>
<div class="contenedor">
	<div class="titulo-pagina">
		<span class="sobretitulo">Quiénes somos</span>
		<h1>Sobre Big Bang</h1>
		<p>Una licorería de barrio que se pasó a lo digital, sin perder el trato cercano.</p>
	</div>
	<div class="nosotros">
		<article class="tarjeta">
			<h2>Misión</h2>
			<p>Ofrecer una experiencia única en el mundo de las bebidas, con una amplia selección de productos de calidad y un servicio personalizado y cercano, siempre promoviendo el consumo responsable.</p>
		</article>
		<article class="tarjeta">
			<h2>Visión</h2>
			<p>Ser la licorería en línea preferida de Lima, reconocida por su innovación, la calidad de su catálogo y una experiencia de compra simple y confiable.</p>
		</article>
		<article class="tarjeta">
			<h2>Consumo responsable</h2>
			<p>Vendemos solo a mayores de 18 años y pedimos DNI en cada entrega. Disfruta con moderación: si tomas, no manejes.</p>
		</article>
	</div>
</div>
<%@ include file="/WEB-INF/jspf/pie.jspf" %>
