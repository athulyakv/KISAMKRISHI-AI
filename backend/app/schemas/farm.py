from pydantic import BaseModel, Field
from datetime import datetime
from typing import List, Optional
from enum import Enum

class ExpenseCategory(str, Enum):
    SEEDS = "Seeds"
    FERTILIZER = "Fertilizer"
    PESTICIDE = "Pesticide"
    LABOR = "Labor"
    EQUIPMENT = "Equipment"
    OTHER = "Other"

class GrowthStage(str, Enum):
    SOWING = "Sowing"
    GERMINATION = "Germination"
    VEGETATIVE = "Vegetative"
    FLOWERING = "Flowering"
    HARVEST = "Harvest"

class FarmFieldBase(BaseModel):
    name: str
    location: Optional[str] = None
    size_acres: float
    soil_type: str
    irrigation_type: str

class FarmField(FarmFieldBase):
    id: str
    created_at: datetime

class CropCycleBase(BaseModel):
    field_id: str
    crop_type: str
    sowing_date: datetime
    expected_harvest_date: Optional[datetime] = None
    current_stage: GrowthStage = GrowthStage.SOWING

class CropCycle(CropCycleBase):
    id: str
    age_days: int

class ExpenseBase(BaseModel):
    crop_cycle_id: str
    category: ExpenseCategory
    amount: float
    description: Optional[str] = None
    date: datetime

class Expense(ExpenseBase):
    id: str

class LaborRecordBase(BaseModel):
    crop_cycle_id: str
    worker_name: str
    wages: float
    date: datetime
    hours: float = 8.0

class LaborRecord(LaborRecordBase):
    id: str

class HarvestRecordBase(BaseModel):
    crop_cycle_id: str
    yield_kg: float
    selling_price_per_kg: float
    date: datetime

class HarvestRecord(HarvestRecordBase):
    id: str
    total_revenue: float
    profit: float

class FarmAnalytics(BaseModel):
    total_expenses: float
    total_revenue: float
    net_profit: float
    roi: float
    expected_yield: float
    expense_breakdown: dict # category -> amount
