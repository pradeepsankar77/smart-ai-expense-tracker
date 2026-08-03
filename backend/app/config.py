import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

class Settings:
    PROJECT_NAME: str = "Smart AI Expense Tracker API"
    VERSION: str = "1.0.0"
    SUPABASE_PROJECT_ID: str = os.getenv("SUPABASE_PROJECT_ID", "mukmbqyifbidqcpsmniy")
    SUPABASE_URL: str = os.getenv("SUPABASE_URL", "https://mukmbqyifbidqcpsmniy.supabase.co")
    SUPABASE_ANON_KEY: str = os.getenv("SUPABASE_ANON_KEY", "")
    SUPABASE_SERVICE_ROLE_KEY: str = os.getenv("SUPABASE_SERVICE_ROLE_KEY", "")
    SUPABASE_JWT_SECRET: str = os.getenv("SUPABASE_JWT_SECRET", "")
    PORT: int = int(os.getenv("PORT", 8000))
    HOST: str = os.getenv("HOST", "0.0.0.0")

settings = Settings()
