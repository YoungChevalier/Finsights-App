class GamificationRules:
    # Level thresholds: Level 1 (0-499), Level 2 (500-1499), Level 3 (1500-2999), Level 4 (3000-4999), Level 5 (5000+)
    LEVEL_THRESHOLDS = [
        (0, 1),
        (500, 2),
        (1500, 3),
        (3000, 4),
        (5000, 5)
    ]
    
    # 1 INR saved = 1 XP
    XP_PER_RUPEE = 1.0
    
    # Streak bonuses
    STREAK_BONUS_7_DAYS = 100
    STREAK_BONUS_30_DAYS = 500

    @classmethod
    def calculate_level(cls, total_xp: int) -> int:
        """Determines the user's level based on their total XP."""
        current_level = 1
        for threshold, level in cls.LEVEL_THRESHOLDS:
            if total_xp >= threshold:
                current_level = level
            else:
                break
        return current_level

    @classmethod
    def calculate_streak_bonus(cls, streak_count: int) -> int:
        """Returns bonus XP if a streak milestone is reached."""
        if streak_count == 7:
            return cls.STREAK_BONUS_7_DAYS
        elif streak_count == 30:
            return cls.STREAK_BONUS_30_DAYS
        return 0

    @classmethod
    def calculate_savings_xp(cls, amount: float) -> int:
        """Calculates XP gained for a deposit amount."""
        return int(amount * cls.XP_PER_RUPEE)
