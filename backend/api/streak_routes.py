from fastapi import APIRouter, Depends, HTTPException
from datetime import datetime, timedelta
from pymongo import ReturnDocument
from api.auth_routes import get_current_user
from models.schemas import CheckinResponse, UserResponse
from core.gamification import GamificationRules
from db.mongodb import get_database

router = APIRouter()

@router.post("/checkin", response_model=CheckinResponse)
async def streak_checkin(current_user: str = Depends(get_current_user)):
    """
    Records daily app open, updates streak count.
    Resets if > 48h since last checkin (so if you miss a whole day).
    Awards bonus XP on streaks of 7/30 days.
    """
    db = get_database()
    
    user_doc = await db.users.find_one({"user_id": current_user})
    if not user_doc:
        raise HTTPException(status_code=404, detail="User profile not found. Create one first.")
        
    now = datetime.utcnow()
    last_checkin = user_doc.get("last_checkin")
    
    streak_count = user_doc.get("streak_count", 0)
    bonus_xp = 0
    xp_to_add = 0
    
    if not last_checkin:
        # First time checkin
        streak_count = 1
    else:
        time_diff = now - last_checkin
        
        # Check if it's the same calendar day (roughly) or within 24h
        # For simplicity, we just look at calendar day difference or raw hours
        if time_diff < timedelta(hours=24) and now.date() == last_checkin.date():
            # Already checked in today
            return CheckinResponse(
                status="ALREADY_CHECKED_IN_TODAY",
                streak_count=streak_count,
                bonus_xp_gained=0,
                updated_profile=UserResponse(**user_doc)
            )
        elif time_diff < timedelta(hours=48):
            # Valid streak increment (next day)
            streak_count += 1
            bonus_xp = GamificationRules.calculate_streak_bonus(streak_count)
        else:
            # Missed a day, reset streak
            streak_count = 1
            
    xp_to_add += bonus_xp
    # Let's say checkin itself gives 10 XP
    xp_to_add += 10
    
    new_total_xp = user_doc.get("xp", 0) + xp_to_add
    new_level = GamificationRules.calculate_level(new_total_xp)
    
    update_data = {
        "$set": {
            "last_checkin": now,
            "streak_count": streak_count,
            "level": new_level
        },
        "$inc": {
            "xp": xp_to_add
        }
    }
    
    updated_user_doc = await db.users.find_one_and_update(
        {"user_id": current_user},
        update_data,
        return_document=ReturnDocument.AFTER
    )
    
    updated_profile = UserResponse(**updated_user_doc)
    
    return CheckinResponse(
        status="SUCCESS",
        streak_count=streak_count,
        bonus_xp_gained=bonus_xp,
        updated_profile=updated_profile
    )
