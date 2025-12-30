import re

# Read the current file
with open('lib/services/city_locator_service.dart', 'r', encoding='utf-8') as f:
    content = f.read()

# Extract all City entries
city_pattern = r"City\('([^']+)',\s*[-\d.]+,\s*[-\d.]+,\s*'([^']+)'\)"
matches = re.findall(city_pattern, content)

# Group by province and remove duplicates
provinces = {}
duplicates = []
all_cities = []

for city_name, province_name in matches:
    # Check for duplicates
    city_key = f"{city_name}|{province_name}"
    if city_key in all_cities:
        duplicates.append((city_name, province_name))
    else:
        all_cities.append(city_key)
    
    if province_name not in provinces:
        provinces[province_name] = set()
    provinces[province_name].add(city_name)

# Convert sets to lists for counting
for prov in provinces:
    provinces[prov] = list(provinces[prov])

print("="*80)
print("FINAL VERIFICATION - COMPLETE SUMATRA COVERAGE")
print("="*80)

# Official targets
targets = {
    'Aceh': 28, 'Sumatera Utara': 33, 'Sumatera Barat': 19,
    'Riau': 12, 'Kepulauan Riau': 7, 'Jambi': 11,
    'Bengkulu': 10, 'Sumatera Selatan': 17, 'Lampung': 15,
    'Kepulauan Bangka Belitung': 7
}

total_actual = 0
total_target = sum(targets.values())
complete_provinces = 0

for prov_name in sorted(targets.keys()):
    actual = len(provinces.get(prov_name, []))
    target = targets[prov_name]
    
    status = "✅" if actual >= target else "❌"
    percentage = (actual / target * 100) if target > 0 else 0
    
    print(f"{status} {prov_name}: {actual}/{target} ({percentage:.1f}%)")
    
    if actual >= target:
        complete_provinces += 1
    
    total_actual += actual

print("\n" + "="*50)
print("SUMMARY:")
print(f"✅ Provinsi lengkap: {complete_provinces}/10")
print(f"📊 Total kabupaten/kota: {total_actual}/{total_target} ({total_actual/total_target*100:.1f}%)")

if duplicates:
    print(f"\n⚠️  Found {len(duplicates)} duplicates:")
    for city, prov in duplicates[:5]:
        print(f"   - {city} ({prov})")

if total_actual >= total_target:
    print("\n🎉 MISI SELESAI!")
    print("🚀 Semua 10 provinsi Sumatra sudah memiliki data kabupaten/kota lengkap!")
    print("💡 Anti-repetition mechanism akan bekerja optimal dengan database ini!")
else:
    missing = total_target - total_actual
    print(f"\n⚠️  Still missing {missing} locations")

print("="*80)
