#!/usr/bin/env python3
"""Build the offline Bible that ships inside the app.

Input : english.json from the Ethiopian-Bible-Api project (King James Version,
        public domain), shaped {"books": [{"number": 1, "chapters": [[verse, ...]]}]}
Output: Scripture_Unlock/Resources/Bible/bible.sqlite

Usage : python3 tools/build_bible.py <path to english.json>

The source drops or splits verses in some chapters (Matthew 2:16 is missing, for example)
and leaves margin notes in others. `kjv_repairs.json` replaces those chapters with the
King James text from bolls.life, read on 2026-12-16.

The source marks words the translators supplied as {was}, and margin notes as
{the light from...: Heb. between ...}. Supplied words are kept, notes are dropped.

To add another translation, add its rows with a new `translation` code. Check its
rights and its verse numbering first (see docs/CONTENT.md).
"""
import json
import pathlib
import re
import sqlite3
import sys

BOOKS = """Genesis Exodus Leviticus Numbers Deuteronomy Joshua Judges Ruth|1 Samuel|2 Samuel|1 Kings|2 Kings|1 Chronicles|2 Chronicles|Ezra Nehemiah Esther Job Psalms Proverbs Ecclesiastes|Song of Solomon|Isaiah Jeremiah Lamentations Ezekiel Daniel Hosea Joel Amos Obadiah Jonah Micah Nahum Habakkuk Zephaniah Haggai Zechariah Malachi Matthew Mark Luke John Acts Romans|1 Corinthians|2 Corinthians|Galatians Ephesians Philippians Colossians|1 Thessalonians|2 Thessalonians|1 Timothy|2 Timothy|Titus Philemon Hebrews James|1 Peter|2 Peter|1 John|2 John|3 John|Jude Revelation"""


def book_names():
    names = []
    for part in BOOKS.split("|"):
        multi = part[0].isdigit() or part == "Song of Solomon"
        names += [part] if multi else part.split()
    assert len(names) == 66, len(names)
    return names


# Margin notes the source left outside their braces.
STRAY_NOTES = [" before Heb. with", " at the... Heb. at the will, or, purpose",
               " I will...; Heb. By taking away I will make an end",
               " make...; or, fulfil", " fail...; or, fall from"]


def clean(text):
    text = re.sub(r"\s*\{[^{}]*:[^{}]*\}", "", text)   # margin notes
    text = re.sub(r"\s*«[^»]*»", "", text)              # closing notes about each letter
    text = re.sub(r"[{}]", "", text)                    # supplied words: keep the word
    for note in STRAY_NOTES:
        text = text.replace(note, "")
    text = re.sub(r"\s+([,.;:?!])", r"\1", text)
    return re.sub(r"\s+", " ", text).strip()


def main(source):
    root = pathlib.Path(__file__).resolve().parent.parent
    target = root / "Scripture_Unlock/Resources/Bible/bible.sqlite"
    target.unlink(missing_ok=True)
    db = sqlite3.connect(target)
    db.executescript("""
        create table book(number integer primary key, name text not null, chapters integer not null);
        create table verse(translation text not null, book integer not null, chapter integer not null,
                           verse integer not null, text text not null,
                           primary key(translation, book, chapter, verse)) without rowid;
    """)
    data = json.loads(pathlib.Path(source).read_text())
    repairs = json.loads((root / "tools/kjv_repairs.json").read_text())
    for name, book in zip(book_names(), data["books"], strict=True):
        db.execute("insert into book values(?,?,?)", (book["number"], name, len(book["chapters"])))
        for c, verses in enumerate(book["chapters"], 1):
            verses = repairs.get(f"{book['number']}:{c}", verses)
            for v, text in enumerate(verses, 1):
                text = clean(text)
                assert text, (name, c, v)
                db.execute("insert into verse values('kjv',?,?,?,?)", (book["number"], c, v, text))
    db.commit()
    total = db.execute("select count(*) from verse").fetchone()[0]
    assert total == 31102, f"the King James Version has 31,102 verses, found {total}"
    db.execute("vacuum")
    print("verses:", db.execute("select count(*) from verse").fetchone()[0], "->", target)


if __name__ == "__main__":
    main(sys.argv[1])
