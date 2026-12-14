-- Los cinco proveedores con más importe suministrado en 2025

SELECT id_proveedor, proveedor, SUM(importe) AS importe_2025
FROM shoppy.vw_resumen_mensual_proveedor
WHERE EXTRACT(YEAR FROM mes) = 2025
GROUP BY id_proveedor, proveedor
ORDER BY importe_2025 DESC
LIMIT 5;

-- Las unidades suministradas por categoría y año

SELECT categoria, EXTRACT(YEAR FROM fecha) AS anio, SUM(cantidad) AS unidades
FROM shoppy.vw_suministros_detalle
GROUP BY categoria, anio
ORDER BY categoria, anio;

-- Las diez piezas de riesgo con más unidades (un proveedor)

SELECT id_pieza, pieza, categoria, unico_proveedor, unidades_totales
FROM shoppy.vw_riesgo_proveedor_unico
ORDER BY unidades_totales DESC
LIMIT 10;


-- Las diez piezas que llevan más días sin recibir un suministro

SELECT id_pieza, pieza, MAX(fecha) AS ultimo_suministro,
DATE_DIFF(DATE "2026-11-30", MAX(fecha), DAY) AS dias_sin_suministro -- dias desde el ultimo suministro hasta el 30 de noviembre
FROM shoppy.vw_suministros_detalle
GROUP BY id_pieza, pieza
ORDER BY dias_sin_suministro DESC
LIMIT 10;

-- El proveedor principal de cada categoría (más importe)

SELECT categoria, id_proveedor, proveedor, SUM(importe) AS importe_total
FROM shoppy.vw_suministros_detalle
GROUP BY categoria, id_proveedor, proveedor
QUALIFY ROW_NUMBER() OVER (PARTITION BY categoria ORDER BY SUM(importe) DESC) = 1 -- se queda con el proveedor con importe de cada categoria
ORDER BY importe_total DESC;
