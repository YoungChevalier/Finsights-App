"""
FinSights API - Integration Test Runner (Windows-safe, no emoji)
"""
import requests
import json
import sys

BASE = "http://127.0.0.1:8000/api/v1"
results = []
TOKEN = None
USER_ID = None

def log(name, passed, detail=""):
    tag = "PASS" if passed else "FAIL"
    results.append((name, passed))
    msg = f"  [{tag}] {name}"
    if detail:
        msg += f" -- {detail}"
    print(msg)

def section(title):
    print(f"\n{'='*60}")
    print(f"  {title}")
    print(f"{'='*60}")

def headers():
    return {"Authorization": f"Bearer {TOKEN}"}

# ── 0. Health ──
section("0. Health Check")
r = requests.get("http://127.0.0.1:8000/")
log("GET / returns 200", r.status_code == 200, r.text[:60])

# ── 1. Auth ──
section("1. Auth - Firebase Mock -> JWT")
r = requests.post(f"{BASE}/auth/login", json={"firebase_id_token": "test_user_123"})
log("POST /auth/login returns 200", r.status_code == 200)
data = r.json()
TOKEN = data.get("access_token")
USER_ID = "mock_user_test_"
log("JWT token received", TOKEN is not None, f"len={len(TOKEN)}" if TOKEN else "None")

# ── 2. User Profile ──
section("2. User Profile")
r = requests.post(f"{BASE}/users/", json={"name": "Test User", "college": "IIT Delhi"}, headers=headers())
log("POST /users/ create", r.status_code in [200, 400], f"status={r.status_code} {r.json().get('detail', 'created')}")

r = requests.get(f"{BASE}/users/{USER_ID}")
log("GET /users/{id} fetch", r.status_code == 200)
if r.status_code == 200:
    d = r.json()
    log("Profile has gamification fields", all(k in d for k in ["level","xp","coin_balance","streak_count"]))

# ── 3. Savings Deposit ──
section("3. Savings Deposit + XP")
r = requests.post(f"{BASE}/savings/deposit", json={"amount": 600.0, "description": "Test"}, headers=headers())
log("POST /savings/deposit returns 200", r.status_code == 200)
if r.status_code == 200:
    d = r.json()
    log("XP gained = 600", d.get("xp_gained") == 600, f"xp={d.get('xp_gained')}")
    log("level_up field present", "level_up" in d)
    log("updated_profile present", d.get("updated_profile") is not None)
else:
    print(f"  ERROR: {r.status_code} {r.text[:200]}")

# ── 4. Streak Check-in ──
section("4. Streak Check-in")
r = requests.post(f"{BASE}/streak/checkin", headers=headers())
log("POST /streak/checkin returns 200", r.status_code == 200)
if r.status_code == 200:
    d = r.json()
    log("streak_count present", "streak_count" in d)
    log("Status valid", d.get("status") in ["SUCCESS","ALREADY_CHECKED_IN_TODAY"])

# ── 5. Leaderboard ──
section("5. Leaderboard")
r = requests.get(f"{BASE}/leaderboard/")
log("GET /leaderboard/ returns 200", r.status_code == 200)
if r.status_code == 200:
    d = r.json()
    log("top_users array", "top_users" in d, f"count={len(d.get('top_users',[]))}")

r = requests.get(f"{BASE}/leaderboard/?college=IIT Delhi")
log("GET /leaderboard/?college filter", r.status_code == 200)

# ── 6. Account Aggregator ──
section("6. Account Aggregator")
r = requests.post(f"{BASE}/aa/consent/init", json={"bank_id": "HDFC"}, headers=headers())
log("POST /aa/consent/init returns 200", r.status_code == 200)
consent_id = None
if r.status_code == 200:
    d = r.json()
    consent_id = d.get("consent_id")
    log("Consent ID received", consent_id is not None)

if consent_id:
    r = requests.post(f"{BASE}/aa/consent/fetch", json={"consent_id": consent_id}, headers=headers())
    log("POST /aa/consent/fetch returns 200", r.status_code == 200)
    if r.status_code == 200:
        d = r.json()
        log("Transactions fetched", d.get("transactions_fetched", 0) > 0, f"count={d.get('transactions_fetched')}")

# ── 7. Fin-AI Chat ──
section("7. Fin-AI Chatbot")
r = requests.post(f"{BASE}/chat/", json={"message": "What is a SIP?"}, headers=headers())
log("POST /chat/ returns 200", r.status_code == 200)
if r.status_code == 200:
    d = r.json()
    log("Reply received", len(d.get("reply", "")) > 0, d.get("reply", "")[:60].encode("ascii", "replace").decode())

