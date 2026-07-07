"""
Real-time bank sync pipeline service.

Handles:
1. Classifying incoming AA transactions as savings-eligible
2. Awarding XP via the gamification engine
3. Checking city/achievement milestones
4. Dispatching FCM push notifications (mocked)
"""

from datetime import datetime
from typing import Optional, Dict, Any, List
from core.gamification import GamificationRules
from db.mongodb import get_database

# ---------------------------------------------------------------------------
# City milestone thresholds — total lifetime savings that unlock a new city tier
# ---------------------------------------------------------------------------
CITY_MILESTONES = [
    {"threshold": 1000,  "name": "Village",        "badge": "Village Founder"},
    {"threshold": 5000,  "name": "Small Town",     "badge": "Town Builder"},
    {"threshold": 15000, "name": "Metro City",     "badge": "Metro Architect"},
    {"threshold": 50000, "name": "Megapolis",      "badge": "Megapolis Mayor"},
    {"threshold": 100000,"name": "Future City",    "badge": "Future City Pioneer"},
]

# ---------------------------------------------------------------------------
# Heuristics for classifying a transaction as a "savings deposit"
# ---------------------------------------------------------------------------
# We consider a transaction to be a savings deposit if:
#   1. It is of type DEPOSIT (not a withdrawal)
#   2. It is NOT a UPI peer-to-peer transfer (e.g., description doesn't contain
#      common UPI P2P markers like "UPI/", "upi-transfer", "sent to")
#   3. The amount is positive

UPI_P2P_KEYWORDS = [
    "upi/", "upi-transfer", "sent to", "p2p transfer",
    "gpay send", "phonepe send", "paytm send",
]

def classify_as_savings(tx_type: str, description: str, amount: float) -> bool:
    """Returns True if the transaction should be treated as a savings deposit."""
    if tx_type.upper() != "DEPOSIT":
        return False
    if amount <= 0:
        return False
    desc_lower = description.lower()
    for keyword in UPI_P2P_KEYWORDS:
        if keyword in desc_lower:
            return False
    return True


# ---------------------------------------------------------------------------
# City milestone checker
# ---------------------------------------------------------------------------
def check_city_milestones(total_savings: float, previous_savings: float) -> Optional[Dict[str, str]]:
    """
    Checks if the user just crossed a city milestone threshold.
    Returns the newly unlocked milestone dict, or None.
    """
    for milestone in CITY_MILESTONES:
        threshold = milestone["threshold"]
        if previous_savings < threshold <= total_savings:
            return milestone
    return None


# ---------------------------------------------------------------------------
# Mock FCM notification dispatcher
# ---------------------------------------------------------------------------
async def send_fcm_notification(user_id: str, title: str, body: str, data: Dict[str, Any] = None):
    """
    In production this would call Firebase Cloud Messaging Admin SDK:
        messaging.send(messaging.Message(
            notification=messaging.Notification(title=title, body=body),
            data=data,
            token=device_token,
        ))
    For now, we log to console.
    """
    payload = {
        "to": user_id,
        "notification": {"title": title, "body": body},
        "data": data or {},
    }
    print(f"[FCM PUSH] -> {user_id}")
    print(f"  Title : {title}")
    print(f"  Body  : {body}")
    if data:
        print(f"  Data  : {data}")
    print()
    return payload


# ---------------------------------------------------------------------------
# Main pipeline orchestrator
# ---------------------------------------------------------------------------
async def process_bank_transaction(
    user_id: str,
    transaction_id: str,
    amount: float,
    tx_type: str,
    description: str,
    bank_id: str = "unknown",
    balance: float = 0.0,
) -> Dict[str, Any]:
    """
    End-to-end pipeline for a single incoming bank transaction.

    Returns a result dict summarising what happened.
    """
    result: Dict[str, Any] = {
        "transaction_id": transaction_id,
        "classified_as_savings": False,
        "xp_awarded": 0,
        "level_up": False,
        "new_level": None,
        "milestone_unlocked": None,
        "notification_sent": False,
    }

    # ── Step 1: classify ──────────────────────────────────────────────────
    is_savings = classify_as_savings(tx_type, description, amount)
    result["classified_as_savings"] = is_savings

    if not is_savings:
        return result          # nothing more to do for non-savings txns

    db = get_database()

    # ── Step 2: persist the transaction ───────────────────────────────────
    await db.transactions.insert_one({
        "user_id": user_id,
        "bank_id": bank_id,
        "transaction_id": transaction_id,
        "date": datetime.utcnow(),
        "amount": amount,
        "type": tx_type,
        "description": description,
        "balance": balance,
    })

    # ── Step 3: award XP via the gamification engine ──────────────────────
    user_doc = await db.users.find_one({"user_id": user_id})
    if not user_doc:
        result["error"] = "User not found"
        return result

    xp_gained = GamificationRules.calculate_savings_xp(amount)
    new_total_xp = user_doc.get("xp", 0) + xp_gained
    new_level = GamificationRules.calculate_level(new_total_xp)
    previous_savings = user_doc.get("weekly_savings", 0.0)
    new_savings = previous_savings + amount
    level_up = new_level > user_doc.get("level", 1)

    coins_earned = int(amount * 0.1)

    await db.users.update_one(
        {"user_id": user_id},
        {
            "$inc": {
                "xp": xp_gained,
                "weekly_savings": amount,
                "coin_balance": coins_earned,
            },
            "$set": {"level": new_level},
        },
    )

    result["xp_awarded"] = xp_gained
    result["level_up"] = level_up
    result["new_level"] = new_level

    # ── Step 4: check city milestones ─────────────────────────────────────
    milestone = check_city_milestones(new_savings, previous_savings)
    if milestone:
        result["milestone_unlocked"] = milestone

    # ── Step 5: send FCM notification ─────────────────────────────────────
    notif_title = f"+{xp_gained} XP earned!"
    notif_body = f"Your Rs.{int(amount)} deposit just earned you {xp_gained} XP!"

    if level_up:
        notif_body += f" You levelled up to Level {new_level}!"
    if milestone:
        notif_body += f" City unlocked: {milestone['name']}!"

    notif_data = {
        "type": "bank_sync_xp",
        "xp_awarded": str(xp_gained),
        "new_level": str(new_level),
        "level_up": str(level_up),
        "coins_earned": str(coins_earned),
    }
    if milestone:
        notif_data["milestone"] = milestone["name"]
        notif_data["badge"] = milestone["badge"]

    await send_fcm_notification(user_id, notif_title, notif_body, notif_data)
    result["notification_sent"] = True

    return result
