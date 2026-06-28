# IBD Journal

IBD Journal is a free, local-first symptom journal for people living with Crohn's disease, ulcerative colitis, or other forms of inflammatory bowel disease (IBD).

The app is designed to make daily tracking quick and practical: record bathroom visits, symptoms, day notes, and daily wellbeing, then export a doctor-friendly report when needed.

## Why This Exists

Many health trackers try to do too much: food logging, AI insights, subscriptions, accounts, and wellness coaching. IBD Journal is intentionally smaller.

The goal is not to diagnose, treat, or give medical advice. The goal is to help a person keep structured notes without relying on memory, and to make it easier to discuss symptom patterns with a clinician.

## Features

- Bathroom visit tracking
- Bristol stool type
- Blood, mucus, urgency, pain/cramps, incomplete emptying, and volume
- Daily wellbeing report
- Free-form day notes
- Chart/history view
- Doctor-oriented PDF export
- CSV and JSON export
- Interface languages: English, Ukrainian, Russian
- Separate report language setting
- Optional app lock using the device's built-in authentication
- Local storage on the device
- No account required

## Privacy

IBD Journal is built as a local-first app. The symptom data is stored on the user's device in a local SQLite database.

The app does not require an account and does not upload journal data to a server. Exports are created only when the user chooses to share them.

## Medical Disclaimer

IBD Journal is a personal symptom journal. It is not a medical device, does not provide diagnosis, and does not replace professional medical advice.

If you have severe symptoms, heavy bleeding, dehydration, fever, intense pain, or any urgent medical concern, contact a medical professional or emergency service.

## Development Status

This is an early public version. The app was originally built for personal symptom tracking and is being prepared for wider feedback from the IBD community.

## Tech Stack

- Flutter
- Dart
- SQLite via `sqflite`
- PDF export via `pdf`
- Sharing via `share_plus`
- Optional device authentication via `local_auth`

## Getting Started

Install Flutter, then run:

```bash
flutter pub get
flutter test
flutter run
```

To build an Android debug APK:

```bash
flutter build apk --debug
```

## Repository Notes

Generated build files and local machine configuration are intentionally ignored. In particular, Android SDK paths and Flutter SDK paths should stay in local files such as `android/local.properties`, not in the public repository.

## License

No open-source license has been selected yet.

The source code is public for transparency and feedback. A license may be selected later.
