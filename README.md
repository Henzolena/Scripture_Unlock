# Scripture Unlock

An iPhone alarm that wakes you to a short Bible reading. It rings, you read a few verses,
you answer a question or two, and the day starts.

- **Three tabs:** Today, Bible, Me.
- **Three Bibles, all public domain:** Berean Standard Bible (default), World English Bible and
  King James Version.
- **Daily reading:** 30 favourite passages with written questions, or a plan through the whole
  Bible (in a year, or a chapter a day), the New Testament, the Gospels, or Psalms and Proverbs.
  Plan days ask "which word is missing?" questions made from the chapters just read.
- **Verse tools:** select several verses at once to highlight them in four colours, write a
  note, save, copy, share as a picture, or compare the three Bibles.
- **No account and no server.** The Bible and the questions are inside the app.
- **iOS 26.1 or later**, because it uses Apple's AlarmKit to ring in silent mode and Focus.

## Run it

1. Open `Scripture_Unlock.xcodeproj` in Xcode 26.2 or later.
2. Choose an iPhone or a simulator and press Run.

There are no keys to set up and no packages to download.

Run the tests with:

```bash
xcodebuild test -project Scripture_Unlock.xcodeproj -scheme Scripture_Unlock -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:Scripture_UnlockTests
```

## Documentation

| Read this | To learn |
|---|---|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | How the app is laid out, what it stores, and where a change belongs |
| [docs/ALARMS.md](docs/ALARMS.md) | How ringing, snooze and "come back and finish" work |
| [docs/CONTENT.md](docs/CONTENT.md) | Where the Bible text and questions come from, and how to add more |
| [docs/BACKEND.md](docs/BACKEND.md) | Which services exist, which are unused, and the plan for one central backend |
| [docs/REMOVED.md](docs/REMOVED.md) | Features taken out, and how to get their code back |
| [docs/RELEASE.md](docs/RELEASE.md) | What to check before TestFlight and the App Store |
| [docs/APP_STORE.md](docs/APP_STORE.md) | The App Store text, privacy answers and notes for App Review |
| [docs/NIV_LICENCE.md](docs/NIV_LICENCE.md) | How to apply for an NIV licence, and what to change in the app once it arrives |

This repository is public. Never put account emails, keys or passwords in it.
