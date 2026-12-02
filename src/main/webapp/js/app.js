// Licorería Big Bang — interacciones de la tienda y del panel. Sin dependencias.
(function () {
  'use strict';
  const $ = (sel, raiz = document) => raiz.querySelector(sel);
  const $$ = (sel, raiz = document) => Array.from(raiz.querySelectorAll(sel));
  const soles = (n) => 'S/ ' + n.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });

  // ---------- Aviso de mayoría de edad (una vez por navegador) ----------
  const edad = $('#aviso-edad');
  if (edad) {
    let aceptado = false;
    try { aceptado = localStorage.getItem('bb-mayor-de-edad') === 'si'; } catch (e) { /* modo privado */ }
    if (!aceptado) {
      edad.hidden = false;
      $('[data-edad="si"]', edad).focus();
      $('[data-edad="si"]', edad).addEventListener('click', () => {
        try { localStorage.setItem('bb-mayor-de-edad', 'si'); } catch (e) { /* sin almacenamiento */ }
        edad.hidden = true;
      });
    }
  }

  // ---------- Toast: se va solo ----------
  $$('.toast').forEach((t) => setTimeout(() => t.remove(), 3500));

  // ---------- Menú de cuenta: se cierra al hacer clic fuera ----------
  document.addEventListener('click', (e) => {
    $$('details.menu-cuenta[open]').forEach((d) => { if (!d.contains(e.target)) d.open = false; });
  });

  // ---------- Panel: menú lateral en celular ----------
  const panel = $('#panel');
  if (panel) {
    const abrir = $('[data-abrir-menu]');
    const cerrar = () => { panel.classList.remove('menu-abierto'); abrir && abrir.setAttribute('aria-expanded', 'false'); };
    abrir && abrir.addEventListener('click', () => { panel.classList.add('menu-abierto'); abrir.setAttribute('aria-expanded', 'true'); });
    $$('[data-cerrar-menu]').forEach((el) => el.addEventListener('click', cerrar));
    document.addEventListener('keydown', (e) => { if (e.key === 'Escape') cerrar(); });
  }

  // ---------- Selector de cantidad (− / +) ----------
  $$('[data-cantidad]').forEach((caja) => {
    const input = $('input', caja);
    const min = Number(input.min || 1);
    const max = Number(input.max || 999);
    const cambiar = (valor) => {
      const v = Math.min(max, Math.max(min, Math.round(Number(valor) || min)));
      input.value = v;
      input.dispatchEvent(new Event('change', { bubbles: true }));
    };
    $('[data-menos]', caja).addEventListener('click', () => cambiar(Number(input.value) - 1));
    $('[data-mas]', caja).addEventListener('click', () => cambiar(Number(input.value) + 1));
    input.addEventListener('blur', () => cambiar(input.value));
  });

  // Subtotal en vivo en el detalle del producto
  const subtotal = $('[data-subtotal]');
  if (subtotal) {
    const precio = Number(subtotal.dataset.precio);
    const input = $('input[name="cantidad"]');
    const pintar = () => { subtotal.textContent = soles(precio * (Number(input.value) || 0)); };
    input.addEventListener('input', pintar);
    input.addEventListener('change', pintar);
    pintar();
  }

  // En el carrito, cambiar la cantidad guarda solo (con una pequeña espera)
  $$('form[data-autoenviar]').forEach((form) => {
    let espera;
    form.addEventListener('change', () => { clearTimeout(espera); espera = setTimeout(() => form.submit(), 450); });
  });

  // ---------- Confirmar antes de acciones destructivas ----------
  document.addEventListener('submit', (e) => {
    const boton = e.submitter;
    const mensaje = (boton && boton.dataset.confirmar) || e.target.dataset.confirmar;
    if (mensaje && !window.confirm(mensaje)) e.preventDefault();
  });

  // ---------- Buscador dentro de una tabla del panel ----------
  $$('[data-filtrar]').forEach((input) => {
    const tabla = document.getElementById(input.dataset.filtrar);
    const contador = $('[data-contador="' + input.dataset.filtrar + '"]');
    const filas = $$('tbody tr', tabla).filter((tr) => !tr.classList.contains('vacia'));
    const actualizar = () => {
      const texto = input.value.trim().toLowerCase().normalize('NFD').replace(/\p{M}/gu, '');
      let visibles = 0;
      filas.forEach((tr) => {
        const coincide = !texto || tr.textContent.toLowerCase().normalize('NFD').replace(/\p{M}/gu, '').includes(texto);
        tr.hidden = !coincide;
        if (coincide) visibles++;
      });
      if (contador) contador.textContent = visibles + (visibles === 1 ? ' registro' : ' registros');
    };
    input.addEventListener('input', actualizar);
    actualizar();
  });

  // ---------- Ordenar productos del catálogo ----------
  const orden = $('[data-ordenar]');
  if (orden) {
    const lista = document.getElementById(orden.dataset.ordenar);
    const original = $$('.producto', lista);
    orden.addEventListener('change', () => {
      const items = original.slice();
      const precio = (el) => Number(el.dataset.precio);
      const nombre = (el) => el.dataset.nombre;
      if (orden.value === 'precio-asc') items.sort((a, b) => precio(a) - precio(b));
      if (orden.value === 'precio-desc') items.sort((a, b) => precio(b) - precio(a));
      if (orden.value === 'nombre') items.sort((a, b) => nombre(a).localeCompare(nombre(b), 'es'));
      items.forEach((el) => lista.appendChild(el));
    });
  }

  // ---------- Checkout: la dirección solo es obligatoria con delivery ----------
  const direccion = $('#direccion');
  if (direccion) {
    const actualizar = () => {
      const delivery = ($('input[name="metodoEntrega"]:checked') || {}).value !== 'RETIRO';
      direccion.required = delivery;
      $('#bloque-direccion').hidden = !delivery;
    };
    $$('input[name="metodoEntrega"]').forEach((r) => r.addEventListener('change', actualizar));
    actualizar();
  }

  // ---------- Autocompletar para probar la demo ----------
  const llenar = (input, valor) => {
    if (!input) return;
    input.value = valor;
    input.classList.toggle('autocompletado', false);
    void input.offsetWidth; // reinicia la animación
    input.classList.toggle('autocompletado', true);
    input.dispatchEvent(new Event('input', { bubbles: true }));
  };

  // Ingresar: llena correo y contraseña de una cuenta de prueba; el usuario pulsa "Ingresar".
  $$('[data-autocompletar-login]').forEach((boton) => boton.addEventListener('click', () => {
    llenar($('#inputUsuario'), boton.dataset.usuario);
    llenar($('#inputPassword'), boton.dataset.clave);
    $('.acceso-caja button[type="submit"]').focus();
  }));

  // Datos de envío: un cliente ficticio para probar un pedido en segundos.
  const demoPedido = $('[data-autocompletar-pedido]');
  if (demoPedido) {
    demoPedido.addEventListener('click', () => {
      const form = demoPedido.closest('form');
      if (!$('#nombre').value) llenar($('#nombre'), 'Cliente');
      if (!$('#apellido').value) llenar($('#apellido'), 'De Prueba');
      llenar($('#celular'), '900000000');
      llenar($('#dni'), '00000000');
      const delivery = $('input[name="metodoEntrega"][value="DELIVERY"]', form);
      if (delivery) { delivery.checked = true; delivery.dispatchEvent(new Event('change', { bubbles: true })); }
      const distrito = $('#distrito');
      if (distrito && !distrito.value && distrito.options.length > 1) distrito.selectedIndex = 1;
      llenar($('#direccion'), 'Av. Demo 123, a una cuadra del parque');
      llenar($('#observaciones'), 'Pedido de prueba');
      $('button[type="submit"]', form).focus();
    });
  }

  // ---------- Botón flotante para volver arriba ----------
  // Aparece al bajar más de 400 px y se oculta al volver arriba.
  const subir = $('[data-subir]');
  if (subir) {
    let pendiente = false;
    const revisar = () => { subir.classList.toggle('visible', window.scrollY > 400); pendiente = false; };
    window.addEventListener('scroll', () => { if (!pendiente) { pendiente = true; requestAnimationFrame(revisar); } }, { passive: true });
    revisar();
    subir.addEventListener('click', () => {
      const suave = !window.matchMedia('(prefers-reduced-motion: reduce)').matches;
      window.scrollTo({ top: 0, behavior: suave ? 'smooth' : 'auto' });
    });
  }

  // WhatsApp sin número configurado: se avisa que es un canal de demostración.
  const whatsappDemo = $('[data-whatsapp-demo]');
  if (whatsappDemo) {
    whatsappDemo.addEventListener('click', () => {
      $$('.toast').forEach((t) => t.parentNode.removeChild(t));
      const toast = document.createElement('div');
      toast.className = 'toast';
      toast.setAttribute('role', 'status');
      toast.textContent = 'Canal de demostración: aquí se abriría el WhatsApp de la tienda.';
      document.body.appendChild(toast);
      setTimeout(() => { if (toast.parentNode) toast.parentNode.removeChild(toast); }, 3500);
    });
  }

  // ---------- Imprimir reportes ----------
  $$('[data-imprimir]').forEach((b) => b.addEventListener('click', () => window.print()));

  // ---------- Descargar una tabla como CSV (se abre bien en Excel) ----------
  $$('[data-csv]').forEach((boton) => boton.addEventListener('click', () => {
    const tabla = document.getElementById(boton.dataset.csv);
    const celda = (td) => '"' + td.innerText.replace(/\s+/g, ' ').trim().replace(/"/g, '""') + '"';
    const filas = $$('thead tr, tbody tr:not([hidden]):not(.vacia), tfoot tr', tabla)
      .map((tr) => $$('th, td', tr).map(celda).join(';'));
    const blob = new Blob(['﻿' + filas.join('\r\n')], { type: 'text/csv;charset=utf-8' });
    const enlace = document.createElement('a');
    enlace.href = URL.createObjectURL(blob);
    enlace.download = boton.dataset.archivo || 'reporte.csv';
    enlace.click();
    URL.revokeObjectURL(enlace.href);
  }));
})();
