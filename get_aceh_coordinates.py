# Koordinat kabupaten dan kota di Aceh berdasarkan data geografis Indonesia
aceh_locations = [
    # 23 Kabupaten Aceh
    ('Aceh Barat', 4.4500, 96.1500),
    ('Aceh Barat Daya', 3.7500, 96.8500),
    ('Aceh Besar', 5.4000, 95.5000),  # Already exists
    ('Aceh Jaya', 4.6500, 95.6500),
    ('Aceh Selatan', 3.2000, 97.5000),  # Already exists
    ('Aceh Singkil', 2.4000, 97.7500),
    ('Aceh Tamiang', 4.2500, 98.1500),
    ('Aceh Tengah', 4.6000, 96.8000),
    ('Aceh Tenggara', 3.8000, 97.8000),
    ('Aceh Timur', 4.7500, 97.6500),
    ('Aceh Utara', 5.0000, 97.0000),  # Already exists
    ('Bener Meriah', 4.7500, 96.9000),
    ('Bireuen', 5.2000, 96.7000),
    ('Gayo Lues', 4.3000, 97.3000),
    ('Nagan Raya', 4.1500, 96.5500),
    ('Pidie', 5.1500, 95.9500),
    ('Pidie Jaya', 5.1000, 96.1500),
    ('Simeulue', 2.6000, 96.0000),
    
    # 5 Kota Aceh
    ('Banda Aceh', 5.5483, 95.3238),  # Already exists
    ('Sabang', 5.8947, 95.3197),      # Already exists
    ('Langsa', 4.4683, 97.9683),      # Already exists
    ('Lhokseumawe', 5.1801, 97.1507), # Already exists
    ('Subulussalam', 2.7667, 97.9500),
]

print("Daftar lengkap 28 kabupaten/kota Aceh dengan koordinat:")
print("="*60)

existing = ['Banda Aceh', 'Lhokseumawe', 'Sabang', 'Langsa', 'Aceh Besar', 'Aceh Selatan', 'Aceh Utara']
new_locations = []

for name, lat, lon in aceh_locations:
    status = "✅ Sudah ada" if name in existing else "🆕 BARU"
    print(f"{status} - {name}: ({lat:.4f}, {lon:.4f})")
    
    if name not in existing:
        new_locations.append((name, lat, lon))

print(f"\nTotal: {len(aceh_locations)} lokasi")
print(f"Yang sudah ada: {len(existing)}")
print(f"Yang perlu ditambah: {len(new_locations)}")

print("\n" + "="*60)
print("DART CODE untuk ditambah ke city_locator_service.dart:")
print("="*60)

for name, lat, lon in new_locations:
    print(f"    City('{name}', {lat:.4f}, {lon:.4f}, 'Aceh'),")
