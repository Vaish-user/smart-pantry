from datetime import datetime

from fastapi import APIRouter
from database import db
from models import PantryItem

router = APIRouter()


def _item_payload(item: PantryItem) -> dict:
    if hasattr(item, "model_dump"):
        return item.model_dump()
    return item.dict()


@router.post("/add-item/{user_id}")
def add_item(user_id: str, item: PantryItem):
    data = _item_payload(item)
    db.collection("users").document(user_id).collection("pantry").add(data)
    return {"message": "Item added successfully"}


@router.get("/get-items/{user_id}")
def get_items(user_id: str):
    items = []
    docs = (
        db.collection("users")
        .document(user_id)
        .collection("pantry")
        .stream()
    )

    today = datetime.today()

    for doc in docs:
        item = doc.to_dict()
        try:
            expiry = datetime.strptime(item["expiry_date"], "%Y-%m-%d")
            days_left = (expiry - today).days

            if days_left < 0:
                item["status"] = "Expired"
            elif days_left == 0:
                item["status"] = "Expires Today"
            elif days_left <= 2:
                item["status"] = "Expiring Soon"
            else:
                item["status"] = "Safe"

        except Exception:
            item["status"] = "Unknown"

        item["id"] = doc.id
        items.append(item)

    return items


@router.put("/update-item/{user_id}/{item_id}")
def update_item(user_id: str, item_id: str, item: PantryItem):
    data = _item_payload(item)
    db.collection("users").document(user_id).collection("pantry").document(
        item_id
    ).set(data)
    return {"message": "Item updated successfully"}


@router.delete("/delete-item/{user_id}/{item_id}")
def delete_item(user_id: str, item_id: str):
    db.collection("users").document(user_id).collection("pantry").document(
        item_id
    ).delete()
    return {"message": "Item deleted successfully"}


@router.post("/scan-and-add/{user_id}")
def scan_and_add(user_id: str, item: PantryItem):
    data = _item_payload(item)
    db.collection("users").document(user_id).collection("pantry").add(data)
    return {
        "message": "Item scanned and added successfully",
        "data": data,
    }


@router.get("/items-by-category/{user_id}")
def get_by_category(user_id: str, category: str):
    items = []
    docs = (
        db.collection("users")
        .document(user_id)
        .collection("pantry")
        .where("category", "==", category)
        .stream()
    )

    for doc in docs:
        item = doc.to_dict()
        item["id"] = doc.id
        items.append(item)

    return items


@router.get("/search-items/{user_id}")
def search_items(user_id: str, name: str):
    results = []
    docs = (
        db.collection("users").document(user_id).collection("pantry").stream()
    )

    for doc in docs:
        item = doc.to_dict()
        if name.lower() in item["name"].lower():
            item["id"] = doc.id
            results.append(item)

    return results
