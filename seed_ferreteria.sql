-- ============================================================
--  SoftPOS · Datos de ejemplo tipo FERRETERÍA
--  Base de datos: OffPOS   (company_id=1, user_id=1, outlet_id=1)
--  Idempotente: borra los datos de ejemplo previos antes de insertar.
-- ============================================================
SET @company := 1;
SET @user := 1;
SET @outlet := 1;
SET @now := NOW();

-- ---- Limpieza de datos de ejemplo previos (idempotente) ----
DELETE os FROM tbl_set_opening_stocks os
  JOIN tbl_items i ON i.id = os.item_id
  WHERE i.code REGEXP '^10[0-8][0-9][0-9]$' AND i.company_id = @company;
DELETE FROM tbl_items WHERE code REGEXP '^10[0-8][0-9][0-9]$' AND company_id = @company;
DELETE FROM tbl_item_categories WHERE company_id = @company AND name IN
  ('Herramientas Manuales','Herramientas Eléctricas','Plomería','Electricidad',
   'Pinturas y Acabados','Tornillería y Fijaciones','Materiales de Construcción',
   'Seguridad Industrial','Adhesivos y Selladores');
DELETE FROM tbl_units WHERE company_id = @company AND unit_name IN
  ('Pieza','Caja','Metro','Kilogramo','Litro','Galón','Bolsa','Rollo','Juego','Par');
DELETE FROM tbl_brands WHERE company_id = @company AND name IN
  ('Truper','Stanley','DeWalt','Bosch','Makita','Pretul','Comex','Sika','Foset','Genérico');
DELETE FROM tbl_counters WHERE company_id = @company AND name = 'Caja 1';

-- ---- (opcional) Ambientar el negocio como ferretería ----
UPDATE tbl_companies SET business_name = 'Ferretería SoftPOS' WHERE id = @company;
UPDATE tbl_outlets   SET outlet_name   = 'Ferretería SoftPOS - Central' WHERE id = @outlet;

-- ============================================================
-- 1) CATEGORÍAS
-- ============================================================
INSERT INTO tbl_item_categories (name, description, added_date, user_id, company_id, del_status) VALUES
 ('Herramientas Manuales',    'Martillos, llaves, desarmadores, etc.', @now, @user, @company, 'Live'),
 ('Herramientas Eléctricas',  'Taladros, esmeriladoras, lijadoras',    @now, @user, @company, 'Live'),
 ('Plomería',                 'Tubería, conexiones y accesorios PVC',  @now, @user, @company, 'Live'),
 ('Electricidad',             'Cables, interruptores, iluminación',    @now, @user, @company, 'Live'),
 ('Pinturas y Acabados',      'Pinturas, brochas, solventes',          @now, @user, @company, 'Live'),
 ('Tornillería y Fijaciones', 'Tornillos, clavos, taquetes',           @now, @user, @company, 'Live'),
 ('Materiales de Construcción','Cemento, selladores, agregados',       @now, @user, @company, 'Live'),
 ('Seguridad Industrial',     'EPP: guantes, lentes, cascos',          @now, @user, @company, 'Live'),
 ('Adhesivos y Selladores',   'Pegamentos, epóxicos, siliconas',       @now, @user, @company, 'Live');

-- ============================================================
-- 2) UNIDADES
-- ============================================================
INSERT INTO tbl_units (unit_name, description, added_date, user_id, company_id, del_status) VALUES
 ('Pieza',      'Pza', @now, @user, @company, 'Live'),
 ('Caja',       'Cja', @now, @user, @company, 'Live'),
 ('Metro',      'm',   @now, @user, @company, 'Live'),
 ('Kilogramo',  'Kg',  @now, @user, @company, 'Live'),
 ('Litro',      'L',   @now, @user, @company, 'Live'),
 ('Galón',      'Gal', @now, @user, @company, 'Live'),
 ('Bolsa',      'Bls', @now, @user, @company, 'Live'),
 ('Rollo',      'Rll', @now, @user, @company, 'Live'),
 ('Juego',      'Jgo', @now, @user, @company, 'Live'),
 ('Par',        'Par', @now, @user, @company, 'Live');

