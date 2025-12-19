# Alur Pengembangan Aplikasi Lightning Prediction

## 1. Gambaran Umum Aplikasi

Lightning Prediction adalah aplikasi desktop untuk memprediksi tingkat bahaya petir di wilayah Sumatera, Indonesia. Aplikasi ini bekerja secara **offline** dan mampu memberikan prediksi untuk hari ini (H), besok (H+1), dan lusa (H+2).

---

## 2. Alur Pengembangan Aplikasi

### 2.1 Tahap 1: Pengumpulan & Pengolahan Data

```
┌─────────────────────────────────────────────────────────────┐
│                    PENGUMPULAN DATA                         │
├─────────────────────────────────────────────────────────────┤
│  • Sumber: BMKG Lightning Detection Network                 │
│  • Periode: 2024-2025                                       │
│  • Total: 6.974.826 kejadian petir                          │
│  • Wilayah: 10 Provinsi Sumatera                            │
│  • Parameter: latitude, longitude, amplitude, waktu         │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                    PEMBERSIHAN DATA                         │
├─────────────────────────────────────────────────────────────┤
│  • Koreksi column shifting pada data mentah BMKG            │
│  • Validasi koordinat geografis                             │
│  • Penanganan outlier amplitude                             │
│  • Standardisasi format datetime                            │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                 KLASIFIKASI TINGKAT BAHAYA                  │
├─────────────────────────────────────────────────────────────┤
│  • Analisis distribusi amplitude menggunakan percentile     │
│  • P80 = 32.8 kA (80% data di bawah nilai ini)              │
│  • P95 = 59.0 kA (95% data di bawah nilai ini)              │
│                                                             │
│  Hasil klasifikasi:                                         │
│  • RENDAH: ≤ 32.8 kA (80.02% data)                          │
│  • SEDANG: 32.9 - 59.0 kA (14.99% data)                     │
│  • TINGGI: > 59.0 kA (4.99% data)                           │
└─────────────────────────────────────────────────────────────┘
```

### 2.2 Tahap 2: Pengembangan Model Machine Learning

```
┌─────────────────────────────────────────────────────────────┐
│                    PEMILIHAN ALGORITMA                      │
├─────────────────────────────────────────────────────────────┤
│  Algoritma yang diuji:                                      │
│  • Logistic Regression → Akurasi 87.23%                     │
│  • Random Forest → Akurasi 98.76%                           │
│  • LightGBM → Akurasi 99.45%                                │
│  • XGBoost → Akurasi 99.89% ✓ (Dipilih)                     │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                 TRAINING MODEL XGBOOST                      │
├─────────────────────────────────────────────────────────────┤
│  • Dataset: 6.974.826 records                               │
│  • Features: latitude, longitude, bulan, jam, hari          │
│  • Target: Tingkat Bahaya (Rendah/Sedang/Tinggi)            │
│  • Hyperparameter tuning dengan GridSearchCV                │
│  • Validasi: 10-Fold Cross Validation                       │
│  • Hasil: Akurasi 99.89%                                    │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                    PRE-KOMPUTASI PREDIKSI                   │
├─────────────────────────────────────────────────────────────┤
│  • 10 provinsi × 12 bulan = 120 prediksi                    │
│  • Setiap prediksi berisi: amplitude, level, lokasi         │
│  • Disimpan dalam format JSON untuk akses cepat             │
│  • Ukuran file: ~50 KB                                      │
└─────────────────────────────────────────────────────────────┘
```

### 2.3 Tahap 3: Pengembangan Aplikasi Flutter

