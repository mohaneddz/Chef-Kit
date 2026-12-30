![Chef Kit](screenshots/cover.avif)

<h1 style="font-family: Arial, sans-serif; font-size: 34px; color: #ed534c; display: flex; align-items: center; gap: 12px; border-bottom: 3px solid #ed534c; padding-bottom: 8px;">
  <img src="assets/images/icon/bg.webp" alt="ChefKit Home" style="height: 55px; width: 55px; object-fit: cover; border-radius: 50%;">
    ChefKit - Your Cooking Companion
</h1>

**Documentation:** [docs.mohaned.space/chefkit](https://docs.mohaned.space/chefkit)

ChefKit is a modern, multilingual cooking app built with Flutter and Flask.
It combines recipe discovery, chef profiles, inventory management, favorites, and push notifications in one mobile experience.

---

## Global Objective

ChefKit is designed to help users discover recipes, manage ingredients, and engage with chefs through a responsive and localized experience.

Core outcomes:
- Personalized recipe discovery and recommendations
- Reliable favorites and chef follow workflows
- Ingredient-based inventory support
- Multilingual UX (English, Arabic, French)
- Push notifications for daily cooking engagement

---

## Tech Used

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-000000?style=for-the-badge&logo=flask&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3FCF8E?style=for-the-badge&logo=supabase&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)

Frontend:
- Flutter
- flutter_bloc
- http
- sqflite
- firebase_messaging
- flutter_dotenv

Backend:
- Flask
- Supabase (database + auth)
- Firebase Admin SDK
- APScheduler
- Cloudinary

---

## Key Features

| Home | Recipe Discovery | Search |
|---|---|---|
| <img src="screenshots/home.jpg" alt="Home" width="100%"/> | <img src="screenshots/recipe.jpg" alt="Recipe Discovery" width="100%"/> | <img src="screenshots/search.jpg" alt="Search" width="100%"/> |

| Inventory | Chef Profiles | Profile |
|---|---|---|
| <img src="screenshots/inventory.jpg" alt="Inventory" width="100%"/> | <img src="screenshots/chef.jpg" alt="Chef Profiles" width="100%"/> | <img src="screenshots/profile.jpg" alt="Profile" width="100%"/> |

| Sign In | OTP | Arabic |
|---|---|---|
| <img src="screenshots/signin.jpg" alt="Sign In" width="100%"/> | <img src="screenshots/otp.jpg" alt="OTP" width="100%"/> | <img src="screenshots/arabic.jpg" alt="Arabic Localization" width="100%"/> |

- Recipe discovery with trending and seasonal content
- Smart search and recommendations
- Ingredient inventory tracking
- Fridge scanner: labels the food in a photo, and you choose what to add
- Hands-free cooking: steps read aloud, moved by voice or two large buttons
- Step timers, ingredient swaps and a shopping list
- Add ingredients by voice
- Make it yours: text size, high contrast, less movement, timer flash, simple layout, foods to avoid, hand-wave control
- Difficulty levels, "use soon" marks, and a cooking assistant you can type or speak to from cooking mode, answered through the ChefKit server
- Chef profiles with follow support
- Authentication flow with OTP
- Multilingual support (English, Arabic RTL, French)
- The website's Outfit and Tajawal typefaces, and its dish photos bundled for offline use, shown for recipes titled as the dish pictured. Their authors and licences are in `assets/images/dishes/credits.json` and in the app under Profile, Credits

---

## Core Functionality Status

### Recipe Favorites (Fixed)
Users can:
- Save recipes via heart action
- View all favorites in dedicated page
- Sync favorites with backend
- Benefit from optimistic UI updates

Technical notes:
- Supabase `users.user_favourite_recipees` array
- Local cache for offline access
- Retry + error recovery handling

### Chef Follow (Fixed)
Users can:
- Follow/unfollow chefs
- See follower counts update in real-time
- Sync changes with backend
- Get optimistic UI feedback

Technical notes:
- Supabase `follows` table
- Trigger-based follower count updates
- Proper auth checks and resilient rollback behavior

---

## Running without the backend

If the server is unreachable the app shows recipes bundled with it. To test with a local stand-in server (any email and a 6 character password sign in):

