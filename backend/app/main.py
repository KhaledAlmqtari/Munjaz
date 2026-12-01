from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import text
from app.core.config import settings
from app.core.database import engine, Base, SessionLocal
from app.core.seed import seed_database
from app.api.v1.endpoints import router as api_v1_router

# 1. Create tables in PostgreSQL (or fallback DB)
Base.metadata.create_all(bind=engine)

# Ensure read_at column exists on project_messages for existing databases
with engine.begin() as conn:
    try:
        conn.execute(text("ALTER TABLE project_messages ADD COLUMN IF NOT EXISTS read_at TIMESTAMP"))
    except Exception:
        try:
            conn.execute(text("ALTER TABLE project_messages ADD COLUMN read_at DATETIME"))
        except Exception:
            pass

# 2. Seed default users, profiles, and demo catalog
with SessionLocal() as db:
    seed_database(db)

# 3. Create FastAPI App
app = FastAPI(
    title=settings.APP_NAME,
    version=settings.VERSION,
    description="MUNJIZ - Smart Project Scoping & AI Freelancer Collaboration API",
    docs_url="/docs",
    redoc_url="/redoc"
)

# 4. CORS Setup
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 5. Register Endpoints
app.include_router(api_v1_router)

@app.get("/")
def health_check():
    return {
        "status": "online",
        "app": settings.APP_NAME,
        "version": settings.VERSION,
        "database": "PostgreSQL 18.6 (munjiz_db)",
        "docs": "/docs"
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("app.main:app", host="0.0.0.0", port=8000, reload=True)
