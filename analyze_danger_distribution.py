import json

# Load XGBoost predictions
try:
    with open('assets/data/predictions_compact.json', encoding='utf-8') as f:
        xgboost_data = json.load(f)
    
    print("="*60)
    print("ANALISIS DISTRIBUSI DANGER LEVEL DALAM DATA XGBOOST")
    print("="*60)
    print()
    
    # Thresholds
    thresholds = {
        'rendah': (0, 32.8),
        'sedang': (32.9, 59.0),
        'tinggi': (59.1, float('inf'))
    }
    
    total_predictions = 0
    danger_counts = {'rendah': 0, 'sedang': 0, 'tinggi': 0}
    amplitude_samples = {'rendah': [], 'sedang': [], 'tinggi': []}
    
    # Analyze each province
    for prov_name, prov_data in xgboost_data.items():
        print(f"📍 {prov_name}:")
        
        monthly_data = prov_data.get('monthly', {})
        prov_counts = {'rendah': 0, 'sedang': 0, 'tinggi': 0}
        
        for month, data in monthly_data.items():
            amp = data.get('amp', 0)
            level = data.get('level', 'rendah').lower()
            
            total_predictions += 1
            
            # Count by reported level
            if level in prov_counts:
                prov_counts[level] += 1
                danger_counts[level] += 1
            
            # Collect amplitude samples
            if level in amplitude_samples:
                amplitude_samples[level].append(amp)
        
        # Show distribution for this province
        total_prov = sum(prov_counts.values())
        if total_prov > 0:
            rendah_pct = (prov_counts['rendah'] / total_prov) * 100
            sedang_pct = (prov_counts['sedang'] / total_prov) * 100
            tinggi_pct = (prov_counts['tinggi'] / total_prov) * 100
            
            print(f"   Rendah: {prov_counts['rendah']}/12 ({rendah_pct:.0f}%)")
            print(f"   Sedang: {prov_counts['sedang']}/12 ({sedang_pct:.0f}%)")
            print(f"   Tinggi: {prov_counts['tinggi']}/12 ({tinggi_pct:.0f}%)")
        print()
    
    # Overall statistics
    print("="*60)
    print("DISTRIBUSI KESELURUHAN:")
    print("="*60)
    
    rendah_pct = (danger_counts['rendah'] / total_predictions) * 100
    sedang_pct = (danger_counts['sedang'] / total_predictions) * 100
    tinggi_pct = (danger_counts['tinggi'] / total_predictions) * 100
    
    print(f"Total prediksi: {total_predictions}")
    print(f"🟢 Rendah: {danger_counts['rendah']} ({rendah_pct:.1f}%)")
    print(f"🟠 Sedang: {danger_counts['sedang']} ({sedang_pct:.1f}%)")
    print(f"🔴 Tinggi: {danger_counts['tinggi']} ({tinggi_pct:.1f}%)")
    print()
    
    # Amplitude analysis
    print("="*60)
    print("ANALISIS AMPLITUDE:")
    print("="*60)
    
    for level in ['rendah', 'sedang', 'tinggi']:
        amps = amplitude_samples[level]
        if amps:
            print(f"{level.upper()}:")
            print(f"  Jumlah: {len(amps)}")
            print(f"  Range: {min(amps):.2f} - {max(amps):.2f} kA")
            print(f"  Rata-rata: {sum(amps)/len(amps):.2f} kA")
            print(f"  Sample: {amps[:5]}")
            print()
    
    # Check current month (December = 12)
    print("="*60)
    print("PREDIKSI BULAN DESEMBER (BULAN INI):")
    print("="*60)
    
    dec_counts = {'rendah': 0, 'sedang': 0, 'tinggi': 0}
    
    for prov_name, prov_data in xgboost_data.items():
        monthly_data = prov_data.get('monthly', {})
        dec_data = monthly_data.get('12', {})  # December
        
        if dec_data:
            amp = dec_data.get('amp', 0)
            level = dec_data.get('level', 'rendah').lower()
            dec_counts[level] += 1
            
            print(f"{prov_name}: {amp:.2f} kA → {level.upper()}")
    
    print(f"\nDesember summary:")
    print(f"🟢 Rendah: {dec_counts['rendah']}")
    print(f"🟠 Sedang: {dec_counts['sedang']}")
    print(f"🔴 Tinggi: {dec_counts['tinggi']}")
    
    if dec_counts['rendah'] == len(xgboost_data):
        print("\n⚠️  SEMUA PROVINSI DI BULAN DESEMBER BERNILAI RENDAH!")
        print("   Ini menjelaskan kenapa prediksi selalu 'Rendah'")
    
except Exception as e:
    print(f"Error loading data: {e}")
