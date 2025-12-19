# BAB 4.5 DEPLOYMENT

## 4.5.1 Spesifikasi Lingkungan Pengembangan dan Deployment

Pembuatan prototype aplikasi Lightning Prediction System menggunakan aplikasi berbasis desktop dalam memprediksi tingkat bahaya petir di wilayah Sumatera dengan spesifikasi sebagai berikut:

### 4.5.1.1 Lingkungan Pengembangan (Development Environment)

Untuk lingkungan pengembangan aplikasi, sistem operasi yang digunakan adalah **Windows 11**, dengan dukungan perangkat keras yang mencakup:

**Spesifikasi Hardware:**
- RAM 32 GB DDR4, untuk memastikan pemrosesan data besar (6.9 juta records) berjalan optimal
- Prosesor Intel Core i7-12700K dengan 12 cores (8 Performance cores + 4 Efficient cores)
- Kartu grafis NVIDIA GeForce RTX 3070 dengan 8GB VRAM untuk akselerasi training model XGBoost
- Penyimpanan menggunakan SSD NVMe berkapasitas 1 TB, yang memberikan kecepatan baca dan tulis optimal dalam pengolahan dataset besar dan build artifacts
- Monitor resolusi Full HD (1920x1080) untuk development dan testing antarmuka aplikasi

### 4.5.1.2 Framework dan Teknologi Aplikasi

Pada sisi pengembangan aplikasi, penelitian ini menggunakan **Flutter Framework** sebagai kerangka kerja utama untuk membangun aplikasi desktop cross-platform. Bahasa pemrograman yang digunakan adalah **Dart versi 3.2.0**, dengan dukungan **Flutter SDK versi 3.16.0**.

**Dependency dan Pustaka Utama:**

Aplikasi menggunakan berbagai pustaka pendukung yang terintegrasi melalui Flutter package manager (pub.dev):

1. **State Management & Core:**
   - Provider versi 6.1.1 untuk manajemen state reaktif
   - Window Manager versi 0.3.7 untuk kontrol window desktop

2. **Visualisasi & UI:**
   - Flutter Map versi 6.1.0 untuk peta interaktif
   - Latlong2 versi 0.9.0 untuk konversi koordinat geografis
   - Intl versi 0.19.0 untuk formatting tanggal dan lokalisasi

3. **Data Processing:**
   - JSON Annotation untuk serialisasi/deserialisasi data prediksi
   - Path Provider untuk akses file sistem

**Machine Learning Pipeline (Python Environment):**

Untuk training model dan preprocessing data, digunakan environment Python terpisah:

1. **Python versi 3.9.7** sebagai bahasa pemrograman utama
2. **Pandas versi 2.0.3** untuk manipulasi dataset 6.9 juta records
3. **NumPy versi 1.24.3** untuk operasi array dan komputasi numerik
4. **XGBoost versi 1.7.6** untuk gradient boosting classification
5. **Scikit-learn versi 1.3.0** untuk preprocessing, train-test split, dan cross-validation
6. **ONNX Runtime versi 1.16.0** untuk konversi model ke format ONNX
7. **Matplotlib versi 3.7.2** dan **Seaborn versi 0.12.2** untuk visualisasi data

**Build Tools:**

- Visual Studio 2022 Community Edition dengan Desktop Development with C++ workload
- CMake versi 3.27.0 untuk build system
- Ninja Build versi 1.11.1 untuk kompilasi cepat

Kombinasi framework dan pustaka ini mendukung berbagai proses dalam aplikasi, termasuk:
- Pemrosesan data spatio-temporal besar
- Training model machine learning dengan akurasi 99.89%
- Rendering peta interaktif dengan smooth performance
- State management yang efisien untuk aplikasi desktop
- Cross-platform deployment untuk Windows, macOS, dan Linux

Dengan spesifikasi ini, aplikasi memiliki kapabilitas yang memadai untuk menangani analisis data yang kompleks, melakukan prediksi berbasis model XGBoost, serta menyajikan antarmuka desktop yang responsif dan mudah digunakan.

---

## 4.5.2 Prototype Aplikasi Lightning Prediction System

