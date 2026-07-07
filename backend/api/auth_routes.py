from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from core.firebase import verify_firebase_token
from core.security import create_access_token
from models.schemas import LoginRequest, Token

router = APIRouter()
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="api/v1/auth/login") # Just for swagger UI mostly

def get_current_user(token: str = Depends(oauth2_scheme)) -> str:
    from core.security import verify_token
    payload = verify_token(token)
    if not payload or "sub" not in payload:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Could not validate credentials",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return payload["sub"]

@router.post("/login", response_model=Token)
async def login(request: LoginRequest):
    """
    Accepts a Firebase ID token (e.g. from phone auth)
    Verifies it, and returns a signed session JWT for this backend.
    """
    user_info = verify_firebase_token(request.firebase_id_token)
    user_id = user_info.get("uid")
    
    if not user_id:
        raise HTTPException(status_code=400, detail="Invalid token payload")

    access_token = create_access_token(subject=user_id)
    return {"access_token": access_token, "token_type": "bearer"}
