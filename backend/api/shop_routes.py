from fastapi import APIRouter, Depends, HTTPException
from typing import List
from api.auth_routes import get_current_user
from models.monetization_schemas import ShopItem, PurchaseRequest, PurchaseResponse
from db.mongodb import get_database

router = APIRouter()

SHOP_ITEMS = [
    ShopItem(
        item_id="theme_cyberpunk",
        name="Cyberpunk City",
        description="Neon lights and flying cars. Transform your city!",
        coin_price=500,
        real_money_price=49.0
    ),
    ShopItem(
        item_id="theme_retro",
        name="Retro 80s",
        description="Synthwave vibes and pixel art goodness.",
        coin_price=300,
        real_money_price=29.0
    ),
    ShopItem(
        item_id="theme_forest",
        name="Enchanted Forest",
        description="Nature takes back the city. Very zen.",
        coin_price=800,
        real_money_price=99.0
    )
]

@router.get("/items", response_model=List[ShopItem])
async def get_shop_items():
    """
    Returns available cosmetic shop items.
    """
    return SHOP_ITEMS

@router.post("/purchase", response_model=PurchaseResponse)
async def purchase_item(request: PurchaseRequest, current_user: str = Depends(get_current_user)):
    """
    Purchases a cosmetic item using in-app coins.
    Deducts coins and unlocks the theme.
    """
    db = get_database()
    user_doc = await db.users.find_one({"user_id": current_user})
    
    if not user_doc:
        raise HTTPException(status_code=404, detail="User not found")
        
    # Find item
    item = next((i for i in SHOP_ITEMS if i.item_id == request.item_id), None)
    if not item:
        raise HTTPException(status_code=404, detail="Item not found")
        
    current_coins = user_doc.get("coin_balance", 0)
    unlocked_themes = user_doc.get("unlocked_themes", ["Default"])
    
    if item.item_id in unlocked_themes:
        raise HTTPException(status_code=400, detail="Theme already unlocked")
        
    if current_coins < item.coin_price:
        raise HTTPException(status_code=400, detail="Not enough coins")
        
    # Deduct coins and unlock
    new_balance = current_coins - item.coin_price
    unlocked_themes.append(item.item_id)
    
    await db.users.update_one(
        {"user_id": current_user},
        {
            "$set": {
                "coin_balance": new_balance,
                "unlocked_themes": unlocked_themes
            }
        }
    )
    
    return PurchaseResponse(
        status="SUCCESS",
        message=f"Unlocked {item.name}!",
        remaining_coins=new_balance,
        unlocked_themes=unlocked_themes
    )
