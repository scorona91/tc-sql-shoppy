-- tests de claves primarias duplicadas

SELECT "duplicados categorias" AS test, id_categoria, COUNT(*) AS num_repeticiones
FROM shoppy.categorias
GROUP BY id_categoria
HAVING COUNT(*) > 1;

SELECT "duplicados proveedores" AS test, id_proveedor, COUNT(*) AS num_repeticiones
FROM shoppy.proveedores
GROUP BY id_proveedor
HAVING COUNT(*) > 1;

SELECT "duplicados piezas" AS test, id_pieza, COUNT(*) AS num_repeticiones
FROM shoppy.piezas
GROUP BY id_pieza
HAVING COUNT(*) > 1;

SELECT "duplicados suministros" AS test, id_suministro, COUNT(*) AS num_repeticiones
FROM shoppy.suministros
GROUP BY id_suministro
HAVING COUNT(*) > 1;

-- tests de claves foráneas huérfanas

SELECT "huerfanos piezas-categorias" AS test, A.id_pieza, A.id_categoria
FROM shoppy.piezas AS A
LEFT JOIN shoppy.categorias AS B
ON A.id_categoria = B.id_categoria
WHERE B.id_categoria IS NULL;

SELECT "huerfanos suministros-proveedores" AS test, A.id_suministro, A.id_proveedor
FROM shoppy.suministros AS A
LEFT JOIN shoppy.proveedores AS B
ON A.id_proveedor = B.id_proveedor
WHERE B.id_proveedor IS NULL;

SELECT "huerfanos suministros-piezas" AS test, A.id_suministro, A.id_pieza
FROM shoppy.suministros AS A
LEFT JOIN shoppy.piezas AS B
ON A.id_pieza = B.id_pieza
WHERE B.id_pieza IS NULL;


-- tests para cuadrar tablas con SQLite

SELECT "cuadrar categorias" AS test, filas
FROM (SELECT COUNT(*) AS filas FROM shoppy.categorias)
WHERE filas <> 6;

SELECT "cuadrar proveedores" AS test, filas
FROM (SELECT COUNT(*) AS filas FROM shoppy.proveedores)
WHERE filas <> 30;

SELECT "cuadrar piezas" AS test, filas
FROM (SELECT COUNT(*) AS filas FROM shoppy.piezas)
WHERE filas <> 100;

SELECT "cuadrar suministros" AS test, filas
FROM (SELECT COUNT(*) AS filas FROM shoppy.suministros)
WHERE filas <> 3200;
