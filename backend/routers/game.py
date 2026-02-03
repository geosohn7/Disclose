from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from services.logic import logic_service

router = APIRouter(prefix="/game", tags=["game"])

class CorrectionRequest(BaseModel):
    episode_id: str
    page_id: str
    selected_text: str
    correction_text: str

class CorrectionResponse(BaseModel):
    valid: bool
    message: str
    unlock_data: dict = {}

@router.get("/episode/{episode_id}")
async def get_episode_data(episode_id: str):
    # In a real app, fetch specific episode. For now, return static loaded data.
    info = logic_service.get_episode_info()
    if info["episode_id"] != episode_id:
         raise HTTPException(status_code=404, detail="Episode not found")
    return info

@router.post("/check_correction", response_model=CorrectionResponse)
async def check_correction(request: CorrectionRequest):
    """
    Validates the player's text correction.
    """
    result = logic_service.verify_correction(
        request.page_id,
        request.selected_text,
        request.correction_text
    )
    
    response = CorrectionResponse(
        valid=result["valid"],
        message=result["message"]
    )
    
    if result.get("valid"):
        response.unlock_data = {"clue_id": result.get("clue_id")}
        
    return response
