import os
import urllib.request
import zipfile
from pathlib import Path
from PIL import Image

# Path where the dataset will be stored
DATASET_DIR = Path("./dataset")
CLASSES = ["Downy Mildew", "Rust", "Smut", "Blast", "Nutrient Deficiency", "Healthy Leaf"]

def generate_dummy_dataset(num_images_per_class=10):
    """
    Generates a tiny dummy dataset with solid colors so you can test the 
    train_model.py script immediately without waiting for a large download.
    """
    print(f"Generating a dummy dataset with {num_images_per_class} images per class...")
    DATASET_DIR.mkdir(parents=True, exist_ok=True)
    
    colors = [
        (139, 69, 19),  # Brownish (Mildew)
        (205, 92, 92),  # Rusty Red
        (47, 79, 79),   # Dark slate (Smut)
        (188, 143, 143),# Rosy brown (Blast)
        (218, 165, 32), # Yellowish (Deficiency)
        (34, 139, 34),  # Forest Green (Healthy)
    ]
    
    for idx, class_name in enumerate(CLASSES):
        class_dir = DATASET_DIR / class_name
        class_dir.mkdir(parents=True, exist_ok=True)
        
        for i in range(num_images_per_class):
            img = Image.new('RGB', (224, 224), color=colors[idx])
            img.save(class_dir / f"dummy_image_{i}.jpg")
            
    print(f"Dummy dataset generated successfully in {DATASET_DIR.absolute()}")

def instructions_for_real_dataset():
    """
    Instructions for downloading the real PlantVillage dataset.
    """
    print("\n" + "="*50)
    print("🌾 HOW TO DOWNLOAD THE REAL PLANTVILLAGE DATASET 🌾")
    print("="*50)
    print("The best free dataset for crop diseases is the PlantVillage dataset.")
    print("To get the real, high-quality images, follow these steps:\n")
    print("1. Install the Kaggle CLI:")
    print("   pip install kaggle\n")
    print("2. Set up your Kaggle API key:")
    print("   - Go to Kaggle.com -> Account -> Create New API Token")
    print("   - Place the downloaded kaggle.json in ~/.kaggle/kaggle.json (or C:\\Users\\<Username>\\.kaggle\\kaggle.json on Windows)\n")
    print("3. Download the dataset via terminal:")
    print("   kaggle datasets download -d emmarex/plantdisease\n")
    print("4. Extract the zip file and move the folders into your 'dataset' directory.")
    print("   Make sure the folder names match the classes in train_model.py!")
    print("="*50 + "\n")

if __name__ == "__main__":
    # 1. Print instructions for getting the real, massive datasets
    instructions_for_real_dataset()
    
    # 2. Generate a dummy dataset just so your training script doesn't crash 
    # when you try to test the code pipeline today.
    generate_dummy_dataset()
