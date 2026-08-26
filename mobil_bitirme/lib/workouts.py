from fastapi import APIRouter, Depends, HTTPException
from pydantic import ValidationError

from app.core.dependencies import get_current_active_user
from app.schemas.user import User
from app.schemas.workout import WorkoutPlanRequest, WorkoutPlanResponse
from app.services.ai_orchestrator import AIManager

router = APIRouter()


@router.post("/generate-plan", response_model=WorkoutPlanResponse, tags=["Workouts"])
async def generate_workout_plan(
    request: WorkoutPlanRequest,
    current_user: User = Depends(get_current_active_user),
):
    """
    Generates a personalized workout plan using the AI Trainer.

    This endpoint takes the user's goals, experience, and available equipment
    and uses the local LLM to create a structured, multi-day workout plan.
    """
    ai_manager = AIManager()
    try:
        # The AIManager expects a dict, so we convert the Pydantic model
        plan_data = await ai_manager.generate_structured_output(
            user_id=current_user.id,
            user_request=request.model_dump(),
            persona="ai_trainer"
        )

        # Validate the AI's JSON output against our response model.
        # This is a critical step to ensure the AI is behaving as expected.
        validated_plan = WorkoutPlanResponse(**plan_data)

        # TODO: Persist the generated plan to the database for the user.

        return validated_plan

    except RuntimeError as e:
        # This catches errors from the AIManager (connection, parsing, etc.)
        raise HTTPException(
            status_code=502, detail=f"The AI service failed to generate a valid plan: {e}"
        )
    except ValidationError as e:
        # This catches Pydantic errors if the AI's output doesn't match the schema
        raise HTTPException(
            status_code=502, detail=f"The AI service returned a malformed plan: {e}"
        )