import re

# Read the current file to see exactly what we have
with open('lib/services/city_locator_service.dart', 'r', encoding='utf-8') as f:
    content = f.read()

# Extract all City entries
city_pattern = r"City\('([^']+)',\s*[-\d.]+,\s*[-\d.]+,\s*'([^']+)'\)"
matches = re.findall(city_pattern, content)

# Group by province
current_data = {}
for city_name, province_name in matches:
    if province_name not in current_data:
        current_data[province_name] = []
    current_data[province_name].append(city_name)

# Expected complete data
expected_data = {
    'Aceh': [
        # Kota (5)
        'Banda Aceh', 'Sabang', 'Langsa', 'Lhokseumawe', 'Subulussalam',
        # Kabupaten (23) 
        'Aceh Barat', 'Aceh Barat Daya', 'Aceh Besar', 'Aceh Jaya', 'Aceh Selatan',
        'Aceh Singkil', 'Aceh Tamiang', 'Aceh Tengah', 'Aceh Tenggara', 'Aceh Timur',
        'Aceh Utara', 'Bener Meriah', 'Bireuen', 'Gayo Lues', 'Nagan Raya',
        'Pidie', 'Pidie Jaya', 'Simeulue'
    ],
    'Sumatera Barat': [
        # Kota (7)
        'Padang', 'Bukittinggi', 'Padang Panjang', 'Pariaman', 'Payakumbuh', 'Sawahlunto', 'Solok',
        # Kabupaten (12)
        'Agam', 'Dharmasraya', 'Kepulauan Mentawai', 'Lima Puluh Kota', 'Padang Pariaman',
        'Pasaman', 'Pasaman Barat', 'Pesisir Selatan', 'Sijunjung', 'Solok Selatan', 'Tanah Datar'
    ]
}

print("="*70)
print("MENCARI LOKASI YANG MASIH KURANG")
print("="*70)

for prov_name in ['Aceh', 'Sumatera Barat']:
    current = set(current_data.get(prov_name, []))
    expected = set(expected_data[prov_name])
    
    missing = expected - current
    extra = current - expected
    
    print(f"\n🗺️  {prov_name}:")
    print(f"   Current: {len(current)} locations")
    print(f"   Expected: {len(expected)} locations")
    
    if missing:
        print(f"   ❌ MISSING ({len(missing)}):")
        for loc in sorted(missing):
            print(f"      - {loc}")
    
    if extra:
        print(f"   ➕ EXTRA ({len(extra)}):")
        for loc in sorted(extra):
            print(f"      + {loc}")
    
    if not missing and not extra:
        print(f"   ✅ COMPLETE!")

print("\n" + "="*70)
