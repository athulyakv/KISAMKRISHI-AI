import os
import shutil
import pandas as pd
from pathlib import Path

# Paths
SRC_DIR = Path(r"d:\kisan\backend\dataset")
DEST_DIR = Path(r"d:\kisan\backend\ai_training\dataset")

def organize_split(split_name):
    src_split = SRC_DIR / split_name
    csv_path = src_split / "_classes.csv"
    
    if not csv_path.exists():
        print(f"Skipping {split_name} because _classes.csv is missing.")
        return
        
    print(f"Organizing {split_name} data...")
    df = pd.read_csv(csv_path)
    
    # Strip leading spaces from column names (Roboflow exports often have ' Downy', ' Healthy')
    df.columns = df.columns.str.strip()
    
    for idx, row in df.iterrows():
        filename = row['filename']
        
        # Determine the class based on the one-hot columns
        if 'Healthy' in df.columns and row['Healthy'] == 1:
            class_name = "Healthy Leaf"
        elif 'Downy' in df.columns and row['Downy'] == 1:
            class_name = "Downy Mildew"
        elif 'Rust' in df.columns and row['Rust'] == 1:
            class_name = "Rust"
        else:
            continue # Skip images that don't match our main 3 classes for this dataset
            
        # Create destination folder: e.g., dataset/train/Healthy Leaf/
        # Wait, Keras flow_from_directory expects ALL training data in one root, e.g. dataset/train/Class
        # BUT train_model.py expects dataset/Class (without train/val split because it splits using validation_split=0.15)
        # We will merge train, valid, test into one dataset directory since train_model.py handles the split!
        dest_class_dir = DEST_DIR / class_name
        dest_class_dir.mkdir(parents=True, exist_ok=True)
        
        src_img_path = src_split / filename
        dest_img_path = dest_class_dir / f"{split_name}_{filename}"
        
        if src_img_path.exists():
            shutil.copy2(src_img_path, dest_img_path)

if __name__ == "__main__":
    if DEST_DIR.exists():
        # Clear out the dummy dataset
        shutil.rmtree(DEST_DIR)
    
    DEST_DIR.mkdir(parents=True, exist_ok=True)
    
    organize_split("train")
    organize_split("valid")
    organize_split("test")
    
    print("Dataset reorganized successfully! You can now run train_model.py.")
