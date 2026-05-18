import os
import json
import tensorflow as tf
from tensorflow.keras import layers, models
from tensorflow.keras.preprocessing.image import ImageDataGenerator
from tensorflow.keras.applications import EfficientNetV2S
from tensorflow.keras.callbacks import EarlyStopping, ReduceLROnPlateau

# Configuration
IMAGE_SIZE = (224, 224)
BATCH_SIZE = 8
EPOCHS = 10
DATASET_PATH = "./dataset" 
MODEL_SAVE_PATH = "./model_output"

def prepare_data():
    """Prepares and augments data from the dataset."""
    datagen = ImageDataGenerator(
        rotation_range=40,
        width_shift_range=0.2,
        height_shift_range=0.2,
        shear_range=0.2,
        zoom_range=0.2,
        horizontal_flip=True,
        fill_mode='nearest',
        validation_split=0.2 
    )

    train_generator = datagen.flow_from_directory(
        DATASET_PATH,
        target_size=IMAGE_SIZE,
        batch_size=BATCH_SIZE,
        class_mode='categorical',
        subset='training'
    )

    validation_generator = datagen.flow_from_directory(
        DATASET_PATH,
        target_size=IMAGE_SIZE,
        batch_size=BATCH_SIZE,
        class_mode='categorical',
        subset='validation'
    )
    
    return train_generator, validation_generator

def build_model(num_classes):
    """Builds a high-accuracy fine-tuned EfficientNetV2S model."""
    base_model = EfficientNetV2S(
        weights='imagenet', 
        include_top=False, 
        input_shape=(*IMAGE_SIZE, 3)
    )
    
    # Enable fine-tuning for top layers
    base_model.trainable = True
    for layer in base_model.layers[:-50]:
        layer.trainable = False

    model = models.Sequential([
        base_model,
        layers.GlobalAveragePooling2D(),
        layers.Dense(256, activation='relu'),
        layers.BatchNormalization(),
        layers.Dropout(0.4),
        layers.Dense(128, activation='relu'),
        layers.Dropout(0.3),
        layers.Dense(num_classes, activation='softmax')
    ])

    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=1e-4),
        loss='categorical_crossentropy',
        metrics=['accuracy']
    )
    
    return model

def convert_to_tflite(keras_model, output_path):
    """Converts the keras model to TFLite format with quantization."""
    converter = tf.lite.TFLiteConverter.from_keras_model(keras_model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    tflite_model = converter.convert()

    with open(output_path, 'wb') as f:
        f.write(tflite_model)
    print(f"TFLite model saved to {output_path}")

def main():
    os.makedirs(MODEL_SAVE_PATH, exist_ok=True)
    
    print("Preparing datasets...")
    train_gen, val_gen = prepare_data()
    
    print("Building High-Accuracy Model (EfficientNetV2S)...")
    num_classes = len(train_gen.class_indices)
    print(f"Classes detected: {train_gen.class_indices}")
    
    # Save class names for inference
    class_names = {v: k for k, v in train_gen.class_indices.items()}
    class_names_path = os.path.join(MODEL_SAVE_PATH, 'class_names.json')
    with open(class_names_path, 'w') as f:
        json.dump(class_names, f)
    print(f"Saved class names to {class_names_path}")

    model = build_model(num_classes)
    
    # Callbacks for production-grade training
    early_stop = EarlyStopping(monitor='val_loss', patience=10, restore_best_weights=True)
    reduce_lr = ReduceLROnPlateau(monitor='val_loss', factor=0.2, patience=4, min_lr=1e-7)

    print(f"Training model for {EPOCHS} epochs...")
    model.fit(
        train_gen,
        validation_data=val_gen,
        epochs=EPOCHS,
        callbacks=[early_stop, reduce_lr]
    )
    
    model_path = os.path.join(MODEL_SAVE_PATH, 'crop_doctor_model.keras')
    model.save(model_path)
    print(f"Keras model saved to {model_path}")
    
    print("Converting to TFLite (Optimized for Mobile)...")
    tflite_path = os.path.join(MODEL_SAVE_PATH, 'crop_doctor.tflite')
    convert_to_tflite(model, tflite_path)

if __name__ == "__main__":
    main()