```bash
python tool/demo_server.py
adb reverse tcp:5000 tcp:5000
flutter run --dart-define=BASE_URL=http://localhost:5000
```

## Google sign-in

The button works in normal builds against the hosted backend. The web client ID is the default in `lib/common/google_identity.dart`. It must also be listed in Supabase under Authentication, Sign In / Providers, Google.

Google checks the package name and signing key, so a build signed with another key needs its own Android client in the ChefKit Google Cloud project. While that project is in testing, only its listed test users can sign in.

## Fridge scanner

Inventory, Scan. The chip button picks Gemini or the smaller models on the phone, which know 65 foods, miss many and need no key. The sample photo works without any setup. Real photos need a free Gemini API key from aistudio.google.com: enter it with the key button in the scanner. It is stored on the phone. Photos are sent to Google only after you agree.

The UI/UX work for the HCI course is documented in [docs/hci](docs/hci/HCI_CHANGES.md).

## Quick Start

Prerequisites:
- Flutter 3.x+
- Python 3.8+
- Node.js (Firebase tooling)
- Supabase account
- Firebase account

Local development:
```bash
# backend
./start_backend.sh

# app
./start_app_local.sh
```

Production app run:
```bash
./start_app_prod.sh
```

---

## Manual Setup

Backend:
```bash
cd backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

`backend/.env`:
```env
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_anon_key
SUPABASE_SERVICE_KEY=your_service_key
```

Start backend:
```bash
python app.py
```

Flutter app:
```bash
flutter pub get
```

Project root `.env`:
```env
BASE_URL=http://localhost:8000
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_anon_key
```

Run app:
```bash
flutter run --dart-define=BASE_URL=http://localhost:8000
```

---

## Project Structure

```text
chefkit/
|- lib/
|  |- blocs/              # State management (BLoC)
|  |- domain/             # Models and repositories
|  |- views/              # UI screens and widgets
|  |- common/             # Shared utilities
|  |- l10n/               # Localization files
|- backend/
|  |- app.py              # Flask application
|  |- services.py         # Business logic
|  |- auth.py             # Authentication middleware
|  |- requirements.txt    # Python dependencies
|- assets/
|  |- images/             # App images
|  |- fonts/              # Outfit (tool/build_outfit_fonts.py) and Tajawal for Arabic
|- test/                  # Unit and widget tests
```

---

## Testing

```bash
flutter test
flutter test integration_test/
flutter test test/authentication/auth_cubit_test.dart

# contrast, tap size, labels and Arabic at 200% text on every screen
flutter test test/accessibility

# floating food, rising cards, ingredient bounce and Less movement
flutter test test/common/motion_test.dart

# draw every screen into build/screens, no device needed
flutter test test/helpers/render_screens.dart --update-goldens
```

---

## Troubleshooting

Backend not running:
```bash
lsof -ti:8000
lsof -ti:8000 | xargs kill -9
./start_backend.sh
```

Flutter build errors:
```bash
flutter clean
flutter pub get
flutter run
```

Favorites not saving:
1. Verify backend health: `curl http://localhost:8000/health`
2. Ensure user is authenticated (not guest)
3. Check backend logs
4. Confirm `BASE_URL` in `.env`

Chef follow issues:
1. Confirm backend is running
2. Verify authentication token
3. Review Supabase/backend logs

---

## Recent Fixes

### January 10, 2026
- Fixed recipe favorites persistence
- Fixed chef follow functionality
- Improved retry and error handling
- Added optimistic UI updates
- Fixed favorites list refresh behavior
- Added localization coverage for favorites
- Added startup scripts for faster setup

Details: [FIXES_APPLIED.md](FIXES_APPLIED.md)

---

## Known Issues

1. Recipe translations require DB availability (fallback to English)
2. Local cache can desync across devices (pull-to-refresh resolves)
3. Network is still required for follow/favorite operations

---

## Future Enhancements

- Offline queue for favorites sync
- Sync status indicator
- Pagination for large favorites
- Undo action for unfavorite
- Local caching of follow state
- Animated heart interaction
- Rich notifications for likes/follows
- Recipe social sharing
- Voice-guided cooking
- Meal planning calendar

---

## License

This project is proprietary software. All rights reserved.

## Contributors

- Development Team - ChefKit

## Support

For issues or questions, contact the development team.
