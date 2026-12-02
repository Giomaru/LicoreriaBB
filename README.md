# 🍷 Licorería Big Bang

**Demo en vivo:** https://licoreriabb.onrender.com · Panel: entra con el botón *Autocompletar administrador* en [Ingresar](https://licoreriabb.onrender.com/login.jsp)

> En el plan gratuito de Render el servicio se duerme tras 15 minutos sin visitas: la primera carga puede tardar unos 30–60 segundos. La demo usa PostgreSQL en Aiven.

Tienda online de licores con delivery en Lima Norte, hecha con **Java (Servlets y JSP) y MySQL**: catálogo con búsqueda, carrito, checkout que registra el pedido y descuenta stock, y un panel de administración con CRUD completos, indicadores y reportes.

![Java](https://img.shields.io/badge/Java-17-orange) ![Jakarta EE](https://img.shields.io/badge/Jakarta%20Servlet-6.0-blue) ![Tomcat](https://img.shields.io/badge/Tomcat-10.1-yellow) ![MySQL](https://img.shields.io/badge/MySQL-8-4479A1) ![Docker](https://img.shields.io/badge/Docker-ready-2496ED)

![Portada de la tienda](docs/tienda.jpg)

| Panel de administración | Mantenimiento de productos |
|---|---|
| ![Resumen del panel](docs/panel.jpg) | ![CRUD de productos](docs/productos.jpg) |

![Vista en celular: portada, catálogo y panel](docs/movil.jpg)

## Funcionalidades

**Tienda**
- Catálogo con 9 categorías, búsqueda sin importar tildes ni mayúsculas, orden por precio o nombre y aviso de stock bajo o agotado.
- Detalle del producto con selector de cantidad limitado al stock y subtotal en vivo.
- Carrito en sesión: cambiar cantidades, quitar productos y contador en la cabecera.
- **Checkout real:** datos del cliente, distrito de delivery o retiro en tienda, pago con POS o efectivo. El pedido se guarda en una transacción y el stock se descuenta.
- Confirmación con número de pedido, registro e inicio de sesión, y aviso de mayoría de edad.

**Panel de administración** (solo para usuarios administradores)
- **Resumen:** ventas totales, pedidos, productos activos, stock bajo, últimos pedidos y productos por reponer.
- **CRUD de productos, usuarios y distritos de delivery:** registrar, editar desde cada fila, eliminar con confirmación (borrado lógico) y buscador en la tabla.
- **Reporte de pedidos** filtrado por fechas, con totales y ticket promedio.
- **Ventas por producto:** unidades vendidas, ingresos, stock y valor del inventario.
- Los reportes se imprimen o se descargan en CSV (se abre en Excel).

**Diseño**
- Hecho a mano, sin frameworks de CSS: un solo `css/app.css` con variables de diseño, pensado primero para celular.
- En celular, las tablas del panel se convierten en tarjetas y el menú lateral se despliega.

## Arquitectura

Patrón **MVC** de Jakarta EE:

```
src/main/
├── java/
│   ├── model/          → entidades (Producto, Venta, Carrito, Usuario…) y filas de reportes
│   ├── interfaces/     → contratos de acceso a datos
│   ├── mantenimiento/  → DAOs con JDBC: CRUD, pedido transaccional y reportes
│   ├── servlets/       → controladores + filtros (acceso al panel y UTF-8)
│   └── utils/          → conexión por variables de entorno e inicialización de la base
└── webapp/
    ├── WEB-INF/jspf/   → cabecera, pie, marco del panel y tarjeta de producto, compartidos
    ├── *.jsp           → vistas
    ├── css/app.css     → sistema de diseño
    └── js/app.js       → interacciones, sin dependencias
database/bd_licoreria_bb.sql           → esquema y datos de ejemplo (MySQL)
database/bd_licoreria_bb_postgres.sql  → el mismo esquema para PostgreSQL
```

### Decisiones técnicas

- **Pedido en una sola transacción** (`GestionPedido`): inserta la venta y su detalle, y descuenta el stock con `UPDATE … WHERE stock >= ?`. Si un producto se quedó sin stock mientras el cliente compraba, se hace *rollback* y no queda nada a medias.
- **Post/Redirect/Get** en el checkout y el login: recargar la página no duplica el pedido ni reenvía la contraseña.
- **Panel protegido por un filtro** (`FiltroAdmin`): las páginas y los servlets de administración exigen una sesión de tipo administrador, y no se guardan en la caché del navegador.
- **Sin inyección SQL ni XSS:** todas las consultas usan `PreparedStatement` (también el login) y todo texto que viene de la base se escapa antes de pintarlo.
- **Vistas sin duplicación:** la cabecera, el pie y el marco del panel son fragmentos `.jspf` incluidos en cada página. Antes estaban copiados en las 17 páginas.
- **Errores controlados:** páginas propias para 404 y 500; nunca aparece la pantalla técnica de Tomcat.
- **Funciona con MySQL o PostgreSQL:** SQL portable (columnas explícitas, `GROUP BY` completo, sin procedimientos almacenados). En local usa MySQL con Docker; la demo publicada usa PostgreSQL. La app detecta qué base tiene.
- **Se instala sola:** si la base está vacía, crea el esquema y los datos con el script que corresponde (`InicializadorBD`).

## Ejecutar

**Con Docker (recomendado):**

```bash
docker compose up --build
```

Abre http://localhost:8080. Docker levanta MySQL con el esquema y datos de ejemplo, compila con Maven y despliega en Tomcat.

| Usuario | Clave | Rol |
|---|---|---|
| `admin@licoreriabb.pe` | `admin123` | Administrador |
| `cliente@licoreriabb.pe` | `cliente1` | Cliente |

**Sin Docker:** importa `database/bd_licoreria_bb.sql` en MySQL 8, define `DB_PASSWORD` con tu clave de MySQL y ejecuta el proyecto en Tomcat 10.1 desde Eclipse (*Import → Existing Projects*) o compílalo con `mvn package`.

### Publicarla

`render.yaml` la despliega en Render (plan gratuito, Docker). La base va aparte: PostgreSQL gratis de Aiven (también sirve un MySQL). Al arrancar, si la base de `DB_URL` está vacía, la app crea las tablas y los datos de ejemplo. En Render solo se completan `DB_URL`, `DB_USER` y `DB_PASSWORD`; la URL debe pedir SSL:

```
jdbc:postgresql://HOST:PUERTO/defaultdb?sslmode=require
```

## Historia del proyecto

Nació en 2023 como proyecto del curso de Desarrollo de Entornos Web en **CIBERTEC**, hecho en equipo con ramas y pull requests, para practicar los CRUD con Servlets, JSP y JDBC. En 2026 lo retomé para llevarlo a nivel profesional:

- Rediseño completo, adaptado a celular y PC.
- Checkout que de verdad registra el pedido (antes solo mostraba "pedido realizado") y reportes con datos reales (antes salían vacíos).
- Panel protegido (antes se entraba escribiendo la URL), editar y eliminar desde cada fila, y buscador en las tablas.
- Errores corregidos: la búsqueda de productos devolvía el código 0, `web.xml` registraba servlets inexistentes y los formularios rompían las tildes.
- Script SQL reconstruido, credenciales en variables de entorno, compilación con Maven y ejecución con Docker.

## Limitaciones conocidas

- Las contraseñas se guardan en texto plano; en producción usaría **BCrypt**.
- Las vistas usan *scriptlets* de JSP; hoy usaría JSTL o un motor de plantillas, y separaría una API REST.
- No hay pruebas automatizadas: los flujos se verificaron a mano contra la base (CRUD, checkout, stock y permisos).
- El pago es contra entrega (POS o efectivo): no hay pasarela de pago en línea.

## Equipo

- **Giomar Ramirez** — [GitHub](https://github.com/Giomaru) · [LinkedIn](https://www.linkedin.com/in/giomaru/)
- Jackeline Garay — [Jacky2601](https://github.com/Jacky2601)
- Manuel León — [MaGuLeon](https://github.com/MaGuLeon)

Las fotos de categorías y de portada fueron generadas con IA. Las fotos de productos son referenciales y se usan solo con fines educativos.
