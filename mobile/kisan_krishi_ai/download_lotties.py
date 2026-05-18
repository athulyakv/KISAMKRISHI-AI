import os
import urllib.request
import json

base_dir = r"d:\kisan\mobile\kisan_krishi_ai\assets\lottie"
os.makedirs(base_dir, exist_ok=True)

files = {
    "farming.json": "https://lottie.host/80404313-176b-4e6f-823c-d7840134015f/O59NshRE6K.json",
    "security.json": "https://lottie.host/6253c078-4fcc-4859-a681-309d784a37ca/pX74L3XpA4.json",
    "connection.json": "https://lottie.host/80e98083-f365-4f3d-82c5-3a0fd72566ec/mK7uG16Y0O.json"
}

opener = urllib.request.build_opener()
opener.addheaders = [('User-Agent', 'Mozilla/5.0')]
urllib.request.install_opener(opener)

for name, url in files.items():
    path = os.path.join(base_dir, name)
    try:
        print(f"Downloading {name}...")
        urllib.request.urlretrieve(url, path)
        print(f"Saved {name}")
    except Exception as e:
        print(f"Failed to download {name}: {e}")
        # Write an empty valid json as fallback
        with open(path, "w") as f:
            f.write("{}")

print("Done.")
