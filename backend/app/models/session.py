from pydantic import BaseModel


class LogSession(BaseModel):
    session_id: str
    file_name: str
    parse_status: str
    vehicle_type: str
