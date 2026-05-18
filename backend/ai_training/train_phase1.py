"""
Kambu Disease Model Trainer — Phase 1 (6 classes)
Trains with currently available data:
  - Blast
  - Downy Mildew
  - Healthy Leaf
  - Not Kambu
  - Rust
  - Smut
"""

import os
import json
import numpy as np
import tensorflow as tf
from tensorflow.keras import layers, models
from tensorflow.keras.preprocessing.image import ImageDataGenerator
from tensorflow.keras.applications import MobileNetV3Large
from tensorflow.keras.callbacks import EarlyStopping, ReduceLROnPlateau, ModelCheckpoint
from sklearn.utils.class_weight import compute_class_weight
from pathlib import Path

# === Config ===
IMAGE_SIZE    = (224, 224)
BATCH_SIZE    = 16
EPOCHS        = 40
DATASET_PATH  = "D:/kisan/backend/ai_training/dataset"
OUTPUT_PATH   = "D:/kisan/backend/ai_training/model_output"

def check_dataset():
    print("=" * 55)
    print("DATASET CHECK")
    print("=" * 55)
    classes = [d for d in os.listdir(DATASET_PATH)
               if os.path.isdir(os.path.join(DATASET_PATH, d))]
    classes.sort()
    total = 0
    for cls in classes:
        imgs = []
        for ext in ["*.jpg","*.jpeg","*.png","*.JPG"]:
            imgs += list(Path(DATASET_PATH, cls).glob(ext))
        n = len(imgs)
        total += n
        status = "OK" if n >= 100 else ("LOW" if n > 0 else "SKIP")
        print(f"  [{status}] {cls:<22s}: {n:>5d} images")
    print(f"  {'TOTAL':<28s}: {total:>5d} images")
    print("=" * 55)
    return classes

def prepare_data():
    train_datagen = ImageDataGenerator(
        rescale=1./255,
        rotation_range=40,
        width_shift_range=0.2,
        height_shift_range=0.2,
        shear_range=0.2,
        zoom_range=0.25,
        horizontal_flip=True,
        brightness_range=[0.75, 1.25],
        fill_mode='nearest',
        validation_split=0.2
    )
    val_datagen = ImageDataGenerator(rescale=1./255, validation_split=0.2)

    train_gen = train_datagen.flow_from_directory(
        DATASET_PATH, target_size=IMAGE_SIZE, batch_size=BATCH_SIZE,
        class_mode='categorical', subset='training', shuffle=True
    )
    val_gen = val_datagen.flow_from_directory(
        DATASET_PATH, target_size=IMAGE_SIZE, batch_size=BATCH_SIZE,
        class_mode='categorical', subset='validation'
    )
    return train_gen, val_gen

def build_model(num_classes):
    print(f"\nBuilding MobileNetV3Large for {num_classes} classes...")
    base = MobileNetV3Large(weights='imagenet', include_top=False,
                            input_shape=(*IMAGE_SIZE, 3))
    base.trainable = True
    # Unfreeze top 80 layers for fine-tuning
    for layer in base.layers[:-80]:
        layer.trainable = False

    inp = tf.keras.Input(shape=(*IMAGE_SIZE, 3))
    x   = base(inp, training=False)
    x   = layers.GlobalAveragePooling2D()(x)
    x   = layers.Dense(512, activation='relu')(x)
    x   = layers.BatchNormalization()(x)
    x   = layers.Dropout(0.5)(x)
    x   = layers.Dense(256, activation='relu')(x)
    x   = layers.Dropout(0.3)(x)
    out = layers.Dense(num_classes, activation='softmax')(x)

    model = tf.keras.Model(inp, out)
    model.compile(
        optimizer=tf.keras.optimizers.Adam(1e-4),
        loss='categorical_crossentropy',
        metrics=['accuracy']
    )
    print(f"Params: {model.count_params():,}")
    return model

def main():
    os.makedirs(OUTPUT_PATH, exist_ok=True)

    print("=" * 55)
    print("KAMBU DISEASE DETECTOR — TRAINING (6 classes)")
    print("=" * 55)

    check_dataset()

    print("\nLoading data...")
    train_gen, val_gen = prepare_data()
    num_classes = len(train_gen.class_indices)
    print(f"Classes ({num_classes}): {train_gen.class_indices}")
    print(f"Train: {train_gen.samples} | Val: {val_gen.samples}")

    # Save class names JSON immediately
    class_names = {str(v): k for k, v in train_gen.class_indices.items()}
    json_path = os.path.join(OUTPUT_PATH, "class_names.json")
    with open(json_path, "w") as f:
        json.dump(class_names, f, indent=2)
    print(f"\nClass map saved: {json_path}")
    print(f"  {class_names}")

    # Class weights (handles imbalance)
    weights_arr = compute_class_weight(
        'balanced', classes=np.unique(train_gen.classes), y=train_gen.classes
    )
    class_weights = dict(enumerate(weights_arr))
    print(f"Class weights: {class_weights}")

    model = build_model(num_classes)

    callbacks = [
        EarlyStopping(monitor='val_accuracy', patience=12,
                      restore_best_weights=True, verbose=1),
        ReduceLROnPlateau(monitor='val_loss', factor=0.5,
                          patience=5, min_lr=1e-8, verbose=1),
        ModelCheckpoint(os.path.join(OUTPUT_PATH, 'best_crop_doctor.keras'),
                        monitor='val_accuracy', save_best_only=True, verbose=1),
    ]

    print(f"\nTraining for up to {EPOCHS} epochs...")
    history = model.fit(
        train_gen, validation_data=val_gen,
        epochs=EPOCHS, callbacks=callbacks,
        class_weight=class_weights
    )

    best_acc = max(history.history.get('val_accuracy', [0]))
    print(f"\nBest val accuracy: {best_acc:.2%}")

    # Convert to TFLite
    print("\nConverting to TFLite...")
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    tflite_model = converter.convert()

    tflite_path = os.path.join(OUTPUT_PATH, 'crop_doctor.tflite')
    with open(tflite_path, 'wb') as f:
        f.write(tflite_model)

    size_mb = os.path.getsize(tflite_path) / 1024 / 1024
    print(f"TFLite saved: {tflite_path} ({size_mb:.1f} MB)")

    print("\n" + "="*55)
    print("TRAINING COMPLETE!")
    print(f"  Classes: {list(class_names.values())}")
    print(f"  Best accuracy: {best_acc:.2%}")
    print(f"  Model: {tflite_path}")
    print("  Restart backend: uvicorn app.main:app --reload --port 8000")
    print("="*55)

if __name__ == "__main__":
    main()
