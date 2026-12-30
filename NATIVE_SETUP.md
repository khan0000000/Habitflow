# Setup (Android and iPhone)

1. flutter create --platforms=android,ios .
2. dart run tool/setup_native.dart
3. flutter pub get
4. Uninstall the old app, then: flutter run

Gradle: flutter_local_notifications needs core library desugaring and Java 17 (see the package guide).
iPhone needs a Mac with Xcode. iOS does not allow looping alarm sound from notifications.
