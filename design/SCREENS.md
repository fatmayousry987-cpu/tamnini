# Screens and routes

Last updated: 13 December 2026

Images are exported from Figma at 1x PNG and live in `design/`. The file names below match exactly (case-sensitive). `SCREENS.md` is the source of truth for routes and behavior. The images are for layout only.

## Screen table

| Image                           | Screen (Arabic) | Route            | When it appears                                                                   |
| ------------------------------- | --------------- | ---------------- | --------------------------------------------------------------------------------- |
| `O1_Welcome.png`                | الترحيب         | /onboarding      | First launch only. Page one of three                                              |
| `O2_Name.png`                   | اسمك إيه؟       | /onboarding      | Page two. Saves the name used in the messages                                     |
| `O3_How_it_works.png`           | إزاي بيشتغل؟    | /onboarding      | Page three. Its button goes to /permissions                                       |
| `07_Permissions_onboarding.png` | الصلاحيات       | /permissions     | After /onboarding                                                                 |
| `06_Contacts.png`               | جهات الاتصال    | /contacts        | After /permissions. At least one contact is needed to finish onboarding           |
| `04_Settings.png`               | الإعدادات       | /settings        | Gear icon on the start screen                                                     |
| `03_Start_trip.png`             | ابدئي المشوار   | /                | Home. Gear and contacts icons in the header                                       |
| `02_Live_trip.png`              | الرحلة          | /trip            | After "ابدئي المشوار". Map, timer, SOS (3-second hold), "وصلت بالسلامة"           |
| `05_Arrival_check.png`          | تأكيد الوصول    | /arrival-check   | When the timer ends, or when the notification is tapped                           |
| `08_Alert_sent.png`             | الزرار الواحد   | /escalation      | After /arrival-check with no answer, or after SOS. **Temporary image, see below** |
| `09_Offline_SMS_fallback.png`   | من غير نت       | overlay on /trip | When connectivity drops during a trip. Not a separate route                       |
| `01_Fake_call.png`              | مكالمة واردة    | /fake-call       | "مكالمة وهمية" button on /trip, or a full-screen notification                     |

## Theme

- Two themes: فاتح (the design look) and داكن. Both come from `AppPalette` in
  `lib/core/theme/app_palette.dart`, and every screen reads its colors with
  `context.colors`. The light theme is unchanged.
- The moon and sun button on `/` (physical top-right corner, away from the gear)
  switches between the light and the dark look at once.
- The setting is stored with `SettingsStore.setThemeMode`: `light` (the default),
  `dark`, or `system` for the phone's own look. The app listens to the store, so
  a change shows with no restart.
- `/fake-call` keeps its purple gradient in both themes.

## Redirect rules

- Onboarding not finished, and the trip is idle or confirmed: go to /onboarding.
- Onboarding is one line of screens, in this order: /onboarding (three pages) →
  /permissions → /contacts → /.
- Onboarding counts as finished when she presses "حفظ" on /contacts. That button
  needs at least one contact.
- A running trip is never interrupted. /trip, /arrival-check and /escalation keep
  their own route.
- /fake-call stays open only while the trip is active. The app checks `endsAt`
  on every screen, once a second. When the time is over it leaves the call, so
  the ringtone stops and the arrival check shows. Opening or closing the call
  never changes the trip, and `endsAt` stays the source of truth. Without a
  trip the call falls back to the normal route of the state.
- /contacts and /settings stay open while no trip is running, because the start
  screen sends her to /contacts when no contact is saved.

## Trip flow

1. The user starts a trip on `/` and picks a duration. Demo mode uses 30 seconds. Normal mode uses 20 minutes. With no saved contact the start button shows "ضيفي جهة اتصال واحدة على الأقل" and opens /contacts, the same rule as the settings and the onboarding screens.
2. The app shows `/trip` with the map and the countdown.
3. If the user taps "وصلت بالسلامة", the trip ends and the app returns to `/`.
4. When the countdown reaches zero, the app schedules a local notification for that moment. Tapping it opens `/arrival-check`. The app also goes there directly if it is open when the timer ends.
5. On `/arrival-check`, the user taps "أيوه، وصلت" to end the trip, or waits. After 59 seconds with no answer, the app opens `/escalation`. The demo switch on `/` (وضع التجربة) or a build with `--dart-define=DEMO_MODE=true` uses 8 seconds, and the screen reads the same value.
6. On `/escalation`, each contact has two buttons: واتساب and رسالة SMS. The main button sends to the first contact on the preferred channel: WhatsApp when there is internet, SMS when there is none. Every button opens the other app with a ready message. A contact that opened gets a check mark, and "رجوع لجهات الاتصال" on the ready screen shows the list again for the next contact. The app does not send anything by itself.
7. SOS: the user holds the SOS button on `/trip` for 3 seconds. A finger that moves does not cancel the hold, and a screen reader can activate the button. SOS opens `/escalation` with `isSos`, so the SOS text shows.

