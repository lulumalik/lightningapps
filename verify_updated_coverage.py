# Verify actual coverage by reading the updated city_locator_service.dart file

import re

# Read the updated city_locator_service.dart file
with open('lib/services/city_locator_service.dart', 'r', encoding='utf-8') as f:
    content = f.read()

# Extract all City entries using regex
city_pattern = r"City\('([^']+)',\s*[-\d.]+,\s*[-\d.]+,\s*'([^']+)'\)"
matches = re.findall(city_pattern, content)

# Group by province
provinces = {}
for city_name, province_name in matches:
    if province_name not in provinces:
        provinces[province_name] = []
    provinces[province_name].append(city_name)

# Expected totals (official counts)
expected_totals = {
    'Aceh': 28,  # 23 kabupaten + 5 kota
    'Sumatera Utara': 33,  # 25 kabupaten + 8 kota
    'Sumatera Barat': 19,  # 12 kabupaten + 7 kota
    'Riau': 12,  # 10 kabupaten + 2 kota
    'Kepulauan Riau': 7,  # 5 kabupaten + 2 kota
    'Jambi': 11,  # 9 kabupaten + 2 kota
    'Bengkulu': 10,  # 9 kabupaten + 1 kota
    'Sumatera Selatan': 17,  # 13 kabupaten + 4 kota
    'Lampung': 15,  # 13 kabupaten + 2 kota
    'Kepulauan Bangka Belitung': 7,  # 6 kabupaten + 1 kota
}

print("="*80)
print("VERIFIKASI COVERAGE SETELAH UPDATE")
print("="*80)
print()

total_actual = 0
total_expected = sum(expected_totals.values())
all_complete = True

for prov_name in sorted(expected_totals.keys()):
    actual_count = len(provinces.get(prov_name, []))
    expected_count = expected_totals[prov_name]
    
    coverage_pct = (actual_count / expected_count) * 100 if expected_count > 0 else 0
    status = "✅" if actual_count >= expected_count else "❌"
    
    if actual_count < expected_count:
        all_complete = False
    
    print(f"{status} {prov_name}:")
    print(f"   📊 Coverage: {actual_count}/{expected_count} ({coverage_pct:.1f}%)")
    
    if actual_count < expected_count:
        print(f"   ⚠️  Masih kurang {expected_count - actual_count} lokasi")
    elif actual_count > expected_count:
        print(f"   ✨ Ada {actual_count - expected_count} lokasi tambahan")
    else:
        print(f"   ✅ LENGKAP!")
    
    # Show first few cities as sample
    cities = provinces.get(prov_name, [])
    if cities:
        sample = cities[:5]
        print(f"   📋 Sample: {', '.join(sample)}{'...' if len(cities) > 5 else ''}")
    
    total_actual += actual_count
    print()

print("="*80)
print("SUMMARY:")
print("="*80)
print(f"Total kabupaten/kota sekarang: {total_actual}")
print(f"Total yang diharapkan: {total_expected}")
print(f"Coverage keseluruhan: {(total_actual/total_expected)*100:.1f}%")

if all_complete:
    print("🎉 SEMUA PROVINSI SUMATRA SUDAH LENGKAP 100%!")
    print("🚀 Sistem anti-repetition akan bekerja optimal dengan database yang lengkap!")
else:
    missing_total = total_expected - total_actual
    print(f"⚠️  Masih kurang {missing_total} kabupaten/kota")

print("\n" + "="*80)
