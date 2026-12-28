# ReWear Paris (Flutter)

Curated Parisian peer-to-peer marketplace for authenticated vintage denim, designer handbags, and luxury secondhand fashion — structured as a **flat Flutter package**.

## Flat Project Structure

```
pubspec.yaml
analysis_options.yaml
lib/
  main.dart                  # App entry point, responsive shell, bottom nav, header
  theme.dart                 # Colors, gradients, Material 3 theme, Euro formatter
  models.dart                # Marketplace models & JSON serialization
  seed_data.dart             # Parisian sellers, listings, chat, alerts, earnings
  app_state.dart             # ChangeNotifier state + SharedPreferences persistence
  shared_widgets.dart        # SafeNetImage, GradientText, GradientPillButton, tags
  discover_screen.dart       # Discover feed, Boost hero, Parisian sellers, grids
  browse_screen.dart         # Paris Vestiaire Hub, filters, sort, Buy → cards
  listing_detail_screen.dart # Gallery, Suivre toggle, 2×2 specs, checkout bar
  inbox_screen.dart          # Conversations & real-time chat/offer thread
  alerts_screen.dart         # Activity & notification center
  profile_screen.dart        # Clara PRO card, Aperçu boutique, Dressing Actif
  modals.dart                # Sell, Offer, Cart, Filter, Analytics, Wallet, QR, Settings
web/
  index.html                 # Flutter Web PWA entry point ($FLUTTER_BASE_HREF)
  manifest.json              # Web App Manifest (any & maskable icons)
  icons/                     # 192px, 512px, maskable, apple-touch-icon
.github/workflows/
  github-pages.yml           # Builds Flutter Web PWA & deploys to GitHub Pages
  firebase-distribution.yml  # Builds Flutter Android APK & distributes on Firebase
```

## Run Locally

```bash
flutter pub get
flutter run -d chrome        # Web PWA
flutter create --platforms=android .   # Generate Android folder once if needed
flutter build apk --debug    # Android APK
```

## GitHub Actions Secrets (Firebase App Distribution)

Add these in **Settings → Secrets and variables → Actions**:
- `FIREBASE_APP_ID`: Your Android Firebase App ID (`1:...:android:...`).
- `FIREBASE_CREDENTIAL_FILE_CONTENT`: Full JSON content of your Firebase service account key.
- *(Optional variable)* `FIREBASE_TESTER_GROUPS`: Tester group alias (defaults to `testers`).
