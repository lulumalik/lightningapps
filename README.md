# Lightning Prediction App

Aplikasi Desktop Flutter untuk Prediksi Kejadian Petir secara Offline.

## Fitur

- **Prediksi Offline**: Menggunakan model XGBoost yang telah dilatih dengan data historis petir Sumatera 2024-2025
- **Prediksi H, H+1, H+2**: Prediksi tingkat bahaya petir untuk hari ini, besok, dan lusa
- **Visualisasi Peta**: Menampilkan lokasi prediksi pada peta interaktif
- **Tabel Hasil**: Menampilkan hasil prediksi dalam format tabel seperti yang diminta

## Tingkat Bahaya Petir (Berdasarkan P80 dan P95 Percentile)

| Tingkat | Rentang Amplitudo | Distribusi Data | Deskripsi |
|---------|-------------------|-----------------|-----------|
| **Rendah** | 0.3 – 32.8 kA | 80.02% (5,581,399 baris) | Amplitude ≤ P80, aktivitas petir ringan |
| **Sedang** | 32.9 – 59.0 kA | 14.99% (1,045,825 baris) | P80 < Amplitude ≤ P95, aktivitas menengah |
| **Tinggi** | 59.1 – 741.9 kA | 4.98% (347,602 baris) | Amplitude > P95, aktivitas tinggi & destruktif |

## Provinsi yang Didukung

1. Aceh
2. Sumatera Utara
3. Sumatera Barat
4. Riau
5. Kepulauan Riau
6. Jambi
7. Bengkulu
8. Sumatera Selatan
9. Bangka Belitung
10. Lampung

## Cara Penggunaan

1. Pilih provinsi dari dropdown
2. Pilih tanggal (H) menggunakan date picker
3. Klik tombol "PREDIKSI"
4. Lihat hasil prediksi pada:
   - Peta dengan marker lokasi
   - Tabel dengan detail prediksi H, H+1, H+2

## Instalasi & Menjalankan

### Prerequisites

- Flutter SDK 3.0+
- Windows/macOS/Linux development environment

### Langkah-langkah

```bash
# Clone atau masuk ke direktori project
cd lightningapps

# Install dependencies
flutter pub get

# Jalankan aplikasi (Windows)
flutter run -d windows

# Jalankan aplikasi (macOS)
flutter run -d macos

# Jalankan aplikasi (Linux)
flutter run -d linux
```

### Build Release

```bash
# Windows
flutter build windows --release

# macOS
flutter build macos --release

# Linux
flutter build linux --release
```

## Struktur Project

```
lightningapps/
├── lib/
│   ├── main.dart                 # Entry point
│   ├── models/
│   │   ├── province.dart         # Model provinsi
│   │   └── prediction_result.dart # Model hasil prediksi
│   ├── providers/
│   │   └── prediction_provider.dart # State management
│   ├── services/
│   │   └── prediction_service.dart  # Logic prediksi
│   ├── screens/
│   │   └── home_screen.dart      # Halaman utama
│   └── widgets/
│       ├── header_widget.dart    # Header aplikasi
│       ├── province_selector.dart # Dropdown provinsi
│       ├── date_selector.dart    # Date picker
│       ├── prediction_button.dart # Tombol prediksi
│       ├── danger_legend.dart    # Legend tingkat bahaya
│       ├── result_map.dart       # Peta hasil
│       └── result_table.dart     # Tabel hasil
├── assets/
│   ├── models/                   # ONNX model files
│   ├── data/                     # Data files
│   └── images/                   # Image assets
├── scripts/
│   └── export_xgboost_onnx.py    # Script export model
└── pubspec.yaml                  # Dependencies
```

## Model XGBoost

Model dilatih menggunakan hyperparameter terbaik dari tuning:
- `learning_rate`: 0.05
- `max_depth`: 3
- `min_child_weight`: 2
- `n_estimators`: 100

Akurasi model: **99.89%** (10-Fold Cross Validation)

## Export Model ke ONNX

Untuk mengexport model XGBoost ke format ONNX:

```bash
cd scripts
pip install xgboost scikit-learn onnxmltools skl2onnx
python export_xgboost_onnx.py
```

## Teknologi

- **Flutter**: Framework UI cross-platform
- **Provider**: State management
- **flutter_map**: Peta interaktif
- **XGBoost**: Model machine learning
- **ONNX Runtime**: Inference engine offline

## Lisensi

Copyright © 2025 - Lightning Prediction System
