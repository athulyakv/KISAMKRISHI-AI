## KisanKrishi AI Backend (FastAPI)

### Run locally (without Docker)

Prereqs: Python 3.12, PostgreSQL running.

```bash
python -m venv .venv
.venv\\Scripts\\activate
pip install -r requirements.txt
set DATABASE_URL=postgresql+psycopg://postgres:103%23athu2604%40%25@localhost:5432/kisan
uvicorn app.main:app --reload --port 8000
```

### Key endpoints

- `GET /health`
- `POST /auth/login` → JWT (demo OTP)
- `POST /ai/disease/predict` (multipart image upload)
- `POST /ai/soil/analyze`
- `POST /ai/irrigation/recommend`
- `POST /ai/chat`
- `GET /market/kambu`
- `GET /schemes`

