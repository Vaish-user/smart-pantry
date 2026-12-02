import hashlib
import uuid

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field

router = APIRouter(prefix="/auth", tags=["auth"])

# In-memory store for demo / local dev (resets on server restart)
_users_by_email: dict[str, dict] = {}


class AuthBody(BaseModel):
    email: str = Field(min_length=3, max_length=320)
    password: str = Field(min_length=1, max_length=256)


def _hash_password(password: str) -> str:
    return hashlib.sha256(password.encode("utf-8")).hexdigest()


@router.post("/register")
def register(body: AuthBody):
    key = body.email.lower()
    if key in _users_by_email:
        raise HTTPException(status_code=400, detail="Email already registered")
    user_id = str(uuid.uuid4())
    _users_by_email[key] = {
        "id": user_id,
        "password_hash": _hash_password(body.password),
        "email": body.email,
    }
    return {"user_id": user_id, "email": body.email}


@router.post("/login")
def login(body: AuthBody):
    key = body.email.lower()
    row = _users_by_email.get(key)
    if not row or row["password_hash"] != _hash_password(body.password):
        raise HTTPException(status_code=401, detail="Invalid email or password")
    return {"user_id": row["id"], "email": row["email"]}
