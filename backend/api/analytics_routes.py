from fastapi import APIRouter, Depends
from typing import List
from api.auth_routes import get_current_user
from models.analytics_schemas import TransactionInput, AnalyticsReportResponse
from services.analytics import analytics_service

router = APIRouter()

@router.post("/spending", response_model=AnalyticsReportResponse)
async def analyze_spending(
    transactions: List[TransactionInput], 
    current_user: str = Depends(get_current_user)
):
    """
    Analyzes a list of user transactions using Machine Learning.
    Returns insights including predicted spend, anomaly detection, weekend patterns, and a suggested gamified quest.
    """
    report = analytics_service.process_transactions(transactions)
    return report
