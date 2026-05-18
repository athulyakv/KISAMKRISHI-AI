from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

response = client.post(
    "/auth/register",
    json={
        "full_name": "Test User",
        "phone": "9999999999",
        "email": "test10@example.com",
        "password": "password123",
        "village": "Test Village",
        "district": "Test District",
        "role": "farmer"
    }
)

print(response.status_code)
print(response.json() if response.status_code != 500 else response.text)
