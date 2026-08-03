from fastapi import APIRouter
from app.config import settings
from app.services.supabase_service import get_supabase_admin

router = APIRouter(tags=["Health"])

@router.get("/api/health")
def health_check():
    supabase_status = "connected"
    try:
        supabase = get_supabase_admin()
        # Ping profiles count
        res = supabase.table("profiles").select("id", count="exact").limit(1).execute()
    except Exception as e:
        supabase_status = f"error: {str(e)}"

    return {
        "status": "healthy",
        "service": settings.PROJECT_NAME,
        "version": settings.VERSION,
        "supabase_project_id": settings.SUPABASE_PROJECT_ID,
        "supabase_status": supabase_status
    }
