from fastapi import APIRouter, Depends, HTTPException
from api.auth_routes import get_current_user
from models.schemas import ChatRequest, ChatResponse
from services.fin_ai import fin_ai_service
from db.mongodb import get_database

router = APIRouter()

@router.post("/", response_model=ChatResponse)
async def chat_with_fin_ai(request: ChatRequest, current_user: str = Depends(get_current_user)):
    """
    Accepts a user message and returns a response from the Fin-AI Gemini chatbot.
    """
    db = get_database()
    
    # Fetch user context
    user_doc = await db.users.find_one({"user_id": current_user})
    if not user_doc:
        raise HTTPException(status_code=404, detail="User profile not found. Create one first.")
        
    # Get Gemini response
    reply = await fin_ai_service.generate_chat_response(user_doc, request.message)
    
    return ChatResponse(reply=reply)
