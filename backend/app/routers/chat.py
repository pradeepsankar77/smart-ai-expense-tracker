from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import List, Optional, Dict, Any
from app.services.ai_service import AIService
from app.services.supabase_service import get_supabase_admin

router = APIRouter(tags=["AI Chat 24/7"])

class ChatRequest(BaseModel):
    message: str
    user_id: Optional[str] = None
    user_name: Optional[str] = "User"
    currency: Optional[str] = "$"
    monthly_budget: Optional[float] = 3000.0
    expenses: Optional[List[Dict[str, Any]]] = None

class ChatResponse(BaseModel):
    reply: str
    suggestions: List[str]
    chart_data: Optional[Dict[str, Any]] = None
    financial_context: Dict[str, Any]

@router.post("/api/chat", response_model=ChatResponse)
def handle_chat(payload: ChatRequest):
    """
    24/7 AI Chatbot endpoint for real-time financial assistance, category queries, and budget recommendations.
    """
    try:
        user_expenses = payload.expenses or []

        # If user_id is provided, try fetching recent expenses from Supabase DB
        if payload.user_id:
            try:
                supabase = get_supabase_admin()
                res = supabase.table("expenses").select("*, categories(name)").eq("user_id", payload.user_id).order("date", desc=True).limit(50).execute()
                if res.data:
                    user_expenses = []
                    for row in res.data:
                        cat_name = row.get("categories", {}).get("name") if isinstance(row.get("categories"), dict) else "General"
                        user_expenses.append({
                            "id": row.get("id"),
                            "title": row.get("title"),
                            "amount": float(row.get("amount", 0)),
                            "category_name": cat_name,
                            "date": row.get("date")
                        })
            except Exception as e:
                print(f"[Supabase DB Fetch Warning]: {e}")

        result = AIService.generate_chat_response(
            user_message=payload.message,
            user_name=payload.user_name or "User",
            user_currency=payload.currency or "$",
            expenses=user_expenses,
            monthly_budget=payload.monthly_budget or 3000.0
        )

        return ChatResponse(
            reply=result["response"],
            suggestions=result["suggestions"],
            chart_data=result.get("chart_data"),
            financial_context=result["financial_context"]
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
