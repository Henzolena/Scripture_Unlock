# Bible text and questions

## The Bible

`Resources/Bible/bible.sqlite` holds three translations, all public domain:

| Code | Translation | Verses | Notes |
|---|---|---|---|
| `bsb` | Berean Standard Bible | 31,086 | **The default.** Modern, easy English. Leaves out 16 disputed verses (Matthew 17:21 and others), as most modern Bibles do; the reader skips those numbers. |
| `web` | World English Bible | 31,098 | Modern English. Leaves out 5 disputed verses (Luke 17:36 and others) and, like many modern Bibles, puts Romans 16:25-27 at 14:24-26. |
| `kjv` | King James Version | 31,102 | Offered in Me > Settings > Bible. |

The choice is kept under the `bibleTranslation` key (`Bible.Translation`). Saved verses are
stored by place, so they show in whichever translation is chosen.

| Table | Columns |
|---|---|
| `book` | number, name, chapters |
| `verse` | translation, book, chapter, verse, text |

To rebuild it:

```bash
python3 tools/build_bible.py /path/to/Ethiopian-Bible-Api/data/english.json /path/to/bsb.txt /path/to/eng-web_vpl.txt
```

`bsb.txt` is the official file from https://bereanbible.com/bsb.txt (downloaded 2026-12-17,
4.3 MB). `eng-web_vpl.txt` is inside https://ebible.org/Scriptures/eng-web_vpl.zip (2020 stable
text, downloaded 2026-12-17, 5.3 MB); its deuterocanonical books are skipped. Neither file is
kept in the repo.

The source file dropped 6 verses, split others and left margin notes in the text.
`tools/kjv_repairs.json` replaces the affected chapters with the King James text read from
bolls.life on 2026-12-16. The build stops unless there are exactly 31,102 verses.

**Rights:** the Berean Standard Bible was placed in the public domain on 30 April 2023
(https://berean.bible/licensing.htm); any use is allowed, and the name may be used while the
text is unchanged. The World English Bible is public domain; "World English Bible" is a
trademark of eBible.org, and the name may only be used while the text is unchanged (see
eng-web_about.htm in the download). The King James Version is in the public domain in the United States. In
the United Kingdom it is covered by Crown rights, so check before selling there.

## Other translations

A translation needs two things before it goes in: written permission or public domain
status, and verse numbering that matches.

| Translation | State |
|---|---|
| NIV | Copyrighted by Biblica. Not to be used without a licence. Henok asked for it on 2026-12-17; see [NIV_LICENCE.md](NIV_LICENCE.md), including the YouVersion Platform route. The copy in the Ethiopian-Bible-Api project was taken from bolls.life and gives no right to publish it. |
| Amharic | **Not ready.** 283 of 1,189 chapters have a different verse count from the English. John 3:16 shows 3:18. Rights not confirmed. |
| Tigrinya | **Not ready.** 557 of 1,189 chapters differ. John 3:16 shows 3:17. Rights not confirmed. |
| Oromo | **Not ready.** 15 chapters differ and some text has stray symbols. Rights not confirmed. |

## Readings and questions

`tools/passages_source.py` has 30 readings with 3 questions each. Edit that file, then run:

```bash
python3 tools/build_passages.py
```

Each question names the verse that answers it and the exact words that prove it, once in the
BSB and once in the KJV. Questions and answers are in plain modern English and must be true
in both. The build stops if either proof is not in its verse, and the app's tests check it
again.

That proves an answer is in the text. It does not prove the question is fair or well put.
**The questions were drafted by an AI tool and need a person who knows the Bible to read
them before release.**

Everyone sees the same reading on the same date. After 30 days it starts again.

## Reading plans

Me > Settings > Daily reading chooses what the alarm and the Today screen open
(`ReadingPlan`, kept under the `readingPlan` key):

| Plan | Days | Each day |
|---|---|---|
| Favourite passages (default) | 30 | One of the passages above, with its written questions |
| The whole Bible in a year | 365 | 3 or 4 chapters, Genesis to Revelation |
| The whole Bible, a chapter a day | 1,189 | One chapter |
| The New Testament | 260 | One chapter |
| The four Gospels | 89 | One chapter |
| Psalms and Proverbs | 181 | One chapter |

Plans count days read, not calendar days: a missed day waits, so no chapter is skipped. A day
finished today stays today's reading until midnight, so "Read again" and a second alarm show
the same chapters. After the last day the plan starts again. Progress is kept under
`plan.<name>.next` and `plan.<name>.doneOn`, and can be reset by swiping the plan.

### Missing-word questions

Plan days have no written questions. `MissingWord` takes a verse from what was just read,
hides one word and offers four choices. The hidden word is lower case (so never a name or
LORD), at least five letters, and not a common joining word. The three wrong choices are other
words from the same reading that do not appear in that verse, so only one choice fits. The
tests run this on every chapter of all three Bibles. If a reading is too short to give a
question, finishing it is enough.
