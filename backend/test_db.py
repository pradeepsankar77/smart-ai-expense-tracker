import os
from supabase import create_client
from dotenv import load_dotenv

load_dotenv("backend/.env")

url = os.getenv("SUPABASE_URL")
key = os.getenv("SUPABASE_SERVICE_ROLE_KEY")

supabase = create_client(url, key)

print("Connecting to Supabase at:", url)

# Test listing tables or ping
try:
    res = supabase.table("profiles").select("*").limit(1).execute()
    print("Profiles query result:", res.data)
except Exception as e:
    print("Error querying profiles:", e)
