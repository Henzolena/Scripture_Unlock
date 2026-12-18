# Release

## Before TestFlight

- [x] Tests pass for build 14 (BSB as the default, larger iPad layout): 46 of 46, 2026-12-17.
- [x] Raise the build number in Xcode. Now 1.0 (14). The last build sent was 1.0 (13).
- [x] On a real iPhone, with it locked and in silent mode: the alarm rings with the chosen
      sound, snooze rings again after 5 minutes, and finishing the reading stops it.
      Passed on an iPhone 14, iOS 27.2.1, 2026-12-17, with the default sound (Digital Pure).
- [x] Leave the reading half way and check that it rings again in 15 seconds.
      Passed on the iOS 26.1 simulator, 2026-12-17: the follow-up alarm was set as the app
      closed and fired 15.0 seconds later (seen in the system log). Not yet seen on a real
      iPhone; the 1- and 3-minute returns use the same code and passed on the iPhone 14.
- [x] On a real iPhone: silence the alarm with the power button and check that it rings again within a minute.
      Passed on an iPhone 14, iOS 27.2.1, 2026-12-17. Repeat if the alarm code changes.
- [x] Update over the old version and check that alarms are still there.
      Passed on the simulator, 2026-12-17: data saved in the 1.0 (12) format, then build 13
      opened on it. Both alarms kept their time, days, label and sound, the reading days
      were kept, and the welcome screen was skipped. `UpgradeTests` checks the same.

## Before the App Store

- [x] All 90 questions checked, 2026-12-17, and rewritten the same day in plain modern
      English for the BSB: each has a quote that is in its verse in both the BSB and the KJV
      (checked by script), and each answer was read against both texts. A pastor's read is
      still welcome.
- [x] Alarm sounds need no licence. The downloaded sounds were replaced on 2026-12-17 with
      ten made from scratch by `tools/make_tones.py`.
- [x] A privacy page for this app is online: https://ennoic.io/scripture-unlock/privacy
      (since 2026-12-17). Use this address for the App Store's privacy link. The source is
      [privacy.html](privacy.html). If it changes, copy it to
      `public/scripture-unlock/privacy.html` in the Ennoic website project and publish that.
- [x] Price free ($0.00). Available in 174 countries or regions, not China mainland, which
      would need a security assessment and an AI-content filing (set 2026-12-17).
- [x] App Store privacy answers: "Data Not Collected", with the privacy policy URL. Published
      2026-12-17 after checking build 14 has no network code.
- [x] Content Rights: yes, third-party content (the BSB and KJV, both public domain) with the
      necessary rights. Age rating questions brought up to date (new ones all "No"); still 4+.
- [ ] Digital Services Act trader details (App Compliance page), needed for the EU.
- [x] Listing text, review notes and categories from [APP_STORE.md](APP_STORE.md) pasted in.
      Description and keywords updated for the BSB on 2026-12-17.

## Build 1.0 (14)

**Submitted for review on 2026-12-17.** Set to release automatically once Apple approves it.

Uploaded to App Store Connect on 2026-12-17 and attached to version 1.0 in place of build 13
(13 had the King James as the only Bible). Archived and exported for the App Store on 2026-12-17 from branch `redesign/simple-app`.
The archive is in Xcode's Organizer (Window > Organizer > Archives). To send it, choose it
and press **Distribute App > App Store Connect**. Then add it to the version in App Store
Connect and submit for review. Testers on TestFlight will get a very different app (no
account), so tell them first.
- [x] New screenshots: six for iPhone (1320 x 2868) and six for iPad (2064 x 2752), in
      `fastlane/screenshots/en-US`. Git ignores them, so they are only on the Mac that made
      them. Made 2026-12-17 with sample data on build 14, dark appearance, and uploaded to App
      Store Connect the same day. Retake them if a pictured screen changes.

## Signing

Bundle ID `com.gorobale.Scripture-Unlock`, team `98DPKSGQ2P`, automatic signing in Xcode.
Certificates for release come from fastlane match (`fastlane/Matchfile`). The app asks for no
special permissions from Apple.

The business is now called Ennoic, but keep the old name in the bundle ID. Apple treats a new
ID as a different app, so people with the current one would stop getting updates.
