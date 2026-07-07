from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from core.config import settings
from db.mongodb import connect_to_mongo, close_mongo_connection
from api.auth_routes import router as auth_router
from api.aa_routes import router as aa_router
from api.user_routes import router as user_router
from api.savings_routes import router as savings_router
from api.leaderboard_routes import router as leaderboard_router
from api.streak_routes import router as streak_router
from api.chat_routes import router as chat_router
from api.analytics_routes import router as analytics_router
from api.shop_routes import router as shop_router
from api.quest_routes import router as quest_router
from api.affiliate_routes import router as affiliate_router
from api.webhook_routes import router as webhook_router
from services.quest_engine import evaluate_active_quests
from apscheduler.schedulers.asyncio import AsyncIOScheduler

app = FastAPI(
    title=settings.PROJECT_NAME,
    description="Backend API for FinSights with Auth and Account Aggregator integration",
    version="1.0.0",
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], # In production, this should be restricted
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

scheduler = AsyncIOScheduler()

@app.on_event("startup")
async def startup_db_client():
    await connect_to_mongo()
    # Start the quest evaluation job to run every 1 minute for local testing
    scheduler.add_job(evaluate_active_quests, 'interval', minutes=1)
    scheduler.start()

@app.on_event("shutdown")
async def shutdown_db_client():
    await close_mongo_connection()
    scheduler.shutdown()

# Include Routers
app.include_router(auth_router, prefix=f"{settings.API_V1_STR}/auth", tags=["auth"])
app.include_router(aa_router, prefix=f"{settings.API_V1_STR}/aa", tags=["account_aggregator"])
app.include_router(user_router, prefix=f"{settings.API_V1_STR}/users", tags=["users"])
app.include_router(savings_router, prefix=f"{settings.API_V1_STR}/savings", tags=["savings"])
app.include_router(leaderboard_router, prefix=f"{settings.API_V1_STR}/leaderboard", tags=["leaderboard"])
app.include_router(streak_router, prefix=f"{settings.API_V1_STR}/streak", tags=["streak"])
app.include_router(chat_router, prefix=f"{settings.API_V1_STR}/chat", tags=["chat"])
app.include_router(analytics_router, prefix=f"{settings.API_V1_STR}/analytics", tags=["analytics"])
app.include_router(affiliate_router, prefix=f"{settings.API_V1_STR}/affiliates", tags=["affiliates"])
app.include_router(shop_router, prefix=f"{settings.API_V1_STR}/shop", tags=["shop"])
app.include_router(quest_router, prefix=f"{settings.API_V1_STR}/quests", tags=["quests"])
app.include_router(webhook_router, prefix=f"{settings.API_V1_STR}/bank-sync", tags=["bank_sync"])

@app.get("/")
async def root():
    return {"message": "Welcome to the FinSights API"}
