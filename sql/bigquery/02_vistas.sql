-- Detalle de cada lote
CREATE OR REPLACE VIEW shoppy.vw_suministros_detalle AS
SELECT S.id_suministro,
       S.fecha_suministro AS fecha,
       DATE_TRUNC(S.fecha_suministro, MONTH) AS mes, -- deja la fecha en el dia 1 de su mes para poder agrupar por meses
       S.id_proveedor,
       P.nombre AS proveedor,
       P.ciudad,
       P.provincia,
       S.id_pieza,
       PZ.nombre AS pieza,
       PZ.color,
       C.nombre AS categoria,
       S.cantidad,
       PZ.precio,
       S.cantidad * PZ.precio AS importe
FROM shoppy.suministros AS S
JOIN shoppy.proveedores AS P
ON S.id_proveedor = P.id_proveedor
JOIN shoppy.piezas AS PZ
ON S.id_pieza = PZ.id_pieza
JOIN shoppy.categorias AS C
ON PZ.id_categoria = C.id_categoria; -- la categoria se une con la pieza porque suministros no tiene id_categoria

-- Resumen mensual por proveedor
CREATE OR REPLACE VIEW shoppy.vw_resumen_mensual_proveedor AS
SELECT mes,
       id_proveedor,
       ANY_VALUE(proveedor) AS proveedor, -- coge un valor del grupo, vale porque en cada grupo el proveedor es siempre el mismo
       COUNT(*) AS lotes,
       SUM(cantidad) AS unidades,
       SUM(importe) AS importe
FROM shoppy.vw_suministros_detalle -- sale de la vista de detalle para no repetir los JOIN
GROUP BY mes, id_proveedor;


-- Piezas con un solo proveedor
CREATE OR REPLACE VIEW shoppy.vw_riesgo_proveedor_unico AS
SELECT id_pieza,
       ANY_VALUE(pieza) AS pieza,
       ANY_VALUE(categoria) AS categoria,
       ANY_VALUE(proveedor) AS unico_proveedor,
       SUM(cantidad) AS unidades_totales,
       MAX(fecha) AS ultimo_suministro
FROM shoppy.vw_suministros_detalle
GROUP BY id_pieza
HAVING COUNT(DISTINCT id_proveedor) = 1; -- cuenta los proveedores distintos de cada pieza y se queda con las que tienen uno
