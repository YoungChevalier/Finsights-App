from fastapi import APIRouter, Depends, HTTPException
from api.auth_routes import get_current_user
from models.monetization_schemas import AffiliateEligibilityResponse, AffiliateOffer, ClickEventRequest
from models.domain import AffiliateConversionDBModel
from db.mongodb import get_database

router = APIRouter()

# Mock Offers from Partner Banks
MOCK_OFFERS = [
    AffiliateOffer(
        offer_id="offer_hdfc_savings",
        name="HDFC High-Yield Savings",
        description="Earn up to 7% p.a. with zero balance requirements.",
        interest_rate="7.0%",
        cta_url="https://partner.hdfcbank.com/signup?ref=finsights",
        commission_tier="tier_1_cpa"
    ),
    AffiliateOffer(
        offer_id="offer_zerodha_sip",
        name="Zerodha Coin SIP",
        description="Start investing in direct mutual funds for free.",
        interest_rate="Market Linked",
        cta_url="https://zerodha.com/coin?ref=finsights",
        commission_tier="tier_2_cpa"
    )
]

@router.get("/eligible", response_model=AffiliateEligibilityResponse)
async def get_eligible_offers(current_user: str = Depends(get_current_user)):
    """
    Checks user eligibility for affiliate offers (Level 5+ or Saved ₹5000+).
    """
    db = get_database()
    user_doc = await db.users.find_one({"user_id": current_user})
    
    if not user_doc:
        raise HTTPException(status_code=404, detail="User not found")
        
    level = user_doc.get("level", 1)
    weekly_savings = user_doc.get("weekly_savings", 0.0)
    
    is_eligible = level >= 5 or weekly_savings >= 5000.0
    
    if is_eligible:
        return AffiliateEligibilityResponse(eligible=True, offers=MOCK_OFFERS)
    
    return AffiliateEligibilityResponse(eligible=False, offers=[])

@router.post("/click")
async def track_offer_click(request: ClickEventRequest, current_user: str = Depends(get_current_user)):
    """
    Logs an affiliate click/conversion event for accounting.
    """
    db = get_database()
    
    conversion = AffiliateConversionDBModel(
        user_id=current_user,
        offer_id=request.offer_id,
        commission_tier=request.commission_tier
    )
    
    await db.affiliate_conversions.insert_one(conversion.model_dump())
    return {"status": "SUCCESS", "message": "Conversion tracked"}
