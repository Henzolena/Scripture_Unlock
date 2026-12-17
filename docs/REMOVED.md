# What was removed

The earlier version had 72 Swift files and tried to do a lot at once. These parts were taken
out so the app does one thing well. All of it is safe in Git at commit `54efe83`.

| Removed | Why |
|---|---|
| Sign-in, cloud sync, profile and photo | Nothing left in the app needs an account. Sync could also delete alarms. |
| Community, study rooms, leaderboard | Planned to return as simple groups in a later release |
| Verse packs, daily practice, mastery, achievements | Replaced by one daily reading and a day count |
| AI quiz, question writer, study guides | Questions are now fixed and tied to a verse |
| Verse of the day and Bible audio | Came from the server that went offline |
| Partner email and push | No server |
| Snooze penalty | Made mornings harder to understand |
| Notes on verses | Saving a verse stays. Notes can return if people ask. |
| Non-English Bibles | Verse numbering is wrong. See [CONTENT.md](CONTENT.md). |

To look at an old file, or bring one back:

```bash
git show 54efe83:Scripture_Unlock/Services/CommunityService.swift
```

## Effect on people who update

Their alarms and days read are kept. Anything stored only in the old cloud account, such as
bookmarks, notes and study rooms, is no longer shown. It has not been deleted from Supabase.
