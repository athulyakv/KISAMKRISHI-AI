import requests
import sys

URL = "http://127.0.0.1:8000/ai/disease/predict"
IMAGE_PATH = r"d:\kisan\backend\dataset\test\20150428_101730_jpg.rf.dc1ef0aa328deedb78a9b3d13549d2a4.jpg"

print(f"Testing API with image: {IMAGE_PATH}")

try:
    with open(IMAGE_PATH, 'rb') as f:
        files = {'image': ('test_image.jpg', f, 'image/jpeg')}
        response = requests.post(URL, files=files)

    print(f"Status Code: {response.status_code}")
    print("Response JSON:")
    print(response.json())
except FileNotFoundError:
    print("Image not found. Please verify the path.")
except Exception as e:
    print(f"An error occurred: {e}")