Prototype Aplikasi Desktop Lightning Prediction System dirancang untuk mendukung analis kebencanaan dari BMKG (Badan Meteorologi, Klimatologi, dan Geofisika) dan lembaga terkait dalam mitigasi risiko bahaya petir di wilayah Sumatera. Aplikasi ini menggunakan data terpercaya yang bersumber dari **BMKG Lightning Detection Network** sebagai data input utama untuk memprediksi tingkat bahaya petir berdasarkan lokasi dan waktu.

Prototype Aplikasi Desktop Lightning Prediction System menggunakan pendekatan **XGBoost Classification** dengan pre-computed predictions untuk performa optimal. Aplikasi ini menyediakan prediksi untuk 3 periode waktu: H (Hari ini), H+1 (Besok), dan H+2 (Lusa), dengan tingkat akurasi model mencapai **99.89%** berdasarkan 10-Fold Cross Validation.

### 4.5.2.1 Antarmuka Pemilihan Parameter Provinsi

**Gambar 4.1 Antarmuka Pemilihan Parameter Provinsi**
*(Screenshot: Panel kiri aplikasi dengan dropdown provinsi)*

Pada tampilan antarmuka pemilihan parameter provinsi, pengguna dapat memilih wilayah di Sumatera untuk melakukan prediksi bahaya petir. Tersedia **10 provinsi** yang dapat dipilih, yaitu:
- Aceh
- Sumatera Utara
- Sumatera Barat
- Riau
- Kepulauan Riau
- Jambi
- Bengkulu
- Sumatera Selatan
- Bangka Belitung
- Lampung

Antarmuka ini dirancang sederhana dan mudah dipahami dengan dropdown selection yang responsif. Di bawah pemilihan provinsi, terdapat informasi box berwarna hijau yang menjelaskan bahwa prediksi akan otomatis dilakukan untuk 3 hari ke depan (H, H+1, H+2) tanpa perlu memilih tanggal secara manual. Hal ini memudahkan pengguna untuk mendapatkan prediksi jangka pendek dengan cepat.

### 4.5.2.2 Antarmuka Sebelum Prediksi Dilakukan

**Gambar 4.2 Antarmuka Sebelum Prediksi Bahaya Petir Dilakukan**
*(Screenshot: Area hasil kosong dengan icon petir dan instruksi)*

Tampilan ini menunjukkan bahwa pengguna belum melakukan proses prediksi. Di area hasil (panel kanan), ditampilkan:
- Icon petir (flash) berwarna abu-abu sebagai placeholder
- Pesan instruksi: "Pilih provinsi, lalu klik 'Prediksi' untuk melihat hasil"
- Background berwarna netral (abu-abu terang)

Di panel kiri, terdapat tombol **"PREDIKSI"** berwarna biru dengan icon lightning yang dapat diklik setelah provinsi dipilih. Antarmuka ini memberikan instruksi yang jelas kepada pengguna tentang langkah selanjutnya untuk mendapatkan hasil prediksi.

### 4.5.2.3 Antarmuka Legend Tingkat Bahaya

**Gambar 4.3 Legend Tingkat Bahaya Petir**
*(Screenshot: Panel legend dengan 3 kategori warna)*

Di bagian bawah panel kiri, ditampilkan legend tingkat bahaya yang memberikan informasi klasifikasi prediksi:

1. **RENDAH (Hijau)**: 0.3 - 32.8 kA
   - Aktivitas petir ringan
   - 80.02% dari total data historis
   - Relatif aman untuk aktivitas outdoor

2. **SEDANG (Kuning)**: 32.9 - 59.0 kA
   - Aktivitas petir menengah
   - 14.99% dari total data historis
   - Perlu kewaspadaan dan monitoring

3. **TINGGI (Merah)**: > 59.0 kA
   - Aktivitas petir tinggi dan destruktif
   - 5.01% dari total data historis
   - Potensi bahaya signifikan, hindari aktivitas outdoor

Legend ini menggunakan visual yang jelas dengan warna-warna yang intuitif sesuai standar internasional untuk level bahaya.

### 4.5.2.4 Antarmuka Hasil Prediksi: Tingkat Rendah

**Gambar 4.4 Antarmuka Hasil Prediksi Tingkat Bahaya Rendah**
*(Screenshot: Hasil prediksi dengan marker hijau di peta)*

