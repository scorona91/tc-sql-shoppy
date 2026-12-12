import os
import pathlib
import random
import sqlite3
from datetime import date, timedelta
from faker import Faker


def main():
    random.seed(42)
    fake = Faker("es_ES")
    Faker.seed(42)

    os.makedirs("data", exist_ok=True)
    db_path = "data/shoppy.db"
    if os.path.exists(db_path):
        os.remove(db_path)

    con = sqlite3.connect(db_path)
    con.execute("PRAGMA foreign_keys = ON")

    esquema_sql = pathlib.Path("sql/01_esquema.sql").read_text(encoding="utf-8")
    con.executescript(esquema_sql)

    categorias_config = [
        ("Microcontroladores", (4.5, 45.0)),
        ("Sensores", (2.0, 35.0)),
        ("Cables y Conectores", (1.5, 18.0)),
        ("Pantallas y Displays", (6.0, 65.0)),
        ("Modulos de Comunicacion", (5.0, 40.0)),
        ("Fuentes y Alimentacion", (5.5, 55.0)),
    ]
    con.executemany("INSERT INTO categorias (nombre) VALUES (?)", [(c[0],) for c in categorias_config])
    cat_rows = con.execute("SELECT id_categoria, nombre FROM categorias").fetchall()
    rangos_precio = {nombre: cfg[1] for cfg in categorias_config for cid, nombre in cat_rows if nombre == cfg[0]}
    cat_ids = [cid for cid, _ in cat_rows]
    cat_id_a_nombre = {cid: nombre for cid, nombre in cat_rows}

    ciudades_provincias = [
        ("Bilbao", "Bizkaia"),
        ("Barakaldo", "Bizkaia"),
        ("Getxo", "Bizkaia"),
        ("Donostia", "Gipuzkoa"),
        ("Vitoria-Gasteiz", "Araba"),
        ("Madrid", "Madrid"),
        ("Barcelona", "Barcelona"),
        ("Valencia", "Valencia"),
        ("Sevilla", "Sevilla"),
        ("Zaragoza", "Zaragoza"),
    ]
    proveedores = []
    for i in range(1, 31):
        ciudad, provincia = random.choice(ciudades_provincias)
        nombre_prov = f"{fake.company()} S.L. ({i})"
        direccion_prov = fake.street_address().replace(chr(10), ", ")
        proveedores.append((nombre_prov, direccion_prov, ciudad, provincia))
    con.executemany("INSERT INTO proveedores (nombre, direccion, ciudad, provincia) VALUES (?, ?, ?, ?)", proveedores)

    colores = ["Negro", "Blanco", "Azul", "Verde", "Rojo", "Gris", "Amarillo"]
    piezas = []
    for i in range(1, 101):
        cid = random.choice(cat_ids)
        nombre_cat = cat_id_a_nombre[cid]
        p_min, p_max = rangos_precio[nombre_cat]
        precio = round(random.uniform(p_min, p_max), 2)
        color = random.choice(colores)
        nombre_pieza = f"{nombre_cat[:-1] if nombre_cat.endswith(chr(115)) else nombre_cat} Mod-{i:03d}"
        piezas.append((nombre_pieza, color, precio, cid))
    con.executemany("INSERT INTO piezas (nombre, color, precio, id_categoria) VALUES (?, ?, ?, ?)", piezas)

    prov_ids = [r[0] for r in con.execute("SELECT id_proveedor FROM proveedores").fetchall()]
    pieza_ids = [r[0] for r in con.execute("SELECT id_pieza FROM piezas").fetchall()]

    hoy = date(2026, 11, 30)
    inicio = date(2024, 12, 1)
    dias_totales = (hoy - inicio).days

    piezas_proveedor_unico = pieza_ids[:10]
    proveedor_asignado_unico = {pid: random.choice(prov_ids) for pid in piezas_proveedor_unico}
    piezas_multiprov = pieza_ids[10:]

    suministros = []
    for _ in range(3200):
        if random.random() < 0.25:
            pid_pieza = random.choice(piezas_proveedor_unico)
            pid_prov = proveedor_asignado_unico[pid_pieza]
        else:
            pid_pieza = random.choice(piezas_multiprov)
            pid_prov = random.choice(prov_ids)
        fecha = (inicio + timedelta(days=random.randint(0, dias_totales))).isoformat()
        cantidad = random.randint(5, 250)
        suministros.append((pid_prov, pid_pieza, fecha, cantidad))

    con.executemany("INSERT INTO suministros (id_proveedor, id_pieza, fecha_suministro, cantidad) VALUES (?, ?, ?, ?)", suministros)
    con.commit()
    con.close()
    print("GENERAR_DATOS_OK")


if __name__ == "__main__":
    main()
