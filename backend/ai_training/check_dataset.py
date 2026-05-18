import os
from pathlib import Path

dataset_dir = Path(r"d:\kisan\backend\dataset")
print(f"Analyzing {dataset_dir}...")

for split in ["train", "valid", "test"]:
    split_dir = dataset_dir / split
    if not split_dir.exists():
        print(f"{split} dir not found!")
        continue
        
    print(f"\n--- {split.upper()} ---")
    items = list(split_dir.iterdir())
    
    dirs = [d for d in items if d.is_dir()]
    files = [f for f in items if f.is_file()]
    
    print(f"Directories: {len(dirs)}")
    for d in dirs:
        print(f"  - {d.name} ({len(list(d.iterdir()))} files)")
        
    print(f"Files in root: {len(files)}")
    
    # Check for annotation files
    csv_files = [f for f in files if f.suffix == '.csv']
    json_files = [f for f in files if f.suffix == '.json']
    
    if csv_files:
        print(f"CSV files found: {[f.name for f in csv_files]}")
        with open(csv_files[0], 'r') as f:
            print("First 3 lines of CSV:")
            print(f.readline().strip())
            print(f.readline().strip())
            print(f.readline().strip())
    if json_files:
        print(f"JSON files found: {[f.name for f in json_files]}")
