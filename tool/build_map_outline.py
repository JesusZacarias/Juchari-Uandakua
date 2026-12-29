"""Genera assets/map/outline.json desde los contornos municipales de INEGI.

Uso: python3 tool/build_map_outline.py entrada.geojson
Entrada: https://gaia.inegi.org.mx/wscatgeo/v2/geo/mgem/16

Ajusta los vértices a una cuadrícula común: los municipios vecinos comparten
vértices y conservan la misma frontera, sin huecos entre ellos.
"""
import json
import pathlib
import sys

GRID = 0.006  # grados, cerca de 650 m
WEST, SOUTH, EAST, NORTH = -102.65, 19.15, -101.25, 20.05
LABELS = {"Uruapan", "Pátzcuaro", "Zacapu", "Los Reyes"}


def rings_of(geometry):
    if geometry["type"] == "Polygon":
        return geometry["coordinates"]
    return [ring for polygon in geometry["coordinates"] for ring in polygon]


def snap(ring):
    points = []
    for x, y in ring:
        point = (round(x / GRID), round(y / GRID))
        if not points or points[-1] != point:
            points.append(point)
    return points if len(points) >= 4 else []


def centroid(ring):
    area = cx = cy = 0
    for (x0, y0), (x1, y1) in zip(ring, ring[1:]):
        cross = x0 * y1 - x1 * y0
        area += cross
        cx += (x0 + x1) * cross
        cy += (y0 + y1) * cross
    return abs(area), round(cx / (3 * area) * GRID, 4), round(cy / (3 * area) * GRID, 4)


data = json.load(open(sys.argv[1], encoding="utf-8"))
municipalities = []
for feature in sorted(data["features"], key=lambda f: f["properties"]["cvegeo"]):
    rings = rings_of(feature["geometry"])
    xs = [p[0] for r in rings for p in r]
    ys = [p[1] for r in rings for p in r]
    if max(xs) < WEST or min(xs) > EAST or max(ys) < SOUTH or min(ys) > NORTH:
        continue
    snapped = [r for r in map(snap, rings) if r]
    name = feature["properties"]["nomgeo"]
    item = {
        "id": feature["properties"]["cvegeo"],
        "name": name,
        "rings": [[v for point in r for v in point] for r in snapped],
    }
    if name in LABELS:
        item["label"] = max(centroid(r) for r in snapped)[1:]
    municipalities.append(item)

out = {
    "source": data["metadatos"]["Fuente_informacion_vectorial"],
    "note": "Contornos simplificados por Juchári Uandákua. No son límites oficiales ni lingüísticos.",
    "grid": GRID,
    "bounds": [WEST, SOUTH, EAST, NORTH],
    "municipalities": municipalities,
}
path = pathlib.Path(__file__).parent.parent / "assets/map/outline.json"
path.write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
print(len(municipalities), "municipios,", path.stat().st_size, "bytes")