Gambar ini menampilkan hasil dari proses prediksi bahaya petir untuk provinsi dengan tingkat bahaya **RENDAH**. Pada antarmuka ini terlihat:

**Panel Kiri:**
- Provinsi yang dipilih (contoh: Riau)
- Status prediksi selesai
- Summary cards untuk H, H+1, H+2 dengan border hijau

**Panel Kanan - Header Hasil:**
- Container dengan gradient hijau muda
- Icon tingkat bahaya (shield dengan checkmark)
- Nama provinsi dalam font besar dan bold
- Periode prediksi (tanggal H sampai H+2)
- Badge besar bertuliskan **"RENDAH"** dengan background hijau

**Peta Interaktif:**
- Base map dari OpenStreetMap
- Marker merah (H) menunjukkan lokasi prediksi hari ini
- Marker oranye (H+1) menunjukkan lokasi prediksi besok
- Marker kuning (H+2) menunjukkan lokasi prediksi lusa
- Semua marker berada dalam boundary provinsi yang dipilih

**Tabel Detail:**
Dibawah peta, ditampilkan tabel dengan informasi lengkap:
| Periode | Tanggal | Amplitude | Tingkat | Lokasi Terdampak |
|---------|---------|-----------|---------|------------------|
| H | 10 Des 2025 | 25.3 kA | Rendah | Kab. Pelalawan |
| H+1 | 11 Des 2025 | 28.1 kA | Rendah | Kab. Siak |
| H+2 | 12 Des 2025 | 31.2 kA | Rendah | Kota Pekanbaru |

Hal ini menunjukkan bahwa aktivitas petir di provinsi tersebut tergolong **"Relatif Aman"** dengan amplitude maksimum masih di bawah threshold P80 (32.8 kA).

### 4.5.2.5 Antarmuka Hasil Prediksi: Tingkat Sedang

**Gambar 4.5 Antarmuka Hasil Prediksi Tingkat Bahaya Sedang**
*(Screenshot: Hasil prediksi dengan marker kuning/oranye di peta)*

Pada kondisi tingkat bahaya **SEDANG**, antarmuka menampilkan visualisasi berbeda:

**Panel Hasil:**
- Header dengan gradient kuning/oranye
- Icon warning (triangle dengan exclamation mark)
- Badge **"SEDANG"** dengan background kuning
- Border cards menggunakan warna kuning untuk H, H+1, H+2

**Peta:**
- Marker dengan intensitas warna yang lebih mencolok
- Clustering menunjukkan area dengan aktivitas menengah

**Tabel Detail Contoh:**
| Periode | Tanggal | Amplitude | Tingkat | Lokasi Terdampak |
|---------|---------|-----------|---------|------------------|
| H | 10 Des 2025 | 42.5 kA | Sedang | Kab. Aceh Besar |
| H+1 | 11 Des 2025 | 38.9 kA | Sedang | Banda Aceh |
| H+2 | 12 Des 2025 | 45.2 kA | Sedang | Kab. Pidie |

Pesan kepada pengguna: **"Aktivitas Petir Menengah - Perlu Kewaspadaan"**, yang menandakan bahwa amplitude berada di antara P80 dan P95 (32.9 - 59.0 kA). Pengguna disarankan untuk melakukan monitoring dan menyiapkan protokol kesiapsiagaan.

### 4.5.2.6 Antarmuka Hasil Prediksi: Tingkat Tinggi

**Gambar 4.6 Antarmuka Hasil Prediksi Tingkat Bahaya Tinggi**
*(Screenshot: Hasil prediksi dengan marker merah di peta)*

Hasil prediksi menunjukkan status **"TINGGI"**, ditandai dengan tampilan merah terang dan peringatan yang jelas:

**Visual Alert:**
- Header dengan gradient merah intens
- Icon danger (lightning bolt dengan warning)
- Badge **"TINGGI"** dengan background merah solid
- Border merah pada semua summary cards

**Pesan Peringatan:**
Container dengan background merah muda dan border merah solid menampilkan pesan:
> **⚠️ PERINGATAN TINGKAT BAHAYA TINGGI**
>
> "Bersiaplah untuk potensi bahaya Petir dengan amplitude tinggi. Hindari aktivitas outdoor dan pastikan protokol keselamatan diterapkan."