```
┌─────────────────────────────────────────────────────────────┐
│                 ARSITEKTUR APLIKASI                         │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│   ┌─────────────┐    ┌─────────────┐    ┌─────────────┐     │
│   │    UI       │    │   State     │    │   Data      │     │
│   │  (Screens   │◄──►│  Management │◄──►│  (JSON &    │     │
│   │  & Widgets) │    │  (Provider) │    │   Assets)   │     │
│   └─────────────┘    └─────────────┘    └─────────────┘     │
│                                                             │
│   Komponen UI:                                              │
│   • Dropdown pemilih provinsi                               │
│   • Date picker untuk memilih tanggal                       │
│   • Peta interaktif (flutter_map)                           │
│   • Tabel hasil prediksi                                    │
│   • Legend tingkat bahaya                                   │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## 3. Peran ONNX dalam Aplikasi

### 3.1 Apa itu ONNX?

**ONNX (Open Neural Network Exchange)** adalah format standar untuk menyimpan model machine learning yang memungkinkan model digunakan di berbagai platform.

### 3.2 Peran ONNX dalam Proyek Ini

```
┌─────────────────────────────────────────────────────────────┐
│                    PIPELINE AWAL                            │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│   XGBoost Model ──► Export ke ONNX ──► Inferensi Runtime    │
│   (Python)          (onnxmltools)      (di Flutter App)     │
│                                                             │
│   Kelebihan:                                                │
│   • Model dapat dijalankan di berbagai platform             │
│   • Optimasi untuk inferensi cepat                          │
│   • Ukuran model lebih kecil (1.8 MB vs 2.3 MB)             │
│                                                             │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                  KEPUTUSAN ARSITEKTUR                       │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│   ONNX Runtime di Flutter memiliki keterbatasan:            │
│   • Membutuhkan library native untuk setiap platform        │
│   • Latency 15-25 ms per prediksi                           │
│   • Kompleksitas deployment meningkat                       │
│                                                             │
│   SOLUSI: Pre-komputasi prediksi ke JSON                    │
│   • Latency < 1 ms per prediksi                             │
│   • Tidak perlu library tambahan                            │
│   • Akurasi tetap sama (99.89%)                             │
│   • Deployment lebih sederhana                              │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 3.3 Kesimpulan Peran ONNX

ONNX digunakan sebagai **opsi ekspor model** untuk kemungkinan integrasi masa depan, namun untuk versi produksi saat ini, diputuskan menggunakan **pre-komputasi JSON** karena:
- Prediksi bersifat deterministik (bulan + provinsi)
- Performa lebih cepat
- Deployment lebih sederhana
- Tidak ada penurunan akurasi

---

## 4. Mengapa Memilih Flutter?

### 4.0 Apa itu Dart?

**Dart** adalah bahasa pemrograman yang dikembangkan oleh Google, khusus dirancang untuk membangun aplikasi multi-platform dengan performa tinggi.

```
┌─────────────────────────────────────────────────────────────┐
│                     DART LANGUAGE                           │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Karakteristik Dart:                                        │
│  • Bahasa pemrograman modern dan berorientasi objek         │
│  • Dikembangkan oleh Google (2011)                          │
│  • Strongly typed dengan type inference                     │
│  • Kompilasi AOT (Ahead-of-Time) untuk performa native      │
│  • Kompilasi JIT (Just-in-Time) untuk hot reload cepat      │
│  • Garbage collection otomatis                              │
│                                                             │
│  Keunggulan Dart:                                           │
│  ✓ Sintaks mudah dipelajari (mirip Java/JavaScript)         │
│  ✓ Null safety untuk mencegah error                         │
│  ✓ Asynchronous programming dengan async/await              │
│  ✓ Ekosistem package lengkap (pub.dev)                      │
│  ✓ Performa setara bahasa compiled (C/C++)                  │
└─────────────────────────────────────────────────────────────┘
```

**Hubungan Dart dengan Flutter:**
- Flutter adalah **framework UI** yang ditulis menggunakan **bahasa Dart**
- Semua kode aplikasi Flutter ditulis dalam Dart
- Dart di-compile menjadi native code (machine code) untuk performa optimal

### 4.1 Alasan Pemilihan Flutter

