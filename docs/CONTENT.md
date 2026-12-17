# Bible text and questions

## The Bible

`Resources/Bible/bible.sqlite` holds the King James Version: 66 books and 31,102 verses.

| Table | Columns |
|---|---|
| `book` | number, name, chapters |
| `verse` | translation, book, chapter, verse, text |

To rebuild it:

```bash
python3 tools/build_bible.py /path/to/Ethiopian-Bible-Api/data/english.json
```

The source file dropped 6 verses, split others and left margin notes in the text.
`tools/kjv_repairs.json` replaces the affected chapters with the King James text read from
bolls.life on 2026-12-16. The build stops unless there are exactly 31,102 verses.

**Rights:** the King James Version is in the public domain in the United States. In the
United Kingdom it is covered by Crown rights, so check before selling there.

## Other translations

A translation needs two things before it goes in: written permission or public domain
status, and verse numbering that matches.

| Translation | State |
|---|---|
| Berean Standard Bible (modern English) | Public domain. A good replacement for the King James. Not downloaded yet. |
| NIV | Copyrighted. Not to be used without a licence. |
| Amharic | **Not ready.** 283 of 1,189 chapters have a different verse count from the English. John 3:16 shows 3:18. Rights not confirmed. |
| Tigrinya | **Not ready.** 557 of 1,189 chapters differ. John 3:16 shows 3:17. Rights not confirmed. |
| Oromo | **Not ready.** 15 chapters differ and some text has stray symbols. Rights not confirmed. |

## Readings and questions

`tools/passages_source.py` has 30 readings with 3 questions each. Edit that file, then run:

```bash
python3 tools/build_passages.py
```

Each question names the verse that answers it and the exact words that prove it. The build
stops if those words are not in the verse, and the app's tests check it again.

That proves an answer is in the text. It does not prove the question is fair or well put.
**The questions were drafted by an AI tool and need a person who knows the Bible to read
them before release.**

Everyone sees the same reading on the same date. After 30 days it starts again.
