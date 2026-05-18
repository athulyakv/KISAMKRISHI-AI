from fastapi import APIRouter

from app.api.routers import ai, auth, health, market, schemes, farm

api_router = APIRouter()
api_router.include_router(health.router)
api_router.include_router(auth.router)
api_router.include_router(ai.router)
api_router.include_router(market.router)
api_router.include_router(schemes.router)
api_router.include_router(farm.router)

