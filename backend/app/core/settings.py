from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    app_name: str = "KisanKrishi AI API"
    environment: str = "dev"

    # Security
    jwt_secret: str = "CHANGE_ME_DEV_ONLY"
    jwt_algorithm: str = "HS256"
    jwt_exp_minutes: int = 60 * 24 * 30

    # Database
    database_url: str = "postgresql+psycopg://kisan:kisan@localhost:5432/kisan"

    # Redis (optional)
    redis_url: str = "redis://localhost:6379/0"

    # External APIs (placeholders)
    openweather_api_key: str | None = None
    
    # Twilio
    twilio_account_sid: str | None = None
    twilio_auth_token: str | None = None
    twilio_verify_service_sid: str | None = None
    
    # Google
    google_client_id: str | None = None
    gemini_api_key: str | None = None
    groq_api_key: str | None = None


settings = Settings()

