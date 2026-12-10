# Screens and routes

Last updated: 10 December 2026

Images are exported from Figma at 1x PNG and live in `design/`. The file names below match exactly (case-sensitive). `SCREENS.md` is the source of truth for routes and behavior. The images are for layout only.

## Screen table

| Image                           | Screen (Arabic) | Route            | When it appears                                                                   |
| ------------------------------- | --------------- | ---------------- | --------------------------------------------------------------------------------- |
| `O1_Welcome.png`                | الترحيب         | /welcome         | First launch only                                                                 |
| `O2_Name.png`                   | اسمك إيه؟       | /name            | After welcome. Saves the name used in SMS messages                                |
| `O3_How_it_works.png`           | إزاي بيشتغل؟    | /how-it-works    | After name                                                                        |
| `07_Permissions_onboarding.png` | الصلاحيات       | /permissions     | After how-it-works, or when a permission is missing                               |
| `06_Contacts.png`               | جهات الاتصال    | /contacts        | After permissions, or from Settings                                               |
| `04_Settings.png`               | الإعدادات       | /settings        | Gear icon on the start screen                                                     |
| `03_Start_trip.png`             | ابدئي المشوار   | /                | Home. Gear and contacts icons in the header                                       |
| `02_Live_trip.png`              | الرحلة          | /trip            | After "ابدئي المشوار". Map, timer, SOS (3-second hold), "وصلت بالسلامة"           |
| `05_Arrival_check.png`          | تأكيد الوصول    | /arrival-check   | When the timer ends, or when the notification is tapped                           |
| `08_Alert_sent.png`             | الزرار الواحد   | /escalation      | After /arrival-check with no answer, or after SOS. **Temporary image, see below** |
| `09_Offline_SMS_fallback.png`   | من غير نت       | overlay on /trip | When connectivity drops during a trip. Not a separate route                       |
| `01_Fake_call.png`              | مكالمة واردة    | /fake-call       | "مكالمة وهمية" button on /trip, or a full-screen notification                     |

## Redirect rules

- No name saved: go to /name.
- No permissions granted: go to /permissions.
- No contacts saved: go to /contacts.
- Otherwise: go to /.

## Trip flow

1. The user starts a trip on `/` and picks a duration. Demo mode uses 30 seconds. Normal mode uses 20 minutes.
2. The app shows `/trip` with the map and the countdown.
3. If the user taps "وصلت بالسلامة", the trip ends and the app returns to `/`.
4. When the countdown reaches zero, the app schedules a local notification for that moment. Tapping it opens `/arrival-check`. The app also goes there directly if it is open when the timer ends.
5. On `/arrival-check`, the user taps "أيوه، وصلت" to end the trip, or waits. After 59 seconds with no answer, the app opens `/escalation`.
6. On `/escalation`, the user taps the main button, which opens the SMS app with a ready message. The app does not send anything by itself.
7. SOS: the user holds the SOS button on `/trip` for 3 seconds. This opens `/escalation` with the SOS message text.

## Screen details

### `/arrival-check` (05)

- Title: "انتِ كويسة؟"
- Main button: "أيوه، وصلت"
- Secondary button: "لسه في الطريق · زوّدي الوقت"
- Bottom strip: "هنفتحلك شاشة التنبيه بعد ٥٩ ثانية"

### `/escalation` (08, temporary layout)

- Title: "محتاجين نطمّن عليكي"
- Subtitle: "المشوار خلص من ٣ دقايق، ومفيش تأكيد إنك وصلتي." (the number of minutes changes with the real elapsed time)
- Main button: "افتحي الرسايل وابعتيلهم"
- Secondary button: "أنا بخير، وقفي التنبيه"
- Bottom strip: "مفيش إرسال تلقائي، انتي اللي بتدوسي إرسال"

**Messages-opened state** (same route, after the SMS app opens):

- Title: "الرسالة جاهزة في الرسائل"
- Subtitle: "دوسي إرسال جوه تطبيق الرسائل. التنبيه مش بيتبعت لوحده."
- Shows the message text.
- Buttons: "أنا بخير، وقفي التنبيه" and "افتحي الرسائل تاني"

### `/escalation` in SOS mode

- Title: "محتاجة مساعدة دلوقتي"
- Same buttons and the SOS message text.

### `/trip` (02)

- Pill above the map: "موقعك بيتسجل عشان يتبعت في الرسالة"
- SOS hint under the button: "اضغطي مطوّلاً ٣ ثواني"

### `/` (03)

- Helper text: "هيبدأ عداد ٢٠ دقيقة، ولو مش واصلة في الوقت هنفتحلك شاشة التنبيه"

### `09` offline overlay

- Title: "النت واقع؟ مش مشكلة"
- Subtitle: "التنبيه بيمشي SMS من موبايلك، مش محتاج إنترنت."
- Row: "طريقة التنبيه" value: "رسالة من موبايلك"
- Row: "جهات الاتصال" value: "٣ جاهزين"
- Main button: "افتحي الرسايل وابعتيلهم"
- Secondary button: "وصلت بالسلامة، وقفي التنبيه"
- Bottom strip: "انتي اللي بتدوسي إرسال في تطبيق الرسائل"

### `/fake-call` (01)

- Incoming call screen with a slide-to-answer control and a decline button.
- Caller name comes from Settings ("اسم المكالمة الوهمية").

## SMS messages

- Normal: "أنا {name} خلصت مشواري ولسه موصلتش. ده آخر موقع ليّا: {mapsLink}"
- SOS: "أنا {name} محتاجة مساعدة دلوقتي. ده آخر موقع ليّا: {mapsLink}"
- Maps link: `https://maps.google.com/?q={lat},{lng}`, using the last known location.
- The app opens the SMS app with `sms:{numbers}?body={encodedMessage}`. Numbers are separated by commas.

## Copy rules (apply everywhere)

- Never write "تلقائي", "تلقائياً", "بيتبعت لوحده", or "هيبعت لوحده" in any screen text. The only exception is the explicit negation in `/escalation`: "مفيش إرسال تلقائي".
- After the SMS app opens, write "الرسالة جاهزة في الرسائل". Never write "تم الإرسال", because the app cannot know whether the message was sent.
- The timer ending does not send anything. It only opens `/arrival-check` and then `/escalation`.

## Notes

- `08_Alert_sent.png` is out of date. It shows "تم الإرسال" on each contact, which breaks the copy rules. Build `/escalation` from the text above until the new design arrives, and do not copy the old image's labels.
- Icons and copy use Egyptian Arabic. Numbers in the UI use Arabic-Indic digits.
- The Android SMS sender (SmsManager) is behind a feature flag and is optional. The default flow is the SMS app with a ready message.
