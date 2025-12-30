import csv

# Koordinat sample dari Aceh
sample_coords = [
    (4.4473, 96.7307),  # rendah
    (3.8398, 96.8085),  # rendah
    (4.3701, 96.3116),  # tinggi
    (5.1801, 97.1507),  # Lhokseumawe area
    (4.4683, 97.9683),  # Langsa area
    (5.0000, 97.0000),  # Aceh Utara area
]

# Data kota Aceh dari city_locator_service.dart
aceh_cities = [
    ('Banda Aceh', 5.5483, 95.3238),
    ('Lhokseumawe', 5.1801, 97.1507),
    ('Sabang', 5.8947, 95.3197),
    ('Langsa', 4.4683, 97.9683),
    ('Aceh Besar', 5.4000, 95.5000),
    ('Aceh Selatan', 3.2000, 97.5000),
    ('Aceh Utara', 5.0000, 97.0000),
]

import math

def haversine(lat1, lon1, lat2, lon2):
    R = 6371.0
    dLat = math.radians(lat2 - lat1)
    dLon = math.radians(lon2 - lon1)
    a = math.sin(dLat/2)**2 + math.cos(math.radians(lat1)) * math.cos(math.radians(lat2)) * math.sin(dLon/2)**2
    c = 2 * math.atan2(math.sqrt(a), math.sqrt(1-a))
    return R * c

print("Mapping koordinat cluster ke kota terdekat:\n")
for coord in sample_coords:
    lat, lon = coord
    print(f"Koordinat: ({lat:.4f}, {lon:.4f})")
    
    # Find nearest city
    nearest = None
    min_dist = float('inf')
    
    for city in aceh_cities:
        name, city_lat, city_lon = city
        dist = haversine(lat, lon, city_lat, city_lon)
        if dist < min_dist:
            min_dist = dist
            nearest = name
    
    print(f"  -> Kota terdekat: {nearest} ({min_dist:.1f} km)")
    
    # Show all cities within 150km
    nearby = []
    for city in aceh_cities:
        name, city_lat, city_lon = city
        dist = haversine(lat, lon, city_lat, city_lon)
        if dist <= 150:
            nearby.append((name, dist))
    
    nearby.sort(key=lambda x: x[1])
    print(f"  -> Dalam radius 150km: {', '.join([f'{n} ({d:.0f}km)' for n, d in nearby])}")
    print()

print("\n" + "="*60)
print("ANALISIS: Kenapa Langsa, Aceh Utara, Lhokseumawe terus muncul?")
print("="*60)
print("\nKoordinat cluster banyak di area:")
print("- Lat 4.0-5.2 (area tengah Aceh)")
print("- Lon 96.3-98.0 (area timur Aceh)")
print("\nKota di area ini:")
print("- Lhokseumawe (5.18, 97.15)")
print("- Langsa (4.47, 97.97)")
print("- Aceh Utara (5.00, 97.00)")
print("\nSolusi:")
print("1. Tambah variasi koordinat cluster di area barat dan selatan Aceh")
print("2. Gunakan strategi grid-based selection untuk distribusi merata")
print("3. Tambah weight berdasarkan frekuensi kemunculan (avoid repeated cities)")