# ── 8. ML Analytics ──
section("8. ML Spending Analytics")
txns = [
    {"id": "t1", "date": "2026-03-01T10:00:00", "amount": 500, "category": "Food", "merchant": "Zomato"},
    {"id": "t2", "date": "2026-03-02T10:00:00", "amount": 200, "category": "Food", "merchant": "Swiggy"},
    {"id": "t3", "date": "2026-03-08T10:00:00", "amount": 2000, "category": "Shopping", "merchant": "Zara"},
    {"id": "t4", "date": "2026-04-01T10:00:00", "amount": 600, "category": "Food", "merchant": "Zomato"},
    {"id": "t5", "date": "2026-04-05T10:00:00", "amount": 150, "category": "Food", "merchant": "Swiggy"},
    {"id": "t6", "date": "2026-04-12T10:00:00", "amount": 5000, "category": "Shopping", "merchant": "Amazon"},
    {"id": "t7", "date": "2026-05-01T10:00:00", "amount": 400, "category": "Food", "merchant": "Zomato"},
    {"id": "t8", "date": "2026-05-07T10:00:00", "amount": 300, "category": "Food", "merchant": "Swiggy"},
    {"id": "t9", "date": "2026-05-14T10:00:00", "amount": 1800, "category": "Shopping", "merchant": "Myntra"},
    {"id": "t10", "date": "2026-05-20T10:00:00", "amount": 100, "category": "Transport", "merchant": "Uber"},
]
r = requests.post(f"{BASE}/analytics/spending", json=txns, headers=headers())
log("POST /analytics/spending returns 200", r.status_code == 200)
if r.status_code == 200:
    d = r.json()
    log("top_spend_category", d.get("top_spend_category") is not None, d.get("top_spend_category"))
    log("weekend_heavy bool", isinstance(d.get("weekend_heavy"), bool), str(d.get("weekend_heavy")))
    log("predicted_monthly_spend", isinstance(d.get("predicted_monthly_spend"), dict))
    log("suggested_quest", len(d.get("suggested_quest","")) > 0, d.get("suggested_quest","")[:50])
else:
    print(f"  ERROR: {r.status_code} {r.text[:300]}")

# ── 9. Shop ──
section("9. Cosmetic Shop")
r = requests.get(f"{BASE}/shop/items")
log("GET /shop/items returns 200", r.status_code == 200)
if r.status_code == 200:
    items = r.json()
    log("3 items returned", len(items) == 3)

r = requests.post(f"{BASE}/shop/purchase", json={"item_id": "theme_retro"}, headers=headers())
log("POST /shop/purchase", r.status_code in [200,400], r.json().get("detail", r.json().get("message","")))

# ── 10. Affiliates ──
section("10. Affiliate CPA")
r = requests.get(f"{BASE}/affiliates/eligible", headers=headers())
log("GET /affiliates/eligible returns 200", r.status_code == 200)
if r.status_code == 200:
    d = r.json()
    log("eligible field present", "eligible" in d, f"eligible={d.get('eligible')}")

r = requests.post(f"{BASE}/affiliates/click", json={"offer_id": "offer_hdfc", "commission_tier": "tier_1"}, headers=headers())
log("POST /affiliates/click returns 200", r.status_code == 200)

# ── 11. Quests ──
section("11. Quest System")
r = requests.post(f"{BASE}/quests/seed")
log("POST /quests/seed returns 200", r.status_code == 200)

r = requests.get(f"{BASE}/quests/suggested", headers=headers())
log("GET /quests/suggested returns 200", r.status_code == 200)
if r.status_code == 200:
    log("Quests returned", len(r.json()) > 0, f"count={len(r.json())}")

r = requests.post(f"{BASE}/quests/q_streak_saver/accept", headers=headers())
log("POST /quests/accept", r.status_code in [200,400], r.json().get("message", r.json().get("detail","")))

r = requests.get(f"{BASE}/quests/my", headers=headers())
log("GET /quests/my returns 200", r.status_code == 200)

# ── 12. Bank Sync Pipeline ──
section("12. Bank Sync Pipeline")
r = requests.post(f"{BASE}/bank-sync/test/trigger", json={"user_id": USER_ID, "amount": 500, "description": "Salary Credit NEFT"})
log("POST /test/trigger returns 200", r.status_code == 200)
if r.status_code == 200:
    d = r.json()
    log("Classified as savings", d.get("classified_as_savings") == True)
    log("XP awarded = 500", d.get("xp_awarded") == 500, f"xp={d.get('xp_awarded')}")
    log("Notification sent", d.get("notification_sent") == True)

r = requests.post(f"{BASE}/bank-sync/test/trigger-upi", json={"user_id": USER_ID, "amount": 200})
log("POST /test/trigger-upi returns 200", r.status_code == 200)
if r.status_code == 200:
    d = r.json()
    log("UPI filtered out (no savings)", d.get("classified_as_savings") == False)
    log("UPI: xp=0", d.get("xp_awarded") == 0)

r = requests.post(f"{BASE}/bank-sync/webhook/aa", json={
    "consent_id": "test",
    "events": [
        {"user_id": USER_ID, "transaction_id": "w1", "amount": 3000, "type": "DEPOSIT", "description": "Salary NEFT"},
        {"user_id": USER_ID, "transaction_id": "w2", "amount": 500, "type": "WITHDRAWAL", "description": "Amazon"},
        {"user_id": USER_ID, "transaction_id": "w3", "amount": 100, "type": "DEPOSIT", "description": "UPI/CR/gpay send"},
    ]
})
log("POST /webhook/aa batch returns 200", r.status_code == 200)
if r.status_code == 200:
    batch = r.json()
    log("3 results returned", len(batch) == 3)
    log("Only salary got XP", batch[0]["xp_awarded"] == 3000 and batch[1]["xp_awarded"] == 0 and batch[2]["xp_awarded"] == 0)

# ── Summary ──
section("TEST SUMMARY")
passed = sum(1 for _, p in results if p)
total = len(results)
failed = total - passed
print(f"\n  Total : {total}")
print(f"  Passed: {passed}")
print(f"  Failed: {failed}")
if failed > 0:
    print("\n  Failed tests:")
    for name, p in results:
        if not p:
            print(f"    [FAIL] {name}")
print(f"\n  Score: {passed}/{total} ({100*passed//total if total else 0}%)\n")
sys.exit(0 if failed == 0 else 1)