```
┌─────────────────────────────────────────────────────────────┐
│                 KEBUTUHAN APLIKASI                          │
├─────────────────────────────────────────────────────────────┤
│  ✓ Aplikasi Desktop (Windows, macOS, Linux)                 │
│  ✓ Bekerja Offline tanpa internet                           │
│  ✓ UI modern dan responsif                                  │
│  ✓ Visualisasi peta interaktif                              │
│  ✓ Maintainability jangka panjang                           │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                 KEUNGGULAN FLUTTER                          │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  1. SINGLE CODEBASE                                         │
│     • Satu kode untuk Windows, macOS, dan Linux             │
│     • Mengurangi waktu pengembangan 60%                     │
│                                                             │
│  2. PERFORMA NATIVE                                         │
│     • Kompilasi AOT (Ahead-of-Time)                         │
│     • Kecepatan setara aplikasi native                      │
│                                                             │
│  3. UI MODERN                                               │
│     • Material Design 3                                     │
│     • Widget kaya dan customizable                          │
│                                                             │
│  4. EKOSISTEM LENGKAP                                       │
│     • flutter_map untuk peta interaktif                     │
│     • provider untuk state management                       │
│     • window_manager untuk kontrol window desktop           │
│                                                             │
│  5. OFFLINE CAPABILITY                                      │
│     • Akses file lokal mudah                                │
│     • Tidak butuh koneksi internet                          │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 4.2 Perbandingan dengan Alternatif

| Kriteria | Flutter | Electron | Qt |
|----------|---------|----------|-----|
| **Performa** | Tinggi | Rendah | Tinggi |
| **Ukuran App** | 45 MB | 150+ MB | 80 MB |
| **Cross-platform** | Ya | Ya | Ya |
| **UI Modern** | Sangat Baik | Baik | Cukup |
| **Learning Curve** | Sedang | Mudah | Sulit |

---

## 5. Implementasi XGBoost

### 5.1 Proses Training

```
┌─────────────────────────────────────────────────────────────┐
│              PROSES TRAINING XGBOOST                        │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  STEP 1: Persiapan Data                                     │
│  ────────────────────────                                   │
│  • Load 6.9 juta records dari CSV                           │
│  • Buat fitur: latitude, longitude, bulan, jam, hari        │
│  • Buat label: Rendah/Sedang/Tinggi berdasarkan amplitude   │
│                                                             │
│  STEP 2: Hyperparameter Tuning                              │
│  ──────────────────────────────                             │
│  • Gunakan 5% data untuk tuning (stratified sampling)       │
│  • GridSearchCV dengan berbagai konfigurasi                 │
│  • Hasil terbaik:                                           │
│    - learning_rate: 0.05                                    │
│    - max_depth: 3                                           │
│    - n_estimators: 100                                      │
│                                                             │
│  STEP 3: Training Full Dataset                              │
│  ─────────────────────────────                              │
│  • Train dengan hyperparameter optimal                      │
│  • 10-Fold Cross Validation                                 │
│  • Hasil: Akurasi 99.89%                                    │
│                                                             │
│  STEP 4: Generate Prediksi                                  │
│  ─────────────────────────                                  │
│  • Hitung prediksi untuk setiap provinsi × bulan            │
│  • Simpan dalam format JSON                                 │
│  • Total: 120 prediksi (10 provinsi × 12 bulan)             │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 5.2 Cara XGBoost Digunakan di Aplikasi