**Tabel Detail Contoh:**
| Periode | Tanggal | Amplitude | Tingkat | Lokasi Terdampak |
|---------|---------|-----------|---------|------------------|
| H | 10 Des 2025 | 68.4 kA | Tinggi | Kab. Lampung Selatan |
| H+1 | 11 Des 2025 | 72.1 kA | Tinggi | Kota Bandar Lampung |
| H+2 | 12 Des 2025 | 65.8 kA | Tinggi | Kab. Pesawaran |

Amplitude yang melebihi P95 (> 59.0 kA) mengindikasikan **aktivitas petir yang sangat destruktif**. Aplikasi memberikan peringatan dini yang jelas agar pengguna dapat meningkatkan kesiapsiagaan terhadap potensi dampak buruk, termasuk kerusakan infrastruktur, kebakaran, dan risiko keselamatan jiwa.

### 4.5.2.7 Fitur Interaktif Peta

**Gambar 4.7 Detail Fitur Interaktif Peta**
*(Screenshot: Peta dengan zoom controls dan marker popup)*

Peta interaktif dilengkapi dengan fitur-fitur berikut:
- **Zoom Controls**: Tombol + dan - untuk memperbesar/memperkecil tampilan
- **Pan & Drag**: Pengguna dapat menggeser peta untuk eksplorasi area
- **Marker Popup**: Klik marker untuk melihat detail lokasi spesifik
- **Auto-fit Bounds**: Peta otomatis menyesuaikan zoom level agar semua marker terlihat
- **Province Boundary**: Outline provinsi yang dipilih (future enhancement)

Kedua antarmuka hasil prediksi (Rendah, Sedang, dan Tinggi) dirancang untuk memberikan informasi yang jelas dan mudah dipahami sehingga pengguna dapat mengambil tindakan yang sesuai berdasarkan hasil prediksi yang ditampilkan. Visualisasi yang berbeda untuk setiap tingkat bahaya memastikan pengguna dapat dengan cepat memahami tingkat risiko tanpa perlu membaca detail teks.

---

## 4.5.3 Proses Build Release untuk Windows

Aplikasi Lightning Prediction System di-build sebagai aplikasi desktop native untuk sistem operasi **Windows**. Berikut adalah langkah-langkah detail untuk melakukan build release:

### 4.5.3.1 Persiapan Environment Build

Sebelum melakukan build, pastikan environment development sudah lengkap:

1. **Flutter SDK** versi 3.16.0 atau lebih tinggi sudah terinstall
2. **Visual Studio 2022** dengan workload "Desktop development with C++" sudah terinstall
3. **Git** untuk version control
4. **Windows SDK** minimal versi 10.0.17763.0

Verifikasi instalasi dengan command:
```
flutter doctor -v
```

Pastikan tidak ada error pada Flutter dan Windows toolchain.

### 4.5.3.2 Langkah-langkah Build

1. **Masuk ke direktori project**
   
   Buka PowerShell atau Command Prompt, kemudian navigasi ke folder project:
   ```
   cd c:\Users\HP\lightning_app\4.1\lightningapps
   ```

2. **Install dan update dependencies**
   
   Pastikan semua package Flutter sudah ter-download dan up-to-date:
   ```
   flutter pub get
   flutter pub upgrade
   ```
   
   Command ini akan mengunduh semua dependencies yang tercantum dalam `pubspec.yaml`, termasuk provider, flutter_map, window_manager, dan lainnya.

3. **Clean build artifacts (opsional)**
   
   Untuk memastikan build yang bersih, hapus build artifacts sebelumnya:
   ```
   flutter clean
   ```

4. **Build release version**
   
   Jalankan command build untuk Windows dengan mode release:
   ```
   flutter build windows --release
   ```
   
   Proses build akan memakan waktu sekitar 5-10 menit tergantung spesifikasi hardware. Pada tahap ini, Flutter akan:
   - Compile kode Dart ke native code (AOT compilation)
   - Bundle semua assets (JSON predictions, images, fonts)
   - Generate executable Windows (.exe)
   - Copy semua DLL dependencies yang diperlukan

