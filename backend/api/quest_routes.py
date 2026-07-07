from fastapi import APIRouter, Depends, HTTPException
from typing import List
from datetime import datetime, timedelta
from api.auth_routes import get_current_user
from models.quest_schemas import QuestTemplateDBModel, UserQuestDBModel, QuestResponse
from db.mongodb import get_database

router = APIRouter()

QUEST_TEMPLATES = [
    {
        "template_id": "q_no_spend_sat",
        "name": "No-Spend Saturday",
        "description": "Spend ₹0 this coming Saturday.",
        "condition": {"type": "no_spend", "target_day": "Saturday"},
        "reward": {"xp": 300, "coins": 50, "badge": "Weekend Warrior"},
        "duration_days": 3
    },
    {
        "template_id": "q_streak_saver",
        "name": "Streak Saver",
        "description": "Maintain a 7-day app check-in streak.",
        "condition": {"type": "streak", "target": 7},
        "reward": {"xp": 500, "coins": 100},
        "duration_days": 7
    },
    {
        "template_id": "q_1000_week",
        "name": "₹1000 in a Week",
        "description": "Save ₹1000 total across all deposits this week.",
        "condition": {"type": "save_amount", "target": 1000},
        "reward": {"xp": 400, "coins": 80},
        "duration_days": 7
    },
    {
        "template_id": "q_crypto_curious",
        "name": "Crypto Curious",
        "description": "Read the Crypto Basics lesson.",
        "condition": {"type": "complete_lesson", "target": "crypto_basics"},
        "reward": {"xp": 200, "coins": 20},
        "duration_days": 2
    },
    {
        "template_id": "q_lock_it_up",
        "name": "Lock it Up",
        "description": "Activate Smart Lock for 30 days.",
        "condition": {"type": "smart_lock", "target_days": 30},
        "reward": {"xp": 1000, "coins": 300, "badge": "Vault Keeper"},
        "duration_days": 30
    }
]

@router.post("/seed")
async def seed_quests():
    """Admin endpoint to seed templates."""
    db = get_database()
    # Clear old templates for simplicity during MVP
    await db.quest_templates.delete_many({})
    
    docs = [QuestTemplateDBModel(**q).model_dump() for q in QUEST_TEMPLATES]
    await db.quest_templates.insert_many(docs)
    return {"message": "Quests seeded successfully"}

@router.get("/suggested", response_model=List[QuestResponse])
async def get_suggested_quests(current_user: str = Depends(get_current_user)):
    """Returns available quests for the user."""
    db = get_database()
    templates_cursor = db.quest_templates.find({})
    
    # In a real system, filter out templates the user already accepted or completed
    suggested = []
    async for template in templates_cursor:
        suggested.append(QuestResponse(
            template_id=template["template_id"],
            name=template["name"],
            description=template["description"],
            reward=template["reward"],
            duration_days=template["duration_days"]
        ))
        
    # Return max 3 suggestions
    return suggested[:3]

@router.post("/{template_id}/accept")
async def accept_quest(template_id: str, current_user: str = Depends(get_current_user)):
    """User opts into a quest."""
    db = get_database()
    
    template = await db.quest_templates.find_one({"template_id": template_id})
    if not template:
        raise HTTPException(status_code=404, detail="Quest template not found")
        
    existing_user_quest = await db.user_quests.find_one({"user_id": current_user, "template_id": template_id, "status": "ACTIVE"})
    if existing_user_quest:
        raise HTTPException(status_code=400, detail="Quest already active")
        
    expires_at = datetime.utcnow() + timedelta(days=template["duration_days"])
    
    user_quest = UserQuestDBModel(
        user_id=current_user,
        template_id=template_id,
        status="ACTIVE",
        progress=0.0,
        expires_at=expires_at
    )
    
    await db.user_quests.insert_one(user_quest.model_dump())
    return {"message": "Quest accepted"}

@router.get("/my", response_model=List[QuestResponse])
async def get_my_quests(current_user: str = Depends(get_current_user)):
    """Returns active and completed quests for the user."""
    db = get_database()
    
    pipeline = [
        {"$match": {"user_id": current_user}},
        {"$lookup": {
            "from": "quest_templates",
            "localField": "template_id",
            "foreignField": "template_id",
            "as": "template"
        }},
        {"$unwind": "$template"}
    ]
    
    my_quests = []
    async for uq in db.user_quests.aggregate(pipeline):
        my_quests.append(QuestResponse(
            template_id=uq["template_id"],
            name=uq["template"]["name"],
            description=uq["template"]["description"],
            reward=uq["template"]["reward"],
            duration_days=uq["template"]["duration_days"],
            status=uq["status"],
            progress=uq["progress"]
        ))
        
    return my_quests
