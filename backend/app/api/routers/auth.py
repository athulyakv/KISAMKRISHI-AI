import datetime as dt
import uuid
from typing import Optional

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select, or_
from sqlalchemy.orm import Session

from app.api.deps import get_current_user
from app.core.security import (
    create_access_token, 
    create_refresh_token, 
    get_password_hash, 
    verify_password,
    decode_token
)
from app.db.session import get_db
from app.models.models import User, UserRole, OTPCode, UserSession
from app.schemas.auth import (
    AuthLoginRequest, 
    RegisterRequest, 
    VerifyOTPRequest, 
    TokenResponse, 
    GoogleLoginRequest,
    RefreshTokenRequest,
    ForgotPasswordRequest,
    ResetPasswordRequest,
    ProfileUpdate,
    UserProfile
)

from app.services.communication import CommunicationService

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/send-otp")
async def send_otp(phone: str, db: Session = Depends(get_db)):
    # 1. Send via Twilio Verify Service (it handles code generation and expiration)
    # The code arg is ignored by CommunicationService when Twilio Verify is active.
    success = await CommunicationService.send_otp(phone, "")
    
    if not success:
        raise HTTPException(status_code=500, detail="Failed to send OTP via SMS")
        
    return {"message": "OTP sent successfully"}


@router.post("/register", response_model=TokenResponse)
async def register(req: RegisterRequest, db: Session = Depends(get_db)):
    # ... (existing check)
    existing_user = db.scalar(
        select(User).where(or_(User.email == req.email, User.phone == req.phone))
    )
    if existing_user:
        raise HTTPException(status_code=400, detail="User already exists")

    # Create user
    user = User(
        name=req.full_name,
        email=req.email,
        phone=req.phone,
        password_hash=get_password_hash(req.password),
        village=req.village,
        district=req.district,
        state=req.state,
        land_size_acres=req.land_size,
        preferred_language=req.language,
        role=UserRole(req.role) if req.role in [r.value for r in UserRole] else UserRole.farmer,
    )
    db.add(user)
    db.commit()
    db.refresh(user)

    # In production: You might want to send a welcome email here
    # await CommunicationService.send_welcome_email(user.email)

    # Generate tokens
    access_token = create_access_token(subject=str(user.id), role=user.role.value)
    refresh_token = create_refresh_token(subject=str(user.id))

    session = UserSession(user_id=user.id, refresh_token=refresh_token)
    db.add(session)
    db.commit()

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        user_id=user.id,
        role=user.role.value,
        name=user.name
    )


@router.post("/login", response_model=TokenResponse)
async def login(req: AuthLoginRequest, db: Session = Depends(get_db)):
    user = db.scalar(
        select(User).where(or_(User.email == req.login, User.phone == req.login))
    )

    # Method 1: Password
    if req.password:
        if not user or not user.password_hash or not verify_password(req.password, user.password_hash):
            raise HTTPException(status_code=401, detail="Invalid credentials")
    
    # Method 2: OTP
    elif req.otp:
        # Check via Twilio Verify API
        is_valid = await CommunicationService.verify_otp(phone=req.login, code=req.otp)
        if not is_valid:
            raise HTTPException(status_code=401, detail="Invalid or expired OTP")
            
        # Auto-Registration Feature: If user doesn't exist, create them
        if not user:
            user = User(
                name="New User",
                phone=req.login,
                role=UserRole.farmer,
                is_verified=True,
                profile_completed=False
            )
            db.add(user)
            db.commit()
            db.refresh(user)
    else:
        raise HTTPException(status_code=400, detail="Password or OTP required")

    # Update verification status if Logging via OTP
    if req.otp and not user.is_verified:
        user.is_verified = True
        db.commit()

    # Generate tokens
    access_token = create_access_token(subject=str(user.id), role=user.role.value)
    refresh_token = create_refresh_token(subject=str(user.id))

    # Save session
    session = UserSession(
        user_id=user.id,
        refresh_token=refresh_token,
        device_name="Mobile App Login"
    )
    db.add(session)
    db.commit()

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        user_id=user.id,
        role=user.role.value,
        name=user.name
    )