## Screen details

### `/arrival-check` (05)

- Title: "انتِ كويسة؟"
- Main button: "أيوه، وصلت"
- Secondary button: "لسه في الطريق · زوّدي الوقت"
- Bottom strip: "هنفتحلك شاشة التنبيه بعد ٥٩ ثانية". Demo mode (`وضع التجربة` or `DEMO_MODE=true`) shows ٨.

### `/escalation` (08, temporary layout)

- Title: "محتاجين نطمّن عليكي"
- Location line: "جاري تحديد الموقع...", then "الموقع جاهز" or "الموقع مش متاح".
- Every send button shows "جاري تحديد الموقع…" and does nothing until the
  location is known or the 8 second limit is over. Then the buttons work, and
  the message goes without a link when there is no location.
- One row per contact with two buttons: "واتساب" and "رسالة SMS". The
  preferred channel is filled.
- Main button: "إرسال على واتساب" or "إرسال برسالة SMS", for the first contact
  on the preferred channel.
- Secondary button: "نسخ الرسالة"
- Text button: "إنهاء"
- The footer pill "مفيش إرسال تلقائي، انتي اللي بتدوسي إرسال" is not on the
  screen in this build. The copy rule still holds: nothing is sent by the app.

**Messages-opened screen** (same route, after WhatsApp or the messages app
opens):

- Title: "الرسالة جاهزة في الرسائل". After WhatsApp opens: "الرسالة جاهزة في واتساب".
  In SOS mode: "رسالة الاستغاثة جاهزة في الرسائل" (or واتساب).
- Subtitle: "افتحي تطبيق الرسائل ودوسي إرسال بنفسك. إحنا مش بنبعت حاجة عنك."
  (the app name changes with the channel)
- Card: "الرسالة لـ {contact name}", the number, then the message text.
- Buttons: "افتحي الرسالة تاني" (opens the same app again), "رجوع لجهات الاتصال"
  (shows the contact list again) and "الرجوع للرئيسية" (ends the alert).
- Pill: "الرسالة جاهزة، والإرسال بإيدك"
- The screen only shows when the app really opened. When it does not open, the
  alert screen stays and says "تعذر فتح الرسائل" or "واتساب مش متاح على الموبايل ده".

### `/escalation` in SOS mode

- Title: "طلب استغاثة"
- Same buttons and the SOS message text. The arrival-timeout text is never used
  here.

### `/onboarding` (O1, O2, O3)

- Three pages in one `PageView`, with three dots at the bottom.
- Page one (O1): "طمّنيني", the shield, and "يلا نبدأ".
- Page two (O2): "اسمك إيه؟", one field, and the note that the name stays on the
  phone. An empty field shows "اكتبي اسمك الأول". The name is saved in Hive.
- Page three (O3): the three numbered steps, then "فهمت، نكمّل". Step three
  says that every contact has two buttons, واتساب and الرسائل, and that she
  presses send herself.
- "تخطّي" is on the top corner. It goes to /permissions and keeps a name she
  already typed.

### `/permissions` (07)

- Three cards, each with a reason, a status ("اتفعّل" or "لسه") and a button.
- "الإشعارات": asks for the notification permission.
- "التنبيه في وقته": asks for the exact alarm permission. The reason says that
  Android can delay the end-of-trip reminder by about 30 seconds without it. If
  she says no, the app still schedules the reminder, but the phone may delay it.
- "الموقع": asks for the location permission.
- "التالي" goes to `/contacts`. Nothing here blocks the app.

### `/contacts` (06)

- Title: "جهات الاتصال". Up to 3 contacts, typed by her: name and mobile number.
- The app does not read the phone book. There is no contacts permission, and no
  text may say or hint that the app reads contacts.
- "+ إضافة جهة اتصال" opens a form. A bad number shows
  "اكتبي رقم موبايل مصري، زي ٠١٠١٢٣٤٥٦٧٨".
- Tapping a row edits it. The trash button deletes it.
- "حفظ" with no contact shows "ضيفي جهة اتصال واحدة على الأقل" and stays here.
- The screenshot shows a list of phone contacts with checkboxes. That list is
  replaced by the contacts she types, because the app has no contacts permission.

