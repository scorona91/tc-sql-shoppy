# AI_LOG · Team Challenge SQL (Murder Mystery y Shoppy)

Este registro no cuenta para la nota. Sirve para ver dónde vais solos y dónde os apoyáis. Si no habéis usado IA en una parte, dejad el nivel en 0: también es un dato útil.

**Grupo:** Grupo 7
**Grupo:** Sergio Corona, Óscar Hernández, Gabriel Acosta, Daniel Villegas

**Herramientas usadas:** (ChatGPT, Claude, Gemini, Copilot, el asistente de BigQuery... o ninguna)
**Herramientas usadas:** Claude, Gemini

> El repositorio es público: no pongáis datos personales, IDs de proyecto ni contraseñas en los prompts que copiéis aquí.

| Parte | Quién la ha llevado | Nivel de IA (0-3) | Nº de prompts | ¿Lo podríais repetir sin IA? (sí / en parte / no) |
|---|---|---|---|---|
| I · Murder Mystery | Sergio | 0 | 1 | si |
| II · Diseño del modelo | Gabriel | 1 | 1 | en parte |
| II · Esquema SQL | Gabriel | 1 | 2 | en parte|
| II · Datos sintéticos y tests | Gabriel | 1 | 2 | en parte |
| III · BigQuery | Óscar | 1 | 6 | en parte |

## Registro de prompts

Copiad este bloque por cada prompt que haya influido en vuestro trabajo.

### Parte I · Prompt 1 (Como scrum master revision de PRs)

- **Objetivo:** apoyarme en LLM para revisar los PRs de mis compañeros (modelo, datos y tests; tablas y carga; vistas y consultas) antes de aprobar.
- **Prompt:** Le pasaba los esquemas, notebooks, tablas y demás y le pedía que revisara si había algún fallo o algo que pudiese comprometer la rama main, antes de mergear.
- **Respuesta relevante:** detectó que date.today() hacía los datos no reproducibles, que con un reparto aleatorio ninguna pieza tendría un único proveedor (la vista de riesgo saldría vacía).
- **Cambios:** pedí a Dev 1 los cambios; los resultados quedaron en fechas fijas y 10 piezas de proveedor único.
- **Comprobación:** ejecuté un script propio sobre la base regenerada: 3.200 filas, 10 piezas con un único proveedor y última fecha 2026-11-30. En BigQuery revisé que las filas cuadraban (6, 30, 100 y 3.200) y que los tests devolvían 0.
- **Decisión propia:** consideré que los cambios eran necesarios para evitar romper el proyecto antes de aprobar. Luego de los cambios, revisé por mi cuenta si estos estaban correctamente hechos y procedí a la ejecución para revisar que todo funcionaba correctamente.


### Parte II · Prompt 1

- **Objetivo:** qué queríais resolver.
- **Prompt:** copiadlo tal cual.
- **Respuesta relevante:** la parte que usasteis, resumida.
- **Cambios:** qué modificasteis y por qué.
- **Comprobación:** cómo verificasteis que funcionaba (un test de calidad, un cálculo a mano, el coste en BigQuery…).
- **Decisión propia:** qué decidisteis vosotros.
- **Objetivo:** revisar las restricciones (`PK`, `FK`, `UNIQUE`, `CHECK` y fechas ISO) en `sql/01_esquema.sql` antes de cerrar la PR
- **Prompt:** Revisa el esquema SQLite de Shoppy para comprobar que las claves primarias, foráneas, restricciones CHECK de precios y cantidades y formato de fechas están bien definidos
- **Respuesta relevante:** confirmó la integridad referencial en `suministros`, las restricciones `CHECK (> 0)` y la conveniencia de fijar fechas coherentes y reglas de negocio claras
- **Cambios:** ajusté las restricciones y la justificación de tipos de datos en `02_Modelo_Shoppy.ipynb` y `sql/01_esquema.sql`
- **Comprobación:** ejecuté el esquema desde cero en SQLite verificando que no hubiera errores de sintaxis ni conflictos de claves
- **Decisión propia:** decidí mantener el esquema limpio en SQLite estándar con restricciones explícitas en cada tabla

### Parte II · Prompt 2

- **Objetivo:** comprobar que el script `generar_datos.py` y los tests de calidad `sql/02_tests_calidad.sql` cubren todos los casos límite sin falsos positivos
- **Prompt:** Revisa los tests de calidad en SQLite para asegurar que detectan nulos, duplicados, claves huérfanas y valores fuera de rango devolviendo 0 filas cuando la base de datos está bien
- **Respuesta relevante:** señaló cómo estructurar las comprobaciones de integridad y rangos para que cada consulta devuelva 0 filas si los datos cumplen las reglas
- **Cambios:** adapté los tests en `sql/02_tests_calidad.sql` y ejecuté `generar_datos.py` para poblar la base de datos con fechas fijas y proveedores coherentes
- **Comprobación:** ejecuté `02_Modelo_Shoppy.ipynb` de principio a fin y verifiqué que todos los tests de calidad devolvían 0 filas
- **Decisión propia:** fijé fechas deterministas en `generar_datos.py` para que los resultados fueran reproducibles en cualquier ejecución

### Parte II · Prompt 3

