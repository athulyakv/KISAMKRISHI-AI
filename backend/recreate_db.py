import asyncio
from app.db.base import Base
from app.db.session import engine
import app.models.models

def recreate():
    print("Dropping tables...")
    Base.metadata.drop_all(bind=engine)
    print("Creating tables...")
    Base.metadata.create_all(bind=engine)
    print("Done!")

if __name__ == "__main__":
    recreate()
