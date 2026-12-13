# Tamnini (طمّنيني)

A trip check-in app for women in Egypt. Start a trip, and if you don't confirm
you arrived safely, the app puts a ready-to-send help message on your screen
for your trusted contacts, with your location.

Built for the InnovateHER hackathon. [Track:Safety & Accessibility]

## The problem

[One or two sentences: the moment between leaving and arriving is when a
woman is most alone, and sharing a live location is not the same as someone
noticing something is wrong.]

## How it works

1. **Add up to 3 trusted contacts.** Numbers are normalized to Egyptian
   international format.
2. **Start a trip.** Default length is 20 minutes. Only the end time is saved,
   so the countdown is always correct, even after the app is closed or the
   phone restarts.
3. **Arrival check.** When the time is up, a notification asks "وصلتي؟".
   Tap "أنا بخير" to finish, or ask for more time.
4. **Grace period.** If there is no answer within 59 seconds, the emergency
   screen opens.
5. **Emergency screen.** It builds a message with a map link to your location,
   and opens your messages app for each contact. You press send.
6. **Hold for emergency.** On the trip screen, holding the button for 3 seconds
   skips straight to step 5.

## A deliberate design choice: you stay in control

Tamnini never sends a message by itself. It prepares the message and opens
your messages app, and you press send. This avoids false alarms, avoids
asking for SMS-sending permission, and keeps the app honest about what it can
do. After the messages app opens, the app says only "الرسالة جاهزة في الرسائل".

## Tech

- Flutter, Arabic-first and fully RTL (Cairo font)
- go_router for state-driven routing
- Hive for local storage (plain maps, no code generation)
- flutter_local_notifications with exact alarms
- geolocator for location, url_launcher for the messages app
- Trip logic is pure Dart and fully tested (75+ tests)

## Time handling

The countdown is computed from a stored UTC `endsAt`, never from a running
timer. On launch or resume the app restores the state from `endsAt`, so
a trip survives the app being closed.

## Limitations (MVP)

- Android only, tested on one device.
- The emergency screen appears when the app is opened. Nothing is sent
  in the background.
- No live location sharing and no map view yet.
- Exact alarms may be restricted by battery-saving settings on some phones.

## Run it

```
flutter pub get
flutter run
```
Turn on "وضع التجربة" on the home screen for a 30-second trip.

## Team

[Fatma Yousry]