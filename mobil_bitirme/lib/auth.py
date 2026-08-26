from fastapi import APIRouter, HTTPException, status, Depends
from sqlmodel import Session
from app.schemas.auth import RegisterModel, Token, LoginModel, UserOut
from app.db.session import get_session
from app.db.models import User
from app.services.security import verify_password, create_access_token
# Import the CRUD service for users
from app.services.crud.crud_user import user as crud_user

router = APIRouter()

@router.post("/register", response_model=UserOut)
def register(payload: RegisterModel, db: Session = Depends(get_session)):
    # Check if a user with the same username or email already exists
    existing_user_by_username = crud_user.get_by_username(db, username=payload.username)
    if existing_user_by_username:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Username already registered")
    
    existing_user_by_email = crud_user.get_by_email(db, email=payload.email)
    if existing_user_by_email:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Email already registered")

    # Create the new user using the CRUD service
    user = crud_user.create(db, obj_in=payload)
    return user

@router.post("/login", response_model=Token)
def login(payload: LoginModel, db: Session = Depends(get_session)):
    user = crud_user.get_by_username(db, username=payload.username)
    if not user or not verify_password(payload.password, user.hashed_password):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid credentials")
    
    access_token = create_access_token({"sub": str(user.id), "role": user.role})
    return {"access_token": access_token, "token_type": "bearer"}
