# M01 · Pontevedra

Open [pontevedra.tscn](../../game/world/pontevedra/pontevedra.tscn) in Godot 4.7.2
Compatibility and press F6. Walk with WASD, arrows or the left touch stick.
This is a local exploration scene with its own Web entry. Normal play still uses
the existing authenticated destinations.

## Rebuild

From the repository root, with uv and the Godot executable on PATH:

```sh
uv run --python 3.13 --with shapely==2.1.2 python tools/worldgen/generate.py
godot --path game res://world/pontevedra/pontevedra.tscn
python3 tools/export_v2_laboratory.py --scene pontevedra --output build/pontevedra
python3 -m http.server 8176 --bind 127.0.0.1 --directory build/pontevedra
```

Open http://localhost:8176/ for Web. With Python 3.13 and Shapely 2.1.2
(GEOS 3.13.1) installed, plain Python runs the generator fully offline.
Only an explicit generator `--download` refreshes the cached XML from the
[OSM map API](https://api.openstreetmap.org/api/0.6/map?bbox=-8.6465,42.4295,-8.6405,42.4340).
The checked-in gzip is the reproducible input. New live data may change output.
For a different small city, create its JSON config and matching game/world directory
and pass `--city NAME`. Review placement, route and landmarks per city.

## Artistic acceptance

Follow [the official Evermore art direction](../../docs/art-direction.md) and
[Visual Style Bible v1.1](../../docs/visual-style-bible.md). Use the relevant
[asset approval checklist](../../docs/asset-approval-checklist.md) and
[master generation prompt](../../docs/art-generation-prompt.md) for authorized
art work. Establish a representative finished street/plaza before scaling it.
The generated geometry provides the spatial foundation. Handcraft original
16-bit pixel artwork with organic silhouettes, layered environmental detail,
earthy color ramps and atmospheric light before visual acceptance. The existing
procedural facades remain a technical prototype. Preserve spatial data, collision,
canonical character identity and manually authored landmarks while refining art.
Commercial Evermore sprites, textures and maps must not be copied.

## Representation

[OSM2World](https://osm2world.org/) supports GLB, levels of detail and extensive
PBR materials. The M01 evaluation was a feature review. A compact polygon
bake gives explicit control over a single shared pixel shader, occlusion,
collision and stable IDs. No OSM2World binaries or assets are bundled.

WGS84 local tangent approximation at the bbox midpoint, X east and Z south,
metres rounded to millimetres. See origin and metres_per_degree in
`data/pontevedra.metadata.json.gz`. Its features dictionary indexes projected
geometry and tags by OSM type/id, including named streets, POIs and squares.
Peregrina way/193143663, Ferraría way/304177115, Leña way/192558000,
Verdura way/192557681. IDs track OSM objects across rebuilds until remapped.

The generator clips polygons and triangulates them with holes. Road lines use
tagged width or class estimates. Buildings use metres, then levels × 3.15 m,
then 2–4 floors by ID. Flat roofs and shader arches, shutters and ironwork are
stylized. The Godot scene reads only the generated geometry JSON, builds
48 m render batches with frustum culling, a flat continuous floor, double-sided
wall triangles and perimeter collision. No network or navigation service is needed.
Add IDs to `replaced` to omit their extrusion and put replacement art and
collision under Landmarks. Generation writes only data and geometry files.
The cross and two fountains use OSM positions and estimated dimensions.
The six lamps are authored. Reference views of [Leña](https://www.lavozdegalicia.es/noticia/pontevedra/2021/02/06/recorrido-pontevedra-pasado/0003_202102P6C10991.htm)
and [Ferrería](https://www.pinterest.com/pin/316377942570163494/) informed the arcade
and balcony treatment. Existing Dreamscape art supplies Joss, trees and lamps.

## Data licensing

© OpenStreetMap contributors · https://www.openstreetmap.org/copyright

The cached extract, derived feature database and generated geometry data are
available under [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/).
Keep this notice and the visible in-game attribution. For public use of the
derived database or works made from it, offer recipients the corresponding
machine-readable database or complete reconstruction materials under ODbL.
Publish the matching cache, metadata, geometry, config and generator together
with a public download link alongside any public build. See the
[OSMF attribution guidelines](https://osmfoundation.org/wiki/Licence/Attribution_Guidelines).
Shapely (BSD) and GEOS (LGPL) are generation dependencies only. No external
textures or photographic pixels were imported.
