from pydantic import BaseModel
from typing import List, Optional
from datetime import datetime

class LoginRequest(BaseModel):
    firebase_id_token: str

class Token(BaseModel):
    access_token: str
    token_type: str

class ConsentInitRequest(BaseModel):
    bank_id: str

class ConsentInitResponse(BaseModel):
    consent_id: str
    consent_url: str

class ConsentFetchRequest(BaseModel):
    consent_id: str

class TransactionSchema(BaseModel):
    id: str
    date: datetime
    amount: float
    type: str # "DEPOSIT" or "WITHDRAWAL"
    description: str
    balance: float

class ConsentFetchResponse(BaseModel):
    status: str
    transactions_fetched: int
    data: List[TransactionSchema]

# Gamification Schemas

class UserCreate(BaseModel):
    name: str
    college: Optional[str] = None

class UserResponse(BaseModel):
    user_id: str
    name: str
    college: Optional[str]
    level: int
    xp: int
    coin_balance: int
    streak_count: int
    last_checkin: Optional[datetime]
    weekly_savings: float

class DepositRequest(BaseModel):
    amount: float
    description: Optional[str] = "Manual deposit"

class DepositResponse(BaseModel):
    status: str
    xp_gained: int
    level_up: bool
    new_level: int
    updated_profile: UserResponse

class LeaderboardEntry(BaseModel):
    user_id: str
    name: str
    college: Optional[str]
    level: int
    weekly_savings: float
    rank: int

class LeaderboardResponse(BaseModel):
    top_users: List[LeaderboardEntry]

class CheckinResponse(BaseModel):
    status: str
    streak_count: int
    bonus_xp_gained: int
    updated_profile: UserResponse

# Fin-AI Chatbot Schemas

class ChatRequest(BaseModel):
    message: str

class ChatResponse(BaseModel):
    reply: str