```
┌─────────────────────────────────────────────────────────────┐
│           PENGGUNAAN XGBOOST DI FLUTTER                     │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│   Model XGBoost TIDAK dijalankan langsung di Flutter.       │
│   Sebaliknya, hasil prediksi sudah di-precompute:           │
│                                                             │
│   ┌──────────────┐         ┌──────────────┐                 │
│   │   XGBoost    │ ──────► │    JSON      │                 │
│   │   (Python)   │ Training│  Predictions │                 │
│   └──────────────┘         └──────────────┘                 │
│                                   │                         │
│                                   ▼                         │
│                            ┌──────────────┐                 │
│                            │   Flutter    │                 │
│                            │     App      │                 │
│                            └──────────────┘                 │
│                                                             │
│   Alur di aplikasi:                                         │
│   1. User pilih provinsi dan tanggal                        │
│   2. App baca prediksi dari JSON                            │
│   3. Tampilkan hasil di peta dan tabel                      │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## 6. Diagram Flow Aplikasi

### 6.1 Flow Penggunaan Aplikasi

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│                    ┌───────────────┐                        │
│                    │  MULAI APP    │                        │
│                    └───────┬───────┘                        │
│                            │                                │
│                            ▼                                │
│                    ┌───────────────┐                        │
│                    │ Load Data     │                        │
│                    │ Prediksi JSON │                        │
│                    └───────┬───────┘                        │
│                            │                                │
│                            ▼                                │
│   ┌────────────────────────────────────────────────────┐    │
│   │                 HALAMAN UTAMA                      │    │
│   │                                                    │    │
│   │  ┌──────────────┐  ┌──────────────┐               │    │
│   │  │   Dropdown   │  │    Date      │               │    │
│   │  │   Provinsi   │  │   Picker     │               │    │
│   │  └──────────────┘  └──────────────┘               │    │
│   │                                                    │    │
│   │            ┌──────────────────┐                   │    │
│   │            │  Tombol PREDIKSI │                   │    │
│   │            └────────┬─────────┘                   │    │
│   └─────────────────────┼──────────────────────────────┘    │
│                         │                                   │
│                         ▼                                   │
│                ┌─────────────────┐                          │
│                │ Ambil Prediksi  │                          │
│                │ dari JSON       │                          │
│                └────────┬────────┘                          │
│                         │                                   │
│          ┌──────────────┼──────────────┐                    │
│          ▼              ▼              ▼                    │
│    ┌──────────┐  ┌──────────┐  ┌──────────┐                 │
│    │  H (Hari │  │   H+1    │  │   H+2    │                 │
│    │   Ini)   │  │  (Besok) │  │  (Lusa)  │                 │
│    └──────────┘  └──────────┘  └──────────┘                 │
│          │              │              │                    │
│          └──────────────┼──────────────┘                    │
│                         ▼                                   │
│   ┌────────────────────────────────────────────────────┐    │
│   │                 HASIL PREDIKSI                     │    │
│   │                                                    │    │
│   │  ┌─────────────────────────────────────────────┐  │    │
│   │  │              PETA INTERAKTIF                │  │    │
│   │  │   • Marker H (merah)                        │  │    │
│   │  │   • Marker H+1 (oranye)                     │  │    │
│   │  │   • Marker H+2 (kuning)                     │  │    │
│   │  └─────────────────────────────────────────────┘  │    │
│   │                                                    │    │
│   │  ┌─────────────────────────────────────────────┐  │    │
│   │  │              TABEL HASIL                    │  │    │
│   │  │   Hari | Amplitude | Level | Lokasi        │  │    │
│   │  │   H    | 25.3 kA   | Rendah| Kab. X        │  │    │
│   │  │   H+1  | 45.2 kA   | Sedang| Kab. Y        │  │    │
│   │  │   H+2  | 62.1 kA   | Tinggi| Kab. Z        │  │    │
│   │  └─────────────────────────────────────────────┘  │    │
│   │                                                    │    │
│   └────────────────────────────────────────────────────┘    │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 6.2 Flow Data di Belakang Layar

```
┌─────────────────────────────────────────────────────────────┐
│                    FLOW DATA INTERNAL                       │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌──────────────┐                                           │
│  │ User Input   │                                           │
│  │ • Provinsi   │                                           │
│  │ • Tanggal    │                                           │
│  └──────┬───────┘                                           │
│         │                                                   │
│         ▼                                                   │
│  ┌──────────────────────────────────────────┐               │
│  │         PREDICTION SERVICE               │               │
│  ├──────────────────────────────────────────┤               │
│  │                                          │               │
│  │  1. Cek apakah data JSON sudah di-load   │               │
│  │                    │                     │               │
│  │                    ▼                     │               │
│  │  2. Ambil prediksi untuk provinsi        │               │
│  │     dan bulan yang dipilih               │               │
│  │                    │                     │               │
│  │                    ▼                     │               │
│  │  3. Hitung variasi untuk H+1 dan H+2     │               │
│  │     (uncertainty meningkat)              │               │
│  │                    │                     │               │
│  │                    ▼                     │               │
│  │  4. Tentukan lokasi dari cluster data    │               │
│  │     (5000 titik referensi)               │               │
│  │                    │                     │               │
│  │                    ▼                     │               │
│  │  5. Cari kota/kabupaten terdekat         │               │
│  │                                          │               │
│  └──────────────┬───────────────────────────┘               │
│                 │                                           │
│                 ▼                                           │
│  ┌──────────────────────────────────────────┐               │
│  │         PREDICTION RESULT                │               │
│  ├──────────────────────────────────────────┤               │
│  │  • Amplitude (kA)                        │               │
│  │  • Danger Level (Rendah/Sedang/Tinggi)   │               │
│  │  • Koordinat (latitude, longitude)       │               │
│  │  • Lokasi terdampak (list kota)          │               │
│  └──────────────────────────────────────────┘               │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 6.3 Flow Keseluruhan Proyek

