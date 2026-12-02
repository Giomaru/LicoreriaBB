-- Base de datos de Licorería BB
-- Reconstruida a partir de las consultas del código (Gestion*.java).

CREATE DATABASE IF NOT EXISTS BD_LICORERIA_BB CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE BD_LICORERIA_BB;

CREATE TABLE tb_categorias (
  id_categoria  INT PRIMARY KEY AUTO_INCREMENT,
  nom_categoria VARCHAR(50) NOT NULL
);

CREATE TABLE tb_productos (
  id_producto   INT PRIMARY KEY AUTO_INCREMENT,
  id_categoria  INT          NOT NULL,
  marca_prod    VARCHAR(80)  NOT NULL,
  descripcion   VARCHAR(255) NOT NULL,
  precio        DECIMAL(8,2) NOT NULL CHECK (precio > 0),
  stock         INT          NOT NULL DEFAULT 0 CHECK (stock >= 0),
  estado        INT          NOT NULL DEFAULT 1,  -- 1 = activo, 2 = eliminado (borrado lógico)
  FOREIGN KEY (id_categoria) REFERENCES tb_categorias (id_categoria)
);

CREATE TABLE tb_usuarios (
  id_usuario   INT PRIMARY KEY AUTO_INCREMENT,
  nombre       VARCHAR(50)  NOT NULL,
  ape_paterno  VARCHAR(50)  NOT NULL,
  ape_materno  VARCHAR(50)  NOT NULL,
  usuario      VARCHAR(30)  NOT NULL UNIQUE,
  clave        VARCHAR(100) NOT NULL,
  tipoid       INT NOT NULL DEFAULT 2,  -- 1 = administrador, 2 = cliente
  estado       INT NOT NULL DEFAULT 1
);

CREATE TABLE tb_distritos (
  id_distrito  INT PRIMARY KEY AUTO_INCREMENT,
  nom_distrito VARCHAR(60) NOT NULL,
  estado       INT NOT NULL DEFAULT 1
);

CREATE TABLE tb_venta (
  id_venta       INT PRIMARY KEY AUTO_INCREMENT,
  fecha          DATE NULL,
  nombre         VARCHAR(50)  NULL,
  apellido       VARCHAR(50)  NULL,
  celular        VARCHAR(15)  NULL,
  dni            VARCHAR(8)   NULL,
  direccion      VARCHAR(200) NULL,
  observaciones  VARCHAR(255) NULL,
  id_distrito    INT NOT NULL,
  metodo_pago    VARCHAR(20)  NULL,  -- POS / EFECTIVO
  FOREIGN KEY (id_distrito) REFERENCES tb_distritos (id_distrito)
);

CREATE TABLE tb_detalle_venta (
  id_detalleVenta INT PRIMARY KEY AUTO_INCREMENT,
  id_venta        INT NOT NULL,
  id_producto     INT NOT NULL,
  cantidad        INT NOT NULL CHECK (cantidad > 0),
  subtotal        DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (id_venta)    REFERENCES tb_venta (id_venta),
  FOREIGN KEY (id_producto) REFERENCES tb_productos (id_producto)
);

DELIMITER $$
CREATE PROCEDURE usp_validaAcceso (IN p_usuario VARCHAR(30), IN p_clave VARCHAR(100))
BEGIN
  SELECT * FROM tb_usuarios WHERE usuario = p_usuario AND clave = p_clave AND estado = 1;
END $$
DELIMITER ;

-- Datos de ejemplo -----------------------------------------------------------

INSERT INTO tb_categorias (nom_categoria) VALUES
 ('Vino'), ('Whisky'), ('Tequila'), ('Ron'), ('Champagne'), ('Vodka'), ('Gin'), ('Pisco'), ('Otros licores');

INSERT INTO tb_productos (id_categoria, marca_prod, descripcion, precio, stock) VALUES
 (1, 'Tabernero Gran Tinto', 'Vino tinto semiseco peruano 750 ml', 24.90, 40),
 (1, 'Casillero del Diablo Cabernet', 'Vino tinto chileno 750 ml', 45.90, 25),
 (2, 'Johnnie Walker Red Label', 'Whisky escocés 750 ml', 69.90, 30),
 (2, 'Jack Daniel''s Old No. 7', 'Whiskey de Tennessee 750 ml', 119.90, 15),
 (3, 'José Cuervo Especial', 'Tequila reposado 750 ml', 79.90, 20),
 (4, 'Cartavio Black', 'Ron peruano añejo 750 ml', 39.90, 35),
 (4, 'Flor de Caña 7 años', 'Ron nicaragüense 750 ml', 89.90, 12),
 (5, 'Moët & Chandon Brut', 'Champagne francés 750 ml', 289.90, 6),
 (6, 'Absolut', 'Vodka sueco 750 ml', 64.90, 22),
 (7, 'Beefeater London Dry', 'Gin inglés 700 ml', 99.90, 10),
 (8, 'Pisco Portón Mosto Verde', 'Pisco peruano quebranta 750 ml', 109.90, 18),
 (8, 'Pisco Tabernero Italia', 'Pisco peruano aromático 700 ml', 34.90, 30),
 (9, 'Baileys Original', 'Crema de whisky irlandesa 750 ml', 74.90, 14);

INSERT INTO tb_distritos (nom_distrito) VALUES
 ('Los Olivos'), ('San Martín de Porres'), ('Comas'), ('Independencia'), ('Puente Piedra'), ('Carabayllo');

-- Usuarios de demostración (solo para pruebas locales)
INSERT INTO tb_usuarios (nombre, ape_paterno, ape_materno, usuario, clave, tipoid) VALUES
 ('Admin', 'Demo', 'Demo', 'admin@licoreriabb.pe', 'admin123', 1),
 ('Cliente', 'Demo', 'Demo', 'cliente@licoreriabb.pe', 'cliente1', 2);
