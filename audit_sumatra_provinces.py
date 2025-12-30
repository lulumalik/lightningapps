# Audit coverage kabupaten/kota untuk semua provinsi Sumatra

# Data resmi kabupaten/kota per provinsi Sumatra
sumatra_complete_data = {
    'Aceh': {
        'kabupaten': [
            'Aceh Barat', 'Aceh Barat Daya', 'Aceh Besar', 'Aceh Jaya', 'Aceh Selatan', 
            'Aceh Singkil', 'Aceh Tamiang', 'Aceh Tengah', 'Aceh Tenggara', 'Aceh Timur', 
            'Aceh Utara', 'Bener Meriah', 'Bireuen', 'Gayo Lues', 'Nagan Raya', 
            'Pidie', 'Pidie Jaya', 'Simeulue'
        ],
        'kota': [
            'Banda Aceh', 'Sabang', 'Langsa', 'Lhokseumawe', 'Subulussalam'
        ]
    },
    'Sumatera Utara': {
        'kabupaten': [
            'Asahan', 'Batubara', 'Dairi', 'Deli Serdang', 'Humbang Hasundutan',
            'Karo', 'Labuhanbatu', 'Labuhanbatu Selatan', 'Labuhanbatu Utara', 
            'Langkat', 'Mandailing Natal', 'Nias', 'Nias Barat', 'Nias Selatan', 
            'Nias Utara', 'Padang Lawas', 'Padang Lawas Utara', 'Pakpak Bharat', 
            'Samosir', 'Serdang Bedagai', 'Simalungun', 'Tapanuli Selatan', 
            'Tapanuli Tengah', 'Tapanuli Utara', 'Toba Samosir'
        ],
        'kota': [
            'Medan', 'Binjai', 'Tebing Tinggi', 'Pematang Siantar', 'Tanjung Balai', 
            'Sibolga', 'Padang Sidempuan', 'Gunung Sitoli'
        ]
    },
    'Sumatera Barat': {
        'kabupaten': [
            'Agam', 'Dharmasraya', 'Kepulauan Mentawai', 'Lima Puluh Kota', 
            'Padang Pariaman', 'Pasaman', 'Pasaman Barat', 'Pesisir Selatan', 
            'Sijunjung', 'Solok', 'Solok Selatan', 'Tanah Datar'
        ],
        'kota': [
            'Padang', 'Bukittinggi', 'Padang Panjang', 'Pariaman', 'Payakumbuh', 
            'Sawahlunto', 'Solok'
        ]
    },
    'Riau': {
        'kabupaten': [
            'Bengkalis', 'Indragiri Hilir', 'Indragiri Hulu', 'Kampar', 'Kuantan Singingi', 
            'Pelalawan', 'Rokan Hilir', 'Rokan Hulu', 'Siak', 'Meranti'
        ],
        'kota': [
            'Pekanbaru', 'Dumai'
        ]
    },
    'Kepulauan Riau': {
        'kabupaten': [
            'Bintan', 'Karimun', 'Kepulauan Anambas', 'Lingga', 'Natuna'
        ],
        'kota': [
            'Batam', 'Tanjung Pinang'
        ]
    },
    'Jambi': {
        'kabupaten': [
            'Batanghari', 'Bungo', 'Kerinci', 'Merangin', 'Muaro Jambi', 
            'Sarolangun', 'Tanjung Jabung Barat', 'Tanjung Jabung Timur', 'Tebo'
        ],
        'kota': [
            'Jambi', 'Sungai Penuh'
        ]
    },
    'Bengkulu': {
        'kabupaten': [
            'Bengkulu Selatan', 'Bengkulu Tengah', 'Bengkulu Utara', 'Kaur', 
            'Kepahiang', 'Lebong', 'Mukomuko', 'Rejang Lebong', 'Seluma'
        ],
        'kota': [
            'Bengkulu'
        ]
    },
    'Sumatera Selatan': {
        'kabupaten': [
            'Banyuasin', 'Empat Lawang', 'Lahat', 'Muara Enim', 'Musi Banyuasin', 
            'Musi Rawas', 'Musi Rawas Utara', 'Ogan Ilir', 'Ogan Komering Ilir', 
            'Ogan Komering Ulu', 'Ogan Komering Ulu Selatan', 'Ogan Komering Ulu Timur', 
            'Penukal Abab Lematang Ilir'
        ],
        'kota': [
            'Palembang', 'Pagar Alam', 'Lubuk Linggau', 'Prabumulih'
        ]
    },
    'Lampung': {
        'kabupaten': [
            'Lampung Barat', 'Lampung Selatan', 'Lampung Tengah', 'Lampung Timur', 
            'Lampung Utara', 'Mesuji', 'Pesawaran', 'Pesisir Barat', 'Pringsewu', 
            'Tanggamus', 'Tulang Bawang', 'Tulang Bawang Barat', 'Way Kanan'
        ],
        'kota': [
            'Bandar Lampung', 'Metro'
        ]
    },
    'Kepulauan Bangka Belitung': {
        'kabupaten': [
            'Bangka', 'Bangka Barat', 'Bangka Selatan', 'Bangka Tengah', 
            'Belitung', 'Belitung Timur'
        ],
        'kota': [
            'Pangkal Pinang'
        ]
    }
}

