# Architecture

SwiftUI and SwiftData, with no outside packages. 30 Swift files, about 3,200 lines.

```
App/       ScriptureUnlockApp   starts the app and its storage
           RootView             chooses welcome, ringing alarm, or the three tabs
           AlarmIntents         the two buttons on the ringing alarm
Models/    Alarm, StreakEntry, SavedVerse,
           VerseHighlight, VerseNote           stored on the phone
           Passage, Reading, AlarmTone         read-only content
Services/  AlarmCenter          every rule about what rings and when
           AlarmSystem          the only code that talks to AlarmKit
           AlarmSound           the sound while the app is open on an unfinished reading
           Bible                loads bible.sqlite into memory and reads it
           QuestionRound        asks questions until each is answered
           ReadingPlan          the daily plans and how far each has got
           MissingWord          "which word is missing?" questions for plan days
Views/     Welcome, Today, Reading, Bible, Me
Resources/ Bible/bible.sqlite, Bible/passages.json, Sounds/*.caf
```

## Screens

```
Welcome (first time only): what it does -> time and days -> permission

Today ---- Today's reading -> read -> questions -> done
      \--- Alarms -> alarm editor -> sound
Bible ---- book -> chapter -> tap verses -> highlight, note, save, copy, share, compare
      \--- search
Me ------- days in a row, saved verses, highlights, notes, alarms,
           daily reading, Bible, appearance, privacy

Alarm rings -> "Start reading" -> the same reading flow -> done
```

The alarm and the Today tab share one reading flow, `ReadingFlow`. Change it once and both change.

## What is stored

Everything is on the phone.

| What | Where |
|---|---|
| Alarms, days read, saved verses, highlights, notes | SwiftData, in the default store |
| Last chapter, Bible, reading plan and its progress, appearance, welcome done | UserDefaults |
| A copy of each alarm's settings (`plan-<id>`) | UserDefaults, so snooze works without opening the app |
| The alarm waiting for its reading (`ringingAlarm`) | UserDefaults, ignored after 2 hours |

`Alarm` and `StreakEntry` keep the names and fields used by version 1.0 (12), so people who
update keep their alarms and days. `VerseHighlight` and `VerseNote` are new models added beside
the old ones, so a 1.0 (14) store opens without a migration and keeps its saved verses.
`UpgradeTests` proves both. If you rename a stored field,
run that test.

## House rules

- One main action per screen.
- Plain words. No feature names the reader has to learn.
- Standard iOS controls and text styles, so large text, VoiceOver and dark mode work.
- A failure the user should know about is shown to them, with the fix.
- New data on the phone needs a line in this table, in `PrivacyView` and in `docs/privacy.html`.

## Verse tools

In the Bible, tapping a verse selects it, and tapping more verses adds them. The panel at the
bottom acts on the whole selection: four highlight colours (tap the same colour again, or the
crossed-out circle, to remove it), a note, save, copy, share and compare.

- Marks made in one go share one time, so Me shows them as one passage ("Psalm 23:1-2, 4").
  `MarkGroups` does the grouping.
- A note belongs to the verses selected when it was written. "Edit note" appears only when the
  selection is inside an existing note; select more than that and Note starts a new one.
- Share makes a 1080-pixel picture of the verses (`VerseCard`) or plain text. Saving the picture
  to Photos asks permission the first time (`NSPhotoLibraryAddUsageDescription`).
- Compare shows the selected verses in every Bible the app has.
