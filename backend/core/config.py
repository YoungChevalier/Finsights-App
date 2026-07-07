from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    PROJECT_NAME: str = "FinSights API"
    API_V1_STR: str = "/api/v1"
    
    # JWT Settings
    SECRET_KEY: str = "a-very-secret-key-for-local-development-only"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24 * 7 # 7 days
    
    # MongoDB Settings
    MONGODB_URL: str = "mongodb://localhost:27017"
    DATABASE_NAME: str = "finsights"
    USE_MOCK_DB: bool = True  # Use in-memory mongomock when real MongoDB isn't available
    
    # Firebase (Optional for local testing without actual firebase project)
    MOCK_FIREBASE_AUTH: bool = True
    
    # Gemini API
    GEMINI_API_KEY: str = "your-api-key-here"

    class Config:
        case_sensitive = True
        env_file = ".env"

settings = Settings()
