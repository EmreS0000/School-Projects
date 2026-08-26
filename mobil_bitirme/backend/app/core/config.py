from pydantic import BaseSettings

class Settings(BaseSettings):
    app_name: str = "MobilBitirme Backend"
    database_url: str = "sqlite:///./mobil_bitirme.db"
    jwt_secret: str = "change-me-in-prod"
    access_token_expire_minutes: int = 60 * 24 * 7
    embedding_model: str = "all-MiniLM-L6-v2"
    faiss_dir: str = "./data/faiss"
    memory_ttl_days: int = 90

    class Config:
        env_file = ".env"

settings = Settings()