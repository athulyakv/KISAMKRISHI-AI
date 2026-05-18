import os
import pandas as pd
import numpy as np
from sklearn.ensemble import RandomForestRegressor, RandomForestClassifier
from sklearn.model_selection import train_test_split
from sklearn.metrics import mean_squared_error, accuracy_score
import joblib

MODEL_SAVE_PATH = "./model_output"

def generate_synthetic_data(num_samples=5000):
    np.random.seed(42)
    
    # Generate realistic soil features
    n = np.random.uniform(0, 250, num_samples)
    p = np.random.uniform(0, 120, num_samples)
    k = np.random.uniform(0, 250, num_samples)
    ph = np.random.uniform(4.5, 9.0, num_samples)
    moisture = np.random.uniform(5, 40, num_samples)
    oc = np.random.uniform(0.1, 2.5, num_samples)
    
    # Calculate a realistic soil score based on agronomy rules to serve as ground truth
    score = np.zeros(num_samples)
    score += np.clip(n / 200 * 15, 0, 15)
    score += np.clip(p / 100 * 15, 0, 15)
    score += np.clip(k / 200 * 15, 0, 15)
    score += np.clip(oc / 2 * 10, 0, 10)
    
    # Bonuses for optimal ranges
    score += np.where((moisture >= 18) & (moisture <= 30), 5, 0)
    score += np.where((ph >= 6.0) & (ph <= 7.5), 10, 0)
    
    # Base baseline
    score += 30
    score = np.clip(score, 0, 100)
    
    # Determine best suitable crop as a classification target
    # 0: Kambu (Pearl Millet) - likes slightly alkaline/neutral, low moisture
    # 1: Rice - likes high moisture, clay
    # 2: Groundnut - likes sandy, neutral pH
    # 3: Maize - likes high N
    crops = []
    for i in range(num_samples):
        if moisture[i] > 28:
            crops.append(1) # Rice
        elif n[i] > 150:
            crops.append(3) # Maize
        elif ph[i] >= 6.5 and moisture[i] < 20:
            crops.append(0) # Kambu
        else:
            crops.append(2) # Groundnut
            
    df = pd.DataFrame({
        'N': n, 'P': p, 'K': k, 'pH': ph, 'Moisture': moisture, 'OC': oc,
        'Score': score, 'Crop': crops
    })
    
    return df

def train_and_save_models():
    os.makedirs(MODEL_SAVE_PATH, exist_ok=True)
    
    print("Generating synthetic soil dataset...")
    df = generate_synthetic_data()
    
    X = df[['N', 'P', 'K', 'pH', 'Moisture', 'OC']]
    y_score = df['Score']
    y_crop = df['Crop']
    
    X_train, X_test, ys_train, ys_test, yc_train, yc_test = train_test_split(
        X, y_score, y_crop, test_size=0.2, random_state=42
    )
    
    # Train Score Regressor
    print("Training RandomForest Regressor for Soil Score...")
    score_model = RandomForestRegressor(n_estimators=100, max_depth=10, random_state=42)
    score_model.fit(X_train, ys_train)
    
    s_preds = score_model.predict(X_test)
    mse = mean_squared_error(ys_test, s_preds)
    print(f"Score Model MSE: {mse:.2f}")
    
    # Train Crop Classifier
    print("Training RandomForest Classifier for Crop Suitability...")
    crop_model = RandomForestClassifier(n_estimators=100, max_depth=10, random_state=42)
    crop_model.fit(X_train, yc_train)
    
    c_preds = crop_model.predict(X_test)
    acc = accuracy_score(yc_test, c_preds)
    print(f"Crop Model Accuracy: {acc*100:.2f}%")
    
    # Save models
    score_model_path = os.path.join(MODEL_SAVE_PATH, 'soil_score_rf.joblib')
    crop_model_path = os.path.join(MODEL_SAVE_PATH, 'soil_crop_rf.joblib')
    
    joblib.dump(score_model, score_model_path)
    joblib.dump(crop_model, crop_model_path)
    
    print(f"Models saved to {MODEL_SAVE_PATH}")

if __name__ == "__main__":
    train_and_save_models()
