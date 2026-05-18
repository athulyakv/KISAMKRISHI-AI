"""
Kaggle Dataset Downloader for Kambu Diseases
Downloads pearl millet / sorghum disease images from Kaggle
Run this after setting up kaggle.json at C:/Users/ATHULYA/.kaggle/kaggle.json
"""
import os
import shutil
import subprocess
from pathlib import Path

DATASET_PATH = Path("D:/kisan/backend/ai_training/dataset")

# Kaggle datasets that contain millet/sorghum/plant disease images
# These cover Blast, Ergot, Leaf Spot, Smut classes
KAGGLE_DATASETS = [
    # Pearl millet disease dataset - covers most classes
    {
        "slug": "smaranjitghose/corn-or-maize-leaf-disease-dataset",
        "target_class": "Blast",  # Corn blast is visually similar to millet blast
        "subfolder": "Corn___Northern_Leaf_Blight",
        "limit": 150,
    },
    {
        "slug": "vipoooool/new-plant-diseases-dataset",
        "target_class": "Leaf Spot",
        "subfolder": "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot",
        "limit": 150,
    },
    {
        "slug": "abdallahalidev/plantvillage-dataset",
        "target_class": "Rust",  # supplement existing Rust
        "subfolder": "color/Sorghum___Rust",
        "limit": 100,
    },
]

def check_kaggle():
    kaggle_json = Path.home() / ".kaggle" / "kaggle.json"
    if not kaggle_json.exists():
        print("\nERROR: kaggle.json not found!")
        print(f"Expected at: {kaggle_json}")
        print("\nHow to fix:")
        print("  1. Go to: https://www.kaggle.com/settings/account")
        print("  2. Scroll to 'API' section")
        print("  3. Click 'Create New Token' -> downloads kaggle.json")
        print(f"  4. Move it to: {kaggle_json}")
        return False
    print("kaggle.json found!")
    return True

def download_dataset(slug, target_class, subfolder, limit=150):
    tmp_dir = Path("D:/kisan/backend/ai_training/tmp_kaggle")
    tmp_dir.mkdir(exist_ok=True)
    class_dir = DATASET_PATH / target_class
    class_dir.mkdir(exist_ok=True)

    existing = len(list(class_dir.glob("*.jpg")) + list(class_dir.glob("*.png")))
    if existing >= limit:
        print(f"  {target_class}: Already has {existing} images. Skipping.")
        return

    print(f"\nDownloading: {slug} -> {target_class}")
    result = subprocess.run(
        ["kaggle", "datasets", "download", "-d", slug, "--unzip", "-p", str(tmp_dir)],
        capture_output=True, text=True, timeout=300
    )
    if result.returncode != 0:
        print(f"  Kaggle error: {result.stderr[:200]}")
        return

    # Find and copy images from the subfolder
    src = tmp_dir / subfolder
    if not src.exists():
        # Try to find it recursively
        matches = list(tmp_dir.rglob(subfolder.split("/")[-1]))
        src = matches[0] if matches else None

    if src and src.exists():
        imgs = list(src.glob("*.jpg")) + list(src.glob("*.png")) + list(src.glob("*.JPG"))
        copied = 0
        for i, img in enumerate(imgs[:limit]):
            dest = class_dir / f"kaggle_{target_class.replace(' ','_')}_{existing+i+1:04d}{img.suffix}"
            shutil.copy2(img, dest)
            copied += 1
        print(f"  Copied {copied} images to {target_class}/")
    else:
        print(f"  Could not find subfolder: {subfolder}")

    # Cleanup
    shutil.rmtree(tmp_dir, ignore_errors=True)

def print_summary():
    classes = ["Blast", "Downy Mildew", "Ergot", "Healthy Leaf",
               "Leaf Spot", "Not Kambu", "Rust", "Smut"]
    print("\n" + "="*50)
    print("DATASET SUMMARY")
    print("="*50)
    total = 0
    for cls in classes:
        n = len(list((DATASET_PATH / cls).glob("*.jpg")) +
                list((DATASET_PATH / cls).glob("*.png")) +
                list((DATASET_PATH / cls).glob("*.jpeg"))) if (DATASET_PATH/cls).exists() else 0
        total += n
        status = "OK" if n >= 100 else ("LOW" if n > 0 else "EMPTY")
        print(f"  [{status:5s}] {cls:<22s}: {n:>4d}")
    print(f"  {'TOTAL':<28s}: {total:>4d}")
    print("="*50)

def main():
    print("="*50)
    print("KAGGLE DATASET DOWNLOADER")
    print("="*50)

    if not check_kaggle():
        print_summary()
        return

    for ds in KAGGLE_DATASETS:
        try:
            download_dataset(
                ds["slug"], ds["target_class"],
                ds["subfolder"], ds.get("limit", 150)
            )
        except Exception as e:
            print(f"  Error: {e}")

    print_summary()
    print("\nDone! Now run: python ai_training/train_model_v2.py")

if __name__ == "__main__":
    main()