- **Objetivo:** resolver dudas con el flujo de trabajo en Git (sincronización con `main`, limpieza de archivos sin seguimiento y revisión de PRs del equipo)
- **Prompt:** Ayúdame con los comandos de Git para sincronizar mi repositorio local con main, crear ramas limpias y revisar las PRs de mis compañeros en VS Code sin perder cambios
- **Respuesta relevante:** indicó el flujo con `git fetch`, `git checkout -b`, `git status` y cómo probar los notebooks de las PRs antes de aprobarlas
- **Cambios:** creé ramas separadas para el diagrama E/R y el `AI_LOG.md`, configuré `.gitignore` global para `.DS_Store` y probé en local las PRs pendientes
- **Comprobación:** verifiqué con `git status` y `git log` que cada rama contenía únicamente los archivos correspondientes antes de hacer `push`
- **Decisión propia:** separé cada entrega en su propia rama y Pull Request para mantener limpio el historial de `main`

### Parte III · Prompt 1

- **Objetivo:** pedir pistas para sacar un ranking por grupos en BigQuery sin complicar mucho la consulta
- **Prompt:** dame pistas para sacar el primero de cada grupo en BigQuery a partir del esquema de SQLite
- **Respuesta relevante:** me puso un ejemplo corto de como filtrar directamente por posicion dentro de cada grupo
- **Cambios:** adapte esa idea a nuestra consulta de proveedores por categoria con nuestras propias columnas
- **Comprobación:** ejecute la consulta en el notebook viendo que gastaba pocos MB y comprobe que los datos cuadraban con el resto
- **Decisión propia:** decidi usar directamente de la vista de detalle para no tener que volver a agrupar por meses

### Parte III · Prompt 2

- **Objetivo:** pedir ayuda con las diferencias de sintaxis al pasar nuestras consultas de SQLite a BigQuery
- **Prompt:** quiero pistas para adaptar estas consultas de SQLite a BigQuery, restar dias entre fechas y agrupar textos
- **Respuesta relevante:** me explico las funciones de fechas de BigQuery y como traer campos de texto cuando agrupas
- **Cambios:** aplique esas funciones en el archivo de vistas y en la consulta de dias sin suministro
- **Comprobación:** ejecuté las vistas y mire los resultados en el notebook viendo que las fechas y los dias tenian sentido
- **Decisión propia:** monte las dos vistas secundarias encima de la vista principal para no repetir los mismos cruces de tablas

### Parte III · Prompt 3

- **Objetivo:** comprobar si los tests de calidad estaban bien planteados para devolver 0 filas cuando todo esta correcto
- **Prompt:** Revisa este bloque de tests de calidad y dime si estan bien planteados para devolver 0 filas cuando no hay fallos o si me falta algo
- **Respuesta relevante:** me confirmo que la estructura estaba bien tanto para duplicados y claves huérfanas como para cuadrar el número de filas
- **Cambios:**  solo ordené un poco los nombres de cada test para leerlos mejor
- **Comprobación:** puse todos los tests en el notebook y comprobe que los 11 daban 0 filas
- **Decisión propia:** añadi una columna fija con el nombre de cada test para identificar rapido cada comprobacion en el resultado

### Parte III · Prompt 4

- **Objetivo:** revisar mis consultas finales antes de dar por cerrada la parte de BigQuery
- **Prompt:** revisa este bloque de consultas de bigquery y dime si ves algun fallo o algo que sobre antes de subirlo
- **Respuesta relevante:** me encontro un par de fallos pequeños en los filtros y me dijo como dejar algunas consultas más limpias y en menos lineas sin usar subconsultas innecesarias
- **Cambios:** corregí esos fallos y simplifiqué las consultas siguiendo la idea para que quedaran más cortas y legibles antes de hacer commit
- **Comprobación:** volví a lanzar todas las consultas en el notebook viendo que salian bien los datos y mirando con coste que seguian gastando muy pocos MB
- **Decisión propia:** mantuve la estructura general de mis consultas y los nombres de columnas que yo habia elegido aplicando solo los arreglos que de verdad mejoraban la limpieza

### Parte III · Prompt 5

- **Objetivo:** aclarar dudas con el flujo de trabajo en git para actualizar mi rama con los cambios de main sin perder nada
- **Prompt:** Ayudame con el flujo de trabajo del repositorio en github, un compañero ha subido cambios a main y quiero traerlos a mi rama sin pisar mis commits, dime que pasos seguir
- **Respuesta relevante:** me dio los pasos para bajar lo último de main y juntarlo con mi rama mediante merge
- **Cambios:** seguí los comandos en la terminal antes de cargar los datos y terminar mis pruebas
- **Comprobación:** miré el estado de git y el historial de commits para ver que estaba todo al dia y mis archivos seguian ahí
- **Decisión propia:** esperé a que estuviera la base de datos definitiva en main antes de subir mi PR

### Parte III · Prompt 6

- **Objetivo:** revisar la PR de un compañero antes de darle a aprobar para confirmar que estaba todo bien
- **Prompt:** Voy a revisar el PR de un compañero en github antes de hacer merge, aqui te paso su codigo: (sus cambios). ves algun fallo o algo que pueda dar problemas mas adelante?
- **Respuesta relevante:** me confirmó que los tipos de datos y las claves estaban bien definidos y no daban problema
- **Cambios:** me bajé su rama, ejecuté su notebook completo para probarlo y aprobé la PR
- **Comprobación:** comprobé en mi notebook que la carga de datos desde su base de datos funcionaba sin errores
- **Decisión propia:** revise sobre todo que las claves y restricciones estuvieran bien puestas antes de aprobar nada