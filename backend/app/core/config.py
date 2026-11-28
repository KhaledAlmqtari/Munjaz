import os
import urllib.parse
from pydantic import BaseModel

pg_pass = urllib.parse.quote_plus(os.getenv("PG_PASSWORD", "ND@2005"))
pg_user = os.getenv("PG_USER", "postgres")
pg_host = os.getenv("PG_HOST", "localhost")
pg_port = os.getenv("PG_PORT", "5432")
pg_db = os.getenv("PG_DATABASE", "munjiz_db")

default_db_url = f"postgresql+psycopg2://{pg_user}:{pg_pass}@{pg_host}:{pg_port}/{pg_db}"

class Settings(BaseModel):
    APP_NAME: str = "MUNJIZ Backend API"
    VERSION: str = "1.0.0"
    API_V1_PREFIX: str = "/api/v1"
    DATABASE_URL: str = os.getenv("DATABASE_URL", default_db_url)
    AI_API_KEY: str = os.getenv("AI_API_KEY", "")
    AI_MODEL: str = os.getenv("AI_MODEL", "gemini-1.5-flash")
    SECRET_KEY: str = os.getenv("SECRET_KEY", "munjiz-super-secret-key-2026-production")
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24 * 7  # 7 days

settings = Settings()
