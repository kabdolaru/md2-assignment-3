# Assignment 3
## Personal Notes App — Auth, Security & Firebase

### Overview

You will build a new Personal Notes App from scratch. The app allows users to register, sign in, and privately manage their own notes — each stored under their user account in Firebase Firestore. The goal is to combine Firebase Authentication, JWT-based security, and clean state management in a cohesive, well-architected Flutter application.
Building on previous assignments: apply the navigation guards and nested routing patterns from Assignment 1, and the state management (Riverpod or BLoC) and caching strategy from Assignment 2 to manage auth state and notes data respectively.

### Required App Screens

Splash → Login / Register → Home (notes list) → Note detail / editor → Profile (logout). All routes after Login must be guarded.

### Design System

Main color: white. Accent colors, text, UI elements - black. Only those two.
Use modern fonts & design. 

### Tasks

**Project structure & Clean Architecture setup**

Scaffold the project following the architecture introduced in Weeks 2–3.
• Use layered or feature-first folder structure (auth, notes features).
• Define repository interfaces in the domain layer; inject concrete implementations via get_it or Riverpod
providers (no Firebase calls in the UI layer).
• Adhere to SOLID principles — at minimum, demonstrate Single Responsibility and Dependency Inversion.

**Firebase Authentication & JWT token handling**

Integrate Firebase Authentication as the identity provider.
• Implement Email/Password registration and login screens with proper form validation.
• On successful login, retrieve and securely store the Firebase ID token (JWT) using flutter_secure_storage.
• Implement silent token refresh: call user.getIdToken(true) when the token is expired before any Firestore
operation.
• Handle and display user-friendly messages for all FirebaseAuthException error codes

**Auth state management & route guards**

Extend the navigation and state management patterns from Assignments 1 & 2.
• Expose Firebase's authStateChanges() stream through a StreamProvider (Riverpod) or an auth BLoC.
• All routes beyond Login must be protected — unauthenticated users are redirected to /login via a go_router
guard.
• Implement logout — clear the stored token, reset state, and navigate to /login.
• Add a "remember me" toggle: if off, sign the user out on next cold start

**Firebase Firestore — notes CRUD**

Each authenticated user can manage their own private notes stored in Firestore.
• Store notes under users/{uid}/notes/{noteId} — enforce Firestore security rules so users can only read/write
their own data.
• Implement Create, Read, Update, and Delete operations from the notes list and detail screens.
• Use StreamProvider or equivalent to reflect real-time Firestore updates in the UI (reusing the caching/state
pattern from Assignment 2).
• Each note must contain at minimum: title, body, createdAt timestamp, and updatedAt timestamp.

**Special Feature**

I should be able to convert all my notes into a PDF file and download it.

### Submission Requirements

• Create a new repository named md2-assignment-3 and submit the link via Canvas.
• Include a debug APK (Google Drive link is acceptable).
• Add a README.md explaining your folder structure, auth flow, and Firestore security rules.
• Do not commit google-services.json — share it separately via Canvas.
• A short screen recording (2 min max) demonstrating register, login, CRUD, and logout is required.