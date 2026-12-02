from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from routes import auth
from routes import ocr
from routes import pantry
from routes import recipes

app = FastAPI(title="Smart Pantry API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router)
app.include_router(pantry.router)
app.include_router(ocr.router)
app.include_router(recipes.router)


@app.get("/health")
def health():
    return {"status": "ok"}
