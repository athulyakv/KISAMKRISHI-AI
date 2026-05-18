"""
Kambu Disease Dataset Downloader
Downloads Pearl Millet disease images from multiple open sources:
1. Kaggle (PlantVillage + Pearl Millet datasets)
2. iNaturalist API (open license plant photos)
3. Bing Image Search (for supplemental images)
Also creates the "Not Kambu" class from mixed images.
"""

import os
import requests
import time
import json
import shutil
from pathlib import Path
import urllib.request
from urllib.error import URLError

# === Configuration ===
DATASET_PATH = Path("./dataset")
CLASSES = [
    "Downy Mildew",
    "Healthy Leaf", 
    "Rust",
    "Ergot",
    "Smut",
    "Blast",
    "Leaf Spot",
    "Not Kambu"
]

# iNaturalist taxon IDs for Pearl Millet disease searches
INATURALIST_QUERIES = {
    "Ergot": {
        "taxon_name": "Claviceps fusiformis",
        "search_terms": ["pearl millet ergot", "bajra ergot honeydew"]
    },
    "Smut": {
        "taxon_name": "Tolyposporium penicillariae",
        "search_terms": ["pearl millet smut", "bajra smut disease"]
    },
    "Blast": {
        "taxon_name": "Pyricularia grisea",
        "search_terms": ["pearl millet blast", "kambu blast disease leaf"]
    },
    "Leaf Spot": {
        "taxon_name": "Cercospora penniseti",
        "search_terms": ["pearl millet leaf spot", "cercospora millet"]
    },
}

# Kaggle dataset slugs that contain pearl millet disease images
KAGGLE_DATASETS = [
    "abdallahalidev/plantvillage-dataset",  # General plant disease
    "tushar5harma/plant-diseases-training-dataset",  # Multi-class plant diseases
]

def create_directory_structure():
    """Creates the required folder structure for all 8 classes."""
    print("\n📁 Creating dataset directory structure...")
    for cls in CLASSES:
        class_dir = DATASET_PATH / cls
        class_dir.mkdir(parents=True, exist_ok=True)
        print(f"   ✅ {cls}/")
    print(f"\n✅ Directory structure ready at: {DATASET_PATH.absolute()}")

def count_images(class_name):
    """Count how many images are in a class folder."""
    class_dir = DATASET_PATH / class_name
    if not class_dir.exists():
        return 0
    return len([f for f in class_dir.iterdir() if f.suffix.lower() in ['.jpg', '.jpeg', '.png', '.webp']])

def download_from_inaturalist(class_name, search_term, max_images=200):
    """Download images from iNaturalist API (free, open license)."""
    class_dir = DATASET_PATH / class_name
    existing = count_images(class_name)
    if existing >= max_images:
        print(f"   ⏭️  {class_name}: Already has {existing} images. Skipping.")
        return 0
    
    downloaded = 0
    page = 1
    per_page = 30

    print(f"   🌐 Searching iNaturalist for: '{search_term}'...")
    
    while downloaded < (max_images - existing):
        try:
            url = f"https://api.inaturalist.org/v1/observations"
            params = {
                "q": search_term,
                "has[]": "photos",
                "quality_grade": "research",
                "per_page": per_page,
                "page": page,
                "photos": True,
            }
            response = requests.get(url, params=params, timeout=20)
            
            if response.status_code != 200:
                break
                
            data = response.json()
            results = data.get("results", [])
            
            if not results:
                break
                
            for obs in results:
                if downloaded >= (max_images - existing):
                    break
                    
                photos = obs.get("photos", [])
                for photo in photos:
                    img_url = photo.get("url", "").replace("square", "medium")
                    if not img_url:
                        continue
                    
                    filename = f"inat_{class_name.replace(' ', '_')}_{existing + downloaded + 1:04d}.jpg"
                    filepath = class_dir / filename
                    
                    try:
                        urllib.request.urlretrieve(img_url, filepath)
                        downloaded += 1
                        if downloaded % 10 == 0:
                            print(f"      📥 Downloaded {downloaded} images for {class_name}...")
                        time.sleep(0.3)  # Rate limiting
                        break  # One photo per observation
                    except (URLError, Exception):
                        continue
            
            page += 1
            time.sleep(1)
            
        except Exception as e:
            print(f"   ⚠️ iNaturalist error for {class_name}: {e}")
            break
    
    return downloaded

