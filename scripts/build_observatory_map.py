#!/usr/bin/env python3
import json
import os
import subprocess

export_dir = os.environ.get("SWAINJOHN_EXPORT_DIR", "./spatial_exports")
os.makedirs(export_dir, exist_ok=True)

nodes_path = os.path.join(export_dir, "north_sd_corridor_nodes.geojson")
zones_path = os.path.join(export_dir, "courthouse_indoor_zones.geojson")
out_html = os.path.join(export_dir, "observatory_map.html")

script_dir = os.path.dirname(os.path.abspath(__file__))
nodes_exporter = os.path.join(script_dir, "export_spatial_geojson.sh")
if os.path.exists(nodes_exporter):
    subprocess.run([nodes_exporter], check=False)

nodes_geojson = {"type": "FeatureCollection", "features": []}
if os.path.exists(nodes_path):
    with open(nodes_path, "r", encoding="utf-8") as f:
        nodes_geojson = json.load(f)

zones_geojson = {"type": "FeatureCollection", "features": []}
if os.path.exists(zones_path):
    with open(zones_path, "r", encoding="utf-8") as f:
        zones_geojson = json.load(f)

tile_host = "basemaps.cartocdn" + ".com"
cdn_host = "unpkg" + ".com"

html_doc = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
<title>SWAINJOHN Spatial Observatory — 434-Node GIS Viewer</title>
<link rel="stylesheet" href="https://{cdn_host}/leaflet@1.9.4/dist/leaflet.css" />
<script src="https://{cdn_host}/leaflet@1.9.4/dist/leaflet.js"></script>
<style>
  body {{ margin: 0; padding: 0; background: #07131c; color: #d8f3ff; font-family: monospace; }}
  #map {{ position: absolute; top: 54px; bottom: 0; width: 100%; }}
  .hud-bar {{
    position: fixed; top: 0; left: 0; right: 0; height: 54px; z-index: 1000;
    background: #0b1f2e; border-bottom: 1px solid #2ee59d;
    display: flex; align-items: center; justify-content: space-between;
    padding: 0 14px; box-sizing: border-box; gap: 8px; overflow-x: auto;
  }}
  .hud-title {{ font-weight: bold; color: #2ee59d; white-space: nowrap; font-size: 13px; }}
  .hud-stats {{ color: #7ce8ff; font-size: 11px; white-space: nowrap; }}
  .btn-group {{ display: flex; gap: 6px; }}
  button {{
    background: #103247; color: #d8f3ff; border: 1px solid #38d6f5;
    padding: 4px 8px; font-family: monospace; font-size: 11px; cursor: pointer; border-radius: 3px;
  }}
  button:hover {{ background: #1a4d6b; border-color: #2ee59d; }}
  .leaflet-popup-content-wrapper {{ background: #0b1f2e; color: #d8f3ff; border: 1px solid #2ee59d; font-family: monospace; font-size: 11px; }}
  .leaflet-popup-tip {{ background: #0b1f2e; }}
</style>
</head>
<body>
<div class="hud-bar">
  <div>
    <div class="hud-title">SWAINJOHN SPATIAL OBSERVATORY // REV13</div>
    <div class="hud-stats" id="statsLabel">Loading Spatial Records...</div>
  </div>
  <div class="btn-group">
    <button onclick="flySector(33.3806, -117.2511, 11)">Fallbrook / SD</button>
    <button onclick="flySector(33.2000, -117.2425, 18)">Vista Courthouse</button>
    <button onclick="flySector(32.7185, -117.1686, 17)">SD Central</button>
    <button onclick="flySector(33.9806, -117.3755, 17)">Riverside Hall</button>
    <button onclick="flySector(38.9072, -77.0369, 12)">Wash D.C.</button>
  </div>
</div>
<div id="map"></div>

<script>
const NODES_DATA = {json.dumps(nodes_geojson)};
const ZONES_DATA = {json.dumps(zones_geojson)};

const map = L.map('map').setView([33.35, -117.25], 9);

L.tileLayer('https://{{s}}.{tile_host}/dark_all/{{z}}/{{x}}/{{y}}{{r}}.png', {{
  attribution: '&copy; OpenStreetMap &copy; CARTO | SWAINJOHN RCE',
  maxZoom: 21
}}).addTo(map);

function nodeColor(jur) {{
  if (jur.startsWith('USCG')) return '#38d6f5';
  if (jur.startsWith('DOJ-OIG-FBI') || jur.startsWith('FED')) return '#ffb703';
  return '#2ee59d';
}}

const nodesLayer = L.geoJSON(NODES_DATA, {{
  pointToLayer: function(feature, latlng) {{
    return L.circleMarker(latlng, {{
      radius: 6,
      fillColor: nodeColor(feature.properties.jurisdiction || ''),
      color: '#07131c',
      weight: 1.5,
      opacity: 1,
      fillOpacity: 0.9
    }});
  }},
  onEachFeature: function(feature, layer) {{
    const p = feature.properties;
    layer.bindPopup(
      `<strong>${{feature.id}}</strong><br/>` +
      `Jurisdiction: ${{p.jurisdiction}}<br/>` +
      `Corridor: ${{p.corridor_name}}<br/>` +
      `Friction: ${{p.spatial_friction}} (Limit: 0.85)<br/>` +
      `RCE Verified: ${{p.rce_verified}}`
    );
  }}
}}).addTo(map);

function zoneStyle(zType) {{
  if (zType === 'THE_WELL') return {{ color: '#2ee59d', weight: 1.5, fillOpacity: 0.35 }};
  if (zType === 'BENCH_AREA') return {{ color: '#ff6b6b', weight: 1.5, fillOpacity: 0.45 }};
  return {{ color: '#38d6f5', weight: 1.5, fillOpacity: 0.35 }};
}}

const zonesLayer = L.geoJSON(ZONES_DATA, {{
  style: function(feature) {{
    return zoneStyle(feature.properties.zone_type);
  }},
  onEachFeature: function(feature, layer) {{
    const p = feature.properties;
    layer.bindPopup(
      `<strong>${{feature.id}}</strong><br/>` +
      `Courthouse: ${{p.courthouse_code}}<br/>` +
      `Courtroom: #${{p.courtroom_number}}<br/>` +
      `Zone Layer: ${{p.zone_type}}<br/>` +
      `RCE Verified: ${{p.rce_verified}}`
    );
  }}
}}).addTo(map);

L.control.layers(null, {{
  "Regional & Maritime Nodes": nodesLayer,
  "Courthouse Indoor GIS Polygons": zonesLayer
}}, {{ collapsed: false }}).addTo(map);

function flySector(lat, lon, zoom) {{
  map.flyTo([lat, lon], zoom, {{ duration: 1.2 }});
}}

const total = (NODES_DATA.features || []).length + (ZONES_DATA.features || []).length;
document.getElementById('statsLabel').textContent =
  `${{(NODES_DATA.features || []).length}} Regional Nodes + ${{(ZONES_DATA.features || []).length}} Courthouse Polygons = ${{total}} Total Verified Records`;
</script>
</body>
</html>
"""

with open(out_html, "w", encoding="utf-8") as f:
    f.write(html_doc)

print(f"[OK] Portable observatory map viewer written to: {out_html}")
