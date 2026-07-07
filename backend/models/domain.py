from pydantic import BaseModel, Field
from typing import Optional, Annotated
from datetime import datetime
from bson import ObjectId


# Pydantic V2 compatible ObjectId handling
class PyObjectId(str):
    """A string subclass that validates BSON ObjectId values."""

    @classmethod
    def __get_pydantic_core_schema__(cls, _source_type, _handler):
        from pydantic_core import core_schema
        return core_schema.no_info_plain_validator_function(cls.validate)

    @classmethod
    def validate(cls, v):
        if isinstance(v, ObjectId):
            return str(v)
        if isinstance(v, str) and ObjectId.is_valid(v):
            return v
        # Generate a new one if None or invalid
        return str(ObjectId())


class TransactionDBModel(BaseModel):
    user_id: str
    bank_id: str
    transaction_id: str
    date: datetime
    amount: float
    type: str
    description: str
    balance: float
    created_at: datetime = Field(default_factory=datetime.utcnow)

    model_config = {"arbitrary_types_allowed": True}


class UserDBModel(BaseModel):
    user_id: str
    name: str
    college: Optional[str] = None
    level: int = 1
    xp: int = 0
    coin_balance: int = 0
    streak_count: int = 0
    last_checkin: Optional[datetime] = None
    weekly_savings: float = 0.0
    unlocked_themes: list[str] = Field(default_factory=lambda: ["Default"])
    created_at: datetime = Field(default_factory=datetime.utcnow)

    model_config = {"arbitrary_types_allowed": True}


class DepositDBModel(BaseModel):
    user_id: str
    amount: float
    description: str
    date: datetime = Field(default_factory=datetime.utcnow)

    model_config = {"arbitrary_types_allowed": True}


class AffiliateConversionDBModel(BaseModel):
    user_id: str
    offer_id: str
    commission_tier: str
    timestamp: datetime = Field(default_factory=datetime.utcnow)

    model_config = {"arbitrary_types_allowed": True}
