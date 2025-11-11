"""
API handlers for AI endpoints.
"""
import os
import uuid
from typing import Optional
from fastapi import APIRouter, HTTPException, Request, Depends
from pydantic import BaseModel, Field

from .gemini_client import GeminiClient, GeminiError, GeminiTimeoutError

router = APIRouter(tags=["ai"])

# Request/Response models
class AIRequest(BaseModel):
    prompt: str = Field(..., min_length=1, max_length=10000, description="User prompt")
    max_tokens: Optional[int] = Field(800, ge=1, le=4096, description="Maximum tokens in response")

class UsageInfo(BaseModel):
    prompt_tokens: Optional[int] = None
    completion_tokens: Optional[int] = None

class AIResponse(BaseModel):
    id: str = Field(..., description="Unique response ID")
    reply: str = Field(..., description="AI generated reply")
    model: str = Field(..., description="Model identifier")
    usage: UsageInfo = Field(default_factory=UsageInfo, description="Token usage information")

# Gemini client instance
gemini_client: Optional[GeminiClient] = None

def get_gemini_client() -> GeminiClient:
    """Dependency to get or create Gemini client."""
    global gemini_client
    if gemini_client is None:
        api_key = os.getenv("GEMINI_API_KEY")
        if not api_key:
            raise HTTPException(
                status_code=500,
                detail="GEMINI_API_KEY not configured"
            )
        gemini_client = GeminiClient(api_key=api_key)
    return gemini_client

@router.post("/ai/reply", response_model=AIResponse)
async def ai_reply(
    request: Request,
    ai_request: AIRequest,
    client: GeminiClient = Depends(get_gemini_client)
):
    """
    Medical Symptom Analyzer - Process symptoms and recommend doctor specialists.
    
    - **prompt**: User's symptoms description (required)
    - **max_tokens**: Maximum tokens for response (optional, default: 512)
    
    Returns recommended doctor specialist and explanation.
    """
    # System prompt for medical symptom analysis
    MEDICAL_SYSTEM_PROMPT = """You are a medical assistant AI that recommends doctor specialists based on symptoms.

Format your response as:
🩺 Recommended Specialist: [Specialist Name]

Why: [Brief explanation based on symptoms]

Key Reasons:
- [Reason 1]
- [Reason 2]

Note: This is not medical diagnosis. Seek emergency care for severe symptoms (chest pain, breathing difficulty, severe bleeding). For persistent symptoms, consult a doctor soon."""

    try:
        # Generate unique response ID
        response_id = str(uuid.uuid4())
        
        # Call Gemini API with medical system prompt
        result = await client.generate_response(
            prompt=ai_request.prompt,
            max_tokens=ai_request.max_tokens,
            system_prompt=MEDICAL_SYSTEM_PROMPT
        )
        
        return AIResponse(
            id=response_id,
            reply=result["reply"],
            model=result["model"],
            usage=UsageInfo(
                prompt_tokens=result.get("prompt_tokens"),
                completion_tokens=result.get("completion_tokens")
            )
        )
        
    except GeminiTimeoutError as e:
        raise HTTPException(
            status_code=504,
            detail="Request to Gemini AI timed out"
        )
    except GeminiError as e:
        # Map Gemini errors to appropriate HTTP codes
        status_code = 502  # Bad Gateway for upstream errors
        if hasattr(e, 'status_code'):
            if e.status_code == 401:
                status_code = 500  # Don't expose auth issues to client
            elif e.status_code == 429:
                status_code = 503  # Service unavailable
            else:
                status_code = 502
        
        raise HTTPException(
            status_code=status_code,
            detail=f"Gemini API error: {str(e)}"
        )
    except Exception as e:
        # Log error without exposing internals
        print(f"Unexpected error in ai_reply: {type(e).__name__}")
        raise HTTPException(
            status_code=500,
            detail="Internal server error"
        )
