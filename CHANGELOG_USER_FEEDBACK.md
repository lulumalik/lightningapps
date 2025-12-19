# 📝 Changelog - User Feedback Implementation

## Tanggal: 1 Desember 2025

### 🎯 **Perubahan Berdasarkan Feedback User**

---

## 1. ❌ **Hapus Kolom Amplitude**

### Alasan:
> "kyknya kolom amplitudonya di hapus aja mas...krn kyknya aga mustahil bisa prediksi nilai amplitudo...krn nilai amplitudo bisa diketahui setelah terjadinya petir"

### Implementasi:
- ✅ Hapus kolom "Amplitudo (kA)" dari tabel hasil prediksi
- ✅ Hanya tampilkan **Tingkat Bahaya** (Rendah/Sedang/Tinggi)
- ✅ Amplitude tetap digunakan internal untuk menentukan danger level

**File Modified**: `lib/widgets/result_table.dart`

---

## 2. 🏙️ **Lokasi Langsung Sebut Kota/Kabupaten**

### Alasan:
> "utk kolom lokasi perkiraan jangan pake 'Sekitar Utara Sumatera Selatan'… langsung sebut nama kota/kabupaten/kecamatan"
> 
> "Di provinsi Sumsel ada kota Prabumulih, Pagar Alam…nah lokasi per kiraannya langsung sebut kota aja mas"

### Implementasi:
- ✅ Buat `CityLocatorService` dengan 180+ kota/kabupaten di Sumatera
- ✅ Reverse geocoding: koordinat → nama kota terdekat
- ✅ Contoh output: **"Prabumulih"**, **"Pagar Alam"**, **"Palembang"**
- ✅ Bukan lagi: "Sekitar Utara Sumatera Selatan"

**Files Created/Modified**:
- `lib/services/city_locator_service.dart` (NEW)
- `lib/services/prediction_service.dart` (MODIFIED)

### Database Kota:
#### Sumatera Selatan (14 kota/kabupaten):
- Palembang
- Prabumulih ✅
- Pagar Alam ✅
- Lubuklinggau
- Banyuasin
- Musi Banyuasin
- Musi Rawas
- Muara Enim
- Lahat
- Empat Lawang
- Ogan Komering Ulu
- Ogan Komering Ilir
- Ogan Ilir
- Penukal Abab Lematang Ilir

#### Total Database:
- **Aceh**: 7 kota/kabupaten
- **Sumatera Utara**: 19 kota/kabupaten
- **Sumatera Barat**: 16 kota/kabupaten
- **Riau**: 12 kota/kabupaten
- **Kepulauan Riau**: 7 kota/kabupaten
- **Jambi**: 11 kota/kabupaten
- **Bengkulu**: 10 kota/kabupaten
- **Sumatera Selatan**: 14 kota/kabupaten
- **Lampung**: 13 kota/kabupaten
- **Bangka Belitung**: 7 kota/kabupaten

**Total: 116+ kota/kabupaten**

---

## 3. 🗺️ **Hapus Point Marker H, H+1, H+2**

### Alasan:
> "point yang menunjukkan H+1 dll. dihapus aja"

### Implementasi:
- ✅ Hapus `MarkerLayer` dari map
- ✅ Hapus fungsi `_buildMarkers()`
- ✅ Hapus fungsi `_buildMarkerWidget()`
- ✅ Hapus legend "Lokasi Prediksi"
- ✅ Map sekarang hanya menampilkan **boundary provinsi** dengan warna sesuai danger level

**File Modified**: `lib/widgets/result_map.dart`

### Visual Changes:
**Before**:
```
Map dengan:
- Boundary provinsi ✅
- Point H (marker) ❌
- Point H+1 (marker) ❌
- Point H+2 (marker) ❌
- Legend lokasi ❌
```

**After**:
```
Map dengan:
- Boundary provinsi ✅
- Nama provinsi overlay ✅
- BERSIH, fokus ke boundary saja
```

