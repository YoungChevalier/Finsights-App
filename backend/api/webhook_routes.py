"""
Webhook and test endpoints for the real-time bank sync pipeline.

- POST /webhook/aa   — receives Account Aggregator transaction events
- POST /test/trigger — dev-only endpoint to simulate a bank deposit
"""

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Optional, List
from services.bank_sync import process_bank_transaction
import uuid

router = APIRouter()


# ── Schemas ────────────────────────────────────────────────────────────────

class AATransactionEvent(BaseModel):
    """Payload that an Account Aggregator would POST to our webhook."""
    user_id: str
    transaction_id: str
    amount: float
    type: str                           # "DEPOSIT" or "WITHDRAWAL"
    description: str
    bank_id: str = "mock_bank"
    balance: float = 0.0

class AAWebhookPayload(BaseModel):
    """Wraps one or more transaction events in a single webhook call."""
    consent_id: str
    events: List[AATransactionEvent]

class MockTriggerRequest(BaseModel):
    """Simple request body for the dev test endpoint."""
    user_id: str
    amount: float
    description: Optional[str] = "Salary Credit NEFT"

class PipelineResult(BaseModel):
    transaction_id: str
    classified_as_savings: bool
    xp_awarded: int
    level_up: bool
    new_level: Optional[int]
    milestone_unlocked: Optional[dict]
    notification_sent: bool
    error: Optional[str] = None


# ── Production webhook ────────────────────────────────────────────────────

@router.post("/webhook/aa", response_model=List[PipelineResult])
async def aa_webhook(payload: AAWebhookPayload):
    """
    Account Aggregator webhook receiver.

    In production the AA provider would call this URL whenever new
    transactions are available for a consented user. Each event is run
    through the full bank-sync pipeline (classify → XP → milestone → FCM).
    """
    results = []
    for event in payload.events:
        result = await process_bank_transaction(
            user_id=event.user_id,
            transaction_id=event.transaction_id,
            amount=event.amount,
            tx_type=event.type,
            description=event.description,
            bank_id=event.bank_id,
            balance=event.balance,
        )
        results.append(PipelineResult(**result))
    return results


# ── Dev / test trigger ────────────────────────────────────────────────────

@router.post("/test/trigger", response_model=PipelineResult)
async def test_trigger(req: MockTriggerRequest):
    """
    Development-only endpoint to simulate an incoming savings deposit
    without needing a real Account Aggregator connection.

    Usage in Swagger UI:
        {
            "user_id": "mock_user_test1",
            "amount": 500,
            "description": "Salary Credit NEFT"
        }
    """
    tx_id = f"test_txn_{uuid.uuid4().hex[:10]}"

    result = await process_bank_transaction(
        user_id=req.user_id,
        transaction_id=tx_id,
        amount=req.amount,
        tx_type="DEPOSIT",
        description=req.description or "Salary Credit NEFT",
        bank_id="test_bank",
        balance=0.0,
    )
    return PipelineResult(**result)


@router.post("/test/trigger-upi", response_model=PipelineResult)
async def test_trigger_upi(req: MockTriggerRequest):
    """
    Dev endpoint to test that UPI P2P transfers are correctly
    filtered OUT by the classification heuristic.
    """
    tx_id = f"test_txn_{uuid.uuid4().hex[:10]}"

    result = await process_bank_transaction(
        user_id=req.user_id,
        transaction_id=tx_id,
        amount=req.amount,
        tx_type="DEPOSIT",
        description="UPI/CR/123456/GPay send from friend",
        bank_id="test_bank",
        balance=0.0,
    )
    return PipelineResult(**result)