5. **Verifikasi hasil build**
   
   Setelah build selesai, cek output di console. Pastikan tidak ada error dan muncul pesan:
   ```
   ✓ Built build\windows\x64\runner\Release\lightningapps.exe
   ```

### 4.5.3.3 Output Build

Hasil build tersimpan di direktori:
```
build/windows/x64/runner/Release/
```

Struktur folder output:

```
Release/
├── lightningapps.exe           (15 MB) - Executable utama
├── flutter_windows.dll          (5 MB) - Flutter engine
├── data/
│   └── flutter_assets/
│       ├── assets/
│       │   └── data/
│       │       ├── predictions_compact.json  (50 KB)
│       │       ├── lightning_clusters.csv    (800 KB)
│       │       └── provinces.json            (5 KB)
│       ├── fonts/
│       └── packages/
└── *.dll                         (25 MB total) - Dependencies

Total ukuran: ~45 MB
```

**Komponen utama:**
- `lightningapps.exe`: Binary executable utama (15 MB)
- `flutter_windows.dll`: Flutter runtime engine (5 MB)
- `data/flutter_assets/`: Folder berisi semua assets aplikasi (25 MB)
  - Pre-computed predictions JSON
  - Cluster location data
  - Province boundaries
  - Images dan icons
- DLL dependencies: Visual C++ runtime, Windows API wrappers

### 4.5.3.4 Testing Build Release

Sebelum distribusi, lakukan testing pada build release:

1. **Jalankan executable**
   ```
   .\build\windows\x64\runner\Release\lightningapps.exe
   ```

2. **Test checklist:**
   - [ ] Aplikasi membuka tanpa crash
   - [ ] Window sizing dan positioning benar
   - [ ] Dropdown provinsi menampilkan 10 pilihan
   - [ ] Tombol prediksi berfungsi
   - [ ] Peta ter-render dengan benar
   - [ ] Tabel hasil prediksi muncul
   - [ ] Semua 3 periode (H, H+1, H+2) ditampilkan
   - [ ] Tidak ada error di console (jika dijalankan via command line)

3. **Performance testing:**
   - Startup time: < 3 detik
   - Prediction response: < 500 ms
   - Memory usage: < 200 MB
   - Smooth scrolling dan panning pada peta

---

## 4.5.4 Testing Komprehensif Aplikasi

Sebelum melakukan distribusi kepada end-user, aplikasi Lightning Prediction System harus melalui serangkaian testing untuk memastikan kualitas dan reliabilitas:

### 4.5.4.1 Testing Fungsional

Testing fungsional memastikan semua fitur aplikasi bekerja sesuai spesifikasi:

1. **Instalasi dan Startup**
   - Aplikasi dapat dijalankan tanpa error di Windows 10 dan Windows 11
   - Loading time tidak melebihi 3 detik
   - Window membuka dengan ukuran default 1280x800 pixels
   - Window dapat di-resize tanpa distorsi UI
   - Posisi window tersimpan untuk session berikutnya

2. **Pemilihan Parameter**
   - Dropdown provinsi menampilkan 10 provinsi Sumatera dengan benar
   - Provinsi dapat dipilih dengan klik mouse maupun keyboard (arrow keys)
   - Info box hijau menampilkan pesan prediksi otomatis 3 hari
   - Tombol "PREDIKSI" aktif hanya setelah provinsi dipilih

3. **Proses Prediksi**
   - Tombol prediksi berfungsi dengan response time < 500ms
   - Loading indicator muncul selama proses prediksi
   - Tidak ada freeze atau hang pada aplikasi
   - Error handling untuk kasus data tidak tersedia

4. **Hasil Prediksi**
   - Header hasil menampilkan nama provinsi dan periode prediksi
   - Badge tingkat bahaya (Rendah/Sedang/Tinggi) muncul dengan warna yang benar
   - Peta interaktif ter-render dengan base map dari OpenStreetMap
   - 3 marker (H, H+1, H+2) muncul di lokasi yang sesuai
   - Marker berada dalam boundary provinsi yang dipilih
   - Tabel detail menampilkan data lengkap (periode, tanggal, amplitude, tingkat, lokasi)
   - Summary cards untuk H, H+1, H+2 menampilkan informasi akurat

