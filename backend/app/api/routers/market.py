from fastapi import APIRouter, Depends
from sqlalchemy import desc, select
from sqlalchemy.orm import Session

from app.api.deps import get_current_user
from app.db.session import get_db
from app.models.models import MarketSnapshot, User

router = APIRouter(prefix="/market", tags=["market"])


@router.get("/kambu")
def kambu_prices(
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
    limit: int = 30,
) -> dict:
    rows = db.scalars(
        select(MarketSnapshot)
        .where(MarketSnapshot.commodity == "kambu")
        .order_by(desc(MarketSnapshot.captured_at))
        .limit(limit)
    ).all()

    if not rows:
        demo = [
            {"market": "Salem", "price_per_qtl": 2320},
            {"market": "Erode", "price_per_qtl": 2280},
            {"market": "Namakkal", "price_per_qtl": 2350},
        ]
        return {"commodity": "kambu", "items": demo, "source": "demo"}

    return {
        "commodity": "kambu",
        "items": [
            {
                "market": r.market,
                "price_per_qtl": r.price_per_qtl,
                "captured_at": r.captured_at.isoformat(),
                "raw": r.raw,
            }
            for r in rows
        ],
        "source": "db",
    }