# Data yang sudah ada di aplikasi (dari city_locator_service.dart)
current_coverage = {
    'Aceh': [
        'Banda Aceh', 'Sabang', 'Langsa', 'Lhokseumawe', 'Subulussalam',  # kota
        'Aceh Barat', 'Aceh Barat Daya', 'Aceh Besar', 'Aceh Jaya', 'Aceh Selatan', 
        'Aceh Singkil', 'Aceh Tamiang', 'Aceh Tengah', 'Aceh Tenggara', 'Aceh Timur',
        'Aceh Utara', 'Bener Meriah', 'Bireuen', 'Gayo Lues', 'Nagan Raya', 
        'Pidie', 'Pidie Jaya', 'Simeulue'  # kabupaten
    ],
    'Sumatera Utara': [
        'Medan', 'Binjai', 'Tebing Tinggi', 'Pematang Siantar', 'Tanjung Balai', 
        'Sibolga', 'Padang Sidempuan', 'Gunung Sitoli'
    ],
    'Sumatera Barat': [
        'Padang', 'Bukittinggi', 'Padang Panjang', 'Pariaman', 'Payakumbuh', 'Solok'
    ],
    'Riau': [
        'Pekanbaru', 'Dumai', 'Kampar', 'Rokan Hilir', 'Siak', 'Bengkalis'
    ],
    'Kepulauan Riau': [
        'Batam', 'Tanjung Pinang', 'Bintan', 'Karimun'
    ],
    'Jambi': [
        'Jambi', 'Muaro Jambi', 'Batanghari', 'Tanjung Jabung Barat'
    ],
    'Bengkulu': [
        'Bengkulu', 'Bengkulu Selatan', 'Kepahiang'
    ],
    'Sumatera Selatan': [
        'Palembang', 'Prabumulih', 'Musi Banyuasin', 'Ogan Komering Ilir'
    ],
    'Lampung': [
        'Bandar Lampung', 'Metro', 'Lampung Selatan', 'Tulang Bawang'
    ],
    'Kepulauan Bangka Belitung': [
        'Pangkal Pinang', 'Bangka', 'Bangka Barat', 'Bangka Selatan', 'Belitung'
    ]
}

print("="*80)
print("AUDIT COVERAGE KABUPATEN/KOTA PROVINSI SUMATRA")
print("="*80)
print()

total_missing = 0
provinces_to_update = {}

for prov_name, official_data in sumatra_complete_data.items():
    print(f"🗺️  {prov_name}:")
    
    # Combine official kabupaten and kota
    official_all = official_data['kabupaten'] + official_data['kota']
    current_all = current_coverage.get(prov_name, [])
    
    # Find missing
    missing = [loc for loc in official_all if loc not in current_all]
    
    # Stats
    total_official = len(official_all)
    total_current = len(current_all)
    total_missing_prov = len(missing)
    
    coverage_pct = (total_current / total_official) * 100 if total_official > 0 else 0
    
    print(f"   📊 Coverage: {total_current}/{total_official} ({coverage_pct:.1f}%)")
    print(f"   ✅ Ada: {total_current}")
    print(f"   ❌ Kurang: {total_missing_prov}")
    
    if missing:
        print(f"   🆕 Yang perlu ditambah:")
        for loc in missing:
            location_type = "Kota" if loc in official_data['kota'] else "Kabupaten"
            print(f"      - {loc} ({location_type})")
        
        provinces_to_update[prov_name] = {
            'missing': missing,
            'official_data': official_data
        }
    
    print()
    total_missing += total_missing_prov

print("="*80)
print(f"SUMMARY: {total_missing} lokasi perlu ditambahkan di {len(provinces_to_update)} provinsi")
print("="*80)

if provinces_to_update:
    print("\nPROVINSI YANG PERLU UPDATE:")
    for prov_name, data in provinces_to_update.items():
        print(f"- {prov_name}: {len(data['missing'])} lokasi")
else:
    print("\n✅ SEMUA PROVINSI SUDAH LENGKAP!")
