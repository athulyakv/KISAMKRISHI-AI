"""
Kambu Disease Model Trainer v2
Trains an 8-class disease detection model using EfficientNetV2S.
Classes: Downy Mildew, Rust, Healthy Leaf, Ergot, Smut, Blast, Leaf Spot, Not Kambu
"""

import os
import json
import numpy as np
import tensorflow as tf
from tensorflow.keras import layers, models
from tensorflow.keras.preprocessing.image import ImageDataGenerator
from tensorflow.keras.applications import EfficientNetV2S
from tensorflow.keras.callbacks import EarlyStopping, ReduceLROnPlateau, ModelCheckpoint
from pathlib import Path

# === Configuration ===
IMAGE_SIZE = (224, 224)
BATCH_SIZE = 16   # Reduced for stability on CPU
EPOCHS = 50
DATASET_PATH = "./dataset"
MODEL_SAVE_PATH = "./model_output"

# All 8 expected classes (alphabetical = how Keras loads them)
EXPECTED_CLASSES = [
    "Blast",
    "Downy Mildew",
    "Ergot",
    "Healthy Leaf",
    "Leaf Spot",
    "Not Kambu",
    "Rust",
    "Smut",
]

def check_dataset():
    """Verify dataset is ready and report class counts."""
    print("=" * 55)
    print("📊 DATASET CHECK")
    print("=" * 55)
    issues = []
    for cls in EXPECTED_CLASSES:
        cls_path = Path(DATASET_PATH) / cls
        if not cls_path.exists():
            issues.append(f"❌ MISSING folder: {cls}")
            count = 0
        else:
            count = len(list(cls_path.glob("*.jpg")) + 
                        list(cls_path.glob("*.jpeg")) + 
                        list(cls_path.glob("*.png")))
            status = "✅" if count >= 50 else ("⚠️ LOW" if count > 0 else "❌ EMPTY")
            print(f"  {status}  {cls:<20s}: {count} images")
    
    if issues:
        for issue in issues:
            print(issue)
        print("\n⚠️  Some classes are missing. Train anyway with available data.")
    print("=" * 55)

def prepare_data():
    """Load and augment dataset with strong augmentation for robustness."""
    train_datagen = ImageDataGenerator(
        rescale=1./255,
        rotation_range=45,
        width_shift_range=0.25,
        height_shift_range=0.25,
        shear_range=0.2,
        zoom_range=0.3,
        horizontal_flip=True,
        vertical_flip=True,
        brightness_range=[0.7, 1.3],
        fill_mode='nearest',
        validation_split=0.2
    )

    val_datagen = ImageDataGenerator(
        rescale=1./255,
        validation_split=0.2
    )

    train_generator = train_datagen.flow_from_directory(
        DATASET_PATH,
        target_size=IMAGE_SIZE,
        batch_size=BATCH_SIZE,
        class_mode='categorical',
        subset='training',
        shuffle=True,
    )

    validation_generator = val_datagen.flow_from_directory(
        DATASET_PATH,
        target_size=IMAGE_SIZE,
        batch_size=BATCH_SIZE,
        class_mode='categorical',
        subset='validation',
    )

    return train_generator, validation_generator

def compute_class_weights(generator):
    """Compute class weights to handle imbalanced dataset."""
    from sklearn.utils.class_weight import compute_class_weight
    classes = np.unique(generator.classes)
    weights = compute_class_weight('balanced', classes=classes, y=generator.classes)
    return dict(zip(classes, weights))

def build_model(num_classes):
    """Builds EfficientNetV2S model fine-tuned for Kambu disease detection."""
    print(f"\n🧠 Building EfficientNetV2S model with {num_classes} classes...")
    
    base_model = EfficientNetV2S(
        weights='imagenet',
        include_top=False,
        input_shape=(*IMAGE_SIZE, 3)
    )

    # Freeze all but last 30 layers for fine-tuning
    base_model.trainable = True
    for layer in base_model.layers[:-30]:
        layer.trainable = False

    inputs = tf.keras.Input(shape=(*IMAGE_SIZE, 3))
    x = base_model(inputs, training=False)
    x = layers.GlobalAveragePooling2D()(x)
    x = layers.Dense(512, activation='relu')(x)
    x = layers.BatchNormalization()(x)
    x = layers.Dropout(0.5)(x)
    x = layers.Dense(256, activation='relu')(x)
    x = layers.Dropout(0.3)(x)
    outputs = layers.Dense(num_classes, activation='softmax')(x)

    model = tf.keras.Model(inputs, outputs)

    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=5e-5),
        loss='categorical_crossentropy',
        metrics=['accuracy', tf.keras.metrics.TopKCategoricalAccuracy(k=2, name='top_2_accuracy')]
    )
    print(f"✅ Model built. Total params: {model.count_params():,}")
    return model

