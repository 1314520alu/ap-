from fastapi import FastAPI

from app.api.routes.health import router as health_router
from app.api.routes.logs import router as logs_router


app = FastAPI(title="AP Copter Analyzer")
app.include_router(health_router, prefix="/api")
app.include_router(logs_router, prefix="/api")
