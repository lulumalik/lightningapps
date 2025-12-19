"""
Train XGBoost Model dengan Data Lengkap 6.9 Juta Records
=========================================================

Script ini:
1. Load data lightning 6.9 juta records
2. Train XGBoost dengan hyperparameter terbaik
3. Generate prediksi per provinsi per bulan
4. Export ke JSON untuk Flutter app

Thresholds (3 clusters):
- Rendah: amplitude <= 19.0 kA
- Sedang: 19.0 < amplitude <= 80.0 kA  
- Tinggi: amplitude > 80.0 kA
"""

import os
import sys
import json
import numpy as np
import pandas as pd
from pathlib import Path
from datetime import datetime, timedelta
import warnings
warnings.filterwarnings('ignore')

from sklearn.model_selection import train_test_split
from sklearn.preprocessing import LabelEncoder
from sklearn.metrics import accuracy_score, classification_report
import xgboost as xgb

# Paths
BASE_DIR = Path(__file__).parent.parent.parent
DATA_CSV = BASE_DIR / "output_danger_level_4classes" / "lightning_data_with_danger_levels_4classes.csv"
PROVINCE_CSV = BASE_DIR / "output_province_means" / "province_means_data.csv"
OUTPUT_DIR = Path(__file__).parent.parent / "assets" / "data"

# Danger level thresholds (3 clusters)
AMPLITUDE_THRESHOLDS = {
    "rendah_max": 19.0,
    "sedang_max": 80.0
}

def classify_danger_level(amplitude):
    """Classify danger level based on amplitude thresholds."""
    amp = abs(amplitude)
    if amp <= AMPLITUDE_THRESHOLDS["rendah_max"]:
        return "Rendah"
    elif amp <= AMPLITUDE_THRESHOLDS["sedang_max"]:
        return "Sedang"
    else:
        return "Tinggi"

def load_province_data():
    """Load province boundaries."""
    df = pd.read_csv(PROVINCE_CSV)
    provinces = {}
    for _, row in df.iterrows():
        provinces[row["Provinsi"]] = {
            "name": row["Provinsi"],
            "min_lat": float(row["Min_Lat"]),
            "max_lat": float(row["Max_Lat"]),
            "min_lon": float(row["Min_Lon"]),
            "max_lon": float(row["Max_Lon"]),
            "center_lat": float(row["Mean_Lat"]),
            "center_lon": float(row["Mean_Lon"]),
            "avg_amplitude": float(row["Amplitudo_kA"])
        }
    return provinces

def load_lightning_data():
    """Load full lightning dataset."""
    print("Loading lightning data (this may take a while)...")
    
    # Check file size
    file_size = DATA_CSV.stat().st_size / (1024 * 1024 * 1024)
    print(f"File size: {file_size:.2f} GB")
    
    # Load data in chunks for memory efficiency
    chunks = []
    chunk_size = 500000
    
    for i, chunk in enumerate(pd.read_csv(DATA_CSV, chunksize=chunk_size)):
        chunks.append(chunk)
        print(f"  Loaded chunk {i+1}: {len(chunk)} rows")
        if i >= 13:  # ~7 million rows
            break
    
    df = pd.concat(chunks, ignore_index=True)
    print(f"Total loaded: {len(df):,} records")
    
    return df

def assign_province(row, provinces):
    """Assign province based on coordinates."""
    lat, lon = row['latitude'], row['longitude']
    
    for prov_name, bounds in provinces.items():
        if (bounds['min_lat'] <= lat <= bounds['max_lat'] and
            bounds['min_lon'] <= lon <= bounds['max_lon']):
            return prov_name
    
    return None

