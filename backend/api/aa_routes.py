from fastapi import APIRouter, Depends, HTTPException
from api.auth_routes import get_current_user
from models.schemas import ConsentInitRequest, ConsentInitResponse, ConsentFetchRequest, ConsentFetchResponse
from services.aa_mock import aa_mock_service
from db.mongodb import get_database

router = APIRouter()

@router.post("/consent/init", response_model=ConsentInitResponse)
async def init_consent(request: ConsentInitRequest, current_user: str = Depends(get_current_user)):
    """
    Initiates a consent request with the Account Aggregator for the given bank.
    Returns a consent URL to redirect the user to.
    """
    try:
        response = aa_mock_service.init_consent(current_user, request.bank_id)
        return ConsentInitResponse(**response)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/consent/fetch", response_model=ConsentFetchResponse)
async def fetch_consent_data(request: ConsentFetchRequest, current_user: str = Depends(get_current_user)):
    """
    Fetches bank data after consent is approved.
    Stores it in MongoDB and returns the data.
    """
    try:
        # 1. Fetch data from mock AA
        transactions = aa_mock_service.fetch_data(request.consent_id)
        
        # 2. Store in MongoDB
        db = get_database()
        
        # Add user_id and bank_id (mocked from the service)
        consent_info = aa_mock_service.consents.get(request.consent_id)
        if not consent_info or consent_info["user_id"] != current_user:
            raise HTTPException(status_code=403, detail="Unauthorized consent fetch")
            
        bank_id = consent_info["bank_id"]
        
        # Prepare for DB insertion
        db_transactions = []
        for txn in transactions:
            db_txn = {
                "user_id": current_user,
                "bank_id": bank_id,
                "transaction_id": txn["id"],
                "date": txn["date"],
                "amount": txn["amount"],
                "type": txn["type"],
                "description": txn["description"],
                "balance": txn["balance"]
            }
            db_transactions.append(db_txn)
            
        if db_transactions:
            await db.transactions.insert_many(db_transactions)
            
        return ConsentFetchResponse(
            status="SUCCESS",
            transactions_fetched=len(transactions),
            data=transactions
        )
    except ValueError as ve:
        raise HTTPException(status_code=400, detail=str(ve))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
