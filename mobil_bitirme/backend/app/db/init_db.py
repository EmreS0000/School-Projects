from sqlmodel import SQLModel
from app.db.session import engine
from pathlib import Path
import json


def create_db_and_tables():
    SQLModel.metadata.create_all(engine)
    data_dir = Path(__file__).parent.parent / "data"
    data_dir.mkdir(exist_ok=True)
    exercises_file = data_dir / "exercises.json"
    if not exercises_file.exists():
        exercises = [
            {"id": 1, "name": "Push Up", "muscle_group": "Chest", "equipment": "Bodyweight", "difficulty": "Beginner", "gif": ""},
            {"id": 2, "name": "Squat", "muscle_group": "Legs", "equipment": "Bodyweight", "difficulty": "Beginner", "gif": ""},
        ]
        exercises_file.write_text(json.dumps(exercises, indent=2))
