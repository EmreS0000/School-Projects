from typing import Any, Dict, Optional, Union

from sqlmodel import Session, select

from app.core.security import get_password_hash
from app.db.models import User
from app.schemas.auth import RegisterModel  # Use RegisterModel for creation
from app.schemas.user import UserUpdate  # Keep UserUpdate for updates
from .base import CRUDBase


class CRUDUser(CRUDBase[User, RegisterModel, UserUpdate]):
    def get_by_email(self, db: Session, *, email: str) -> Optional[User]:
        """
        Get a user by their email address.
        """
        statement = select(User).where(User.email == email)
        return db.exec(statement).first()

    def get_by_username(self, db: Session, *, username: str) -> Optional[User]:
        """
        Get a user by their username.
        """
        statement = select(User).where(User.username == username)
        return db.exec(statement).first()

    def create(self, db: Session, *, obj_in: RegisterModel) -> User:
        """
        Create a new user, hashing the password before saving.
        """
        db_obj = User(
            username=obj_in.username,
            email=obj_in.email,
            hashed_password=get_password_hash(obj_in.password),
            role=obj_in.role,
            is_active=True,
        )
        db.add(db_obj)
        db.commit()
        db.refresh(db_obj)
        return db_obj

    def update(self, db: Session, *, db_obj: User, obj_in: Union[UserUpdate, Dict[str, Any]]) -> User:
        """
        Update a user, handling password updates correctly.
        """
        update_data = obj_in if isinstance(obj_in, dict) else obj_in.model_dump(exclude_unset=True)
        if "password" in update_data and update_data["password"]:
            update_data["hashed_password"] = get_password_hash(update_data["password"])
            del update_data["password"]
        return super().update(db, db_obj=db_obj, obj_in=update_data)


user = CRUDUser(User)