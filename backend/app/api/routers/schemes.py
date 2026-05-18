from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.api.deps import get_current_user
from app.db.session import get_db
from app.models.models import Scheme, User

router = APIRouter(prefix="/schemes", tags=["schemes"])


@router.get("")
def list_schemes(
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict:
    schemes = db.scalars(select(Scheme)).all()
    if schemes:
        return {"items": [_to_dict(s) for s in schemes], "source": "db"}

    demo = [
        {
            "name": "PM-Kisan",
            "description": "Income support for eligible farmer families.",
            "apply_url": "https://pmkisan.gov.in/",
            "eligibility_rules": {"land_owner": True},
        },
        {
            "name": "Crop Insurance (PMFBY)",
            "description": "Crop insurance for notified crops/areas.",
            "apply_url": "https://pmfby.gov.in/",
            "eligibility_rules": {"farmer": True},
        },
        {
            "name": "Seed Subsidy",
            "description": "Subsidy for certified seeds (state-specific).",
            "apply_url": None,
            "eligibility_rules": {"state": "TN"},
        },
    ]
    return {"items": demo, "source": "demo"}


@router.post("/seed")
def seed_demo_data(
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict:
    """Seed a few demo schemes into DB (idempotent-ish)."""
    existing = set(db.scalars(select(Scheme.name)).all())
    created = 0
    for s in [
        Scheme(
            name="PM-Kisan",
            description="Income support for eligible farmer families.",
            eligibility_rules={"land_owner": True},
            apply_url="https://pmkisan.gov.in/",
        ),
        Scheme(
            name="Crop Insurance (PMFBY)",
            description="Crop insurance for notified crops/areas.",
            eligibility_rules={"farmer": True},
            apply_url="https://pmfby.gov.in/",
        ),
    ]:
        if s.name in existing:
            continue
        db.add(s)
        created += 1
    db.commit()
    return {"created": created}


def _to_dict(s: Scheme) -> dict:
    return {
        "id": str(s.id),
        "name": s.name,
        "description": s.description,
        "eligibility_rules": s.eligibility_rules,
        "apply_url": s.apply_url,
    }

