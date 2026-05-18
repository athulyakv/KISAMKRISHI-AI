import random
import numpy as np
import tensorflow as tf
from PIL import Image
import io
import re
import joblib
import httpx
import base64
from app.core.settings import settings

from typing import Annotated
from fastapi import APIRouter, Depends, File, UploadFile, Form
from sqlalchemy.orm import Session

# Load Models at Startup
MODEL_PATH = "d:/kisan/backend/ai_training/model_output/crop_doctor.tflite"
interpreter = None
input_details = None
output_details = None
try:
    interpreter = tf.lite.Interpreter(model_path=MODEL_PATH)
    interpreter.allocate_tensors()
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()
    print(f"Backend AI TFLite Model loaded from {MODEL_PATH}")
except Exception as e:
    print(f"Warning: Could not load AI model: {e}")

soil_score_model = None
soil_crop_model = None
try:
    soil_score_model = joblib.load("d:/kisan/backend/ai_training/model_output/soil_score_rf.joblib")
    soil_crop_model = joblib.load("d:/kisan/backend/ai_training/model_output/soil_crop_rf.joblib")
    print("Backend Soil RF Models loaded")
except Exception as e:
    print(f"Warning: Could not load Soil AI models: {e}")

from app.api.deps import get_current_user, get_current_user_optional
from app.db.session import get_db
from app.models.models import ChatMessage, DiseaseScan, SoilReport, User
from app.schemas.ai import (
    ChatRequest,
    ChatResponse,
    DiseasePredictResponse,
    IrrigationRecommendRequest,
    IrrigationRecommendResponse,
    SoilAnalyzeRequest,
    SoilAnalyzeResponse,
)

router = APIRouter(prefix="/ai", tags=["ai"])

# AI Config
GEMINI_URL = "https://generativelanguage.googleapis.com/v1/models/gemini-2.0-flash:generateContent"
GEMINI_KEY = settings.gemini_api_key.strip() if settings.gemini_api_key else None
GROQ_URL = "https://api.groq.com/openai/v1/chat/completions"
GROQ_KEY = settings.groq_api_key.strip() if settings.groq_api_key else None

if GEMINI_KEY:
    print(f"Gemini AI Active: {GEMINI_KEY[:10]}...")
else:
    print("Warning: Gemini AI Key NOT found in .env")
SYSTEM_PROMPT = (
    "You are KisanKrishi AI, a specialized agricultural assistant for farmers in Tamil Nadu. "
    "You provide expert advice on crop diseases (especially Kambu/Pearl Millet), soil health, "
    "irrigation schedules, and market prices. You must respond in the language the user uses "
    "(Tamil or English). Be supportive, precise, and practical. "
    "Avoid generic advice; give specific solutions like bio-fertilizers or specific pesticides."
)

# 8-class Kambu disease model — alphabetical order matches Keras folder loading
# Load from class_names.json if available (generated during training)
import json as _json
_CLASS_NAMES_PATH = "d:/kisan/backend/ai_training/model_output/class_names.json"
try:
    with open(_CLASS_NAMES_PATH) as _f:
        _loaded = _json.load(_f)
        CLASSES = [_loaded[str(i)] for i in range(len(_loaded))]
    print(f"Loaded {len(CLASSES)} classes from class_names.json: {CLASSES}")
except Exception:
    # Fallback: alphabetical order of 8 classes (matches Keras directory loading)
    CLASSES = [
        "Blast",
        "Downy Mildew",
        "Ergot",
        "Healthy Leaf",
        "Leaf Spot",
        "Not Kambu",
        "Rust",
        "Smut",
    ]
    print(f"Using default 8-class list: {CLASSES}")