@router.post("/refresh-token", response_model=TokenResponse)
def refresh_token(req: RefreshTokenRequest, db: Session = Depends(get_db)):
    payload = decode_token(req.refresh_token)
    if not payload or payload.get("type") != "refresh":
        raise HTTPException(status_code=401, detail="Invalid refresh token")
    
    user_id = payload.get("sub")
    user = db.get(User, user_id)
    if not user:
        raise HTTPException(status_code=401, detail="User not found")
    
    # Verify session in DB
    session = db.scalar(
        select(UserSession).where(
            UserSession.user_id == user.id,
            UserSession.refresh_token == req.refresh_token,
            UserSession.is_active == True
        )
    )
    if not session:
        raise HTTPException(status_code=401, detail="Session expired or inactive")

    # Generate new tokens
    new_access_token = create_access_token(subject=str(user.id), role=user.role.value)
    new_refresh_token = create_refresh_token(subject=str(user.id))

    # Update session
    session.refresh_token = new_refresh_token
    session.last_login = dt.datetime.now(dt.timezone.utc)
    db.commit()

    return TokenResponse(
        access_token=new_access_token,
        refresh_token=new_refresh_token,
        user_id=user.id,
        role=user.role.value
    )


@router.post("/google-login", response_model=TokenResponse)
def google_login(req: GoogleLoginRequest, db: Session = Depends(get_db)):
    from google.oauth2 import id_token
    from google.auth.transport import requests
    from app.core.settings import settings

    try:
        # Verify the token against Google
        idinfo = id_token.verify_oauth2_token(
            req.id_token, requests.Request(), settings.google_client_id
        )
        email = idinfo.get("email")
        name = idinfo.get("name", "Google User")
        
        if not email:
            raise HTTPException(status_code=400, detail="Google token has no email")
            
    except ValueError:
        raise HTTPException(status_code=401, detail="Invalid Google token")
    
    user = db.scalar(select(User).where(User.email == email))
    if not user:
        # Create a new user from Google profile
        user = User(
            email=email,
            name=name,
            role=UserRole.farmer,
            is_verified=True,
            profile_completed=False
        )
        db.add(user)
        db.commit()
        db.refresh(user)

    access_token = create_access_token(subject=str(user.id), role=user.role.value)
    refresh_token = create_refresh_token(subject=str(user.id))

    session = UserSession(
        user_id=user.id,
        refresh_token=refresh_token,
        device_name=req.device_name
    )
    db.add(session)
    db.commit()

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        user_id=user.id,
        role=user.role.value
    )


@router.post("/forgot-password")
def forgot_password(req: ForgotPasswordRequest, db: Session = Depends(get_db)):
    # 1. Find user by email or phone
    # 2. Generate a flow token or OTP
    # 3. Send email/SMS
    return {"message": "If account exists, reset instructions have been sent."}


@router.post("/reset-password")
def reset_password(req: ResetPasswordRequest, db: Session = Depends(get_db)):
    # 1. Verify token
    # 2. Update password
    return {"message": "Password reset successful"}


@router.get("/profile", response_model=UserProfile)
def get_profile(user: User = Depends(get_current_user)):
    return user


@router.put("/profile", response_model=UserProfile)
def update_profile(req: ProfileUpdate, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    for field, value in req.dict(exclude_unset=True).items():
        setattr(user, field, value)
    
    db.commit()
    db.refresh(user)
    return user


@router.post("/logout")
def logout(req: RefreshTokenRequest, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    session = db.scalar(
        select(UserSession).where(
            UserSession.user_id == user.id,
            UserSession.refresh_token == req.refresh_token
        )
    )
    if session:
        session.is_active = False
        db.commit()
    return {"message": "Logged out successfully"}


@router.post("/verify-otp")
def verify_otp(req: VerifyOTPRequest, db: Session = Depends(get_db)):
    # Logic for manual OTP verification if needed outside login flow
    pass