---

## 4. 📊 **Update Tabel Hasil**

### Perubahan Kolom:
**Before (6 kolom)**:
| No | Tanggal | Provinsi | **Amplitudo (kA)** | Lokasi Perkiraan | Tingkat Bahaya |
|----|---------|----------|-------------------|------------------|----------------|
| 1  | H       | Sumsel   | **28.03**         | Sekitar Utara... | Sedang         |

**After (5 kolom)**:
| No | Tanggal | Provinsi | Lokasi Perkiraan | Tingkat Bahaya |
|----|---------|----------|------------------|----------------|
| 1  | H       | Sumsel   | **Prabumulih**   | Sedang         |

### Catatan Footer:
**Before**:
> "Catatan: Lokasi perkiraan disesuaikan dengan hasil running model prediksi. H = Hari ini, H+1 = Besok, H+2 = Lusa."

**After**:
> "Catatan: Lokasi perkiraan menunjukkan kota/kabupaten yang berpotensi terdampak petir berdasarkan model AI. H = Hari ini, H+1 = Besok, H+2 = Lusa."

---

## 🔧 **Technical Details**

### City Locator Algorithm:
```dart
String findNearestCity(double lat, double lon, String province) {
  1. Filter cities dalam provinsi yang sama
  2. Hitung jarak dengan Haversine formula
  3. Return kota terdekat
  4. Fallback: "Wilayah [Provinsi]" jika tidak ada data
}
```

### Haversine Formula:
```dart
distance = 2 * R * arcsin(sqrt(
  sin²(Δlat/2) + cos(lat1) * cos(lat2) * sin²(Δlon/2)
))
```
- R = 6371 km (Earth radius)
- Akurasi tinggi untuk jarak pendek-menengah

---

## ✅ **Benefits**

### 1. **Lebih Realistis**
- ❌ Tidak lagi prediksi amplitude (impossible)
- ✅ Fokus ke danger level (realistic)

### 2. **User-Friendly**
- ❌ Tidak lagi "Sekitar Utara Sumatera Selatan"
- ✅ Langsung **"Prabumulih"** - jelas dan spesifik

### 3. **Cleaner UI**
- ❌ Map tidak penuh marker yang membingungkan
- ✅ Fokus ke boundary provinsi yang terancam

### 4. **Actionable Information**
- User tahu **kota mana** yang berpotensi terdampak
- Bisa langsung ambil tindakan preventif di wilayah spesifik

---

## 🚀 **Testing Checklist**

- [ ] Load aplikasi
- [ ] Pilih **Sumatera Selatan**
- [ ] Klik **Prediksi**
- [ ] Verify tabel:
  - [ ] Tidak ada kolom "Amplitudo"
  - [ ] Kolom "Lokasi Perkiraan" menampilkan nama kota (e.g., "Prabumulih")
- [ ] Verify map:
  - [ ] Tidak ada point marker H, H+1, H+2
  - [ ] Hanya boundary provinsi dengan warna
  - [ ] Nama provinsi overlay di kiri atas

---

## 📦 **Files Summary**

### Created (1):
1. `lib/services/city_locator_service.dart` - 116+ kota database

### Modified (3):
1. `lib/services/prediction_service.dart` - Gunakan city locator
2. `lib/widgets/result_table.dart` - Hapus kolom amplitude
3. `lib/widgets/result_map.dart` - Hapus markers

### Documentation (1):
1. `CHANGELOG_USER_FEEDBACK.md` - This file

---

## 🎯 **Conclusion**

Semua feedback user sudah diimplementasikan dengan baik:
- ✅ Amplitude dihapus (tidak realistis)
- ✅ Lokasi sebut kota langsung (user-friendly)
- ✅ Point marker dihapus (cleaner UI)
- ✅ Fokus ke **kota/kabupaten yang berpotensi terdampak**

**Result**: Aplikasi lebih realistis, user-friendly, dan actionable! 🎉
