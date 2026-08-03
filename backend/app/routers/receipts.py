from fastapi import APIRouter, UploadFile, File, Form, HTTPException
from typing import Optional
from app.services.receipt_parser import ReceiptParserService

router = APIRouter(tags=["Receipt OCR"])

@router.post("/api/receipts/parse")
async def parse_receipt(
    file: UploadFile = File(...),
    user_id: Optional[str] = Form(None)
):
    """
    Parses an uploaded receipt image, extracts expense parameters (title, amount, category, date),
    and returns structured expense data ready to be saved into Supabase.
    """
    try:
        content = await file.read()
        if not content:
            raise HTTPException(status_code=400, detail="Uploaded file is empty.")
        
        parsed = ReceiptParserService.parse_receipt_image(content, filename=file.filename or "receipt.jpg")
        return parsed
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to parse receipt: {str(e)}")
