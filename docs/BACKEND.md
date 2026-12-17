# Backend

**The app uses no server.** It needs no account, no key and no internet connection.

## Why

The earlier version depended on six outside services. When the Bible server went offline,
the Bible, the audio and new questions all stopped. A morning alarm has to work every day.

## What exists

| Service | Was used for | Used by the app now |
|---|---|---|
| Supabase | Sign-in, sync, community, push | No. Still running, with its data untouched |
| Railway (Ethiopian Bible API) | Bible text, questions, audio | No. Offline when checked on 2026-12-16 |
| Gemini, Mistral | Writing questions and devotionals | No |
| Resend | Accountability email | No |
| Apple push | Notifications | No |
| Apple Developer, App Store Connect | Signing and release | Yes, for release only |
| GitHub | Source code | Yes |

`supabase/` keeps the database history and the two server functions, so the live project
can still be understood and rebuilt.

## The rule when a server is needed again

Groups will need one. Use **one Supabase project for everything**: sign-in, data, files and
server functions. Do not add a second host.

1. Use the existing Scripture Unlock project.
2. Any AI or email key lives in that project's function secrets, never in the app.
3. Every function checks who is calling and who they are allowed to reach. The two old
   ones, `send-push` and `accountability-email`, do not check the recipient. Fix or delete
   them before using them.
4. The alarm, the reading and the Bible must keep working with no connection.
5. An app with accounts must also offer account deletion, and reporting and blocking if
   people can write to each other. Apple requires both.

Logins and owners are kept in the owner's private notes, not here, because this repository
is public.
