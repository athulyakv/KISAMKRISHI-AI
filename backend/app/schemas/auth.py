import uuid
from typing import Optional
from pydantic import BaseModel, EmailStr, Field


class AuthLoginRequest(BaseModel):
    login: str = Field(..., examples=["9876543210", "farmer@example.com"])
    password: Optional[str] = Field(None, examples=["strongpassword123"])
    otp: Optional[str] = Field(None, examples=["123456"])


class RegisterRequest(BaseModel):
    full_name: str
    phone: str
    email: EmailStr
    password: str
    village: str
    district: str
    state: str = "Tamil Nadu"
    land_size: Optional[float] = 0.0
    language: str = "ta"
    role: str = "farmer"


class VerifyOTPRequest(BaseModel):
    phone: str
    code: str


class GoogleLoginRequest(BaseModel):
    id_token: str
    device_name: Optional[str] = "Mobile Device"


class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    user_id: uuid.UUID
    role: str
    name: Optional[str] = None


class RefreshTokenRequest(BaseModel):
    refresh_token: str


class ForgotPasswordRequest(BaseModel):
    login: str  # Email or phone


class ResetPasswordRequest(BaseModel):
    token: str
    new_password: str


class ProfileUpdate(BaseModel):
    name: Optional[str] = None
    village: Optional[str] = None
    district: Optional[str] = None
    state: Optional[str] = None
    land_size_acres: Optional[float] = None
    soil_type: Optional[str] = None
    crop_type: Optional[str] = None
    gps_lat: Optional[float] = None
    gps_lng: Optional[float] = None
    preferred_language: Optional[str] = None
    profile_completed: Optional[bool] = None


class UserProfile(BaseModel):
    id: uuid.UUID
    phone: Optional[str]
    email: Optional[str]
    name: Optional[str]
    village: Optional[str]
    district: Optional[str]
    state: Optional[str]
    role: str
    land_size_acres: Optional[float]
    soil_type: Optional[str]
    crop_type: Optional[str]
    preferred_language: str
    is_verified: bool
    profile_completed: bool

    class Config:
        from_attributes = True

