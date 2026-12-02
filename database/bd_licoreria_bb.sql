-- Base de datos de Licorería BB
-- Reconstruida a partir de las consultas del código (Gestion*.java).

SET NAMES utf8mb4;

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

-- El ID de cada producto coincide con su foto en webapp/productos (PRO<id>.jpg);
-- los productos con ID mayor a 105 usan la silueta genérica PRO0.jpg.
INSERT INTO tb_productos (id_producto, id_categoria, marca_prod, descripcion, precio, stock) VALUES
 (1, 1, 'Vino Tinto Reserva', 'Vino tinto reserva 750 ml', 39.90, 30),
 (10, 1, 'Vino Tinto Premium 90 pts', 'Vino tinto premiado con 90 puntos 750 ml', 69.90, 15),
 (46, 2, 'Johnnie Walker Blue Label', 'Whisky escocés ultra premium 750 ml', 899.90, 4),
 (47, 2, 'Johnnie Walker 18 años', 'Whisky escocés 18 años 750 ml', 329.90, 8),
 (48, 2, 'Johnnie Walker Double Black', 'Whisky escocés ahumado 750 ml', 159.90, 12),
 (50, 2, 'Chivas Regal 12 años', 'Whisky escocés 12 años 750 ml', 139.90, 20),
 (52, 2, 'Gentleman Jack', 'Whiskey de Tennessee doble filtrado 750 ml', 169.90, 10),
 (56, 2, 'Jack Daniels Honey', 'Licor de whiskey con miel 750 ml', 109.90, 18),
 (57, 2, 'Ballantines Finest', 'Whisky escocés 750 ml', 59.90, 35),
 (59, 2, 'Royal Salute 21 años', 'Whisky escocés 21 años 700 ml', 749.90, 3),
 (63, 3, 'Patrón Silver', 'Tequila 100% agave 750 ml', 189.90, 10),
 (64, 3, 'El Jimador Reposado', 'Tequila reposado 750 ml', 79.90, 20),
 (65, 3, 'José Cuervo Especial Silver', 'Tequila plata 750 ml', 69.90, 25),
 (66, 3, 'José Cuervo Especial Reposado', 'Tequila reposado 750 ml', 69.90, 25),
 (67, 3, '1800 Blanco', 'Tequila 100% agave 750 ml', 129.90, 12),
 (29, 4, 'Ron Abuelo Añejo', 'Ron panameño añejo 750 ml', 59.90, 20),
 (31, 4, 'Barceló Imperial', 'Ron dominicano premium 700 ml', 119.90, 12),
 (34, 4, 'Havana Club 7 años', 'Ron cubano 7 años 700 ml', 89.90, 18),
 (38, 4, 'Zacapa Royal', 'Ron guatemalteco edición especial 750 ml', 999.90, 2),
 (40, 4, 'Zacapa XO', 'Ron guatemalteco solera 25 años 750 ml', 449.90, 5),
 (43, 4, 'Flor de Caña 12 años', 'Ron nicaragüense 12 años 750 ml', 139.90, 10),
 (73, 5, 'Moët & Chandon Brut Impérial', 'Champagne francés 750 ml', 289.90, 10),
 (74, 5, 'Moët & Chandon Rosé Impérial', 'Champagne rosé francés 750 ml', 339.90, 6),
 (75, 5, 'Dom Pérignon Vintage', 'Champagne francés de añada 750 ml', 1199.90, 2),
 (76, 5, 'Veuve Clicquot La Grande Dame', 'Champagne francés premium 750 ml', 899.90, 3),
 (11, 6, 'Absolut Vodka 1 L', 'Vodka sueco 1 litro', 74.90, 30),
 (12, 6, 'Absolut Apeach', 'Vodka sueco sabor durazno 750 ml', 64.90, 15),
 (13, 6, 'Smirnoff Red', 'Vodka triple destilado 750 ml', 39.90, 40),
 (14, 6, 'Skyy Vodka', 'Vodka americano 750 ml', 49.90, 25),
 (23, 6, 'Belvedere', 'Vodka polaco premium 700 ml', 149.90, 8),
 (24, 6, 'Cîroc', 'Vodka francés de uva 750 ml', 159.90, 8),
 (83, 7, 'Beefeater Pink', 'Gin con fresa 700 ml', 89.90, 14),
 (85, 7, 'Beefeater London Dry', 'Gin inglés 700 ml', 89.90, 20),
 (86, 7, 'Bombay Sapphire', 'Gin inglés 750 ml', 109.90, 16),
 (87, 7, 'Hendricks', 'Gin escocés con pepino y rosa 700 ml', 169.90, 8),
 (88, 7, 'Tanqueray London Dry', 'Gin inglés 700 ml', 99.90, 15),
 (89, 7, 'Tanqueray Flor de Sevilla', 'Gin con naranja de Sevilla 700 ml', 109.90, 12),
 (106, 8, 'Pisco Portón Mosto Verde', 'Pisco peruano quebranta 750 ml', 109.90, 18),
 (107, 8, 'Pisco Tabernero Italia', 'Pisco peruano aromático 700 ml', 34.90, 30),
 (3, 9, 'Vermut Avelino Rojo', 'Vermut rojo 750 ml', 49.90, 15),
 (28, 9, 'Malibu', 'Licor de coco con ron 750 ml', 54.90, 20);

INSERT INTO tb_distritos (nom_distrito) VALUES
 ('Los Olivos'), ('San Martín de Porres'), ('Comas'), ('Independencia'), ('Puente Piedra'), ('Carabayllo');

-- Usuarios de demostración (solo para pruebas locales)
INSERT INTO tb_usuarios (nombre, ape_paterno, ape_materno, usuario, clave, tipoid) VALUES
 ('Admin', 'Demo', 'Demo', 'admin@licoreriabb.pe', 'admin123', 1),
 ('Cliente', 'Demo', 'Demo', 'cliente@licoreriabb.pe', 'cliente1', 2);
