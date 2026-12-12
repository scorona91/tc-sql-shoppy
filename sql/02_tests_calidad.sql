SELECT id_categoria, COUNT(*) AS n FROM categorias GROUP BY id_categoria HAVING n > 1;
SELECT id_proveedor, COUNT(*) AS n FROM proveedores GROUP BY id_proveedor HAVING n > 1;
SELECT id_pieza, COUNT(*) AS n FROM piezas GROUP BY id_pieza HAVING n > 1;
SELECT id_suministro, COUNT(*) AS n FROM suministros GROUP BY id_suministro HAVING n > 1;

SELECT * FROM categorias WHERE nombre IS NULL OR TRIM(nombre) = "";
SELECT * FROM proveedores WHERE nombre IS NULL OR TRIM(nombre) = "" OR direccion IS NULL OR TRIM(direccion) = "" OR ciudad IS NULL OR TRIM(ciudad) = "" OR provincia IS NULL OR TRIM(provincia) = "";
SELECT * FROM piezas WHERE nombre IS NULL OR TRIM(nombre) = "" OR color IS NULL OR TRIM(color) = "" OR precio IS NULL OR id_categoria IS NULL;
SELECT * FROM suministros WHERE id_proveedor IS NULL OR id_pieza IS NULL OR fecha_suministro IS NULL OR TRIM(fecha_suministro) = "" OR cantidad IS NULL;

SELECT * FROM piezas WHERE id_categoria NOT IN (SELECT id_categoria FROM categorias);
SELECT * FROM suministros WHERE id_proveedor NOT IN (SELECT id_proveedor FROM proveedores) OR id_pieza NOT IN (SELECT id_pieza FROM piezas);

SELECT * FROM piezas WHERE precio <= 0;
SELECT * FROM suministros WHERE cantidad <= 0 OR fecha_suministro > date("now");
