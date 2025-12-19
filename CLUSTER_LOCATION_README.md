# 📍 Cluster Location System - Lightning Prediction

## Overview
Sistem ini menggunakan data cluster aktual dari 6.9 juta record petir untuk menentukan lokasi prediksi petir yang akurat, bukan random variation.

## Fitur Utama

### 1. **Data-Driven Location**
- Menggunakan data cluster dari `lightning_data_with_hazard_score_clustered.csv`
- 5000 lokasi cluster untuk wilayah Sumatera
- 3 kategori danger level: **Rendah**, **Sedang**, **Tinggi**

### 2. **Akurasi Lokasi**
- Point H, H+1, H+2 sekarang menunjukkan **lokasi aktual** dari cluster data
- Lokasi dipilih berdasarkan:
  - Danger level prediksi
  - Boundary provinsi (lat/lon min/max)
  - Data historis petir

### 3. **Boundary Validation**
- Semua point H, H+1, H+2 dijamin berada **di dalam boundary provinsi**
- Jika tidak ada cluster dalam provinsi, pilih yang terdekat
- Fallback ke center provinsi jika tidak ada data

## Cara Kerja

### Step 1: Load Cluster Data
```dart
ClusterLocationService.loadClusterData()
```
- Membaca `assets/data/lightning_clusters.csv`
- Menyimpan 5000 lokasi cluster dengan label (rendah/sedang/tinggi)

### Step 2: Get Location by Danger Level
```dart
final location = await ClusterLocationService.getLocationForDangerLevel(
  dangerLevel: DangerLevel.tinggi,
  centerLat: province.centerLat,
  centerLon: province.centerLon,
  minLat: province.minLat,
  maxLat: province.maxLat,
  minLon: province.minLon,
  maxLon: province.maxLon,
);
```

### Step 3: Filter & Select
1. **Filter** lokasi berdasarkan:
   - Cluster label yang sesuai danger level
   - Berada dalam boundary provinsi
2. **Pilih** random dari lokasi yang cocok
3. **Fallback** jika tidak ada:
   - Cari cluster sama yang terdekat
   - Gunakan center provinsi

## Interpretasi Point Map

### Point H (Hari Ini)
- Menunjukkan lokasi potensial petir **hari ini**
- Berdasarkan data cluster sesuai danger level

### Point H+1 (Besok)
- Lokasi potensial petir **besok**
- Menggunakan cluster data dengan variasi amplitude kecil

### Point H+2 (Lusa)
- Lokasi potensial petir **lusa**
- Variasi amplitude lebih besar, tetapi tetap dari data aktual

## Data Source

### File Cluster
```
lightningapps/assets/data/lightning_clusters.csv
```

**Format:**
```csv
latitude,longitude,cluster3_label
0.0088,100.0881,sedang
-4.0839,105.5605,sedang
2.1402,99.6672,rendah
-3.826,103.7275,tinggi
```

### Extract Command
```python
import pandas as pd
df = pd.read_csv('output_hazard_score/lightning_data_with_hazard_score_clustered.csv')
sumatera = df[(df['latitude'] >= -6) & (df['latitude'] <= 6) & 
               (df['longitude'] >= 95) & (df['longitude'] <= 110)]
sumatera[['latitude', 'longitude', 'cluster3_label']].drop_duplicates().sample(5000).to_csv(...)
```

## Benefits

### ✅ Akurasi Tinggi
- Lokasi berdasarkan **data historis aktual**
- Bukan random atau estimasi

### ✅ Boundary Compliance
- Semua point **di dalam provinsi**
- Tidak ada point "tersesat" di luar boundary

### ✅ Interpretable
- User bisa melihat **wilayah berisiko** secara spesifik
- Membantu decision making untuk preparedness

## Troubleshooting

### Problem: Point masih keluar boundary
**Solution:** 
- Check data cluster coverage untuk provinsi tersebut
- Tambah data cluster dari provinsi tetangga

### Problem: Semua point di center
**Solution:**
- Verify `lightning_clusters.csv` ter-load dengan benar
- Check filter boundary min/max lat/lon

## Future Improvements

1. **Sub-region clustering** - Cluster per kabupaten/kota
2. **Time-based weighting** - Lokasi berbeda per jam/musim
3. **Multi-day correlation** - H+1, H+2 tidak terlalu jauh dari H
4. **Confidence radius** - Tampilkan radius confidence per point