-- ============================================================
-- 3) MARCAS
-- ============================================================
INSERT INTO tbl_brands (name, description, added_date, user_id, company_id, del_status) VALUES
 ('Truper',   'Herramientas Truper',   @now, @user, @company, 'Live'),
 ('Stanley',  'Stanley Tools',         @now, @user, @company, 'Live'),
 ('DeWalt',   'DeWalt Power Tools',    @now, @user, @company, 'Live'),
 ('Bosch',    'Bosch',                 @now, @user, @company, 'Live'),
 ('Makita',   'Makita',                @now, @user, @company, 'Live'),
 ('Pretul',   'Pretul',                @now, @user, @company, 'Live'),
 ('Comex',    'Pinturas Comex',        @now, @user, @company, 'Live'),
 ('Sika',     'Sika',                  @now, @user, @company, 'Live'),
 ('Foset',    'Foset',                 @now, @user, @company, 'Live'),
 ('Genérico', 'Marca genérica',        @now, @user, @company, 'Live');

-- ============================================================
-- 4) CAJA / COUNTER (necesaria para "Abrir Registro")
-- ============================================================
INSERT INTO tbl_counters (name, outlet_id, printer_id, description, added_date, user_id, company_id, del_status)
VALUES ('Caja 1', @outlet, NULL, 'Caja principal', @now, @user, @company, 'Live');

-- ============================================================
-- 5) PRODUCTOS + STOCK INICIAL
--    Se usa una tabla temporal para mantener el mapeo legible.
-- ============================================================
CREATE TEMPORARY TABLE seed_items (
  code VARCHAR(20), name VARCHAR(100), cat VARCHAR(60), brand VARCHAR(40),
  unit VARCHAR(20), pp FLOAT, sp FLOAT, alert INT, stock INT
);

INSERT INTO seed_items (code,name,cat,brand,unit,pp,sp,alert,stock) VALUES
-- Herramientas Manuales
('10001','Martillo de uña 16 oz','Herramientas Manuales','Truper','Pieza',18,32,5,40),
('10002','Juego de desarmadores 6 pzas','Herramientas Manuales','Stanley','Juego',45,85,3,25),
('10003','Llave stillson 14"','Herramientas Manuales','Truper','Pieza',55,98,3,20),
('10004','Alicate universal 8"','Herramientas Manuales','Stanley','Pieza',22,42,5,35),
('10005','Cinta métrica 5 m','Herramientas Manuales','Truper','Pieza',12,24,10,80),
('10006','Nivel de aluminio 24"','Herramientas Manuales','Pretul','Pieza',40,75,3,18),
('10007','Serrucho 20"','Herramientas Manuales','Truper','Pieza',28,52,4,22),
-- Herramientas Eléctricas
('10101','Taladro percutor 1/2" 750W','Herramientas Eléctricas','Bosch','Pieza',220,380,2,12),
('10102','Esmeriladora angular 4-1/2"','Herramientas Eléctricas','DeWalt','Pieza',180,320,2,10),
('10103','Rotomartillo SDS 800W','Herramientas Eléctricas','Makita','Pieza',480,790,2,6),
('10104','Lijadora orbital 1/4','Herramientas Eléctricas','Bosch','Pieza',150,270,2,8),
-- Plomería
('10201','Tubo PVC 1/2" x 3 m','Plomería','Genérico','Pieza',8,16,20,100),
('10202','Codo PVC 1/2" 90°','Plomería','Genérico','Pieza',1.5,3.5,50,300),
('10203','Llave de paso 1/2"','Plomería','Foset','Pieza',14,28,10,45),
('10204','Cinta teflón 1/2"','Plomería','Foset','Rollo',1,3,40,200),
('10205','Válvula check 1/2"','Plomería','Foset','Pieza',20,38,5,25),
-- Electricidad
('10301','Cable THW 12 AWG','Electricidad','Genérico','Metro',2,4.5,100,500),
('10302','Interruptor sencillo','Electricidad','Genérico','Pieza',5,11,20,120),
('10303','Tomacorriente doble','Electricidad','Genérico','Pieza',7,15,20,100),
('10304','Foco LED 9W','Electricidad','Genérico','Pieza',6,14,30,150),
('10305','Cinta aislante','Electricidad','Truper','Rollo',3,7,30,180),
-- Pinturas y Acabados
('10401','Pintura látex blanco','Pinturas y Acabados','Comex','Galón',85,145,5,30),
('10402','Brocha 3"','Pinturas y Acabados','Pretul','Pieza',8,17,10,60),
('10403','Rodillo 9" con mango','Pinturas y Acabados','Pretul','Juego',15,30,8,40),
('10404','Thinner estándar','Pinturas y Acabados','Genérico','Litro',12,22,10,50),
-- Tornillería y Fijaciones
('10501','Tornillo autorroscante 1" (100 pz)','Tornillería y Fijaciones','Genérico','Caja',9,19,15,70),
('10502','Taquete plástico 1/4 (50 pz)','Tornillería y Fijaciones','Genérico','Bolsa',4,9,20,90),
('10503','Clavo 2-1/2"','Tornillería y Fijaciones','Genérico','Kilogramo',18,30,10,60),
-- Materiales de Construcción
('10601','Cemento gris 42.5 kg','Materiales de Construcción','Genérico','Bolsa',26,38,20,200),
('10602','Silicón transparente','Materiales de Construcción','Sika','Pieza',10,20,10,55),
-- Seguridad Industrial
('10701','Guantes de nitrilo','Seguridad Industrial','Truper','Par',5,12,20,100),
('10702','Lentes de seguridad','Seguridad Industrial','Truper','Pieza',8,18,15,80),
('10703','Casco de seguridad','Seguridad Industrial','Genérico','Pieza',25,48,5,30),
-- Adhesivos y Selladores
('10801','Pegamento PVC 250 ml','Adhesivos y Selladores','Sika','Pieza',9,18,10,60),
('10802','Adhesivo epóxico 2 componentes','Adhesivos y Selladores','Sika','Pieza',14,28,8,40);

