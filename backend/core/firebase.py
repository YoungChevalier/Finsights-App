from fastapi import HTTPException, status
from core.config import settings

# Conditionally import firebase-admin (not needed in mock mode)
try:
    import firebase_admin
    from firebase_admin import credentials, auth
    _firebase_available = True
except ImportError:
    _firebase_available = False

def verify_firebase_token(id_token: str) -> dict:
    if settings.MOCK_FIREBASE_AUTH:
        # Mock logic: simply treat the id_token as the user_id for testing purposes
        if not id_token:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid mock firebase token",
            )
        return {
            "uid": f"mock_user_{id_token[:5]}",
            "phone_number": "+1234567890"
        }
    else:
        if not _firebase_available:
            raise HTTPException(
                status_code=500,
                detail="firebase-admin is not installed. Set MOCK_FIREBASE_AUTH=true or install firebase-admin.",
            )
        try:
            decoded_token = auth.verify_id_token(id_token)
            return decoded_token
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail=f"Invalid authentication credentials: {str(e)}",
            )
