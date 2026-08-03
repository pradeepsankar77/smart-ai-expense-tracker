from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import List, Dict, Any, Optional
from app.services.ai_service import AIService

router = APIRouter(tags=["Analytics & Insights"])

class AnalyticsRequest(BaseModel):
    user_id: Optional[str] = None
    monthly_budget: Optional[float] = 3000.0
    currency: Optional[str] = "$"
    expenses: List[Dict[str, Any]] = []

@router.post("/api/analytics/insights")
def get_insights(payload: AnalyticsRequest):
    """
    Computes health scores, category distributions, spending velocity, and AI recommendations.
    """
    try:
        results = AIService.generate_insights(
            expenses=payload.expenses,
            monthly_budget=payload.monthly_budget or 3000.0,
            user_currency=payload.currency or "$"
        )
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