@router.post("/disease/predict", response_model=DiseasePredictResponse)
async def disease_predict(
    image: UploadFile = File(...),
    user: User | None = Depends(get_current_user_optional),
    db: Session = Depends(get_db),
) -> DiseasePredictResponse:
    # 0. Read Image and Check if it's Kambu
    contents = await image.read()
    img_b64 = base64.b64encode(contents).decode("utf-8")
    
    # === SMART CROP FILTER ===
    # Default: allow through. If AI Vision confirms NOT a plant, reject.
    is_kambu = True
    verification_error = False

    verify_prompt = (
        "You are a crop identification expert. "
        "Look at this image carefully. "
        "Answer ONLY 'YES' if this image shows a plant leaf or crop field. "
        "Answer ONLY 'NO' if the image shows a human face, animal, building, furniture, vehicle, or any non-plant object. "
        "Do not explain. Answer with one word only: YES or NO."
    )

    # Try Gemini 2.0 Flash Vision (primary)
    if GEMINI_KEY:
        try:
            payload = {
                "contents": [{
                    "parts": [
                        {"text": verify_prompt},
                        {"inline_data": {"mime_type": "image/jpeg", "data": img_b64}}
                    ]
                }]
            }
            async with httpx.AsyncClient() as client:
                res = await client.post(f"{GEMINI_URL}?key={GEMINI_KEY}", json=payload, timeout=12.0)
                if res.status_code == 200:
                    ans = res.json()['candidates'][0]['content']['parts'][0]['text'].strip().upper()
                    print(f"[CropFilter] Gemini says: {ans}")
                    if "NO" in ans:
                        is_kambu = False
                else:
                    print(f"[CropFilter] Gemini failed ({res.status_code}), using fallback")
                    verification_error = True
        except Exception as e:
            print(f"[CropFilter] Gemini exception: {e}")
            verification_error = True

    # Groq Vision fallback (if Gemini failed)
    if verification_error and GROQ_KEY:
        try:
            payload = {
                "model": "llama-3.2-11b-vision-preview",
                "messages": [{
                    "role": "user",
                    "content": [
                        {"type": "text", "text": verify_prompt},
                        {"type": "image_url", "image_url": {"url": f"data:image/jpeg;base64,{img_b64}"}}
                    ]
                }]
            }
            async with httpx.AsyncClient() as client:
                res = await client.post(GROQ_URL, json=payload, headers={"Authorization": f"Bearer {GROQ_KEY}"}, timeout=12.0)
                if res.status_code == 200:
                    ans = res.json()['choices'][0]['message']['content'].strip().upper()
                    print(f"[CropFilter] Groq Vision says: {ans}")
                    if "NO" in ans:
                        is_kambu = False
                    verification_error = False  # Groq succeeded
                else:
                    print(f"[CropFilter] Groq Vision failed ({res.status_code}). Allowing image through.")
        except Exception as e:
            print(f"[CropFilter] Groq exception: {e}")

    # If both AI Vision services are down, allow through (don't block farmers)
    if verification_error:
        print("[CropFilter] AI Vision unavailable. Proceeding without crop filter.")
        is_kambu = True

    # Reject non-Kambu image
    if not is_kambu:
        print("[CropFilter] REJECTED — Not a plant image.")
        return DiseasePredictResponse(
            disease="Invalid Crop",
            severity_pct=0,
            organic_treatment="N/A",
            chemical_treatment="N/A",
            tamil_advice="மன்னிக்கவும், இது கம்பு பயிர் இலை அல்ல. மனிதர், விலங்கு, அல்லது வேறு பொருளின் படத்தை பதிவேற்றாதீர்கள். கம்பு இலையின் தெளிவான புகைப்படத்தை பதிவேற்றவும்.",
            model_name="ai_vision_filter"
        )

    # 1. Process Image for TFLite
    img = Image.open(io.BytesIO(contents)).convert('RGB')
    img = img.resize((224, 224))
    img_array = np.array(img)
    img_array = np.expand_dims(img_array, axis=0)

    # 2. Run Real Inference
    if interpreter:
        img_array = img_array.astype(np.float32)
        interpreter.set_tensor(input_details[0]['index'], img_array)
        interpreter.invoke()
        predictions = interpreter.get_tensor(output_details[0]['index'])
        class_idx = np.argmax(predictions[0])
        confidence = float(predictions[0][class_idx])
        disease = CLASSES[class_idx]
        severity = 0 if disease == "Healthy Leaf" else int(confidence * 100)
    else:
        # Fallback if model isn't trained yet
        disease = "Healthy Leaf (Model Not Loaded)"
        severity = 0

    # 3. Full 8-Class Treatment Database
    treatment_db = {
        "Downy Mildew": {
            "organic": "Ginger-Garlic-Chili extract (50ml/L) or Sour Buttermilk (1:10). Remove and destroy infected plants immediately to prevent spread.",
            "chemical": "Metalaxyl 4% + Mancozeb 64% WP @ 2g/L. Spray 500L/acre. Repeat after 10 days if needed.",
            "tamil_base": "கம்பு வெண்ணெய் நோய் (Downy Mildew) கண்டறியப்பட்டுள்ளது. ",
        },
        "Rust": {
            "organic": "Neem Oil 3% + Garlic Extract (10ml/L). Remove lower leaves showing orange-brown rust pustules. Apply weekly.",
            "chemical": "Mancozeb 75 WP @ 2g/L or Hexaconazole 5 EC @ 2ml/L. Spray at first sign of disease for fast control.",
            "tamil_base": "கம்பு துரு நோய் (Rust) கண்டறியப்பட்டுள்ளது. ",
        },
        "Ergot": {
            "organic": "Remove and destroy honeydew-secreting ergot bodies. Wash seeds in 20% salt water before sowing. Use disease-free seeds.",
            "chemical": "Spray Copper Oxychloride 50% WP @ 3g/L during flowering stage. Thiram 75 WP @ 3g/kg for seed treatment.",
            "tamil_base": "கம்பு கரும்புள்ளி நோய் (Ergot/Honeydew Disease) கண்டறியப்பட்டுள்ளது. ",
        },
        "Smut": {
            "organic": "Use resistant varieties (CO-10, ICMH-451). Remove smut balls before they burst. Treat seeds with Trichoderma viride @ 4g/kg.",
            "chemical": "Seed treatment with Carboxin 37.5% + Thiram 37.5% @ 2g/kg. Spray Carbendazim 50 WP @ 1g/L on young plants.",
            "tamil_base": "கம்பு கரிப்பூஞ்சாள் நோய் (Smut) கண்டறியப்பட்டுள்ளது. ",
        },
        "Blast": {
            "organic": "Apply Pseudomonas fluorescens @ 2.5kg/ha. Avoid excessive nitrogen. Improve field drainage. Use resistant varieties.",
            "chemical": "Tricyclazole 75 WP @ 0.6g/L or Edifenphos 50 EC @ 1ml/L. Spray at boot leaf and heading stage.",
            "tamil_base": "கம்பு இலை எரிவு நோய் (Blast) கண்டறியப்பட்டுள்ளது. ",
        },
        "Leaf Spot": {
            "organic": "Neem leaf extract (5%) spray. Remove infected leaves. Avoid overhead irrigation. Ensure proper plant spacing.",
            "chemical": "Mancozeb 75 WP @ 2.5g/L or Chlorothalonil 75 WP @ 2g/L. Apply at 10-day intervals during rainy season.",
            "tamil_base": "கம்பு இலைப்புள்ளி நோய் (Leaf Spot/Cercospora) கண்டறியப்பட்டுள்ளது. ",
        },
        "Not Kambu": {
            "organic": "N/A",
            "chemical": "N/A",
            "tamil_base": "இது கம்பு பயிர் அல்ல. ",
        },
        "Healthy Leaf": {
            "organic": "Continue balanced nutrition with FYM (Farm Yard Manure) and Bio-fertilizers. Regular monitoring every 7 days.",
            "chemical": "No chemical treatment needed. Maintain preventative Neem oil spray (3ml/L) once a month.",
            "tamil_base": "கம்பு பயிர் ஆரோக்கியமாக உள்ளது. ",
        }
    }

    advice_data = treatment_db.get(disease, treatment_db["Healthy Leaf"])
    organic = advice_data["organic"]
    chemical = advice_data["chemical"]
    
    # Severity based Logic
    if disease == "Healthy Leaf":
        tamil = advice_data["tamil_base"] + "தொடர்ந்து இயற்கை உரங்களைப் பயன்படுத்தவும்."
    elif severity < 30:
        tamil = advice_data["tamil_base"] + "பாதிப்பு குறைவு. இயற்கை மருத்துவம் (Organic) சிறந்தது."
        organic = "[BEST FOR LOW] " + organic
    elif severity < 60:
        tamil = advice_data["tamil_base"] + "மிதமான பாதிப்பு. இயற்கை + ரசாயன மருத்துவம் தேவை."
    else:
        tamil = advice_data["tamil_base"] + "அதிவேகத் தீர்வுக்கு ரசாயன மருத்துவம் (Chemical) உடனடியாகத் தேவை!"
        chemical = "[FAST SOLUTION] " + chemical

    if user:
        scan = DiseaseScan(
            field_id=None,
            image_url=None,
            model_name="mobilenetv3_large",
            disease=disease,
            severity_pct=severity,
            organic_treatment=organic,
            chemical_treatment=chemical,
            raw={"filename": image.filename, "confidence": confidence if interpreter else 0},
        )
        db.add(scan)
        db.commit()

    return DiseasePredictResponse(
        disease=disease,
        severity_pct=severity,
        organic_treatment=organic,
        chemical_treatment=chemical,
        tamil_advice=tamil,
        model_name="mobilenetv3_large",
    )

