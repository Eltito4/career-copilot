import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="Career Copilot API", version="1.0.0")

# Leer CORS_ORIGINS desde variable de entorno
cors_origins = os.getenv("CORS_ORIGINS", "http://localhost:3000").split(",")
cors_origins = [origin.strip() for origin in cors_origins]

app.add_middleware(
    CORSMiddleware,
    allow_origins=cors_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
def read_root():
    return {"message": "Career Copilot API", "version": "1.0.0"}


@app.get("/health")
def health_check():
    return {"status": "healthy"}


@app.get("/api/profiles")
def get_profiles():
    """Get user profiles"""
    return {"profiles": []}


@app.post("/api/profiles")
def create_profile(data: dict):
    """Create a new profile"""
    return {"created": True, "id": 1}
