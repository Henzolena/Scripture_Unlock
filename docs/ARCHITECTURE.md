# Architecture

SwiftUI and SwiftData, with no outside packages. 23 Swift files, about 2,000 lines.

```
App/       ScriptureUnlockApp   starts the app and its storage
           RootView             chooses welcome, ringing alarm, or the three tabs
           AlarmIntents         the two buttons on the ringing alarm
Models/    Alarm, StreakEntry, SavedVerse      stored on the phone
           Passage, AlarmTone                  read-only content
Services/  AlarmCenter          every rule about what rings and when
           AlarmSystem          the only code that talks to AlarmKit
           AlarmSound           the sound while the app is open on an unfinished reading
           Bible                loads bible.sqlite into memory and reads it
           QuestionRound        asks questions until each is answered
Views/     Welcome, Today, Reading, Bible, Me
Resources/ Bible/bible.sqlite, Bible/passages.json, Sounds/*.caf
```

## Screens

```
Welcome (first time only): what it does -> time and days -> permission

Today ---- Today's reading -> read -> questions -> done
      \--- Alarms -> alarm editor -> sound
Bible ---- book -> chapter -> tap a verse to save, copy or share
      \--- search
Me ------- days in a row, saved verses, alarms, appearance, privacy

Alarm rings -> "Start reading" -> the same reading flow -> done
```

The alarm and the Today tab share one reading flow, `ReadingFlow`. Change it once and both change.

## What is stored

Everything is on the phone.

| What | Where |
|---|---|
| Alarms, days read, saved verses | SwiftData, in the default store |
| Last chapter, appearance, welcome done | UserDefaults |
| A copy of each alarm's settings (`plan-<id>`) | UserDefaults, so snooze works without opening the app |
| The alarm waiting for its reading (`ringingAlarm`) | UserDefaults, ignored after 2 hours |

`Alarm` and `StreakEntry` keep the names and fields used by version 1.0 (12), so people who
update keep their alarms and days. `UpgradeTests` proves it. If you rename a stored field,
run that test.

## House rules

- One main action per screen.
- Plain words. No feature names the reader has to learn.
- Standard iOS controls and text styles, so large text, VoiceOver and dark mode work.
- A failure the user should know about is shown to them, with the fix.
- New data on the phone needs a line in this table, in `PrivacyView` and in `docs/privacy.html`.