-- Insertar productos
INSERT INTO tbl_items
  (code, name, type, p_type, category_id, brand_id, alert_quantity,
   unit_type, purchase_unit_id, sale_unit_id, conversion_rate,
   purchase_price, last_three_purchase_avg, last_purchase_price,
   sale_price, whole_sale_price, enable_disable_status, parent_id,
   added_date, user_id, company_id, del_status)
SELECT
  s.code, s.name, 'General_Product', 'General_Product',
  (SELECT id FROM tbl_item_categories WHERE name=s.cat AND company_id=@company AND del_status='Live' LIMIT 1),
  (SELECT id FROM tbl_brands          WHERE name=s.brand AND company_id=@company AND del_status='Live' LIMIT 1),
  s.alert, 1,
  (SELECT id FROM tbl_units WHERE unit_name=s.unit AND company_id=@company AND del_status='Live' LIMIT 1),
  (SELECT id FROM tbl_units WHERE unit_name=s.unit AND company_id=@company AND del_status='Live' LIMIT 1),
  1, s.pp, s.pp, s.pp, s.sp, s.sp, 'Enable', 0,
  @now, @user, @company, 'Live'
FROM seed_items s;

-- Stock inicial (lo que lee el POS vía tbl_set_opening_stocks)
INSERT INTO tbl_set_opening_stocks
  (item_id, item_type, item_description, stock_quantity, outlet_id, user_id, company_id, del_status)
SELECT i.id, 'General_Product', NULL, s.stock, @outlet, @user, @company, 'Live'
FROM seed_items s
JOIN tbl_items i ON i.code = s.code AND i.company_id = @company;

DROP TEMPORARY TABLE seed_items;

-- Resumen
SELECT
 (SELECT COUNT(*) FROM tbl_item_categories WHERE company_id=@company) AS categorias,
 (SELECT COUNT(*) FROM tbl_units WHERE company_id=@company) AS unidades,
 (SELECT COUNT(*) FROM tbl_brands WHERE company_id=@company) AS marcas,
 (SELECT COUNT(*) FROM tbl_items WHERE company_id=@company) AS productos,
 (SELECT COUNT(*) FROM tbl_counters WHERE company_id=@company) AS cajas;
