# 🍷 Licorería Big Bang (BB)

Tienda online de licores con delivery en Lima Norte: catálogo por categorías, carrito de compras, ventas con distrito de entrega y método de pago, y un panel de administración con mantenimientos y reportes.

Proyecto académico del curso de Desarrollo de Entornos Web en **CIBERTEC** (2023), desarrollado en equipo con flujo de ramas y pull requests (43 commits, 18 ramas). Actualizado en 2026 para que cualquiera pueda ejecutarlo con un solo comando.

![Java](https://img.shields.io/badge/Java-17-orange) ![Jakarta EE](https://img.shields.io/badge/Jakarta%20Servlet-6.0-blue) ![Tomcat](https://img.shields.io/badge/Tomcat-10.1-yellow) ![MySQL](https://img.shields.io/badge/MySQL-8-4479A1) ![Docker](https://img.shields.io/badge/Docker-ready-2496ED)

## Funcionalidades

**Cliente**
- Catálogo con 9 categorías: vino, whisky, tequila, ron, champagne, vodka, gin, pisco y otros licores
- Detalle de producto con precio y stock
- Carrito de compras
- Registro de venta con distrito de delivery y método de pago (POS o efectivo)
- Registro e inicio de sesión

**Administrador**
- Mantenimiento de productos, usuarios y distritos de delivery, con borrado lógico
- Reportes de pedidos y de productos

## Arquitectura

Patrón **MVC** de Jakarta EE:

```
src/main/
├── java/
│   ├── model/          → entidades (Producto, Venta, DetalleVenta, Carrito, Usuario, DistritoDelivery)
│   ├── interfaces/     → contratos de acceso a datos
│   ├── mantenimiento/  → DAOs con JDBC
│   ├── servlets/       → controladores + listener de sesiones
│   └── utils/          → conexión a MySQL por variables de entorno
└── webapp/             → vistas JSP, CSS, JS e imágenes
database/bd_licoreria_bb.sql → esquema, procedimiento almacenado y datos de ejemplo
```

- Una venta se guarda como **cabecera + detalle** (`tb_venta` y `tb_detalle_venta`), recuperando el ID generado con `getGeneratedKeys()`.
- Todas las consultas usan **PreparedStatement** y el login un **procedimiento almacenado**, lo que evita inyección SQL.
- Credenciales de base de datos en variables de entorno (`DB_URL`, `DB_USER`, `DB_PASSWORD`).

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

`render.yaml` la despliega en Render (plan gratuito, Docker). MySQL va aparte, por ejemplo en Aiven gratis. No hace falta cargar el script a mano: al arrancar, si la base de `DB_URL` está vacía, la app crea sola las tablas, el procedimiento y los datos de ejemplo (`utils/InicializadorBD.java`). En Render solo se completan `DB_URL`, `DB_USER` y `DB_PASSWORD`; la URL debe pedir SSL:

```
jdbc:mysql://HOST:PUERTO/defaultdb?sslMode=REQUIRED&serverTimezone=America/Lima&characterEncoding=UTF-8
```

## Mejoras de 2026

- Script SQL de la base de datos, reconstruido a partir del código (antes no estaba en el repositorio).
- Corregido `web.xml`: registraba tres servlets inexistentes, lo que impedía desplegar la aplicación.
- Corregida la búsqueda de usuarios, que leía columnas con nombres distintos a los de la tabla y hacía fallar la edición.
- Credenciales fuera del código, en variables de entorno.
- Compilación con **Maven** y ejecución con **Docker Compose**.

## Limitaciones conocidas

Proyecto de aprendizaje, con decisiones que hoy haría distinto:

- La venta guarda el distrito y el detalle, pero los datos del cliente del formulario aún no se registran (el código está comentado en `VentaServlet`).
- Las contraseñas se guardan en texto plano; en producción usaría **BCrypt**.
- Las vistas JSP mezclan HTML y Java, y no hay pruebas automatizadas.

## Equipo

- **Giomar Ramirez** — [GitHub](https://github.com/Giomaru) · [LinkedIn](https://www.linkedin.com/in/giomaru/)
- Jackeline Garay — [Jacky2601](https://github.com/Jacky2601)
- Manuel León — [MaGuLeon](https://github.com/MaGuLeon)