def prepare_features(df):
    """Prepare features for XGBoost training."""
    print("Preparing features...")
    
    # Features
    feature_cols = ['latitude', 'longitude', 'month', 'hour', 'day_of_year']
    
    # Check columns
    available_cols = df.columns.tolist()
    print(f"Available columns: {available_cols[:10]}...")
    
    # Ensure required columns exist
    if 'month' not in df.columns:
        if 'year' in df.columns and 'day_of_year' in df.columns:
            # Create date from year and day_of_year
            df['date'] = pd.to_datetime(df['year'].astype(str) + df['day_of_year'].astype(str).str.zfill(3), format='%Y%j')
            df['month'] = df['date'].dt.month
    
    if 'hour' not in df.columns:
        df['hour'] = 12  # Default to noon if not available
    
    if 'day_of_year' not in df.columns:
        df['day_of_year'] = 180  # Default to mid-year
    
    X = df[feature_cols].copy()
    
    # Target: danger level based on amplitude
    if 'amplitude (kA)' in df.columns:
        amp_col = 'amplitude (kA)'
    elif 'amplitude_abs' in df.columns:
        amp_col = 'amplitude_abs'
    else:
        raise ValueError("No amplitude column found!")
    
    df['danger_level'] = df[amp_col].apply(classify_danger_level)
    y = df['danger_level']
    
    print(f"Features shape: {X.shape}")
    print(f"Target distribution:\n{y.value_counts()}")
    
    return X, y, df

def train_xgboost(X, y):
    """Train XGBoost classifier with best hyperparameters."""
    print("\n" + "="*60)
    print("Training XGBoost Model")
    print("="*60)
    
    # Encode labels
    le = LabelEncoder()
    y_encoded = le.fit_transform(y)
    
    print(f"Classes: {le.classes_}")
    
    # Split data
    X_train, X_test, y_train, y_test = train_test_split(
        X, y_encoded, test_size=0.2, random_state=42, stratify=y_encoded
    )
    
    print(f"Training set: {len(X_train):,} samples")
    print(f"Test set: {len(X_test):,} samples")
    
    # Best hyperparameters from tuning
    model = xgb.XGBClassifier(
        learning_rate=0.05,
        max_depth=3,
        min_child_weight=2,
        n_estimators=100,
        objective='multi:softmax',
        num_class=3,
        random_state=42,
        n_jobs=-1,
        tree_method='hist',  # Faster for large datasets
        verbosity=1
    )
    
    print("\nTraining model...")
    model.fit(
        X_train, y_train,
        eval_set=[(X_test, y_test)],
        verbose=True
    )
    
    # Evaluate
    y_pred = model.predict(X_test)
    accuracy = accuracy_score(y_test, y_pred)
    
    print(f"\n{'='*60}")
    print(f"Model Accuracy: {accuracy:.4f} ({accuracy*100:.2f}%)")
    print(f"{'='*60}")
    
    print("\nClassification Report:")
    print(classification_report(y_test, y_pred, target_names=le.classes_))
    
    return model, le

def generate_province_predictions(model, le, df, provinces):
    """Generate predictions per province per month."""
    print("\n" + "="*60)
    print("Generating Province Predictions")
    print("="*60)
    
    predictions = {}
    
    for prov_name, prov_data in provinces.items():
        print(f"\nProcessing {prov_name}...")
        
        # Filter data for this province
        mask = (
            (df['latitude'] >= prov_data['min_lat']) & 
            (df['latitude'] <= prov_data['max_lat']) &
            (df['longitude'] >= prov_data['min_lon']) & 
            (df['longitude'] <= prov_data['max_lon'])
        )
        prov_df = df[mask]
        
        if len(prov_df) == 0:
            print(f"  No data for {prov_name}")
            continue
        
        print(f"  Found {len(prov_df):,} records")
        
        # Calculate monthly statistics
        monthly_stats = {}
        
        for month in range(1, 13):
            month_df = prov_df[prov_df['month'] == month]
            
            if len(month_df) == 0:
                continue
            
            # Get amplitude column
            if 'amplitude (kA)' in month_df.columns:
                amp_col = 'amplitude (kA)'
            else:
                amp_col = 'amplitude_abs'
            
            # Calculate statistics
            amp_values = month_df[amp_col].abs()
            
            # Predict danger levels
            features = month_df[['latitude', 'longitude', 'month', 'hour', 'day_of_year']]
            predictions_raw = model.predict(features)
            danger_levels = le.inverse_transform(predictions_raw)
            
            # Count danger levels
            level_counts = pd.Series(danger_levels).value_counts()
            dominant_level = level_counts.idxmax()
            
            # Get representative location (max amplitude point)
            max_idx = amp_values.idxmax()
            max_row = month_df.loc[max_idx]
            
            monthly_stats[month] = {
                "avg_amplitude": round(float(amp_values.mean()), 2),
                "max_amplitude": round(float(amp_values.max()), 2),
                "min_amplitude": round(float(amp_values.min()), 2),
                "std_amplitude": round(float(amp_values.std()), 2),
                "count": int(len(month_df)),
                "dominant_level": dominant_level,
                "level_distribution": {
                    "Rendah": int(level_counts.get("Rendah", 0)),
                    "Sedang": int(level_counts.get("Sedang", 0)),
                    "Tinggi": int(level_counts.get("Tinggi", 0))
                },
                "representative_lat": round(float(max_row['latitude']), 4),
                "representative_lon": round(float(max_row['longitude']), 4)
            }
        
        predictions[prov_name] = {
            "province_info": prov_data,
            "monthly_predictions": monthly_stats,
            "total_records": int(len(prov_df))
        }
    
    return predictions