def save_class_names(class_indices, save_dir):
    """Save class name mapping alongside the model."""
    # Invert: {0: 'Blast', 1: 'Downy Mildew', ...}
    class_names = {str(v): k for k, v in class_indices.items()}
    output_path = os.path.join(save_dir, "class_names.json")
    with open(output_path, "w") as f:
        json.dump(class_names, f, indent=2)
    print(f"✅ Class names saved to: {output_path}")
    print(f"   Mapping: {class_names}")
    return class_names

def convert_to_tflite(keras_model, output_path):
    """Convert Keras model to TFLite with quantization for mobile deployment."""
    print("\n🔄 Converting to TFLite (optimized for mobile)...")
    converter = tf.lite.TFLiteConverter.from_keras_model(keras_model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    # Float16 quantization for better accuracy vs size tradeoff
    converter.target_spec.supported_types = [tf.float16]
    tflite_model = converter.convert()

    with open(output_path, 'wb') as f:
        f.write(tflite_model)
    size_mb = os.path.getsize(output_path) / (1024 * 1024)
    print(f"✅ TFLite model saved: {output_path} ({size_mb:.1f} MB)")

def main():
    print("=" * 55)
    print("🌾 KAMBU DISEASE DETECTOR — MODEL TRAINER v2")
    print("   EfficientNetV2S | 8 Classes | KisanKrishi AI")
    print("=" * 55)

    os.makedirs(MODEL_SAVE_PATH, exist_ok=True)

    # Step 1: Check Dataset
    check_dataset()

    # Step 2: Load Data
    print("\n📂 Loading dataset...")
    train_gen, val_gen = prepare_data()
    num_classes = len(train_gen.class_indices)
    print(f"   Classes found: {num_classes}")
    print(f"   Training samples: {train_gen.samples}")
    print(f"   Validation samples: {val_gen.samples}")

    # Step 3: Save class names immediately (for backend use)
    class_names = save_class_names(train_gen.class_indices, MODEL_SAVE_PATH)

    # Step 4: Compute class weights for imbalanced data
    print("\n⚖️  Computing class weights for imbalanced dataset...")
    try:
        from sklearn.utils.class_weight import compute_class_weight
        class_weights = compute_class_weights(train_gen)
        print(f"   Class weights: {class_weights}")
    except ImportError:
        print("   sklearn not available, using uniform weights")
        class_weights = None

    # Step 5: Build Model
    model = build_model(num_classes)

    # Step 6: Callbacks
    callbacks = [
        EarlyStopping(
            monitor='val_accuracy',
            patience=12,
            restore_best_weights=True,
            verbose=1
        ),
        ReduceLROnPlateau(
            monitor='val_loss',
            factor=0.3,
            patience=5,
            min_lr=1e-8,
            verbose=1
        ),
        ModelCheckpoint(
            filepath=os.path.join(MODEL_SAVE_PATH, 'best_model.keras'),
            monitor='val_accuracy',
            save_best_only=True,
            verbose=1
        )
    ]

    # Step 7: Train
    print(f"\n🚀 Training for up to {EPOCHS} epochs (early stopping enabled)...")
    history = model.fit(
        train_gen,
        validation_data=val_gen,
        epochs=EPOCHS,
        callbacks=callbacks,
        class_weight=class_weights,
    )

    # Step 8: Report results
    best_acc = max(history.history.get('val_accuracy', [0]))
    print(f"\n🏆 Best Validation Accuracy: {best_acc:.2%}")

    # Step 9: Save Keras model
    keras_path = os.path.join(MODEL_SAVE_PATH, 'crop_doctor_v2.keras')
    model.save(keras_path)
    print(f"✅ Keras model saved: {keras_path}")

    # Step 10: Convert to TFLite
    tflite_path = os.path.join(MODEL_SAVE_PATH, 'crop_doctor.tflite')
    convert_to_tflite(model, tflite_path)

    print("\n" + "="*55)
    print("✅ TRAINING COMPLETE!")
    print(f"   Model: {tflite_path}")
    print(f"   Classes: {list(class_names.values())}")
    print("   Next: Restart the FastAPI backend to use the new model")
    print("="*55)

if __name__ == "__main__":
    main()
