# sms_gateway_app

A Flutter mobile application for SMS gateway integration and messaging workflows. The app is designed to connect to backend SMS services and provide a simple, reliable interface for sending and managing messages.

## Features

- Flutter-based mobile UI for SMS gateway interactions
- Support for Firebase-based messaging integrations
- Local development setup that keeps sensitive credentials out of version control

## Getting Started

1. Install Flutter and Dart on your machine.
2. Run `flutter pub get` in the project root.
3. Configure your platform-specific credentials locally (for example Firebase files such as `google-services.json` or `GoogleService-Info.plist`) without committing them.
4. Launch the app with `flutter run`.

## Security Notes

Sensitive files such as Firebase credentials, local environment files, signing keys, and platform secrets are ignored by Git. Do not commit any credentials, API keys, or keystore files.

For help getting started with Flutter development, view the [online documentation](https://docs.flutter.dev/), which offers tutorials, samples, guidance on mobile development, and a full API reference.