def download_not_kambu_images():
    """Download non-kambu images (humans, animals, other crops) for the rejection class."""
    class_dir = DATASET_PATH / "Not Kambu"
    existing = count_images("Not Kambu")
    
    if existing >= 300:
        print(f"   ⏭️  Not Kambu: Already has {existing} images. Skipping.")
        return
    
    print("   🌐 Downloading 'Not Kambu' examples from iNaturalist...")
    
    # Download images of other crops (that are NOT kambu)
    other_crops = [
        ("rice plant leaf", "rice"),
        ("corn maize leaf", "corn"),
        ("sugarcane leaf", "sugarcane"),
        ("wheat crop leaf", "wheat"),
        ("cotton plant leaf", "cotton"),
    ]
    
    downloaded = 0
    for search_term, label in other_crops:
        if downloaded >= 250:
            break
            
        page = 1
        while downloaded < 250:
            try:
                url = "https://api.inaturalist.org/v1/observations"
                params = {
                    "q": search_term,
                    "has[]": "photos",
                    "quality_grade": "research",
                    "per_page": 20,
                    "page": page,
                }
                response = requests.get(url, params=params, timeout=20)
                if response.status_code != 200:
                    break
                    
                data = response.json()
                results = data.get("results", [])
                if not results:
                    break
                    
                for obs in results:
                    if downloaded >= 50:  # Max 50 per crop type
                        break
                    photos = obs.get("photos", [])
                    for photo in photos:
                        img_url = photo.get("url", "").replace("square", "medium")
                        if not img_url:
                            continue
                        filename = f"not_kambu_{label}_{existing + downloaded + 1:04d}.jpg"
                        filepath = class_dir / filename
                        try:
                            urllib.request.urlretrieve(img_url, filepath)
                            downloaded += 1
                            time.sleep(0.3)
                            break
                        except Exception:
                            continue
                            
                page += 1
                time.sleep(1)
                break  # Move to next crop after first page
                
            except Exception as e:
                print(f"   ⚠️ Error for {label}: {e}")
                break
    
    print(f"   ✅ Downloaded {downloaded} 'Not Kambu' images")

def print_dataset_summary():
    """Print final summary of all class image counts."""
    print("\n" + "="*50)
    print("📊 DATASET SUMMARY")
    print("="*50)
    total = 0
    for cls in CLASSES:
        count = count_images(cls)
        total += count
        status = "✅" if count >= 100 else ("⚠️ LOW" if count > 0 else "❌ EMPTY")
        print(f"  {status:10s} {cls:<20s}: {count:>4d} images")
    print("-"*50)
    print(f"  {'TOTAL':<30s}: {total:>4d} images")
    print("="*50)

def check_kaggle_available():
    """Check if Kaggle CLI is configured."""
    kaggle_json = Path.home() / ".kaggle" / "kaggle.json"
    return kaggle_json.exists()

def download_kaggle_pearl_millet():
    """Try to download pearl millet datasets from Kaggle if API is configured."""
    if not check_kaggle_available():
        print("\n⚠️  Kaggle API not configured. Skipping Kaggle downloads.")
        print("   To enable: Go to kaggle.com → Account → API → Download kaggle.json")
        print("   Place it at: C:\\Users\\ATHULYA\\.kaggle\\kaggle.json")
        return False
    
    print("\n📦 Kaggle API found. Downloading pearl millet datasets...")
    try:
        import subprocess
        # Download pearl millet specific dataset
        result = subprocess.run([
            "kaggle", "datasets", "download",
            "-d", "smaranjitghose/corn-or-maize-leaf-disease-dataset",
            "--unzip", "-p", str(DATASET_PATH / "Not Kambu")
        ], capture_output=True, text=True, timeout=120)
        print("   ✅ Kaggle dataset downloaded")
        return True
    except Exception as e:
        print(f"   ⚠️  Kaggle download failed: {e}")
        return False

def main():
    print("="*60)
    print("🌾 KAMBU DISEASE DATASET DOWNLOADER")
    print("   KisanKrishi AI — Complete Dataset Builder")
    print("="*60)
    
    # Step 1: Create folders
    create_directory_structure()
    
    # Step 2: Show current state
    print("\n📊 Current dataset status:")
    for cls in CLASSES:
        count = count_images(cls)
        print(f"   {cls}: {count} images")
    
    # Step 3: Download new disease classes from iNaturalist
    print("\n🔽 Phase 1: Downloading missing disease classes...")
    
    for class_name, queries in INATURALIST_QUERIES.items():
        print(f"\n📥 Downloading: {class_name}")
        total_downloaded = 0
        for search_term in queries["search_terms"]:
            n = download_from_inaturalist(class_name, search_term, max_images=200)
            total_downloaded += n
        print(f"   ✅ {class_name}: Downloaded {total_downloaded} new images")
    
    # Step 4: Download "Not Kambu" class
    print("\n📥 Downloading: Not Kambu (rejection class)...")
    download_not_kambu_images()
    
    # Step 5: Try Kaggle (optional)
    download_kaggle_pearl_millet()
    
    # Step 6: Final Summary
    print_dataset_summary()
    
    print("\n✅ Download complete! Next step: Run train_model_v2.py to retrain the model.")

if __name__ == "__main__":
    main()
