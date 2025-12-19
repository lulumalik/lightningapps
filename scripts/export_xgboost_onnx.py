"""
Export XGBoost Model to ONNX Format for Flutter Desktop App
============================================================

This script trains an XGBoost model on lightning data and exports it to ONNX format
for offline inference in the Flutter desktop application.

Thresholds (3 clusters):
- Rendah: amplitude <= 19.0 kA
- Sedang: 19.0 < amplitude <= 80.0 kA
- Tinggi: amplitude > 80.0 kA
"""

import os
import sys
import numpy as np
import pandas as pd
from pathlib import Path
import pickle
import json

# Add parent directory to path
sys.path.insert(0, str(Path(__file__).parent.parent.parent))

from sklearn.model_selection import train_test_split
from sklearn.preprocessing import LabelEncoder
import xgboost as xgb

# ONNX conversion
from skl2onnx import convert_sklearn
from skl2onnx.common.data_types import FloatTensorType
import onnxmltools
from onnxmltools.convert import convert_xgboost

# Paths
BASE_DIR = Path(__file__).parent.parent.parent
DATA_CSV = BASE_DIR / "output_danger_level_4classes" / "lightning_data_with_danger_levels_4classes.csv"
PROVINCE_CSV = BASE_DIR / "output_province_means" / "province_means_data.csv"
OUTPUT_DIR = Path(__file__).parent.parent / "assets" / "models"

# Danger level thresholds (3 clusters)
THRESHOLDS = {
    "rendah_max": 19.0,
    "sedang_max": 80.0
}

def classify_danger_level(amplitude):
    """Classify danger level based on amplitude thresholds."""
    amp = abs(amplitude)
    if amp <= THRESHOLDS["rendah_max"]:
        return "Rendah"
    elif amp <= THRESHOLDS["sedang_max"]:
        return "Sedang"
    else:
        return "Tinggi"

def load_and_prepare_data():
    """Load lightning data and prepare features for training."""
    print("Loading data...")
    
    # Load a sample for training (full dataset is too large)
    # We'll use stratified sampling
    df = pd.read_csv(DATA_CSV, nrows=500000)  # Load first 500k rows
    
    print(f"Loaded {len(df)} records")
    
    # Create features
    # Features: latitude, longitude, month, hour, day_of_year
    features = ['latitude', 'longitude', 'month', 'hour', 'day_of_year']
    
    # Check available columns
    print(f"Available columns: {df.columns.tolist()}")
    
    # Prepare features
    X = df[features].copy()
    
    # Create target based on amplitude
    if 'amplitude (kA)' in df.columns:
        df['danger_level'] = df['amplitude (kA)'].apply(classify_danger_level)
    elif 'amplitude_abs' in df.columns:
        df['danger_level'] = df['amplitude_abs'].apply(classify_danger_level)
    
    y = df['danger_level']
    
    # Encode labels
    le = LabelEncoder()
    y_encoded = le.fit_transform(y)
    
    print(f"Classes: {le.classes_}")
    print(f"Class distribution: {pd.Series(y_encoded).value_counts()}")
    
    return X, y_encoded, le, features

def train_xgboost_model(X, y):
    """Train XGBoost classifier."""
    print("\nTraining XGBoost model...")
    
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42, stratify=y
    )
    
    # Best hyperparameters from tuning
    model = xgb.XGBClassifier(
        learning_rate=0.05,
        max_depth=3,
        min_child_weight=2,
        n_estimators=100,
        objective='multi:softmax',
        num_class=3,
        random_state=42,
        n_jobs=-1
    )
    
    model.fit(X_train, y_train)
    
    # Evaluate
    train_acc = model.score(X_train, y_train)
    test_acc = model.score(X_test, y_test)
    
    print(f"Training accuracy: {train_acc:.4f}")
    print(f"Test accuracy: {test_acc:.4f}")
    
    return model

