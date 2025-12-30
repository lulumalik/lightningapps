import re

# Official complete data for comparison
official_data = {
    'Aceh': {
        'kota': ['Banda Aceh', 'Sabang', 'Langsa', 'Lhokseumawe', 'Subulussalam'],
        'kabupaten': [
            'Aceh Barat', 'Aceh Barat Daya', 'Aceh Besar', 'Aceh Jaya', 'Aceh Selatan', 
            'Aceh Singkil', 'Aceh Tamiang', 'Aceh Tengah', 'Aceh Tenggara', 'Aceh Timur', 
            'Aceh Utara', 'Bener Meriah', 'Bireuen', 'Gayo Lues', 'Nagan Raya', 
            'Pidie', 'Pidie Jaya', 'Simeulue'
        ]
    },
    'Sumatera Barat': {
        'kota': ['Padang', 'Bukittinggi', 'Padang Panjang', 'Pariaman', 'Payakumbuh', 'Sawahlunto', 'Solok'],
        'kabupaten': [
            'Agam', 'Dharmasraya', 'Kepulauan Mentawai', 'Lima Puluh Kota', 'Padang Pariaman',
            'Pasaman', 'Pasaman Barat', 'Pesisir Selatan', 'Sijunjung', 'Solok Selatan', 'Tanah Datar'
        ]
    }
}

# Read current file
with open('lib/services/city_locator_service.dart', 'r', encoding='utf-8') as f:
    content = f.read()

# Extract all cities per province
city_pattern = r"City\('([^']+)',\s*[-\d.]+,\s*[-\d.]+,\s*'([^']+)'\)"
matches = re.findall(city_pattern, content)

current_cities = {}
for city_name, province_name in matches:
    if province_name not in current_cities:
        current_cities[province_name] = []
    current_cities[province_name].append(city_name)

print("="*70)
print("DETAILED ANALYSIS - EXACT MISSING LOCATIONS")
print("="*70)

total_missing = 0

for prov_name in ['Aceh', 'Sumatera Barat']:
    print(f"\n🔍 {prov_name}:")
    
    # Get expected vs actual
    expected_all = official_data[prov_name]['kota'] + official_data[prov_name]['kabupaten']
    actual_all = current_cities.get(prov_name, [])
    
    expected_set = set(expected_all)
    actual_set = set(actual_all)
    
    missing = expected_set - actual_set
    extra = actual_set - expected_set
    
    print(f"   Expected: {len(expected_all)} locations")
    print(f"   Actual: {len(actual_all)} locations")
    
    if missing:
        print(f"   ❌ MISSING ({len(missing)}):")
        for loc in sorted(missing):
            location_type = "Kota" if loc in official_data[prov_name]['kota'] else "Kabupaten"
            print(f"      - {loc} ({location_type})")
        total_missing += len(missing)
    
    if extra:
        print(f"   ➕ EXTRA/TYPO ({len(extra)}):")
        for loc in sorted(extra):
            print(f"      + {loc}")
    
    if not missing and not extra:
        print(f"   ✅ PERFECT MATCH!")

print(f"\n📊 Total still missing: {total_missing}")

# Show first few current entries for context
print(f"\nCurrent Aceh entries (first 10):")
aceh_current = current_cities.get('Aceh', [])
for i, city in enumerate(aceh_current[:10]):
    print(f"   {i+1}. {city}")

print("="*70)
