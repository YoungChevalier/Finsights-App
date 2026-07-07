from fastapi import APIRouter, Query
from typing import Optional
from models.schemas import LeaderboardResponse, LeaderboardEntry
from db.mongodb import get_database

router = APIRouter()

@router.get("/", response_model=LeaderboardResponse)
async def get_leaderboard(college: Optional[str] = Query(None, description="Filter by college name")):
    """
    Returns top 20 users sorted by weekly savings.
    Supports optional filtering by college.
    """
    db = get_database()
    
    query = {}
    if college:
        query["college"] = {"$regex": f"^{college}$", "$options": "i"} # Case-insensitive match
        
    cursor = db.users.find(query).sort("weekly_savings", -1).limit(20)
    
    top_users = []
    rank = 1
    async for user_doc in cursor:
        top_users.append(
            LeaderboardEntry(
                user_id=user_doc.get("user_id", ""),
                name=user_doc.get("name", "Unknown"),
                college=user_doc.get("college"),
                level=user_doc.get("level", 1),
                weekly_savings=user_doc.get("weekly_savings", 0.0),
                rank=rank
            )
        )
        rank += 1
        
    return LeaderboardResponse(top_users=top_users)