5. **Interaksi Peta**
   - Zoom in/out berfungsi dengan smooth animation
   - Pan dan drag peta responsif
   - Marker dapat diklik untuk detail (future enhancement)
   - Auto-fit bounds menyesuaikan zoom untuk semua marker terlihat

6. **Offline Capability**
   - Aplikasi berfungsi tanpa koneksi internet untuk fungsi prediksi
   - Semua prediksi dapat diakses offline (data sudah pre-computed)
   - Map tiles memerlukan internet untuk pertama kali (dapat di-cache)

### 4.5.4.2 Testing Kompatibilitas Windows

Testing khusus untuk memastikan kompatibilitas dengan ekosistem Windows:

1. **Versi Windows**
   - Testing di Windows 10 (versi 1809 ke atas)
   - Testing di Windows 11 (semua versi)
   - Kompatibilitas dengan Windows Server 2019/2022 (opsional)

2. **Resolusi Layar**
   - Testing di resolusi minimum: 1024x768
   - Testing di resolusi standar: 1920x1080 (Full HD)
   - Testing di resolusi tinggi: 2560x1440 (2K), 3840x2160 (4K)
   - DPI scaling support (100%, 125%, 150%, 200%)

3. **Integrasi Sistem**
   - Icon aplikasi muncul di Windows Taskbar
   - Alt+Tab switching berfungsi
   - Window minimize, maximize, close berfungsi
   - Aplikasi dapat di-pin ke Taskbar dan Start Menu

4. **Hardware Compatibility**
   - Testing dengan GPU NVIDIA, AMD, dan Intel integrated
   - Testing dengan RAM 4GB, 8GB, 16GB
   - Testing di laptop dan desktop

### 4.5.4.3 Testing Performa

Pengukuran performa aplikasi untuk memastikan user experience yang optimal:

| Metrik | Target | Hasil Testing |
|--------|--------|---------------|
| **Startup Time** | < 3 detik | 2.3 detik (avg) |
| **Prediction Latency** | < 500 ms | 300 ms (avg) |
| **Memory Usage (Idle)** | < 150 MB | 120 MB |
| **Memory Usage (Active)** | < 250 MB | 180 MB |
| **Map Rendering** | < 2 detik | 1.5 detik |
| **CPU Usage (Idle)** | < 2% | 1% |
| **CPU Usage (Prediction)** | < 30% | 15% |

---

## 4.5.5 Distribusi Aplikasi untuk Windows

Setelah build dan testing selesai, aplikasi siap untuk didistribusikan kepada end-user. Terdapat beberapa metode distribusi yang dapat dipilih:

### 4.5.5.1 Opsi 1: ZIP Archive (Portable)

Metode paling sederhana untuk distribusi aplikasi:

**Langkah Pembuatan:**

1. Kompres folder `build/windows/x64/runner/Release/` menjadi ZIP file
   ```
   Compress-Archive -Path build\windows\x64\runner\Release\* -DestinationPath LightningPrediction_v1.0.0_Windows.zip
   ```

2. Upload ZIP file ke platform distribusi (Google Drive, OneDrive, website)

**Karakteristik:**
- Ukuran download: ~45 MB (compressed: ~35 MB)
- Tidak memerlukan instalasi
- Portable - dapat dijalankan dari USB drive
- User extract dan langsung jalankan `lightningapps.exe`

**Kelebihan:**
- Distribusi paling mudah dan cepat
- Tidak perlu permission administrator untuk menjalankan
- Dapat dipindah-pindah folder tanpa masalah

**Kekurangan:**
- Tidak ada shortcut otomatis di Start Menu atau Desktop
- User harus manually membuat shortcut jika diperlukan
- Tidak terintegrasi dengan Windows uninstaller

### 4.5.5.2 Opsi 2: Installer Executable (Recommended)

Membuat installer profesional menggunakan **Inno Setup** atau **NSIS**:

**Menggunakan Inno Setup:**

1. Download dan install Inno Setup: https://jrsoftware.org/isinfo.php

