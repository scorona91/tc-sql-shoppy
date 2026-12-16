# tc-sql-shoppy

Proyecto de BigQuery (ID): shoppy-tc-grupo7

# Team Challenge · SQL · Murder Mystery y Shoppy

Proyecto del Sprint 06 de The Bridge, dividido en tres partes: resolver un caso con SQL, diseñar y construir la base de datos de suministros de Shoppy, y llevar esa base de datos a BigQuery para analizarla.

## Equipo (Grupo 7)

| Persona | Usuario de GitHub | Rol |
|---|---|---|
| Sergio Corona | `scorona91` | Scrum Master: Parte I, README, accesos y coordinación |
| Gabriel Acosta | `gabrielito7008` | Parte II: modelo, esquema, datos sintéticos y tests |
| Óscar Hernández | `oscarhval` | Parte III: tablas, carga, vistas y consultas en BigQuery |
| Daniel Villegas | `dvillegas066` | Apoyo a Dev 3 en la Parte III (BigQuery) |

## Proyecto de BigQuery

- **ID del proyecto:** `shoppy-tc-grupo7`
- **Dataset:** `shoppy` (región EU, Sandbox)
- Los profesores tienen acceso de solo lectura (BigQuery Data Viewer y BigQuery Job User).

## Qué hay en cada parte

| Parte | Notebook | Contenido |
|---|---|---|
| I | `01_Murder_Mystery.ipynb` | Investigación paso a paso con SQL, con pregunta, consulta y conclusión en cada paso. Los dos culpables están validados con `comprobar()`. |
| II | `02_Modelo_Shoppy.ipynb` | Decisiones de diseño, diagrama E/R, creación de la base de datos SQLite, tests de calidad y consultas de ejemplo. |
| III | `03_Shoppy_BigQuery.ipynb` | Tablas y carga en BigQuery, tests de calidad, tres vistas de negocio, cinco consultas con su coste y la comparación SQLite frente a BigQuery. |

Diagrama del modelo de datos: [`docs/modelo_shoppy.png`](docs/modelo_shoppy.png)

## Cómo reproducirlo

1. Instala [uv](https://docs.astral.sh/uv/) y clona el repositorio:
   ```bash
   git clone https://github.com/scorona91/tc-sql-shoppy.git
   cd tc-sql-shoppy
   ```
2. Instala el entorno con las versiones exactas de `uv.lock`:
   ```bash
   uv sync
   ```
3. Genera la base de datos de Shoppy (crea `data/shoppy.db` desde cero con semilla fija, así que siempre salen los mismos datos):
   ```bash
   uv run python generar_datos.py
   ```
4. Abre cada notebook en VS Code, elige como kernel el Python de la carpeta `.venv` y ejecuta **Restart & Run All**.
5. El notebook 03 necesita acceso al proyecto de BigQuery. La primera vez que se ejecuta se abre el navegador para iniciar sesión con una cuenta de Google que tenga permisos en el proyecto. No se guardan claves en el repositorio.

## Estructura del repositorio

```
tc-sql-shoppy/
├── 01_Murder_Mystery.ipynb
├── 02_Modelo_Shoppy.ipynb
├── 03_Shoppy_BigQuery.ipynb
├── generar_datos.py
├── data/
│   ├── sql-murder-mystery.db
│   └── shoppy.db
├── sql/
│   ├── 01_esquema.sql
│   ├── 02_tests_calidad.sql
│   └── bigquery/
│       ├── 01_tablas.sql
│       ├── 02_vistas.sql
│       ├── 03_consultas.sql
│       └── 04_tests_calidad.sql
├── docs/modelo_shoppy.png
├── img/
├── AI_LOG.md
├── README.md
├── pyproject.toml
└── uv.lock
```

## Decisiones de diseño

- **Relación proveedores-piezas (N:M):** se resuelve con la tabla `suministros`. Cada fila es un lote: un proveedor entrega una pieza en una fecha con una cantidad. Tiene su propia clave `id_suministro` para permitir dos entregas de la misma pieza, del mismo proveedor, el mismo día.
- **Normalización:** la categoría va en su propia tabla para no repetir su nombre en cada pieza. `provincia` depende de `ciudad`, lo que rompe la 3FN en `proveedores`. Se decidió no separarla porque son solo 30 proveedores y el generador mantiene cada ciudad siempre en su provincia.
- **Tipos y restricciones:** en SQLite, `precio` es `REAL` y las fechas son `TEXT` en formato `AAAA-MM-DD`, con `CHECK` de precio y cantidad positivos, `NOT NULL` y `UNIQUE` en el nombre de la categoría. En BigQuery pasan a `NUMERIC` y `DATE`.
- **Claves en BigQuery:** se declaran con `NOT ENFORCED`, es decir, no se comprueban. Por eso los tests de calidad se repiten en BigQuery: claves duplicadas, claves foráneas huérfanas y cuadre de filas con SQLite.
- **Warehouse desnormalizado:** `vw_suministros_detalle` une las cuatro tablas, y las vistas `vw_resumen_mensual_proveedor` y `vw_riesgo_proveedor_unico` se construyen sobre ella para no repetir los JOIN.

## Datos y resultados

- Base de datos sintética con Faker y semilla fija: 6 categorías, 30 proveedores, 100 piezas y 3.200 suministros entre el 1 de diciembre de 2024 y el 30 de noviembre de 2026.
- Los 12 tests de calidad de SQLite y los 11 de BigQuery devuelven 0 filas.
- Las cinco consultas de negocio de BigQuery leen alrededor de 0,1 MB cada una.

## Limitaciones conocidas

- Algunos nombres de pieza salen recortados (por ejemplo `Microcontroladore Mod-009`) por cómo `generar_datos.py` construye el nombre a partir de la categoría.
- Los nombres de proveedor generados por Faker repiten a veces la forma societaria (`S.L. S.L.`).
- Los datos son sintéticos: las conclusiones de las consultas no describen un negocio real.

## Forma de trabajar

- Tareas en issues, con un tablero Kanban y un hito de presentación.
- Una rama por issue, commits con el formato Conventional Commits y todo lo que entra en `main` pasa por Pull Request revisado por otra persona.
- El uso de IA está registrado en [`AI_LOG.md`](AI_LOG.md).