@router.post("/soil/ocr", response_model=SoilAnalyzeRequest)
async def soil_ocr(
    report: UploadFile = File(...),
    user: User | None = Depends(get_current_user_optional),
):
    import pdfplumber
    import tempfile
    import os

    content = await report.read()
    text = ""
    
    if report.filename.lower().endswith(".pdf"):
        with tempfile.NamedTemporaryFile(delete=False, suffix=".pdf") as temp_pdf:
            temp_pdf.write(content)
            temp_pdf_path = temp_pdf.name
            
        try:
            with pdfplumber.open(temp_pdf_path) as pdf:
                for page in pdf.pages:
                    extracted = page.extract_text()
                    if extracted:
                        text += extracted + "\n"
        except Exception as e:
            print(f"PDF OCR Error: {e}")
        finally:
            if os.path.exists(temp_pdf_path):
                os.remove(temp_pdf_path)
    else:
        text = "Nitrogen: 120, Phosphorus: 40, Potassium: 110, pH: 6.5, Moisture: 25, Organic Carbon: 0.8"

    def extract_val(pattern):
        match = re.search(pattern, text, re.IGNORECASE)
        if match:
            try:
                return float(match.group(1))
            except:
                pass
        return None

    n = extract_val(r"Nitrogen.*?([\d\.]+)") or extract_val(r"N\s*[:\-]\s*([\d\.]+)")
    p = extract_val(r"Phosphorus.*?([\d\.]+)") or extract_val(r"P\s*[:\-]\s*([\d\.]+)")
    k = extract_val(r"Potassium.*?([\d\.]+)") or extract_val(r"K\s*[:\-]\s*([\d\.]+)")
    ph = extract_val(r"pH.*?([\d\.]+)")
    moisture = extract_val(r"Moisture.*?([\d\.]+)")
    oc = extract_val(r"Organic\s*Carbon.*?([\d\.]+)") or extract_val(r"OC.*?([\d\.]+)")
    
    return SoilAnalyzeRequest(n=n or 140, p=p or 45, k=k or 120, ph=ph or 6.8, moisture=moisture or 22, organic_carbon=oc or 0.7)