### `/settings` (04)

Reached from the gear on `/`. Title: "الإعدادات", subtitle "خلي طمنيني على موبايلك".

- Row "اسمك": shows the saved name, or "اكتبي اسمك" when it is empty. Tap
  opens a bottom sheet with one field, so the keyboard never clips it. An empty
  field shows "اكتبي اسمك الأول". The name is saved with
  `SettingsStore.setUserName`.
- Card "جهات الاتصال": up to 3 saved contacts, in the same form as `/contacts`
  (`showContactForm`). Tap a row to edit it. The trash button deletes it. The
  last contact cannot be deleted: "لازم يفضل عندك جهة اتصال واحدة على الأقل".
- Card "طريقة الإرسال": read-only. "لكل جهة اتصال زرارين: واتساب والرسائل.
  واتساب محتاج نت، والرسائل بتشتغل من غير نت. انتي اللي بتختاري وتدوسي إرسال
  بنفسك."
- Card "مكالمة وهمية":
  - Row "اسم المكالمة الوهمية", subtitle "اللي هتظهر على الشاشة", with the
    current name (default "ماما"). Tap opens a bottom sheet with one field.
    The name must be non-empty and at most 20 characters. An empty name shows
    "اكتبي اسم للمكالمة". Saved with `SettingsStore.setFakeCallName`.
  - Row "الصوت والاهتزاز", subtitle "رنّة وهزّة المكالمة", one toggle, on by
    default. It controls the ringtone and the vibration together. Saved with
    `SettingsStore.setFakeCallSound`.
- Card "المظهر": three choices in one row, "فاتح", "داكن", and "زي الموبايل".
  The current one is filled with the main rose. Saved with
  `SettingsStore.setThemeMode`, and the app changes at once.
- Footer: "التغييرات بتتحفظ أول بأول".
- No automatic sending option, and no fake-call option that sends anything.
- The screen keeps its route while the trip is idle or confirmed.

### `/trip` (02)

- No map in the current build.
- SOS hint under the button: "اضغطي مطوّلاً ٣ ثواني"
- Button "مكالمة وهمية" between the SOS block and "وصلت بالسلامة": full
  width, 52 high, solid soft-pink fill (`surfaceTint`) with dark rose text
  (`primaryDark`, about 6:1 contrast), 16 sp semibold, and a phone icon beside
  the label. It opens `/fake-call` over the trip.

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

- A SIMULATED call. It uses no telephony, sends nothing, changes no trip, and
  triggers no alert. The caller name comes from the settings (default "ماما").
- The look follows `design/reference/`: a flat purple gradient (deep purple at
  the top, magenta at the bottom), white text, and a large round avatar with
  the first letter of the name. The reference image itself is never shown in
  the app, and `design/reference/` stays out of git.
- Ringing screen: "مكالمة واردة", the avatar circle, the name large (30 sp),
  "موبايل" under it (17 sp), and two big round buttons (76) at the bottom:
  green "رد" with a phone icon, and red "رفض" with an end-call icon. The
  green button sits on the right.
- The phone ringtone plays in a loop with a repeating vibration when the
  setting is on. The volume follows the phone ring volume, so a phone on
  silent stays silent. The ring stops on answer, on decline, on leaving the
  screen, and when the app goes to the back.
- Answering shows the in-call screen on the same gradient: the caller name,
  "موبايل", a timer (mm:ss, counted from the answer time), and a red end-call
  button "إنهاء". Ending the call, or declining it, goes back to the trip.
- There is no real ringtone claim in the UI and no audio package.

## SMS messages

- Main text: "أنا {name}، مشواري خلص ومأكدتش إني وصلت. اتصلي بيا، ولو ما رديتش شوفي موقعي."
  The maps link follows on its own line.
- When the name is empty, the text starts with "مشواري خلص ومأكدتش إني وصلت. اتصلي بيا، ولو ما رديتش شوفي موقعي."
- SOS text: "أنا {name}، دوست زرار الاستغاثة وأنا محتاجة مساعدة دلوقتي. اتصلي بيا فوراً، ولو ما رديتش شوفي موقعي." then the maps link.
- SOS short SMS: "محتاجة مساعدة. اتصلي بيا." then the maps link. It stays in one SMS segment with a five-decimal link. The name is dropped first when the whole text is over 70 characters.
- Short SMS: "أنا {name}، مأكدتش وصولي. اتصلي بيا." then the maps link.
- The short SMS keeps the name only when the whole text stays inside one
  segment (70 characters). A long name is dropped, so the text never splits.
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
