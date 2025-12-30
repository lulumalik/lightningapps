# Generate all missing cities/kabupaten for Sumatra provinces with coordinates

missing_locations = {
    'Sumatera Utara': [
        # 25 missing kabupaten
        ('Asahan', 2.9833, 99.6167),
        ('Batubara', 3.0500, 99.5167),
        ('Dairi', 2.8833, 98.2333),
        ('Deli Serdang', 3.5333, 98.6667),
        ('Humbang Hasundutan', 2.3167, 98.5000),
        ('Karo', 3.1000, 98.5000),
        ('Labuhanbatu', 2.1500, 100.1000),
        ('Labuhanbatu Selatan', 1.8500, 100.2500),
        ('Labuhanbatu Utara', 2.3500, 99.9000),
        ('Langkat', 3.7833, 98.0833),
        ('Mandailing Natal', 0.7500, 99.2500),
        ('Nias', 1.2000, 97.6000),
        ('Nias Barat', 1.1167, 97.3833),
        ('Nias Selatan', 0.7000, 97.8000),
        ('Nias Utara', 1.4000, 97.1500),
        ('Padang Lawas', 1.2500, 99.7500),
        ('Padang Lawas Utara', 1.5000, 99.5000),
        ('Pakpak Bharat', 2.6167, 98.2500),
        ('Samosir', 2.6500, 98.7000),
        ('Serdang Bedagai', 3.3667, 99.1167),
        ('Simalungun', 2.9500, 99.0000),
        ('Tapanuli Selatan', 1.5500, 99.2000),
        ('Tapanuli Tengah', 1.9167, 98.6667),
        ('Tapanuli Utara', 2.0167, 99.0667),
        ('Toba Samosir', 2.3333, 99.0667),
    ],
    'Sumatera Barat': [
        # 12 missing
        ('Agam', -0.2333, 100.2000),
        ('Dharmasraya', -1.1000, 101.6500),
        ('Kepulauan Mentawai', -2.0833, 99.6500),
        ('Lima Puluh Kota', -0.0167, 100.5167),
        ('Padang Pariaman', -0.6167, 100.1167),
        ('Pasaman', 0.4167, 99.9333),
        ('Pasaman Barat', 0.1833, 99.6167),
        ('Pesisir Selatan', -1.7833, 100.7833),
        ('Sijunjung', -0.6833, 101.0167),
        ('Solok Selatan', -1.4167, 101.3167),
        ('Tanah Datar', -0.4833, 100.5167),
        ('Sawahlunto', -0.6742, 100.7800),  # Kota
    ],
    'Riau': [
        # 6 missing
        ('Indragiri Hilir', -0.3500, 103.2500),
        ('Indragiri Hulu', -0.6167, 102.6000),
        ('Kuantan Singingi', -0.4667, 101.4667),
        ('Pelalawan', 0.3167, 102.2500),
        ('Rokan Hulu', 0.8500, 100.4833),
        ('Meranti', 1.1167, 103.3167),
    ],
    'Kepulauan Riau': [
        # 3 missing
        ('Kepulauan Anambas', 3.0167, 106.1833),
        ('Lingga', -0.2000, 104.6167),
        ('Natuna', 3.9667, 108.2167),
    ],
    'Jambi': [
        # 7 missing
        ('Bungo', -1.5833, 101.9167),
        ('Kerinci', -2.0833, 101.5000),
        ('Merangin', -2.1667, 101.7000),
        ('Sarolangun', -2.2833, 102.6167),
        ('Tanjung Jabung Timur', -1.0500, 103.6667),
        ('Tebo', -1.4167, 102.4167),
        ('Sungai Penuh', -2.0633, 101.3928),  # Kota
    ],
    'Bengkulu': [
        # 7 missing
        ('Bengkulu Tengah', -3.5000, 102.2500),
        ('Bengkulu Utara', -2.6167, 101.9833),
        ('Kaur', -4.6167, 103.4167),
        ('Lebong', -3.1833, 102.1833),
        ('Mukomuko', -2.5833, 101.0833),
        ('Rejang Lebong', -3.4500, 102.5167),
        ('Seluma', -4.0833, 102.5167),
    ],
    'Sumatera Selatan': [
        # 13 missing
        ('Banyuasin', -2.1833, 104.7500),
        ('Empat Lawang', -3.8000, 103.4167),
        ('Lahat', -3.7833, 103.5500),
        ('Muara Enim', -3.6167, 103.9167),
        ('Musi Rawas', -2.9167, 103.0833),
        ('Musi Rawas Utara', -2.4333, 102.6167),
        ('Ogan Ilir', -3.4500, 104.5833),
        ('Ogan Komering Ulu', -4.5167, 103.9833),
        ('Ogan Komering Ulu Selatan', -4.8500, 103.7167),
        ('Ogan Komering Ulu Timur', -4.1833, 104.3833),
        ('Penukal Abab Lematang Ilir', -3.3500, 104.0833),
        ('Pagar Alam', -4.0400, 103.2300),  # Kota
        ('Lubuk Linggau', -3.3047, 102.8586),  # Kota
    ],
    'Lampung': [
        # 11 missing
        ('Lampung Barat', -5.0833, 104.2833),
        ('Lampung Tengah', -4.8167, 105.2833),
        ('Lampung Timur', -4.8500, 105.6500),
        ('Lampung Utara', -4.8167, 104.6833),
        ('Mesuji', -3.4167, 105.4167),
        ('Pesawaran', -5.4167, 105.0833),
        ('Pesisir Barat', -5.6500, 103.9833),
        ('Pringsewu', -5.3583, 104.9750),
        ('Tanggamus', -5.4667, 104.6333),
        ('Tulang Bawang Barat', -4.0167, 105.1833),
        ('Way Kanan', -4.2333, 104.5833),
    ],
    'Kepulauan Bangka Belitung': [
        # 2 missing
        ('Bangka Tengah', -2.6167, 106.1500),
        ('Belitung Timur', -2.8500, 108.2167),
    ]
}

print("="*70)
print("GENERATING DART CODE FOR ALL MISSING CITIES/KABUPATEN")
print("="*70)
print()

total_added = 0

for province, locations in missing_locations.items():
    print(f"// {province} - Tambahan {len(locations)} lokasi")
    
    for name, lat, lon in locations:
        print(f"    City('{name}', {lat:.4f}, {lon:.4f}, '{province}'),")
        total_added += 1
    
    print()

print("="*70)
print(f"TOTAL YANG DITAMBAHKAN: {total_added} kabupaten/kota")
print("="*70)

# Verification summary
verification_data = {
    'Aceh': 28,  # Already complete
    'Sumatera Utara': 8 + 25,
    'Sumatera Barat': 6 + 12, 
    'Riau': 6 + 6,
    'Kepulauan Riau': 4 + 3,
    'Jambi': 4 + 7,
    'Bengkulu': 3 + 7,
    'Sumatera Selatan': 4 + 13,
    'Lampung': 4 + 11,
    'Kepulauan Bangka Belitung': 5 + 2
}

print("VERIFIKASI COVERAGE SETELAH PENAMBAHAN:")
for prov, total in verification_data.items():
    print(f"- {prov}: {total} kabupaten/kota")

total_all = sum(verification_data.values())
print(f"\nTOTAL SELURUH SUMATRA: {total_all} kabupaten/kota")
