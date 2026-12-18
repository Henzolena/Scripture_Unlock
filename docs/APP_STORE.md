# App Store listing

Text to paste into App Store Connect for version 1.0. Every line describes what the app
really does today. Change this file and the listing together.

## App information

| Field | Value |
|---|---|
| Name (30) | Scripture Unlock |
| Subtitle (30) | Wake up to a Bible reading |
| Primary category | Reference |
| Secondary category | Lifestyle |
| Age rating | 4+ (answer "None" to every content question) |
| Privacy policy URL | https://ennoic.io/scripture-unlock/privacy |
| Support URL | https://ennoic.io/contact |
| Copyright | 2026, then the seller name on the Apple account |

## Version 1.0

**Promotional text (170)**

Start the day in Scripture. Your alarm rings, you read a short passage, answer a few
questions, and the day begins.

**Keywords (100)**

```
bible,alarm,devotional,scripture,bsb,kjv,morning,verse,daily,reading,christian,prayer,quiet time
```

**Description**

```
Scripture Unlock is an alarm clock that wakes you to a short Bible reading.

When your alarm rings, the app opens on today's passage. Read a few verses, answer
some questions about what you read, and the alarm is done. If you leave before you
finish, it rings again to call you back.

ONE SHORT READING A DAY
Thirty well-loved passages, from Genesis to Revelation, each with simple questions
that check you understood what you read.

AN ALARM YOU CAN RELY ON
Built on Apple's alarm system, so it rings in silent mode and through Focus, like the
Clock app. Snooze if you need to. Choose from ten alarm sounds.

THE WHOLE BIBLE, OFFLINE
The whole Bible is inside the app, in the Berean Standard Bible, a clear modern
translation, or the King James Version. Read any chapter, save the verses that speak to
you, and come back to them later.

SEE YOUR DAYS ADD UP
Each day you read is marked on your week, and your days in a row are counted.

PRIVATE BY DESIGN
No account. No ads. Nothing about you is collected or sent anywhere. Everything stays on
your device.

Requires iOS 26.1 or later.
```

**What's new (for updates after 1.0)**

```
A simpler app: three tabs, no account, and the whole Bible inside the app. Alarms are more
reliable and ring again if you leave before finishing your reading. New alarm sounds.
```

## App privacy

Answer **"No, we do not collect data from this app."** That gives the label "Data Not
Collected". This is true because the app has no network code, no analytics and no
third-party SDKs (checked in the built app with `nm`). If that ever changes, these answers,
`PrivacyView`, `docs/privacy.html` and the live privacy page must change first.

## Notes for App Review

```
No account or sign-in is needed.

The app uses AlarmKit to set alarms. Allow alarms when asked on first launch.

To hear an alarm quickly: on Today, tap "Next alarm" (or add one with +), then tap
"Test the sound". It rings in about 10 seconds. To see the reading and its questions, tap "Read now"
on Today.

"I can't read today" on the ringing screen stops the alarm without reading.
```

## Screenshots

Six for iPhone 6.9" (1320 x 2868) and six for iPad 13" (2064 x 2752), in
`fastlane/screenshots/en-US` on the Mac that made them (Git ignores the folder).
Upload them in the order of their file names.
