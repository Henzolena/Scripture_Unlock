# Release

## Before TestFlight

- [ ] Tests pass.
- [ ] Raise the build number in Xcode. The last build sent was 1.0 (12).
- [x] On a real iPhone, with it locked and in silent mode: the alarm rings with the chosen
      sound, snooze rings again after 5 minutes, and finishing the reading stops it.
      Passed on an iPhone 14, iOS 27.2.1, 2026-12-17, with the default sound (Digital Pure).
- [ ] On a real iPhone: leave the reading half way and check that it rings again in 15 seconds.
- [x] On a real iPhone: silence the alarm with the power button and check that it rings again within a minute.
      Passed on an iPhone 14, iOS 27.2.1, 2026-12-17. Repeat if the alarm code changes.
- [ ] Update over the old version and check that alarms are still there.

## Before the App Store

- [ ] A person has read all 90 questions.
- [ ] The licence of each alarm sound is confirmed.
- [ ] A privacy page for this app is online. The address used before shows another
      business's policy.
- [ ] App Store privacy answers: "Data Not Collected".
- [ ] New screenshots.

## Signing

Bundle ID `com.gorobale.Scripture-Unlock`, team `98DPKSGQ2P`, automatic signing in Xcode.
Certificates for release come from fastlane match (`fastlane/Matchfile`). The app asks for no
special permissions from Apple.
