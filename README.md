## KisanKrishi AI (Flutter + FastAPI)

Production-structured starter for an AI-powered smart agriculture app focused on **Pearl Millet (Kambu)** farmers in **Tamil Nadu**.

### Repo structure

- `mobile/kisan_krishi_ai/`: Flutter app (offline-first, Tamil-first UX)
- `backend/`: FastAPI + PostgreSQL (+ optional Redis)
- `docker-compose.yml`: local stack for backend

### Run backend (recommended: Docker)

Prereqs: Docker Desktop.

```bash
docker compose up --build
```

API will be available at `http://localhost:8000` and health check at `http://localhost:8000/health`.

### Run mobile app

Prereqs: Flutter stable, Android Studio device/emulator.

```bash
cd mobile/kisan_krishi_ai
flutter pub get
flutter run
flutter run -d web-server
```

### Notes on “production integrations”

- **Auth**: Flutter UI currently uses a safe **mock OTP login** so the app runs instantly offline. Backend exposes `/auth/login` and issues JWT (OTP validation is a TODO hook for Firebase/OTP provider).
- **AI modules**: Backend endpoints exist (`/ai/*`) but return demo results. They are ready for plugging in:
  - TFLite inference (disease)
  - RandomForest/XGBoost (soil)
  - Weather + crop-stage irrigation model
  - GPT-like chatbot with guardrails + retrieval
- **Offline-first**: Mobile uses Hive boxes (`cache`, `sync_queue`, `prefs`) to keep the UI usable in rural connectivity.

