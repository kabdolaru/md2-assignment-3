# Aura Notes

A Personal Notes App built with Flutter, Riverpod, GoRouter, Firebase Auth, and Firestore.

## Folder Structure

The project follows a **Feature-First Architecture** inside the `lib/` directory:

```text
lib/
├── core/
│   ├── router/         # Contains GoRouter configuration and route guards
│   ├── theme/          # Contains AppTheme (Light mode, black & white UI)
│   └── utils/          # General utilities
├── features/
│   ├── auth/           # Authentication Feature
│   │   ├── data/       # Repositories (Firebase & Mock implementations)
│   │   ├── domain/     # Auth Repository Interfaces
│   │   └── presentation/# UI (Login, Register, Profile, Splash)
│   └── notes/          # Notes Management Feature
│       ├── data/       # Repositories (Firebase & Mock implementations)
│       ├── domain/     # Models and Repository Interfaces
│       └── presentation/# UI (Home, Note Editor, PDF Export)
└── main.dart           # Entry point and ProviderScope setup
```

## Auth Flow

The Authentication flow manages users seamlessly utilizing **Firebase Authentication**:

1. **Splash Screen**: On app start, the splash screen acts as an entry point where it checks if the "Remember Me" toggle was previously off. If it was disabled, it immediately calls `signOut()` behind the scenes before proceeding.
2. **Login/Register**: Forms for signing in or registering using Email and Password. Upon success, the session starts.
3. **State Management**: A Riverpod `StreamProvider` explicitly listens to `FirebaseAuth.instance.authStateChanges()`.
4. **Route Guards**: `GoRouter` observes the authentication state stream. If a user tries to access `/home` or `/home/*` without being authenticated, they are automatically redirected to `/login`.
5. **Secure Token Storage**: The application safely queries and performs silent refreshes of JWT tokens, caching them using `flutter_secure_storage`.
6. **Mock Fallback**: If you do not have Firebase initialized (e.g., `google-services.json` missing on Android), the app flawlessly falls back to a Mock Auth layer allowing manual review of UI/UX.

## Firestore Security Rules

To ensure that personal notes remain private, we enforce the following **Firestore Security Rules**:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only access their own notes nested under them
    match /users/{userId}/notes/{noteId} {
      // Allow read/write if the request originates from the owner
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

These rules verify that the incoming user's `auth.uid` explicitly matches the document path ID segment `userId`, strictly barring access to unauthorized individuals.

## Building and Running

1. Drop your `google-services.json` into `android/app/` to utilize actual Firebase functions.
2. Run `flutter pub get`.
3. Run `flutter run`.

(Note: App operates entirely in a Mock Mode out of the box until Firebase configurations are securely provided.)
