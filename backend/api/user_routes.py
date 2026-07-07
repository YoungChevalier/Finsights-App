from fastapi import APIRouter, Depends, HTTPException, status
from typing import Optional
from api.auth_routes import get_current_user
from models.schemas import UserCreate, UserResponse
from models.domain import UserDBModel
from db.mongodb import get_database

router = APIRouter()

@router.post("/", response_model=UserResponse)
async def create_user(user_in: UserCreate, current_user: str = Depends(get_current_user)):
    """
    Creates a new user profile.
    """
    db = get_database()
    
    # Check if user already exists
    existing_user = await db.users.find_one({"user_id": current_user})
    if existing_user:
        raise HTTPException(status_code=400, detail="User profile already exists")
        
    new_user = UserDBModel(
        user_id=current_user,
        name=user_in.name,
        college=user_in.college
    )
    
    await db.users.insert_one(new_user.model_dump())
    
    # Refresh to get all fields properly
    created_user = await db.users.find_one({"user_id": current_user})
    return UserResponse(**created_user)

@router.get("/{user_id}", response_model=UserResponse)
async def get_user(user_id: str):
    """
    Fetches a full user profile by user_id.
    """
    db = get_database()
    user = await db.users.find_one({"user_id": user_id})
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
        
    return UserResponse(**user)
