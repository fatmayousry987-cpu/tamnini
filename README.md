# Tamnini (طمّنيني)

**An Arabic-first safety check-in app for women traveling alone in Egypt.**

Tamnini ("reassure me") works like a friend who is waiting to hear that you got home. You start a trip, choose how long it should take, and the app keeps time for you. When the time is up it asks one simple question: *did you arrive?* If you don't answer, the app prepares a message with your location for a trusted contact. **You always press send yourself. Nothing is sent automatically.**

Built for the InnovateHER hackathon.

---

## The problem

Women in Egypt often travel alone: rides, late-night trips, commutes. Family and friends worry, and the usual fix is a stream of "did you arrive?" messages. Many safety apps feel like alarm systems: loud, red, and built for the worst moment. Tamnini is built for the ordinary moment: calm, warm, and quick to use.

## How it works

1. **Start a trip.** Pick the expected duration. A ring on the home screen moves with time.
2. **Travel normally.** The timer is based on the trip's end time, not on a running in-app timer, so it stays correct if the app is closed or the phone is locked.
3. **"Did you arrive?"** When time is up, a notification opens the arrival-check screen.
4. **If you confirm,** the trip ends. Nothing else happens.
5. **If you don't confirm,** the app opens the escalation screen with a ready message for your trusted contact (WhatsApp, or SMS when you are offline) including your location. You review it and press send.
6. **SOS.** A press-and-hold SOS button prepares a separate, urgent message the same way.

## Features

- Arabic-first, right-to-left UI
- Trip duration chosen by the user, with a ring that moves with time
- Notification at the end of the trip, working with the screen locked
- Message prepared for WhatsApp, with an SMS fallback when there is no internet
- Location included in the message
- Up to 3 trusted contacts, added manually (no access to your contact list)
- Fake call screen (caller name and sound/vibration are configurable) to help you leave an uncomfortable situation
- Settings: your name, contacts, fake call, theme
- Light and dark themes, with a toggle on the home screen
- Responsive layout for different phone and tablet sizes
- Works offline: trip data is stored locally on the device

## Privacy and safety decisions

- **Nothing is sent automatically.** The app opens WhatsApp or the messaging app with the text prepared, and you press send. The UI never says a message was "sent"; it says the message is *ready*.
- **No account, no server.** Everything is stored on the device.
- **No contact list access.** Contacts are typed in by the user.
- **Location is used only when a message is being prepared.**

## Tech stack

- Flutter / Dart
- `go_router` for navigation
- `hive` for local storage (plain Maps)
- `flutter_local_notifications` for trip-end notifications
- `geolocator` for location
- `url_launcher` for opening WhatsApp / SMS
- `flutter_screenutil` for responsive sizing

## Getting started

Requirements: Flutter SDK, an Android device or emulator.

```bash
git clone https://github.com/fatmayousry987-cpu/tamnini.git
cd tamnini
flutter pub get
flutter run
```

### Demo mode

For a quick demo without waiting for a full trip duration:

```bash
flutter run --dart-define=DEMO_MODE=true
```

### Tests and analysis

```bash
flutter analyze
flutter test
```

The project has 181 passing tests covering the trip domain, storage, notifications scheduling, message building, and screen flows.

### Build a release APK

```bash
flutter build apk --release
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`. A ready-to-install APK is also available under **Releases** on this repository.

### First launch on Android

The app asks for notification, exact alarm, and location permissions. **Exact alarm permission matters:** without it, the end-of-trip notification can arrive 20–30 seconds late.

## Project structure

```
lib/
  main.dart, app.dart     app entry and routing
  ...                     trip domain, storage, notifications, screens, shared widgets
design/                   UI screens exported from Figma
SCREENS.md                screen-by-screen description
```

## Known limitations

- Android only (tested on a physical Android device and emulators)
- Messages need the user's final tap on send by design, so the app cannot guarantee delivery
- No live map yet
- Sending an SMS requires a working SIM line

## Design

UI screens were designed in Figma: https://www.figma.com/design/LXIAnc6IgRomirbuXGOvzF/%D8%B7%D9%85%D9%91%D9%86%D9%8A%D9%86%D9%8A---UI-Screens

## Links

- Demo video: https://youtu.be/KmffqlVtNpk
- Hackathon page and rules: https://hackathon-girls-who-code.devpost.com/rules

## Author

**Fatma Yousry Gaber** — Flutter developer, Egypt.