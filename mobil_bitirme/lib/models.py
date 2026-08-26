from typing import List, Optional
from sqlmodel import Field, Relationship, SQLModel


# This is the association object that links a session to an exercise
# and holds the specific details for that link (sets, reps).
class SessionExercise(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    sets: int
    reps: str

    session_id: int = Field(foreign_key="workoutsession.id")
    session: "WorkoutSession" = Relationship(back_populates="session_exercises")

    exercise_id: int = Field(foreign_key="exercise.id")
    exercise: "Exercise" = Relationship(back_populates="session_links")


class User(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    email: str = Field(unique=True, index=True)
    hashed_password: str
    is_active: bool = True
    role: str = "user"  # "user", "admin", "ai_trainer", "ai_dietitian"

    # A user can own multiple workout programs
    workout_programs: List["WorkoutProgram"] = Relationship(back_populates="owner")
    # A user can create custom exercises
    custom_exercises: List["Exercise"] = Relationship(back_populates="owner")


class Exercise(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    name: str = Field(index=True)
    muscle_group: str
    equipment: str
    difficulty: str
    gif_url: Optional[str] = None
    is_custom: bool = False

    # A custom exercise is owned by one user
    owner_id: Optional[int] = Field(default=None, foreign_key="user.id")
    owner: Optional["User"] = Relationship(back_populates="custom_exercises")

    # An exercise can be part of many workout sessions (via the link model)
    session_links: List[SessionExercise] = Relationship(back_populates="exercise")


class WorkoutSession(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    day: str  # e.g., "Day 1", "Monday"
    focus: str  # e.g., "Upper Body", "Push"

    # A session belongs to one program
    program_id: int = Field(foreign_key="workoutprogram.id")
    program: "WorkoutProgram" = Relationship(back_populates="sessions")

    # A session has a list of exercises with sets/reps details
    session_exercises: List[SessionExercise] = Relationship(back_populates="session")


class WorkoutProgram(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    name: str
    duration_weeks: int
    sessions_per_week: int

    # A program is owned by one user
    owner_id: int = Field(foreign_key="user.id")
    owner: "User" = Relationship(back_populates="workout_programs")

    # A program is composed of multiple sessions
    sessions: List[WorkoutSession] = Relationship(back_populates="program")