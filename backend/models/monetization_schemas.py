from pydantic import BaseModel
from typing import List

class AffiliateOffer(BaseModel):
    offer_id: str
    name: str
    description: str
    interest_rate: str
    cta_url: str
    commission_tier: str

class AffiliateEligibilityResponse(BaseModel):
    eligible: bool
    offers: List[AffiliateOffer]

class ClickEventRequest(BaseModel):
    offer_id: str
    commission_tier: str

class ShopItem(BaseModel):
    item_id: str
    name: str
    description: str
    coin_price: int
    real_money_price: float

class PurchaseRequest(BaseModel):
    item_id: str

class PurchaseResponse(BaseModel):
    status: str
    message: str
    remaining_coins: int
    unlocked_themes: List[str]
