from pydantic import BaseModel
from typing import Optional

# Shared properties
class ExerciseBase(BaseModel):
    name: str
    muscle_group: str
    equipment: str
    difficulty: str
    gif_url: Optional[str] = None

# Properties to receive on item creation
class ExerciseCreate(ExerciseBase):
    is_custom: bool = True

# Properties to receive on item update
class ExerciseUpdate(BaseModel):
    name: Optional[str] = None
    muscle_group: Optional[str] = None
    equipment: Optional[str] = None
    difficulty: Optional[str] = None
    gif_url: Optional[str] = None

# Properties to return to client
class Exercise(ExerciseBase):
    id: int
    is_custom: bool
    owner_id: Optional[int] = None

    class Config:
        orm_mode = True