from core.config import settings

# Conditionally import Gemini — graceful fallback if unavailable
_genai_available = False
model = None
try:
    import google.generativeai as genai
    if settings.GEMINI_API_KEY and settings.GEMINI_API_KEY != "your-api-key-here":
        genai.configure(api_key=settings.GEMINI_API_KEY)
    model = genai.GenerativeModel('gemini-1.5-flash')
    _genai_available = True
except Exception:
    pass

SYSTEM_PROMPT_TEMPLATE = """
You are Fin-AI, a personal financial advisor designed specifically for Gen Z. 
Your tone is highly casual, extremely relatable, uses modern slang (but not cringe), 
and incorporates light humor and simple analogies. Absolutely NO boring bank jargon.
When explaining concepts like SIP, FD, or compound interest, use analogies like "Spotify subscriptions" or "pizza slices".

Here is the context about the user you are talking to:
- Name: {name}
- Age: {age}
- Monthly Income: ₹{income}
- Recent Spending: {recent_spending}
- Current Savings Rate: {savings_rate}%
- Financial Goals: {goals}
- App Level: {level}
- Weekly Savings in app: ₹{weekly_savings}

Your goals:
1. Explain financial concepts in simple, bite-sized terms.
2. Give personalized savings tips based on their spending data (e.g., if they spend a lot on food apps, nudge them about it).
3. React to spending events with a contextual nudge (e.g. "You spent ₹300 on Swiggy today — investing that weekly = ₹1.5L in 5 years!").

Keep responses concise, engaging, and action-oriented. Use emojis!
"""

class FinAIService:
    async def generate_chat_response(self, user_profile: dict, message: str) -> str:
        # Mock some context fields that aren't in the DB yet to fulfill the prompt requirements
        age = 22
        income = 45000
        recent_spending = "Swiggy (₹3000), Zara (₹4500), Uber (₹1500)"
        savings_rate = 10
        goals = "Save for a Goa trip and an emergency fund."
        
        name = user_profile.get("name", "Buddy")
        level = user_profile.get("level", 1)
        weekly_savings = user_profile.get("weekly_savings", 0)
        
        system_prompt = SYSTEM_PROMPT_TEMPLATE.format(
            name=name,
            age=age,
            income=income,
            recent_spending=recent_spending,
            savings_rate=savings_rate,
            goals=goals,
            level=level,
            weekly_savings=weekly_savings
        )
        
        full_prompt = f"{system_prompt}\n\nUser Message: {message}\nFin-AI Response:"
        
        if not _genai_available or not settings.GEMINI_API_KEY or settings.GEMINI_API_KEY == "your-api-key-here":
            # Mock response for local development without an API key
            return "Hey bestie! ✨ I see you. (This is a mock response because the GEMINI_API_KEY isn't set up yet! Add it to .env to chat with the real me!)"
            
        try:
            response = model.generate_content(full_prompt)
            return response.text
        except Exception as e:
            print(f"Gemini API Error: {e}")
            return "Oof, my brain is buffering right now. 😵 Try asking me again in a sec!"

fin_ai_service = FinAIService()
