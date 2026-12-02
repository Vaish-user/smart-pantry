from pydantic import BaseModel

class PantryItem(BaseModel):
    name: str
    quantity: int
    expiry_date: str
    category: str