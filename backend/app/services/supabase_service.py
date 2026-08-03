from supabase import create_client, Client
from app.config import settings

def get_supabase_admin() -> Client:
    """Returns Supabase client with admin privileges using Service Role Key."""
    return create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_ROLE_KEY)

def get_supabase_client() -> Client:
    """Returns Supabase client using Anon Key."""
    return create_client(settings.SUPABASE_URL, settings.SUPABASE_ANON_KEY)
