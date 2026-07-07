from pydantic import BaseModel, Field
from typing import Optional, Dict, Any
from datetime import datetime


class QuestTemplateDBModel(BaseModel):
    template_id: str
    name: str
    description: str
    condition: Dict[str, Any]
    reward: Dict[str, Any]
    duration_days: int

    model_config = {"arbitrary_types_allowed": True}


class UserQuestDBModel(BaseModel):
    user_id: str
    template_id: str
    status: str = "ACTIVE"
    progress: float = 0.0
    accepted_at: datetime = Field(default_factory=datetime.utcnow)
    expires_at: datetime

    model_config = {"arbitrary_types_allowed": True}


class QuestResponse(BaseModel):
    template_id: str
    name: str
    description: str
    reward: Dict[str, Any]
    duration_days: int
    status: Optional[str] = None
    progress: Optional[float] = None
