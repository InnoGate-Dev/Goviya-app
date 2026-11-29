# Goviya App

Goviya is a mobile application for farmers, built with Flutter. It provides a localized experience for exploring agricultural information, communicating with experts or other users, viewing product prices, and managing a farmer profile.

## Features

- Authentication and user session handling
- Explore and browse agricultural content
- Product price information
- User and farmer profiles
- In-app messaging and notifications
- Contact, privacy policy, and terms screens
- English and Sinhala localization support
- Firebase-backed authentication and cloud data
- Android and iOS support

## Tech Stack

- Flutter 3.32.5
- Dart 3.7.2 or compatible
- Firebase Core, Authentication, Cloud Firestore, and Messaging
- Provider for state management
- Google Sign-In
- Geolocation and geocoding
- Local and push notifications
- Charts and image handling

## Prerequisites

- Flutter SDK 3.32.5
- Dart SDK compatible with `sdk: ^3.7.2`
- Android Studio or Visual Studio Code
- Android SDK and/or Xcode
- A Firebase project with Android and iOS configuration
- FVM is recommended for using the pinned Flutter version

## Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/InnoGate-Dev/Goviya-app.git
   cd Goviya-app
   ```

2. Install the pinned Flutter version with FVM:

   ```bash
   fvm install
   fvm use
   ```

3. Install dependencies:

   ```bash
   fvm flutter pub get
   ```

4. Configure Firebase:

   - Register the Android app and iOS app in Firebase Console.
   - Add `google-services.json` under `android/app/`.
   - Add `GoogleService-Info.plist` under `ios/Runner/`.
   - Ensure `lib/firebase_options.dart` matches the Firebase project configuration.

5. Run the app:

   ```bash
   fvm flutter run
   ```

## Project Structure

```text
lib/
├── authentication/   # Sign-in and account authentication
├── component/        # Shared UI components
├── constants/        # Application constants
├── contactUs/        # Contact screen and support functionality
├── data/             # Data sources and repository logic
├── explore/          # Agricultural exploration features
├── firebase/         # Firebase-related services
├── home/             # Home and main navigation experience
├── l10n/             # Localization resources
├── models/           # Application data models
├── message/          # Messaging features
├── productPrice/     # Product price information
├── profile/          # User profile management
├── privacy_policy/   # Privacy policy screen
├── term_condition/   # Terms and conditions screen
├── util/             # Utility helpers
├── main.dart         # Application entry point
└── startup.dart      # Startup flow
```

## Available Commands

```bash
# Format source code
fvm dart format lib test

# Run static analysis
fvm flutter analyze

# Run tests
fvm flutter test

# Launch on a connected device
fvm flutter run

# Build Android APK
fvm flutter build apk

# Build iOS app
fvm flutter build ios
```

## Configuration Notes

- Notification behavior is implemented in `lib/notification_service.dart`.
- Firebase initialization and options are defined in `lib/main.dart` and `lib/firebase_options.dart`.
- Supported app assets are located in `assets/images/`.
- Platform-specific configuration is under `android/` and `ios/`.

## Contributing

1. Create a new branch from `master`.
2. Make and test your changes.
3. Run `flutter analyze` and `flutter test` before committing.
4. Open a pull request with a clear description of the change.

## License

No license file is currently included in this repository. All rights are reserved unless a license is added by the repository owner.
