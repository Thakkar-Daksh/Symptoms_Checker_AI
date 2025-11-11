"""
FastAPI main application entry point for Vercel deployment.
"""
import os
from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from dotenv import load_dotenv

from .handlers import router

# Load environment variables
load_dotenv()

# FastAPI app
app = FastAPI(
    title="Medical Symptom Analyzer API",
    description="FastAPI backend for medical symptom analysis using Gemini AI",
    version="1.0.0"
)

# CORS middleware for Flutter web
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "https://flutter-project-daksh.vercel.app",  # Production Flutter app
        "http://localhost:*",  # Local development (any port)
        "http://127.0.0.1:*",  # Local development
        "*"  # Fallback for other origins (remove in strict production)
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include API routes
app.include_router(router, prefix="/api/v1")

@app.get("/")
async def root():
    """Health check endpoint."""
    return {
        "status": "healthy",
        "service": "Gemini AI Backend",
        "version": "1.0.0"
    }

@app.get("/health")
async def health_check():
    """Detailed health check."""
    gemini_api_key = os.getenv("GEMINI_API_KEY")
    return {
        "status": "ok",
        "gemini_configured": bool(gemini_api_key),
        "rate_limit": os.getenv("RATE_LIMIT_PER_MIN", "60")
    }

# Vercel serverless handler
handler = app
