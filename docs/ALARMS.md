# Alarms

`AlarmCenter` holds the rules. `AlarmSystem` is a thin layer over AlarmKit. The tests use a
stand-in for that layer, so the rules are tested without a phone.

## Two slots per alarm

| Slot | Holds |
|---|---|
| The alarm's own ID | The weekly or one-time alarm. Nothing else ever uses it. |
| `followUpID(alarm.id)` | A snooze, or a reminder to come back and finish |

Each slot also has three **backups** (`backupID`) that ring one, two and three minutes later.
See "The power button" below.

The earlier version used one ID for both, so leaving the quiz replaced the weekly alarm.

## What happens

1. **It rings.** iOS shows the alarm, even in silent mode. The buttons are the stop button and Snooze.
2. **Stop** opens the app on "Start reading". The sound carries on inside the app.
   Opening the app from its icon while it rings does the same.
3. **Any touch** makes it quiet. After 60 seconds without a touch the sound returns.
4. **Leaving early** (or pressing the power button here) rings again after 15 seconds, then 1 minute, then 3. After that it stops.
   Coming back cancels the reminder. If it hadn't rung yet, that exit doesn't count.
5. **Finishing** clears the reminder and marks the day as read. A one-time alarm turns itself off.
6. **"I can't read today"** stops everything after one confirmation. Nobody is ever trapped.

**Snooze** lasts 5 minutes and is a real alarm. The limit is set per alarm (off, 1, 2 or 3)
and starts fresh each time the alarm rings.

## The power button

Pressing the iPhone's power button on the lock screen silences an alarm **without telling the
app**. Apple confirms this: https://developer.apple.com/forums/thread/807710. Seen on an
iPhone 13 Pro Max with iOS 27.2.1 on 2026-12-16. The app is not running then, so it can't react
at once. These stop it from skipping the reading:

- **Backups ring after one, two and three minutes.** iOS sets weekly alarms to the minute, so
  one minute is the shortest. Starting to read or snoozing cancels them for that day. After
  the third, nothing more rings.
- **If the app is on screen when the alarm rings**, `alarmChanges` takes it straight to the reading.
- **Opening the app within 15 minutes** of a silenced ring goes to the reading.

For a weekly alarm the backups are weekly too, so they work even if the app isn't opened for days.
After a reading, today is left out until the next time the app opens.

Checked on a locked iPhone 14 in silent mode, with iOS 27.2.1, on 2026-12-17: the power button silenced a 12:10
alarm, and it rang again at 12:11, 12:12 and 12:13. Stopping the 12:13 ring opened "Time to read".
Snooze at 12:21 rang again at 12:26, and stopping that ring opened the reading too.
Leaving the reading on a third exit rang again after 3 minutes, as set. The 15-second wait was
only seen in the simulator.

## Each time the app opens

`checkAll` turns off one-time alarms that have passed, sets again any alarm iOS has lost,
sets any missing backups, and removes leftovers. Working alarms are left alone, except once after an app update.

## Things to know

- On iOS 27 the locked iPhone shows a large **Snooze** button and **slide to stop**. iOS draws
  both and ignores the "Read" label the app gives the stop button. Sliding opens the reading.
- The alert uses AlarmKit's older `stopButton:` initialiser on purpose. The newer one is
  missing from early iOS 26.1 and stops the app from opening. This is the one build warning.
- Sounds are `.caf` files in the app, made by us with `tools/make_tones.py` (no licence
  needed). Each must be under 30 seconds, or iOS plays
  its default sound instead. A test checks this.
- The iOS 26.1 simulator (build 23B5059e) fires alarms on time but does not draw the alarm
  screen. Open the app from its icon to carry on. Test the lock screen on a real iPhone.
- The app has no background modes and sends no notifications.
