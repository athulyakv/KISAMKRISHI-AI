from pydantic import BaseModel, Field


class DiseasePredictResponse(BaseModel):
    disease: str
    severity_pct: int = Field(ge=0, le=100)
    organic_treatment: str
    chemical_treatment: str
    tamil_advice: str
    model_name: str = "mobilenetv3"


class SoilAnalyzeRequest(BaseModel):
    n: float | None = None
    p: float | None = None
    k: float | None = None
    ph: float | None = None
    moisture: float | None = None
    organic_carbon: float | None = None


class SoilAnalyzeResponse(BaseModel):
    soil_score: int = Field(ge=0, le=100)
    recommendation: dict
    split_schedule: list[str] = []
    micronutrients: list[str] = []
    yield_tips: list[str] = []
    soil_classification: str | None = None
    estimated_cost: float | None = None


class IrrigationRecommendRequest(BaseModel):
    crop_type: str = "Kambu"
    growth_stage: str = "Vegetative" # Seedling, Vegetative, Flowering, Maturity
    soil_moisture: float | None = Field(default=None, ge=0, le=1)
    temp_c: float | None = None
    humidity: float | None = Field(default=None, ge=0, le=100)
    rain_probability: float | None = Field(default=None, ge=0, le=1)


class IrrigationRecommendResponse(BaseModel):
    water_today: bool
    liters_per_acre: int
    next_irrigation_days: int
    drought_warning: bool
    rain_skip_alert: bool
    overwatering_warning: bool
    tamil_advice: str
    reasoning: str
    water_savings_liters: int


class ChatRequest(BaseModel):
    message: str
    language: str = "ta"
    image_b64: str | None = None


class ChatResponse(BaseModel):
    reply: str
    meta: dict = {}

