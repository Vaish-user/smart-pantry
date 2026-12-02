# Smart Pantry

A mobile app that helps you track pantry items, catch expiry dates before food goes to waste, and get recipe ideas from what you have.

## Features
- Sign up, log in and reset your password with Firebase Authentication
- Add, edit, search and categorize pantry items stored in Cloud Firestore
- Scan product labels with Google ML Kit text recognition
- Expiry-date scanning on the backend (OpenCV and Tesseract)
- Expiry reminders with local notifications
- Wishlist and cart screens
- Recipe suggestions based on pantry items [update once the recipe API is pushed]

## Tech Stack
| Layer | Technology |
|---|---|
| Mobile app | Flutter, Dart |
| Authentication and database | Firebase Auth, Cloud Firestore, Firebase Storage |
| OCR (on device) | Google ML Kit Text Recognition |
| Backend API | FastAPI (Python), Firebase Admin SDK |
| OCR (backend) | OpenCV, Tesseract |

## Project Structure
```
Smart_pantry/Smart_pantry/   Flutter app (lib/screens, lib/services, lib/models)
smart_pantry_backend/        FastAPI backend (routes: auth, pantry, ocr, wishlist)
```


## Getting Started

### Mobile app
1. Install Flutter and set up an Android device or emulator.
2. Create a Firebase project, enable Authentication and Firestore, and add your own `google-services.json` and `firebase_options.dart`.
3. Run:
```
cd Smart_pantry/Smart_pantry
flutter pub get
flutter run
```

### Backend
1. Install Python 3.10+ and Tesseract OCR.
2. Download a Firebase service account key and save it as `smart_pantry_backend/serviceAccountKey.json`. It is git-ignored, so never commit it.
3. Run:
```
cd smart_pantry_backend
pip install -r requirements.txt
uvicorn main:app --reload
```
API docs are at `http://127.0.0.1:8000/docs`.

## Author
Vaishnavi V. - [GitHub](https://github.com/Vaish-user) - [LinkedIn](https://www.linkedin.com/in/vaishnavi-v-a16439301)
