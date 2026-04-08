# Aura Notes

Aura Notes is a Flutter personal notes app that uses Firebase Authentication, Cloud Firestore, Riverpod, and GoRouter.

## Folder Structure

```text
lib/
├── core/
│   ├── router/
│   │   └── app_router.dart
│   └── theme/
│       └── app_theme.dart
├── firebase_options.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── auth_repository_firebase.dart
│   │   │   └── auth_repository_mock.dart
│   │   ├── domain/
│   │   │   └── auth_repository.dart
│   │   └── presentation/
│   │       ├── auth_providers.dart
│   │       ├── login_screen.dart
│   │       ├── profile_screen.dart
│   │       ├── register_screen.dart
│   │       └── splash_screen.dart
│   └── notes/
│       ├── data/
│       │   ├── notes_repository_firebase.dart
│       │   └── notes_repository_mock.dart
│       ├── domain/
│       │   ├── note_model.dart
│       │   └── notes_repository.dart
│       └── presentation/
│           ├── home_screen.dart
│           ├── note_editor_screen.dart
│           ├── notes_providers.dart
│           └── pdf_export_service.dart
└── main.dart
```

## Auth Flow

1. `main.dart` initializes Firebase with `DefaultFirebaseOptions.currentPlatform` and starts `ProviderScope`.
2. `authBootstrapProvider` runs on app start, reads `remember_me` from `SharedPreferences`, and calls `AuthRepository.onAppStart(...)`.
3. If remember me is off, the stored Firebase session is cleared on cold start.
4. `authStateChangesProvider` exposes the authentication stream from the repository.
5. `GoRouter` protects `/home`, `/home/editor`, and `/home/profile`. Unauthenticated users are redirected to `/login`.
6. After login or registration, the Firebase ID token is stored in `flutter_secure_storage`.
7. On logout, Firebase signs out, the stored token is deleted, and the router redirects to `/login`.

## Notes Flow

- Notes are stored only in `users/{uid}/notes/{noteId}`.
- Each note contains `title`, `body`, `createdAt`, and `updatedAt`.
- `notesProvider` exposes a Firestore stream for the current authenticated user.
- Before Firestore read/write operations, the repository refreshes the Firebase ID token using `getIdToken(true)`.

## Firestore Security Rules

The project includes the rules in `firestore.rules`:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/notes/{noteId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Run the App

1. Make sure `flutterfire configure` has been run for your Firebase project.
2. Keep `android/app/google-services.json` locally, but do not commit it.
3. Run `flutter pub get`.
4. Run `flutter run`.

## Build Debug APK

Run:

```bash
flutter build apk --debug
```
