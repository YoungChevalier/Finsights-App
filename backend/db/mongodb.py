from core.config import settings

class MongoDB:
    client = None

db = MongoDB()

async def connect_to_mongo():
    if settings.USE_MOCK_DB:
        from mongomock_motor import AsyncMongoMockClient
        print("Using in-memory mock MongoDB (mongomock-motor)...")
        db.client = AsyncMongoMockClient()
        print("Mock MongoDB ready.")
    else:
        from motor.motor_asyncio import AsyncIOMotorClient
        print(f"Connecting to MongoDB at {settings.MONGODB_URL}...")
        db.client = AsyncIOMotorClient(settings.MONGODB_URL)
        print("Connected to MongoDB.")

async def close_mongo_connection():
    if db.client:
        print("Closing MongoDB connection...")
        if not settings.USE_MOCK_DB:
            db.client.close()
        print("MongoDB connection closed.")

def get_database():
    return db.client[settings.DATABASE_NAME]