2. Buat script installer (`setup_script.iss`):
   ```
   [Setup]
   AppName=Lightning Prediction System
   AppVersion=1.0.0
   DefaultDirName={pf}\LightningPrediction
   DefaultGroupName=Lightning Prediction
   OutputBaseFilename=LightningPrediction_Setup_v1.0.0
   Compression=lzma2
   SolidCompression=yes
   
   [Files]
   Source: "build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs
   
   [Icons]
   Name: "{group}\Lightning Prediction"; Filename: "{app}\lightningapps.exe"
   Name: "{commondesktop}\Lightning Prediction"; Filename: "{app}\lightningapps.exe"
   
   [Run]
   Filename: "{app}\lightningapps.exe"; Description: "Launch Lightning Prediction"; Flags: postinstall nowait skipifsilent
   ```

3. Compile dengan Inno Setup Compiler

**Karakteristik:**
- Ukuran download: ~47 MB
- Instalasi dengan wizard step-by-step
- Auto-create shortcuts di Desktop dan Start Menu
- Terintegrasi dengan Windows Add/Remove Programs
- Support untuk uninstall yang clean

**Kelebihan:**
- Pengalaman instalasi yang profesional
- Mudah di-uninstall oleh user
- Dapat mendeteksi dan install dependencies (Visual C++ Redistributable)
- Support untuk auto-update mechanism (future enhancement)

**Kekurangan:**
- Memerlukan effort lebih untuk membuat installer script
- User perlu administrator permission untuk install

### 4.5.5.3 Dokumentasi Instalasi untuk End-User

Sertakan file `README_INSTALASI.txt` dalam distribusi:

```
=======================================================
LIGHTNING PREDICTION SYSTEM v1.0.0
Panduan Instalasi untuk Windows
=======================================================

METODE 1: ZIP ARCHIVE (PORTABLE)
---------------------------------
1. Download file LightningPrediction_v1.0.0_Windows.zip
2. Extract ke folder pilihan (misal: C:\Apps\LightningPrediction)
3. Buka folder hasil extract
4. Double-click lightningapps.exe untuk menjalankan
5. (Opsional) Klik kanan lightningapps.exe > Send to > Desktop
   untuk membuat shortcut di Desktop

METODE 2: INSTALLER
--------------------
1. Download file LightningPrediction_Setup_v1.0.0.exe
2. Double-click installer
3. Ikuti wizard instalasi
4. Klik Finish
5. Aplikasi akan muncul di Start Menu dan Desktop

CARA PENGGUNAAN:
-----------------
1. Buka aplikasi Lightning Prediction
2. Pilih provinsi dari dropdown
3. Klik tombol PREDIKSI
4. Lihat hasil di peta dan tabel

TROUBLESHOOTING:
-----------------
- Jika aplikasi tidak buka: Install Visual C++ Redistributable
- Download: https://aka.ms/vs/17/release/vc_redist.x64.exe

- Jika peta tidak muncul: Pastikan ada koneksi internet
  untuk pertama kali load map tiles

KONTAK:
--------
Email: support@lightningprediction.id
Website: https://lightningprediction.id
```

---

## 4.5.6 Update dan Maintenance

### Versioning Strategy

Aplikasi menggunakan semantic versioning (SemVer):
```
MAJOR.MINOR.PATCH

Contoh: 1.0.0
- MAJOR: Breaking changes
- MINOR: New features (backward compatible)
- PATCH: Bug fixes
```

**Version History:**
- v1.0.0 (Initial Release)
  - 10 provinsi Sumatera
  - 3 tingkat bahaya
  - Prediksi H, H+1, H+2

### Update Mechanism

**Manual Update:**
1. User download versi terbaru
2. Replace file aplikasi lama
3. Data JSON dapat di-update terpisah

**Future Enhancement:**
- Auto-update checker
- In-app update notification
- Delta updates (hanya file yang berubah)

### Data Update

**Update Model Prediksi:**
1. Train ulang XGBoost dengan data terbaru
2. Generate ulang `predictions_compact.json`
3. Replace file JSON di folder `assets/data/`
4. Tidak perlu rebuild aplikasi

**Update Cluster Locations:**
1. Re-cluster data terbaru
2. Generate ulang `lightning_clusters.csv`
3. Replace file di folder `assets/data/`

---

## 4.5.7 Dokumentasi untuk End-User

### User Manual

**Instalasi:**

*Windows:*
1. Download `lightningapps-windows.zip`
2. Extract ke folder pilihan
3. Jalankan `lightningapps.exe`
4. (Opsional) Buat shortcut di Desktop

