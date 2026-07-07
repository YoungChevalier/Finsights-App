from pydantic import BaseModel
from typing import List, Dict, Optional
from datetime import datetime

class TransactionInput(BaseModel):
    id: str
    date: datetime
    amount: float
    category: str
    merchant: str

class AnomalyDetail(BaseModel):
    transaction_id: str
    amount: float
    merchant: str
    reason: str

class AnalyticsReportResponse(BaseModel):
    top_spend_category: Optional[str]
    weekend_heavy: bool
    predicted_monthly_spend: Dict[str, float]
    anomalies: List[AnomalyDetail]
    suggested_quest: str
