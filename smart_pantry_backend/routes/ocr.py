import pytesseract
import cv2
import numpy as np
import re
from datetime import datetime
from fastapi import APIRouter, UploadFile, File

router = APIRouter()

# Set Tesseract path (IMPORTANT)
pytesseract.pytesseract.tesseract_cmd = r"C:\Program Files\Tesseract-OCR\tesseract.exe"


@router.post("/scan-expiry")
async def scan_expiry(file: UploadFile = File(...)):

    try:
        # Read image
        image_bytes = await file.read()
        np_arr = np.frombuffer(image_bytes, np.uint8)
        img = cv2.imdecode(np_arr, cv2.IMREAD_COLOR)

        if img is None:
            return {"error": "Image not loaded properly"}

        # 🔥 Crop TOP area (expiry usually here)
        h, w, _ = img.shape
        cropped = img[0:int(h * 0.3), 0:w]

        # Convert to grayscale
        gray = cv2.cvtColor(cropped, cv2.COLOR_BGR2GRAY)

        # Resize (improves OCR accuracy)
        gray = cv2.resize(gray, None, fx=2, fy=2, interpolation=cv2.INTER_CUBIC)

        # Threshold
        thresh = cv2.threshold(gray, 150, 255, cv2.THRESH_BINARY)[1]

        # OCR config
        config = "--oem 3 --psm 6"

        text = pytesseract.image_to_string(thresh, config=config)

        print("\n========== OCR RESULT ==========")
        print(text)
        print("================================\n")

        # 🔥 Clean OCR mistakes
        text = text.upper()
        text = text.replace("OF", "02")
        text = text.replace("O", "0")
        text = text.replace("I", "1")

        # 🔥 Extract date like "APR 02 20"
        match = re.search(r"[A-Z]{3}\s\d{2}\s\d{2}", text)

        expiry_date = "Not found"

        if match:
            expiry_date = match.group()

            # Convert to standard format YYYY-MM-DD
            try:
                formatted = datetime.strptime(expiry_date, "%b %d %y")
                expiry_date = formatted.strftime("%Y-%m-%d")
            except Exception:
                try:
                    formatted = datetime.strptime(expiry_date, "%b %d %Y")
                    expiry_date = formatted.strftime("%Y-%m-%d")
                except Exception:
                    pass

        return {
            "detected_text": text,
            "expiry_date": expiry_date
        }

    except Exception as e:
        return {"error": str(e)}