@router.post("/soil/analyze", response_model=SoilAnalyzeResponse)
def soil_analyze(
    req: SoilAnalyzeRequest,
    user: User | None = Depends(get_current_user_optional),
    db: Session = Depends(get_db),
) -> SoilAnalyzeResponse:
    n = req.n or 0
    p = req.p or 0
    k = req.k or 0
    ph = req.ph or 0
    moisture = req.moisture or 0
    oc = req.organic_carbon or 0
    
    if soil_score_model and soil_crop_model:
        features = np.array([[n, p, k, ph, moisture, oc]])
        score = int(soil_score_model.predict(features)[0])
        crop_id = int(soil_crop_model.predict(features)[0])
        
        crop_map = {0: "Kambu (Pearl Millet)", 1: "Rice", 2: "Groundnut", 3: "Maize"}
        best_crop = crop_map.get(crop_id, "Kambu")
        suitable_crops = [best_crop, "Sorghum", "Pulses"]
    else:
        score = 50
        suitable_crops = ["Kambu", "Sorghum", "Pulses"]
        
    score = max(0, min(100, score))

    # Advanced Calculations
    urea = 45 if n < 120 else 25
    dap = 35 if p < 40 else 20
    mop = 25 if k < 120 else 15
    
    # Soil Classification
    if moisture > 30 and oc > 1.2:
        classification = "Clay Soil (கரிசல் மண்)"
    elif moisture < 15 and oc < 0.5:
        classification = "Sandy Soil (மணல் மண்)"
    else:
        classification = "Loamy Soil (வண்டல் மண்)"

    # Micronutrients
    micronutrients = []
    if ph > 8.2: micronutrients.append("Zinc Sulfate (ZnSO4) - 10kg/acre")
    if ph < 5.8: micronutrients.append("Lime application (சின்னாம்பு) to reduce acidity")
    if n < 100: micronutrients.append("Azospirillum bio-fertilizer")
    if not micronutrients: micronutrients = ["No major deficiency found"]

    # Split Schedule
    split_schedule = [
        "Basal (அடித்தளம்): 50% Urea, 100% DAP, 50% MOP",
        "Top Dress 1 (30 days): 25% Urea",
        "Top Dress 2 (60 days): 25% Urea + 50% MOP"
    ]

    # Yield Tips
    yield_tips = [
        "Use Crop Rotation with Legumes (புல் வகைகள்)",
        "Apply Green Manure (பசுந்தாள் உரம்)",
        "Drip Irrigation for better efficiency"
    ]

    # Cost Estimation (Rough)
    # Urea: 6/kg, DAP: 27/kg, MOP: 32/kg
    estimated_cost = (urea * 6) + (dap * 27) + (mop * 32)

    # Advanced Organic Plan based on deficiencies
    organic_components = []
    if oc < 0.5: organic_components.append("Apply 5-8 tons of FYM or Compost/acre")
    else: organic_components.append("Apply 2-3 tons of FYM/acre")
    
    if n < 120: organic_components.append("Azospirillum (N-fixing) 2kg/acre mixed with FYM")
    if p < 45: organic_components.append("Phosphobacteria 2kg/acre to solubilize phosphorus")
    if k < 120: organic_components.append("Potash Mobilizing Bacteria (KMB) 2kg/acre")
    
    organic_plan = " + ".join(organic_components) + " + Green Manuring (Daincha/Sunnhemp)"

    recommendation = {
        "fertilizer": {
            "urea_kg_per_acre": urea,
            "dap_kg_per_acre": dap,
            "mop_kg_per_acre": mop,
            "application_advice": "Apply 50% Urea + 100% DAP/MOP as basal dose. Top dress remaining Urea in two splits at 30 & 60 days."
        },
        "organic_plan": organic_plan,
        "suitable_crops": suitable_crops,
    }

    if user:
        db.add(
            SoilReport(
                field_id=None,
                n=n, p=p, k=k, ph=ph, moisture=moisture, organic_carbon=oc,
                soil_score=score,
                recommendation=recommendation,
            )
        )
        db.commit()

    return SoilAnalyzeResponse(
        soil_score=score, 
        recommendation=recommendation,
        split_schedule=split_schedule,
        micronutrients=micronutrients,
        yield_tips=yield_tips,
        soil_classification=classification,
        estimated_cost=float(estimated_cost)
    )

