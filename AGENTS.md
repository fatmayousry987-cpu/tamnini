# Tamanni (طمّنيني) MVP: Agent Rules

## Stack

- Flutter, Android first. Arabic RTL UI, Cairo font.
- flutter_riverpod with riverpod_generator. freezed for the trip state.
- Hive for storage (plain Maps, no adapters).
- flutter_map with OpenStreetMap tiles. Set userAgentPackageName. Show "© OpenStreetMap contributors".
- go_router with redirects.

## Forbidden in MVP

- Firebase, auth, any backend or server.
- Automatic SMS sending by default. SmsManager only behind a feature flag, and last.
- Background location tracking, outbox, real-time sharing, iOS-specific code.
- Provider or GetX.
- UI strings containing "تلقائي", "تلقائياً", or "بيتبعت لوحده".
- The text "تم الإرسال" for SMS. Use "الرسالة جاهزة في الرسائل".

## Trip state machine

- States: Idle, Active(endsAt), ArrivalPending(endsAt), Confirmed, Escalated.
- Transitions live only in lib/features/trip/domain/trip_transitions.dart. Pure Dart, no Flutter imports.
- endsAt is a UTC ISO 8601 string stored in Hive.
- Remaining time is computed from endsAt through the injected clock in trip_clock.dart.
- Never use Timer as the source of truth.
- On startup, restore from Hive and recompute from endsAt. If endsAt has passed, go to ArrivalPending.

## Config

- lib/core/config/app_config.dart: defaultTripMinutes = 20, demoTripSeconds = 30.

## Messages

- Normal: "أنا خلصت مشواري ولسه موصلتش. ده آخر موقع ليّا: <link>"
- SOS: "أنا محتاجة مساعدة دلوقتي. ده آخر موقع ليّا: <link>"
- Link: https://maps.google.com/?q=<lat>,<lng> from the last known location.
- Every message includes the user's name.

## Process

- Read this file, design/SCREENS.md, and the screen images before writing code.
- Give a plan and wait for confirmation before implementing.
- After each step: `flutter analyze` and `flutter test` must pass.
- Ask before guessing when a rule or screen is unclear.
- Do not delete design files or existing screens without asking.
