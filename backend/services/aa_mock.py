import uuid
from datetime import datetime, timedelta
import random

class AccountAggregatorMock:
    def __init__(self):
        # In memory store mapping consent_id to user_id
        self.consents = {}

    def init_consent(self, user_id: str, bank_id: str) -> dict:
        consent_id = str(uuid.uuid4())
        self.consents[consent_id] = {
            "user_id": user_id,
            "bank_id": bank_id,
            "status": "PENDING"
        }
        # In a real scenario, this URL would point to the AA's web interface for the user to approve
        consent_url = f"https://mock-aa.example.com/consent?id={consent_id}"
        return {
            "consent_id": consent_id,
            "consent_url": consent_url
        }

    def fetch_data(self, consent_id: str) -> list:
        if consent_id not in self.consents:
            raise ValueError("Invalid consent ID")
        
        # Simulate approval
        self.consents[consent_id]["status"] = "APPROVED"
        
        # Generate some realistic mock transactions
        transactions = []
        balance = 5000.0
        
        merchants = ["Amazon", "Uber", "Starbucks", "Local Grocery", "Netflix", "Salary NEFT"]
        
        for i in range(10):
            days_ago = random.randint(1, 30)
            tx_date = datetime.utcnow() - timedelta(days=days_ago)
            
            is_deposit = random.random() > 0.8
            if is_deposit:
                amount = round(random.uniform(1000.0, 5000.0), 2)
                tx_type = "DEPOSIT"
                desc = "Salary NEFT" if random.random() > 0.5 else "Transfer from Friend"
                balance += amount
            else:
                amount = round(random.uniform(10.0, 200.0), 2)
                tx_type = "WITHDRAWAL"
                desc = random.choice(merchants[:-1]) # Don't choose salary
                balance -= amount
                
            transactions.append({
                "id": f"txn_{uuid.uuid4().hex[:10]}",
                "date": tx_date,
                "amount": amount,
                "type": tx_type,
                "description": desc,
                "balance": round(balance, 2)
            })
            
        # Sort transactions by date descending
        transactions.sort(key=lambda x: x["date"], reverse=True)
        return transactions

aa_mock_service = AccountAggregatorMock()
