from datetime import datetime
from db.mongodb import get_database

async def evaluate_active_quests():
    """
    Background job that evaluates all ACTIVE user quests.
    If a condition is met, it marks it COMPLETED, awards XP/coins,
    and sends a mock FCM notification.
    """
    print(f"[{datetime.utcnow()}] Running Quest Evaluation Job...")
    db = get_database()
    
    # In a real scenario, this would involve complex aggregations to check
    # transactions and streaks. For this MVP, we simulate progress updates.
    
    active_quests = db.user_quests.find({"status": "ACTIVE"})
    
    async for uq in active_quests:
        user_id = uq["user_id"]
        template_id = uq["template_id"]
        
        # Simulate logic: bump progress by 0.5 each run
        new_progress = uq.get("progress", 0.0) + 0.5
        
        if new_progress >= 1.0:
            # Quest Completed!
            print(f">>> User {user_id} COMPLETED quest {template_id}!")
            
            # 1. Update Quest Status
            await db.user_quests.update_one(
                {"_id": uq["_id"]},
                {"$set": {"status": "COMPLETED", "progress": 1.0}}
            )
            
            # 2. Fetch Reward
            template = await db.quest_templates.find_one({"template_id": template_id})
            if template:
                reward_xp = template["reward"].get("xp", 0)
                reward_coins = template["reward"].get("coins", 0)
                
                # 3. Update User Balance
                await db.users.update_one(
                    {"user_id": user_id},
                    {"$inc": {"xp": reward_xp, "coin_balance": reward_coins}}
                )
                
                # 4. Mock FCM Notification
                print(f"[FCM Mock] Sent to {user_id}: You completed {template['name']}! Earned {reward_xp} XP.")
        else:
            # Update progress
            await db.user_quests.update_one(
                {"_id": uq["_id"]},
                {"$set": {"progress": new_progress}}
            )
            
    print("Quest Evaluation Job Finished.")