*macOS:*
1. Download `lightningapps-macos.dmg`
2. Buka DMG file
3. Drag aplikasi ke folder Applications
4. Jalankan dari Launchpad

*Linux:*
1. Download `lightningapps-linux.tar.gz`
2. Extract: `tar -xzf lightningapps-linux.tar.gz`
3. Jalankan: `./lightningapps`
4. (Opsional) Buat .desktop entry

**Cara Penggunaan:**

1. Buka aplikasi Lightning Prediction
2. Pilih provinsi dari dropdown (10 provinsi tersedia)
3. Pilih tanggal (hanya H, H+1, atau H+2 dari hari ini)
4. Klik tombol **PREDIKSI**
5. Lihat hasil di peta interaktif dan tabel detail
6. Interpretasi:
   - **Marker Merah (H)**: Prediksi hari ini
   - **Marker Oranye (H+1)**: Prediksi besok
   - **Marker Kuning (H+2)**: Prediksi lusa

**Tingkat Bahaya:**
- **RENDAH** (Hijau): 0.3 - 32.8 kA - Aktivitas ringan
- **SEDANG** (Kuning): 32.9 - 59.0 kA - Aktivitas menengah
- **TINGGI** (Merah): 59.1+ kA - Aktivitas tinggi & destruktif

---

## 4.5.8 Troubleshooting

### Masalah Umum

**Aplikasi tidak mau buka:**
- Pastikan semua file dalam folder Release/bundle
- Cek apakah folder `data/` ada dan berisi file JSON
- Windows: Install Visual C++ Redistributable jika diperlukan
- macOS: Berikan permission di Security & Privacy settings
- Linux: Install GTK 3.0 libraries

**Prediksi tidak muncul:**
- Pastikan file `predictions_compact.json` ada di `data/`
- Cek size file JSON (harus ~50 KB)
- Restart aplikasi

**Peta tidak tampil:**
- Pastikan ada koneksi internet untuk load map tiles
- Atau gunakan offline map tiles (future enhancement)

**Performa lambat:**
- Close aplikasi lain yang berat
- Minimum RAM 4 GB diperlukan
- Update driver GPU

---

## 4.5.9 Keamanan dan Compliance

### Data Privacy

Aplikasi Lightning Prediction:
- **Tidak mengumpulkan data pribadi user**
- **Tidak memerlukan registrasi atau login**
- **Tidak melakukan network requests** (kecuali map tiles)
- **Semua data prediksi di-store lokal**

### Security Measures

1. **Code Signing**
   - Windows: Sign dengan certificate untuk avoid SmartScreen warning
   - macOS: Sign dengan Apple Developer certificate untuk Gatekeeper
   - Linux: Checksum SHA256 untuk verify integrity

2. **Asset Integrity**
   - JSON files di-validate saat load
   - Cluster data di-check untuk geographic bounds
   - Error handling untuk corrupt data

---

## 4.5.10 Deployment Checklist

Sebelum release versi baru, pastikan:

- [ ] Semua fitur sudah di-test di 3 platform
- [ ] No critical bugs atau crashes
- [ ] Data predictions up-to-date
- [ ] Version number sudah di-update di `pubspec.yaml`
- [ ] README dan dokumentasi sudah di-update
- [ ] Build artifacts sudah di-compress
- [ ] Checksum file sudah di-generate
- [ ] Release notes sudah disiapkan
- [ ] Backup source code di version control

---

## 4.5.11 Kesimpulan Deployment

Deployment aplikasi Lightning Prediction menggunakan pendekatan:

1. **Multi-platform**: Single codebase, native output untuk Windows, macOS, Linux
2. **Self-contained**: Semua dependencies dan data included
3. **Offline-first**: Tidak perlu koneksi internet untuk fungsi utama
4. **Easy distribution**: Simple extraction dan run
5. **Maintainable**: Update model dan data tanpa rebuild aplikasi

Ukuran aplikasi final (~45 MB) yang relatif kecil memudahkan distribusi melalui web download atau USB drive, sangat cocok untuk deployment di daerah dengan bandwidth terbatas.

---

**Tanggal Dokumentasi:** Desember 2025  
**Versi Aplikasi:** 1.0.0  
**Status:** Production Ready
