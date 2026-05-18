from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
import uuid
from datetime import datetime

from ...db.session import get_db
from ...schemas.farm import (
    FarmField, FarmFieldBase, CropCycle, CropCycleBase, 
    Expense, ExpenseBase, FarmAnalytics, GrowthStage,
    LaborRecord, LaborRecordBase, HarvestRecord, HarvestRecordBase
)

router = APIRouter(prefix="/farm", tags=["farm"])

# Mock storage for development
MOCK_FARMS = [
    FarmField(
        id="f1", 
        name="Main Farm (Salem)", 
        size_acres=2.5, 
        soil_type="Black Soil", 
        irrigation_type="Drip", 
        created_at=datetime.now()
    )
]
MOCK_CROPS = [
    CropCycle(
        id="c1",
        field_id="f1",
        crop_type="Kambu (Pearl Millet)",
        sowing_date=datetime.now(),
        current_stage=GrowthStage.VEGETATIVE,
        age_days=45
    )
]
MOCK_EXPENSES = []
MOCK_LABOR = []
MOCK_HARVEST = []

@router.post("/fields", response_model=FarmField)
def create_field(field: FarmFieldBase):
    new_field = FarmField(
        **field.dict(),
        id=str(uuid.uuid4()),
        created_at=datetime.now()
    )
    MOCK_FARMS.append(new_field)
    return new_field

@router.get("/fields", response_model=List[FarmField])
def get_fields():
    return MOCK_FARMS

@router.post("/crops", response_model=CropCycle)
def start_crop_cycle(crop: CropCycleBase):
    age = (datetime.now() - crop.sowing_date).days
    new_crop = CropCycle(
        **crop.dict(),
        id=str(uuid.uuid4()),
        age_days=max(0, age)
    )
    MOCK_CROPS.append(new_crop)
    return new_crop

@router.get("/crops", response_model=List[CropCycle])
def get_crops(field_id: str):
    return [c for c in MOCK_CROPS if c.field_id == field_id]

@router.post("/labor", response_model=LaborRecord)
def log_labor(labor: LaborRecordBase):
    new_labor = LaborRecord(
        **labor.dict(),
        id=str(uuid.uuid4())
    )
    MOCK_LABOR.append(new_labor)
    return new_labor

@router.get("/labor", response_model=List[LaborRecord])
def get_labor(crop_cycle_id: str):
    return [l for l in MOCK_LABOR if l.crop_cycle_id == crop_cycle_id]

@router.post("/harvest", response_model=HarvestRecord)
def log_harvest(harvest: HarvestRecordBase):
    rev = harvest.yield_kg * harvest.selling_price_per_kg
    # Simplified profit calculation
    profit = rev * 0.4 
    new_harvest = HarvestRecord(
        **harvest.dict(),
        id=str(uuid.uuid4()),
        total_revenue=rev,
        profit=profit
    )
    MOCK_HARVEST.append(new_harvest)
    return new_harvest

@router.post("/expenses", response_model=Expense)
def log_expense(expense: ExpenseBase):
    new_expense = Expense(
        **expense.dict(),
        id=str(uuid.uuid4())
    )
    MOCK_EXPENSES.append(new_expense)
    return new_expense

@router.get("/analytics/{crop_cycle_id}", response_model=FarmAnalytics)
def get_analytics(crop_cycle_id: str):
    # Filter expenses for this crop
    expenses = [e for e in MOCK_EXPENSES if e.crop_cycle_id == crop_cycle_id]
    total_exp = sum(e.amount for e in expenses)
    
    # Mock AI Prediction logic
    # In a real app, this would use the ML models based on soil/weather
    expected_yield = 2500.0 # kg
    estimated_price = 28.0 # Rs/kg
    total_rev = expected_yield * estimated_price
    profit = total_rev - total_exp
    roi = (profit / total_exp * 100) if total_exp > 0 else 0
    
    breakdown = {}
    for e in expenses:
        breakdown[e.category] = breakdown.get(e.category, 0) + e.amount

    return FarmAnalytics(
        total_expenses=total_exp,
        total_revenue=total_rev,
        net_profit=profit,
        roi=roi,
        expected_yield=expected_yield,
        expense_breakdown=breakdown
    )