def save_predictions(predictions, model_info):
    """Save predictions to JSON for Flutter app."""
    print("\n" + "="*60)
    print("Saving Predictions")
    print("="*60)
    
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    
    # Save main predictions file
    output_data = {
        "model_info": model_info,
        "thresholds": AMPLITUDE_THRESHOLDS,
        "danger_levels": ["Rendah", "Sedang", "Tinggi"],
        "provinces": predictions,
        "generated_at": datetime.now().isoformat()
    }
    
    output_path = OUTPUT_DIR / "xgboost_predictions.json"
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(output_data, f, indent=2, ensure_ascii=False)
    
    print(f"Saved predictions to: {output_path}")
    
    # Also save a compact version for faster loading
    compact_data = {}
    for prov_name, prov_data in predictions.items():
        compact_data[prov_name] = {
            "center": [prov_data["province_info"]["center_lat"], 
                      prov_data["province_info"]["center_lon"]],
            "avg_amp": prov_data["province_info"]["avg_amplitude"],
            "monthly": {}
        }
        for month, stats in prov_data["monthly_predictions"].items():
            compact_data[prov_name]["monthly"][month] = {
                "amp": stats["avg_amplitude"],
                "max": stats["max_amplitude"],
                "level": stats["dominant_level"],
                "lat": stats["representative_lat"],
                "lon": stats["representative_lon"]
            }
    
    compact_path = OUTPUT_DIR / "predictions_compact.json"
    with open(compact_path, 'w', encoding='utf-8') as f:
        json.dump(compact_data, f, ensure_ascii=False)
    
    print(f"Saved compact predictions to: {compact_path}")
    
    return output_path

def main():
    print("="*60)
    print("XGBoost Training with Full Dataset (6.9M records)")
    print("="*60)
    print(f"Started at: {datetime.now()}")
    
    # Load province data
    provinces = load_province_data()
    print(f"Loaded {len(provinces)} provinces")
    
    # Load lightning data
    df = load_lightning_data()
    
    # Prepare features
    X, y, df = prepare_features(df)
    
    # Train XGBoost
    model, le = train_xgboost(X, y)
    
    # Generate predictions per province
    predictions = generate_province_predictions(model, le, df, provinces)
    
    # Model info
    model_info = {
        "algorithm": "XGBoost",
        "hyperparameters": {
            "learning_rate": 0.05,
            "max_depth": 3,
            "min_child_weight": 2,
            "n_estimators": 100
        },
        "training_samples": len(X),
        "features": ['latitude', 'longitude', 'month', 'hour', 'day_of_year']
    }
    
    # Save predictions
    output_path = save_predictions(predictions, model_info)
    
    print("\n" + "="*60)
    print("Training Complete!")
    print("="*60)
    print(f"Finished at: {datetime.now()}")
    print(f"\nOutput file: {output_path}")
    print("\nYou can now run the Flutter app with real XGBoost predictions!")

if __name__ == "__main__":
    main()
