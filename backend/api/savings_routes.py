from fastapi import APIRouter, Depends, HTTPException
from pymongo import ReturnDocument
from api.auth_routes import get_current_user
from models.schemas import DepositRequest, DepositResponse, UserResponse
from models.domain import DepositDBModel
from core.gamification import GamificationRules
from db.mongodb import get_database

router = APIRouter()

@router.post("/deposit", response_model=DepositResponse)
async def record_deposit(request: DepositRequest, current_user: str = Depends(get_current_user)):
    """
    Records a deposit, calculates XP gain, checks for level-up, and returns updated profile.
    """
    db = get_database()
    
    # 1. Verify user exists
    user_doc = await db.users.find_one({"user_id": current_user})
    if not user_doc:
        raise HTTPException(status_code=404, detail="User profile not found. Create one first.")
        
    # 2. Record Deposit
    new_deposit = DepositDBModel(
        user_id=current_user,
        amount=request.amount,
        description=request.description or "Manual deposit"
    )
    await db.deposits.insert_one(new_deposit.model_dump())
    
    # 3. Calculate Gamification logic
    xp_gained = GamificationRules.calculate_savings_xp(request.amount)
    new_total_xp = user_doc["xp"] + xp_gained
    new_level = GamificationRules.calculate_level(new_total_xp)
    
    level_up = new_level > user_doc["level"]
    
    # 4. Update user profile
    update_data = {
        "$inc": {
            "xp": xp_gained,
            "weekly_savings": request.amount,
            "coin_balance": int(request.amount * 0.1) # Maybe award 10% in coins
        },
        "$set": {
            "level": new_level
        }
    }
    
    updated_user_doc = await db.users.find_one_and_update(
        {"user_id": current_user},
        update_data,
        return_document=ReturnDocument.AFTER
    )
    
    updated_profile = UserResponse(**updated_user_doc)
    
    return DepositResponse(
        status="SUCCESS",
        xp_gained=xp_gained,
        level_up=level_up,
        new_level=new_level,
        updated_profile=updated_profile
    )