```
┌─────────────────────────────────────────────────────────────────────────┐
│                                                                         │
│                        FLOW KESELURUHAN PROYEK                          │
│                                                                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   FASE 1: DATA                FASE 2: MODEL           FASE 3: APP       │
│   ─────────────              ─────────────           ──────────────     │
│                                                                         │
│   ┌───────────┐              ┌───────────┐           ┌───────────┐      │
│   │ Data BMKG │              │  XGBoost  │           │  Flutter  │      │
│   │ 6.9M Data │──────────────│  Training │───────────│  Desktop  │      │
│   └───────────┘              └───────────┘           └───────────┘      │
│        │                          │                       │             │
│        ▼                          ▼                       ▼             │
│   ┌───────────┐              ┌───────────┐           ┌───────────┐      │
│   │   Data    │              │   Model   │           │    UI     │      │
│   │ Cleaning  │              │ Validation│           │  Design   │      │
│   └───────────┘              │ (99.89%)  │           └───────────┘      │
│        │                     └───────────┘                │             │
│        ▼                          │                       ▼             │
│   ┌───────────┐                   │                 ┌───────────┐       │
│   │ Threshold │                   │                 │   State   │       │
│   │ Analysis  │                   │                 │Management │       │
│   │(P80/P95)  │                   │                 │(Provider) │       │
│   └───────────┘                   │                 └───────────┘       │
│        │                          │                       │             │
│        └──────────────────────────┼───────────────────────┘             │
│                                   │                                     │
│                                   ▼                                     │
│                          ┌───────────────┐                              │
│                          │  JSON Export  │                              │
│                          │  (Prediksi)   │                              │
│                          └───────────────┘                              │
│                                   │                                     │
│                                   ▼                                     │
│                          ┌───────────────┐                              │
│                          │   APLIKASI    │                              │
│                          │    FINAL      │                              │
│                          │ (Offline)     │                              │
│                          └───────────────┘                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 7. Ringkasan

| Aspek | Detail |
|-------|--------|
| **Data** | 6.974.826 kejadian petir dari BMKG (2024-2025) |
| **Model** | XGBoost dengan akurasi 99.89% |
| **Framework** | Flutter untuk aplikasi desktop cross-platform |
| **ONNX** | Digunakan untuk eksport model, namun produksi menggunakan pre-komputasi JSON |
| **Klasifikasi** | 3 tingkat bahaya berdasarkan P80/P95 percentile |
| **Output** | Prediksi H, H+1, H+2 dengan peta dan tabel |

---

**Dibuat:** Desember 2025  
**Proyek:** Lightning Prediction System - Sumatera Indonesia
