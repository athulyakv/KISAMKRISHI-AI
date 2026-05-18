import os
import numpy as np
import tensorflow as tf
from PIL import Image

interpreter = tf.lite.Interpreter(model_path='d:/kisan/backend/ai_training/model_output/crop_doctor.tflite')
interpreter.allocate_tensors()
in_idx = interpreter.get_input_details()[0]['index']
out_idx = interpreter.get_output_details()[0]['index']

test_dir = 'd:/kisan/backend/dataset/test'
files = os.listdir(test_dir)[:20]

for f in files:
    if not f.endswith('.jpg'): continue
    img = Image.open(os.path.join(test_dir, f)).convert('RGB').resize((224, 224))
    img_array = np.expand_dims(np.array(img)/255.0, 0).astype(np.float32)
    interpreter.set_tensor(in_idx, img_array)
    interpreter.invoke()
    pred = interpreter.get_tensor(out_idx)[0]
    class_idx = np.argmax(pred)
    print(f"File: {f}, Class: {class_idx}, Pred: {pred}")
