import json

# Load GeoJSON
with open('assets/data/38 Provinsi Indonesia - Provinsi.json', encoding='utf-8') as f:
    data = json.load(f)

# Find Aceh
aceh = [feat for feat in data['features'] if 'Aceh' in feat['properties']['PROVINSI']][0]

# Extract coordinates
coords = []
geom = aceh['geometry']
if geom['type'] == 'MultiPolygon':
    for poly in geom['coordinates']:
        coords.extend(poly[0])
else:
    coords = geom['coordinates'][0]

lats = [c[1] for c in coords]
lons = [c[0] for c in coords]

print(f"Provinsi: {aceh['properties']['PROVINSI']}")
print(f"Lat: {min(lats):.4f} to {max(lats):.4f}")
print(f"Lon: {min(lons):.4f} to {max(lons):.4f}")
print(f"Center approx: ({sum(lats)/len(lats):.4f}, {sum(lons)/len(lons):.4f})")

# Check cluster distribution in Aceh bounds
import csv
with open('assets/data/lightning_clusters.csv') as f:
    reader = csv.DictReader(f)
    clusters = [(float(row['latitude']), float(row['longitude']), row['cluster3_label']) 
                for row in reader]

# Filter by Aceh bounds
min_lat, max_lat = min(lats), max(lats)
min_lon, max_lon = min(lons), max(lons)

aceh_clusters = [c for c in clusters 
                 if min_lat <= c[0] <= max_lat and min_lon <= c[1] <= max_lon]

print(f"\nClusters in Aceh bounds: {len(aceh_clusters)}")
print(f"Rendah: {sum(1 for c in aceh_clusters if c[2]=='rendah')}")
print(f"Sedang: {sum(1 for c in aceh_clusters if c[2]=='sedang')}")
print(f"Tinggi: {sum(1 for c in aceh_clusters if c[2]=='tinggi')}")

# Show sample coordinates
print("\nSample cluster coordinates in Aceh:")
for i, c in enumerate(aceh_clusters[:10]):
    print(f"  {i+1}. ({c[0]:.4f}, {c[1]:.4f}) - {c[2]}")
