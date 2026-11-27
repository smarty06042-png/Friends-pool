# Friends Pool — Flutter starter prototype

This is the first UI prototype for Friends Pool. It is a local demo, not yet a production app.

## Included
- Dashboard with group spending summary
- Sample groups and recent expenses
- Create a group (local in-memory state)
- Add an expense (local in-memory state)
- Activity and profile screens
- INR-first visual design

## Not included yet
- Real user accounts / OTP login
- Cloud database and multi-device sync
- Invite links and member permissions
- Correct per-member balances and settlement engine
- UPI payment confirmation
- Premium billing / advertisements
- Production security, privacy policy and Play Store release setup

## Run it
1. Install Flutter SDK and Android Studio.
2. In this folder run: `flutter pub get`
3. Connect an Android phone with USB debugging enabled, or start an Android emulator.
4. Run: `flutter run`

To build an Android APK later: `flutter build apk --release`

## Important
The current app uses sample data and in-memory state. Do not use it for real financial records yet. The next development step is Firebase setup, real authentication, database rules, and the expense/settlement calculation engine.
