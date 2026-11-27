from fastapi import FastAPI

app = FastAPI(
    title="DevOps Task Management API",
    version="1.0.0"
)

@app.get("/")
def home():
    return {
        "message": "Welcome to DevOps Task Management API"
    }

@app.get("/health")
def health():
    return {
        "status": "healthy",
        "service": "fastapi-backend"
    }