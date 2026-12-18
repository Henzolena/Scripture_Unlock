#!/usr/bin/env python3
"""Build the offline Bible that ships inside the app.

Three translations, all public domain:
  kjv  King James Version, from english.json in the Ethiopian-Bible-Api project,
       shaped {"books": [{"number": 1, "chapters": [[verse, ...]]}]}
  bsb  Berean Standard Bible, the default. bsb.txt from https://bereanbible.com/bsb.txt
       (read 2026-12-17): three header lines, then "Genesis 1:1<TAB>text" per verse.
  web  World English Bible. eng-web_vpl.txt from https://ebible.org/Scriptures/eng-web_vpl.zip
       (2020 stable text, read 2026-12-17): "GEN 1:1 text" per verse. "World English Bible" is
       eBible.org's trademark, so the text must not be changed under that name.
Output: Scripture_Unlock/Resources/Bible/bible.sqlite

Usage : python3 tools/build_bible.py <english.json> <bsb.txt> <eng-web_vpl.txt>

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


def add_bsb(db, path):
    """BSB leaves 16 disputed verses empty (Matthew 17:21 and others), as most modern Bibles
    do. They get no row, so the reader skips that number."""
    names = {name: number for number, name in enumerate(book_names(), 1)}
    names["Psalm"] = names["Psalms"]
    lines = pathlib.Path(path).read_text(encoding="utf-8-sig").splitlines()
    assert lines[2].startswith("Verse\t"), lines[2]
    seen = 0
    for line in lines[3:]:
        ref, _, text = line.partition("\t")
        m = re.fullmatch(r"(.+) (\d+):(\d+)", ref)
        seen += 1
        text = re.sub(r"\s+", " ", text).strip()
        if text:
            db.execute("insert into verse values('bsb',?,?,?,?)",
                       (names[m.group(1)], int(m.group(2)), int(m.group(3)), text))
    assert seen == 31102, f"bsb.txt should list 31,102 verses, found {seen}"


# The deuterocanonical books in the WEB file. The app has the 66 books of the Protestant Bible.
WEB_EXTRA = {"TOB", "JDT", "ESG", "WIS", "SIR", "BAR", "1MA", "2MA", "1ES", "PRM", "PSX", "3MA",
             "4ES", "4MA", "DNG"}


def add_web(db, path):
    """The WEB numbers verses like the KJV except at the end of Romans, where it puts the
    closing doxology at 14:24-26 and leaves 16:25-27 out. Five disputed verses are empty
    (Luke 17:36 and others) and get no row."""
    codes, seen = [], 0
    for line in pathlib.Path(path).read_text(encoding="utf-8-sig").splitlines():
        code, c, v, text = re.fullmatch(r"(\w{3}) (\d+):(\d+) ?(.*)", line).groups()
        if code in WEB_EXTRA:
            continue
        if code not in codes:
            codes.append(code)
        seen += 1
        text = re.sub(r"\s+", " ", text.replace("\u00a0", "")).strip()
        if text:
            db.execute("insert into verse values('web',?,?,?,?)", (len(codes), int(c), int(v), text))
    assert len(codes) == 66 and codes[0] == "GEN" and codes[-1] == "REV", codes
    assert seen == 31103, f"the WEB file should list 31,103 verses, found {seen}"


def main(source, bsb, web):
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
    add_bsb(db, bsb)
    add_web(db, web)
    db.commit()
    count = dict(db.execute("select translation, count(*) from verse group by translation"))
    assert count["kjv"] == 31102, f"the King James Version has 31,102 verses, found {count['kjv']}"
    assert count["bsb"] == 31086, f"the BSB has 31,086 verses with text, found {count['bsb']}"
    assert count["web"] == 31098, f"the WEB has 31,098 verses with text, found {count['web']}"
    db.execute("vacuum")
    print("verses:", count, "->", target)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], sys.argv[3])