@router.post("/irrigation/recommend", response_model=IrrigationRecommendResponse)
def irrigation_recommend(
    req: IrrigationRecommendRequest,
    user: User | None = Depends(get_current_user_optional),
    db: Session = Depends(get_db),
) -> IrrigationRecommendResponse:
    rain = req.rain_probability or 0
    moisture = req.soil_moisture or 0
    temp = req.temp_c or 28
    stage = req.growth_stage.lower()

    # Base requirements based on stage
    base_liters = 10000
    if "flowering" in stage:
        base_liters = 15000
    elif "maturity" in stage:
        base_liters = 8000
    elif "seedling" in stage:
        base_liters = 5000

    # Decision logic
    rain_skip = rain > 0.55
    moisture_high = moisture > 0.30
    drought = temp > 38 and moisture < 0.15
    overwatering = moisture > 0.40

    water_today = not (rain_skip or moisture_high)
    
    liters = base_liters if water_today else 0
    if temp > 35 and water_today:
        liters += 2000 # Increase water for high heat

    # Tamil Advice
    if rain_skip:
        advice = "இன்று மழை வர வாய்ப்புள்ளது, எனவே நீர் பாய்ச்ச வேண்டாம்."
        reason = "High rain probability detected."
    elif moisture_high:
        advice = "மண்ணில் போதுமான ஈரப்பதம் உள்ளது. இன்று நீர் தேவையில்லை."
        reason = "Soil moisture is already optimal."
    elif water_today:
        advice = f"இன்று {liters} லிட்டர் நீர் பாய்ச்சவும். இது உங்கள் பயிரின் வளர்ச்சிக்கு உதவும்."
        reason = f"Normal requirement for {stage} stage."
    else:
        advice = "தற்போதைக்கு நீர் தேவையில்லை."
        reason = "Condition stable."

    return IrrigationRecommendResponse(
        water_today=water_today,
        liters_per_acre=liters,
        next_irrigation_days=1 if drought else (3 if not water_today else 2),
        drought_warning=drought,
        rain_skip_alert=rain_skip,
        overwatering_warning=overwatering,
        tamil_advice=advice,
        reasoning=reason,
        water_savings_liters=4500 if rain_skip else 0
    )

