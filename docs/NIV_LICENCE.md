# Getting the NIV into the app

The NIV belongs to Biblica. The free allowance covers quoting up to 500 verses, not shipping the
whole Bible in an app, so Scripture Unlock needs written permission before it can include the NIV.
Until then the app ships the Berean Standard Bible (default) and the King James Version, both
public domain. The NIV text in the Ethiopian-Bible-Api project came from bolls.life and gives no
right to publish it.

## Where to apply

| Use | Who decides | Form |
|---|---|---|
| Commercial, US and Canada | HarperCollins Christian Publishing | https://www.harpercollinschristian.com/permissions/ |
| Non-commercial, or outside North America | Biblica | https://www.biblica.com/permission-request-form/ |
| UK, EU and EFTA | Hodder & Stoughton (Biblica's partner) | via Biblica |

Biblica's guidance (https://www.biblica.com/permissions/) says an app needs either an Express
License, if the use qualifies, or a Standard Publishing License. A full licence can take about
4 to 6 weeks. They ask for documents proving the legal entity, and incomplete requests are not
considered. No public price list was found, so ask about fees and royalties in the request.

The app is sold worldwide, so it is likely a commercial use in the US. Send the HarperCollins
form and ask Biblica which licence fits; one of them will redirect if needed.

## What to have ready

- Legal entity: Ennoic (formerly Go Robale), with its registration document.
- Contact: Henok Robale, support@ennoic.io.
- App: Scripture Unlock for iPhone and iPad, App Store, worldwide. Free to download, no ads,
  no account, no data collected.
- Use: the full NIV text stored inside the app, read offline. Shown with the NIV copyright
  notice on every chapter and in the settings. The text is not exported or sent anywhere;
  users can copy or share single verses, which go out with the reference and "(NIV)".
- Size of use: the whole Bible (31,102 verses), offered beside the BSB and KJV.
- Expected users in the first year: an honest estimate.
- Start date: as soon as the licence allows; the app is already on sale with other translations.

## Draft request

> Hello,
>
> I'm Henok Robale of Ennoic. We make Scripture Unlock, an alarm clock for iPhone and iPad that
> wakes people to a short Bible reading and a few questions about it. It is free on the App
> Store worldwide, with no ads, no accounts and no data collection.
>
> We would like to include the full text of the New International Version inside the app, read
> offline, as an option beside the Berean Standard Bible and the King James Version. Each
> chapter would carry the NIV copyright notice, and verses that people share would include the
> reference and "(NIV)". The text would not be exported or made available to other apps.
>
> Could you tell us which licence fits this use (an Express License or a Standard Publishing
> License), what fees or royalties apply, and what you need from us? We can send our company
> registration and any other documents you need.
>
> Thank you,
> Henok Robale
> Ennoic, support@ennoic.io

## Another route: YouVersion Platform

YouVersion Platform (https://platform.youversion.com/) gives apps a free key to an API and a
Swift package for over a thousand Bible versions, and its developer overview says that
includes the NIV. Each version is available only after the app's organisation accepts that
publisher's licence in the Platform portal, so the NIV still depends on Biblica's terms there.
That may be quicker than a direct licence, but it was not tried.

It does not fit the alarm as the app is built today. The caching guide
(https://developers.youversion.com/guides/caching, read 2026-12-17) says not to store Bible text
permanently or download Bibles in bulk, so the text is fetched over the internet when shown.
A morning alarm must work offline, and the App Store label says "Data Not Collected"; using the
API would need the internet and a fresh look at that label. The Platform terms, version list and
support pages load only in a browser and were not read.

A fit that keeps the alarm safe: keep the bundled BSB, WEB and KJV for the alarm and offline
reading, and offer the NIV (and other licensed versions, perhaps an Amharic one) online only, in
the Bible tab. Before building it: open a Platform account, check which versions the key can
use, read the terms, and confirm what the app must send and show.

## When the licence arrives

1. Add the NIV rows with `translation = 'niv'` in `tools/build_bible.py`, from a source the
   licence names. Check the verse numbering (see [CONTENT.md](CONTENT.md)).
2. Add `.niv` to `Bible.Translation`, with the exact copyright notice the licence requires.
3. Add NIV proofs to every question in `tools/passages_source.py`, or confirm the answers hold.
4. Decide with Henok whether NIV becomes the default.