def export_to_onnx(model, features, le):
    """Export XGBoost model to ONNX format."""
    print("\nExporting to ONNX...")
    
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    
    # Define input type
    initial_type = [('float_input', FloatTensorType([None, len(features)]))]
    
    # Convert to ONNX
    onnx_model = convert_xgboost(
        model, 
        initial_types=initial_type,
        target_opset=12
    )
    
    # Save ONNX model
    onnx_path = OUTPUT_DIR / "lightning_xgboost.onnx"
    with open(onnx_path, "wb") as f:
        f.write(onnx_model.SerializeToString())
    
    print(f"ONNX model saved to: {onnx_path}")
    
    # Save label encoder mapping
    label_mapping = {int(i): label for i, label in enumerate(le.classes_)}
    mapping_path = OUTPUT_DIR / "label_mapping.json"
    with open(mapping_path, "w") as f:
        json.dump(label_mapping, f, indent=2)
    
    print(f"Label mapping saved to: {mapping_path}")
    
    # Save feature names
    feature_path = OUTPUT_DIR / "feature_names.json"
    with open(feature_path, "w") as f:
        json.dump(features, f, indent=2)
    
    print(f"Feature names saved to: {feature_path}")
    
    return onnx_path

def create_province_data():
    """Create province data JSON for Flutter app."""
    print("\nCreating province data...")
    
    df = pd.read_csv(PROVINCE_CSV)
    
    provinces = []
    for _, row in df.iterrows():
        provinces.append({
            "name": row["Provinsi"],
            "min_lat": float(row["Min_Lat"]),
            "max_lat": float(row["Max_Lat"]),
            "min_lon": float(row["Min_Lon"]),
            "max_lon": float(row["Max_Lon"]),
            "center_lat": float(row["Mean_Lat"]),
            "center_lon": float(row["Mean_Lon"]),
            "avg_amplitude": float(row["Amplitudo_kA"])
        })
    
    province_path = OUTPUT_DIR / "provinces.json"
    with open(province_path, "w") as f:
        json.dump(provinces, f, indent=2)
    
    print(f"Province data saved to: {province_path}")
    
    return provinces

def create_sample_prediction_data():
    """Create sample prediction data for testing."""
    print("\nCreating sample prediction data...")
    
    # Load some sample data for each province
    df = pd.read_csv(DATA_CSV, nrows=100000)
    province_df = pd.read_csv(PROVINCE_CSV)
    
    sample_data = []
    
    for _, prov in province_df.iterrows():
        prov_name = prov["Provinsi"]
        min_lat, max_lat = prov["Min_Lat"], prov["Max_Lat"]
        min_lon, max_lon = prov["Min_Lon"], prov["Max_Lon"]
        
        # Filter data for this province
        mask = (
            (df["latitude"] >= min_lat) & (df["latitude"] <= max_lat) &
            (df["longitude"] >= min_lon) & (df["longitude"] <= max_lon)
        )
        prov_data = df[mask]
        
        if len(prov_data) > 0:
            # Get daily statistics
            if 'amplitude (kA)' in prov_data.columns:
                amp_col = 'amplitude (kA)'
            else:
                amp_col = 'amplitude_abs'
            
            sample_data.append({
                "province": prov_name,
                "avg_amplitude": float(prov_data[amp_col].abs().mean()),
                "max_amplitude": float(prov_data[amp_col].abs().max()),
                "count": int(len(prov_data))
            })
    
    sample_path = OUTPUT_DIR / "sample_data.json"
    with open(sample_path, "w") as f:
        json.dump(sample_data, f, indent=2)
    
    print(f"Sample data saved to: {sample_path}")

def main():
    """Main function to train and export model."""
    print("=" * 60)
    print("XGBoost to ONNX Export for Lightning Prediction App")
    print("=" * 60)
    
    # Load and prepare data
    X, y, le, features = load_and_prepare_data()
    
    # Train model
    model = train_xgboost_model(X, y)
    
    # Export to ONNX
    export_to_onnx(model, features, le)
    
    # Create province data
    create_province_data()
    
    # Create sample data
    create_sample_prediction_data()
    
    print("\n" + "=" * 60)
    print("Export complete!")
    print("=" * 60)

if __name__ == "__main__":
    main()