@router.post("/chat", response_model=ChatResponse)
async def chat(
    req: ChatRequest,
    user: Annotated[User | None, Depends(get_current_user_optional)] = None,
    db: Annotated[Session, Depends(get_db)] = None,
) -> ChatResponse:
    msg = req.message.strip()
    language = req.language
    
    reply = None
    mode = "none"

    # Try Gemini First
    if GEMINI_KEY:
        try:
            parts = [{"text": msg}]
            if req.image_b64:
                img_data = req.image_b64.split(",")[1] if "," in req.image_b64 else req.image_b64
                parts.append({"inline_data": {"mime_type": "image/jpeg", "data": img_data}})
            
            payload = {
                "system_instruction": {"parts": [{"text": SYSTEM_PROMPT}]},
                "contents": [{"role": "user", "parts": parts}],
                "generationConfig": {"temperature": 0.7, "maxOutputTokens": 1024}
            }
            if user:
                payload["contents"][0]["parts"].insert(0, {"text": f"User Context: Name={user.name}, Location={user.village}/{user.district}, Crop={user.crop_type}."})

            async with httpx.AsyncClient() as client:
                res = await client.post(f"{GEMINI_URL}?key={GEMINI_KEY}", json=payload, timeout=20.0)
                if res.status_code == 200:
                    reply = res.json()['candidates'][0]['content']['parts'][0]['text']
                    mode = "gemini"
                else:
                    print(f"Gemini Fallback Triggered (Status {res.status_code})")
        except Exception as e:
            print(f"Gemini Exception: {e}")

    # Fallback to Groq (Llama 3.3)
    if not reply and GROQ_KEY:
        try:
            context = ""
            if user:
                context = f"User Context: Name={user.name}, Location={user.village}/{user.district}, Crop={user.crop_type}. "
            
            payload = {
                "model": "llama-3.3-70b-versatile",
                "messages": [
                    {"role": "system", "content": SYSTEM_PROMPT},
                    {"role": "user", "content": f"{context}\n\nUser Question: {msg}"}
                ],
                "temperature": 0.7,
                "max_tokens": 1024
            }
            async with httpx.AsyncClient() as client:
                res = await client.post(
                    GROQ_URL,
                    json=payload,
                    headers={"Authorization": f"Bearer {GROQ_KEY}", "Content-Type": "application/json"},
                    timeout=20.0
                )
                if res.status_code == 200:
                    reply = res.json()['choices'][0]['message']['content']
                    mode = "groq"
                else:
                    print(f"Groq Error: {res.status_code} - {res.text}")
        except Exception as e:
            print(f"Groq Exception: {e}")

    # Final Demo Fallback
    if not reply:
        reply = (
            "மன்னிக்கவும், AI தற்போது பிஸியாக உள்ளது. (Demo Mode) "
            "உங்கள் கம்பு பயிர் நன்றாக வளர்கிறதா? ஏதாவது குறிப்பிட்ட சந்தேகம் உள்ளதா?"
        )
        mode = "demo"

    if user:
        db.add(ChatMessage(user_id=user.id, role="user", content=msg, meta={"lang": language}))
        db.add(ChatMessage(user_id=user.id, role="assistant", content=reply, meta={"lang": language}))
        db.commit()

    return ChatResponse(reply=reply, meta={"mode": mode})
