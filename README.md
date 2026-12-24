# Yummy (Flutter + Firebase)

Cross-platform recipe & step-by-step cooking app for **Android** (and ready for **iOS** later), inspired by Tasty.

## Features
- **Discover Feed**: Featured recipe hero card, time-of-day greeting, category chips (Moroccan, Breakfast, Lunch, Dinner, Dessert, Snack, Drink), Quick & Easy carousel (< 30 min), and 2-column grid.
- **Smart Search & Filters**: Search by recipe title **or ingredient** across EN/FR/AR, filter by max cooking time, difficulty, and dietary tags.
- **Recipe Detail**: Metric / US unit toggle, servings scaler, interactive ingredient checklist, one-tap "Add to Shopping List", video link button, and step preview.
- **Step-by-Step Cooking Mode**: Fullscreen swipeable coach with **Keep Screen Awake** (`wakelock_plus`) and built-in per-step countdown timers.
- **My Recipes & Shopping List**: Save favorite recipes and manage your grocery list offline (`SharedPreferences`).
- **Multi-language (EN / FR / AR)**: English by default, switchable to French or Arabic (with automatic RTL layout) in **Settings**.
- **Vegetarian Mode & Dark Mode**.
- **Online Firebase Backend + In-App Admin Panel**: Add, edit, delete, and upload photos for recipes right from the app!
- **Demo Mode Fallback**: Runs immediately with 6 starter recipes (including Moroccan Chicken Tajine & Mint Tea) before Firebase is connected.

---

## Step 1: Install Required Tools (Windows)
1. **Android Studio**: https://developer.android.com/studio  
   Install with default settings (includes Android SDK + Emulator + JDK).
2. **Flutter SDK**: https://docs.flutter.dev/get-started/install/windows/mobile  
   Add `flutter/bin` to your Windows `PATH`.
3. Verify everything:
   ```powershell
   flutter doctor
   ```

## Step 2: Generate Android & iOS Platform Folders
Inside this `yummy` folder:
```powershell
flutter create . --org com.yummy --project-name yummy --platforms android,ios
flutter pub get
```
*(Your `lib/` files will be kept intact.)*

Run the app in **Demo Mode** right away:
```powershell
flutter run
```
To build a release Android APK:
```powershell
flutter build apk --release
```

## Step 3: Connect Firebase (Online Recipes + Admin Panel)
1. Create a project at https://console.firebase.google.com/
2. Enable:
   - **Authentication → Email/Password** (and create your Admin user email/password)
   - **Cloud Firestore** (create database in production mode)
   - **Firebase Storage**
3. In Firebase Console → **Firestore Database**, create a collection named `admins`:
   - Document ID: **your Admin user's UID** (copy it from Authentication → Users)
   - Field: `enabled` (boolean) = `true`
4. Paste `firestore.rules` into **Firestore → Rules** and `storage.rules` into **Storage → Rules** and click **Publish**.
5. Install FlutterFire CLI and connect this project:
   ```powershell
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
6. Open `lib/services/firebase_bootstrap.dart`, import `firebase_options.dart`, and change:
   ```dart
   await Firebase.initializeApp(
     options: DefaultFirebaseOptions.currentPlatform,
   );
   ```
7. Rebuild and run! The badge on the Home screen will switch from **DEMO** to **LIVE**.
8. Open **Settings → Admin Panel**, sign in with your admin email/password, and tap the **cloud upload icon** in the top bar once to upload the 6 starter recipes to Firestore!

## Note for iOS (later)
The entire Flutter app (`lib/`) is already cross-platform. When you're ready for iOS, open the same folder on a Mac with Xcode, run `flutterfire configure` to add the iOS app, and build/run with `flutter run` or Xcode.
