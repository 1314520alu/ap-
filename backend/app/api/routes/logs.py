from uuid import uuid4

from fastapi import APIRouter, File, UploadFile, status

from app.models.session import LogSession


router = APIRouter(prefix="/logs", tags=["logs"])


@router.post("/upload", response_model=LogSession, status_code=status.HTTP_201_CREATED)
async def upload_log(file: UploadFile = File(...)) -> LogSession:
    return LogSession(
        session_id=str(uuid4()),
        file_name=file.filename or "unknown.bin",
        parse_status="queued",
        vehicle_type="Copter",
    )
