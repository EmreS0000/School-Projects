from sqlmodel import Session, select
from app.db.session import engine
from app.db.models import User
from app.services.security import get_password_hash
from pathlib import Path
import json


def seed_initial_data():
    with Session(engine) as session:
        # create initial users if not present
        existing = session.exec(select(User).where(User.username == "admin")).first()
        if not existing:
            admin_user = User(username="admin", email="admin@example.com", hashed_password=get_password_hash("adminpass"), role="ADMIN")
            session.add(admin_user)
        session.commit()

    # ensure gyms and exercises data files exist
    data_dir = Path(__file__).parent.parent / "data"
    gyms_file = data_dir / "gyms.json"
    if not gyms_file.exists():
        gyms = [
            {"id": 1, "name": "Local Gym A", "address": "123 Main St", "city": "Hometown", "lat": 0.0, "lng": 0.0, "tags": ["weights", "cardio"]},
            {"id": 2, "name": "Community Center", "address": "45 Center Rd", "city": "Hometown", "lat": 0.0, "lng": 0.0, "tags": ["pool", "classes"]}
        ]
        gyms_file.write_text(json.dumps(gyms, indent=2))

    exercises_file = data_dir / "exercises.json"
    if exercises_file.exists():
        try:
            exercises = json.loads(exercises_file.read_text())
        except Exception:
            exercises = []
        if len(exercises) < 6:
            extras = [
                {"id": 3, "name": "Plank", "muscle_group": "Core", "equipment": "Bodyweight", "difficulty": "Beginner", "gif": ""},
                {"id": 4, "name": "Lunge", "muscle_group": "Legs", "equipment": "Bodyweight", "difficulty": "Beginner", "gif": ""},
                {"id": 5, "name": "Bicycle Crunch", "muscle_group": "Core", "equipment": "Bodyweight", "difficulty": "Intermediate", "gif": ""}
            ]
            exercises.extend(extras)
            exercises_file.write_text(json.dumps(exercises, indent=2))
