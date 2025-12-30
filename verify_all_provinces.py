import json
import csv

# Load GeoJSON
with open('assets/data/38 Provinsi Indonesia - Provinsi.json', encoding='utf-8') as f:
    data = json.load(f)

# Load cluster data
with open('assets/data/lightning_clusters.csv') as f:
    reader = csv.DictReader(f)
    clusters = [(float(row['latitude']), float(row['longitude']), row['cluster3_label']) 
                for row in reader]

# Provinsi Sumatra
sumatra_provinces = [
    'Aceh',
    'Sumatera Utara',
    'Sumatera Barat',
    'Riau',
    'Kepulauan Riau',
    'Jambi',
    'Bengkulu',
    'Sumatera Selatan',
    'Lampung',
    'Kepulauan Bangka Belitung'
]

print("="*70)
print("VERIFIKASI DISTRIBUSI CLUSTER UNTUK SEMUA PROVINSI SUMATRA")
print("="*70)
print()

for prov_name in sumatra_provinces:
    # Find province in GeoJSON
    prov_features = [feat for feat in data['features'] 
                     if prov_name.lower() in feat['properties']['PROVINSI'].lower()]
    
    if not prov_features:
        print(f"⚠️  {prov_name}: Tidak ditemukan di GeoJSON")
        continue
    
    prov = prov_features[0]
    
    # Extract coordinates
    coords = []
    geom = prov['geometry']
    if geom['type'] == 'MultiPolygon':
        for poly in geom['coordinates']:
            coords.extend(poly[0])
    else:
        coords = geom['coordinates'][0]
    
    lats = [c[1] for c in coords]
    lons = [c[0] for c in coords]
    
    min_lat, max_lat = min(lats), max(lats)
    min_lon, max_lon = min(lons), max(lons)
    
    # Count clusters in province bounds (with buffer)
    buffer = 0.5
    prov_clusters = [c for c in clusters 
                     if (min_lat - buffer) <= c[0] <= (max_lat + buffer) 
                     and (min_lon - buffer) <= c[1] <= (max_lon + buffer)]
    
    rendah = sum(1 for c in prov_clusters if c[2] == 'rendah')
    sedang = sum(1 for c in prov_clusters if c[2] == 'sedang')
    tinggi = sum(1 for c in prov_clusters if c[2] == 'tinggi')
    
    status = "✅" if len(prov_clusters) > 50 else "⚠️" if len(prov_clusters) > 20 else "❌"
    
    print(f"{status} {prov_name}")
    print(f"   Bounds: Lat {min_lat:.2f}-{max_lat:.2f}, Lon {min_lon:.2f}-{max_lon:.2f}")
    print(f"   Clusters: {len(prov_clusters)} total (R:{rendah}, S:{sedang}, T:{tinggi})")
    print()

print("="*70)
print("KESIMPULAN:")
print("✅ = Cukup data (>50 cluster)")
print("⚠️  = Data terbatas (20-50 cluster)")
print("❌ = Data sangat terbatas (<20 cluster)")
print("="*70)
