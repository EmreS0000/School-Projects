from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.db import init_db

app = FastAPI(title="MobilBitirme Backend")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(__import__("app.api.v1.auth", fromlist=["router"]).router, prefix="/api/v1/auth", tags=["auth"])
app.include_router(__import__("app.api.v1.exercises", fromlist=["router"]).router, prefix="/api/v1/exercises", tags=["exercises"])
app.include_router(__import__("app.api.v1.ai", fromlist=["router"]).router, prefix="/api/v1/ai", tags=["ai"])
app.include_router(__import__("app.api.v1.admin", fromlist=["router"]).router, prefix="/api/v1/admin", tags=["admin"])

from app.db.seed import seed_initial_data

@app.on_event("startup")
def on_startup():
    init_db.create_db_and_tables()
    seed_initial_data()
    # run maintenance once at startup
    try:
        from app.services.memory_maintenance import run_maintenance
        run_maintenance()
    except Exception as e:
        print(f"Warning: maintenance failed at startup: {e}")
