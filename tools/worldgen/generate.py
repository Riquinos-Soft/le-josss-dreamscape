"""Generate metric geometry and a separate ODbL feature index from cached OSM XML."""

import argparse
import gzip
import hashlib
import json
import math
from pathlib import Path
import urllib.request
import xml.etree.ElementTree as ET

import shapely as geo
from shapely.geometry import LineString, Point, Polygon, box
from shapely.ops import polygonize

ROOT = Path(__file__).resolve().parent
parser = argparse.ArgumentParser()
parser.add_argument("--city", default="pontevedra")
parser.add_argument("--download", action="store_true")
args = parser.parse_args()
config = json.loads((ROOT / (args.city + ".json")).read_text())
cache = ROOT / "data" / (args.city + ".osm.gz")
if args.download:
    url = "https://api.openstreetmap.org/api/0.6/map?bbox=" + ",".join(
        map(str, config["bbox"])
    )
    request = urllib.request.Request(url, headers={"User-Agent": "Dreamscape-M01/1.0"})
    with urllib.request.urlopen(request, timeout=60) as response:
        raw = response.read()
    assert ET.fromstring(raw).tag == "osm"
    cache.write_bytes(gzip.compress(raw, mtime=0))
raw = gzip.decompress(cache.read_bytes())
root = ET.fromstring(raw)
west, south, east, north = config["bbox"]
origin = ((west + east) / 2, (south + north) / 2)
lat = math.radians(origin[1])
mx = 111412.84 * math.cos(lat) - 93.5 * math.cos(3 * lat)
my = 111132.92 - 559.82 * math.cos(2 * lat) + 1.175 * math.cos(4 * lat)


def project(lon, latitude):
    return round((lon - origin[0]) * mx, 3), round((origin[1] - latitude) * my, 3)


bounds = box(*project(west, north), *project(east, south))
nodes = {
    n.get("id"): project(float(n.get("lon")), float(n.get("lat")))
    for n in root.findall("node")
}
ways = {
    w.get("id"): [nodes[n.get("ref")] for n in w.findall("nd")]
    for w in root.findall("way")
}
features = {}
buildings = []
surfaces = []
trees = []
lamps = []


def polygons(shape):
    if shape.geom_type == "Polygon":
        if shape.area > 0.01:
            yield shape
    elif hasattr(shape, "geoms"):
        for part in shape.geoms:
            yield from polygons(part)


def number(value, default):
    try:
        n = float(value.removesuffix(" m"))
        return n if 0 < n < 200 else default
    except ValueError:
        return default


def rings(relation, role):
    lines = [
        ways[m.get("ref")]
        for m in relation.findall("member")
        if m.get("type") == "way" and m.get("role") == role and m.get("ref") in ways
    ]
    return geo.union_all(list(polygonize(lines)))


def points(coords):
    return [[round(x, 3), round(z, 3)] for x, z in coords]


def triangles(shape):
    return [
        p
        for tri in geo.constrained_delaunay_triangles(shape).geoms
        for p in points(list(tri.exterior.coords)[:3])
    ]


for obj in root:
    tags = {t.get("k"): t.get("v") for t in obj.findall("tag")}
    if not tags:
        continue
    key = obj.tag + "/" + obj.get("id")
    ident = int(obj.get("id"))
    road = tags.get("highway")
    building = tags.get("building") not in (None, "no", "roof")
    green = (
        tags.get("leisure") in ("park", "garden")
        or tags.get("landuse") in ("grass", "forest")
        or tags.get("natural") == "wood"
    )
    if obj.tag == "node":
        shape = Point(nodes[obj.get("id")])
        if tags.get("natural") == "tree":
            trees.append(shape.coords[0])
        if road == "street_lamp":
            lamps.append(shape.coords[0])
    elif obj.tag == "way":
        coords = ways[obj.get("id")]
        area = (
            coords[0] == coords[-1]
            and len(coords) >= 4
            and (
                building
                or green
                or tags.get("area") == "yes"
                or tags.get("place") == "square"
            )
        )
        shape = geo.make_valid(Polygon(coords)) if area else LineString(coords)
    elif tags.get("type") == "multipolygon" and (building or green or road):
        shape = rings(obj, "outer").difference(rings(obj, "inner"))
    else:
        continue
    shape = shape.intersection(bounds)
    if shape.is_empty:
        continue
    if (
        building
        or road
        or green
        or any(
            k in tags
            for k in ("name", "amenity", "tourism", "historic", "shop", "natural")
        )
    ):
        features[key] = {
            "tags": {
                k: v
                for k, v in tags.items()
                if k
                in (
                    "name",
                    "name:gl",
                    "name:es",
                    "amenity",
                    "tourism",
                    "historic",
                    "shop",
                    "building",
                    "building:levels",
                    "height",
                    "highway",
                    "natural",
                    "place",
                    "leisure",
                    "landuse",
                    "width",
                )
            },
            "geometry": geo.geometry.mapping(shape),
        }
    if building and key not in config["replaced"]:
        levels = number(tags.get("building:levels", ""), 2 + ident % 3)
        height = number(tags.get("height", ""), levels * 3.15)
        for poly in polygons(shape):
            buildings.append(
                [
                    key,
                    round(height, 2),
                    ident % 5,
                    [points(r.coords) for r in [poly.exterior, *poly.interiors]],
                    triangles(poly),
                ]
            )
    elif green or (
        road
        and road not in ("construction", "proposed", "street_lamp")
        and tags.get("tunnel") != "yes"
    ):
        if shape.geom_type in ("LineString", "MultiLineString"):
            width = number(
                tags.get("width", ""),
                {
                    "footway": 1.8,
                    "steps": 2,
                    "path": 1.5,
                    "pedestrian": 4,
                    "residential": 5,
                    "tertiary": 7,
                }.get(road, 3),
            )
            shape = shape.buffer(width / 2, quad_segs=2).intersection(bounds)
        kind = 1 if green else (3 if tags.get("area") == "yes" else 2)
        for poly in polygons(shape):
            surfaces.append([kind, triangles(poly)])

metadata = dict(
    origin=origin,
    metres_per_degree=[mx, my],
    bbox=config["bbox"],
    source_sha256=hashlib.sha256(raw).hexdigest(),
    features=features,
    attribution="© OpenStreetMap contributors, ODbL 1.0",
)
out = ROOT / "data"
(out / (args.city + ".metadata.json.gz")).write_bytes(
    gzip.compress(
        json.dumps(
            metadata, ensure_ascii=False, sort_keys=True, separators=(",", ":")
        ).encode(),
        mtime=0,
    )
)
geometry = dict(
    bounds=bounds.bounds,
    buildings=buildings,
    surfaces=surfaces,
    trees=trees,
    lamps=lamps,
)
(ROOT.parents[1] / "game/world" / args.city / "geometry.json").write_text(
    json.dumps(geometry, separators=(",", ":")) + "\n"
)
print(len(buildings), len(surfaces), len(trees), len(lamps), bounds.bounds)
