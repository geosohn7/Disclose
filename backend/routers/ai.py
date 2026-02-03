from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from services.llm import llm_service
from services.logic import logic_service

router = APIRouter(prefix="/ai", tags=["ai"])

class InterrogationRequest(BaseModel):
    suspect_id: str
    message: str

class InterrogationResponse(BaseModel):
    response: str
    suspect_id: str

@router.post("/interrogate", response_model=InterrogationResponse)
async def interrogate_suspect(request: InterrogationRequest):
    # Fetch suspect data
    episode_info = logic_service.get_episode_info()
    suspects = episode_info.get("suspects", {})
    
    suspect_data = suspects.get(request.suspect_id)
    if not suspect_data:
        raise HTTPException(status_code=404, detail="Suspect not found")

    # Prepare report context
    pages = episode_info.get("pages", [])
    report_text = "\n".join([f"Page {p['page_id']}: {p['content']}" for p in pages])

    # Call LLM
    answer = await llm_service.interrogate(
        request.suspect_id, 
        request.message, 
        context={
            "suspect_data": suspect_data,
            "report_text": report_text
        }
    )
    
    return InterrogationResponse(
        suspect_id=request.suspect_id,
        response=answer
    )
