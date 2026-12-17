#!/usr/bin/env python3
"""Turn tools/passages_source.py into Scripture_Unlock/Resources/Bible/passages.json.

Stops with an error if a question's proof phrase is not in the verse it names, if a
choice is repeated, or if the proof verse is outside the passage.
Run tools/build_bible.py first.
"""
import json
import pathlib
import sqlite3
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from passages_source import PASSAGES  # noqa: E402

root = pathlib.Path(__file__).resolve().parent.parent
bible = sqlite3.connect(root / "Scripture_Unlock/Resources/Bible/bible.sqlite")
errors, out = [], []

for title, book, chapter, first, last, questions in PASSAGES:
    verses = dict(bible.execute(
        "select verse, text from verse where book=? and chapter=? and verse between ? and ?",
        (book, chapter, first, last)))
    if len(verses) != last - first + 1:
        errors.append(f"{title}: verses missing")
    items = []
    for text, answer, wrong, verse, proof in questions:
        where = f"{title} / {text}"
        if proof not in verses.get(verse, ""):
            errors.append(f"{where}: '{proof}' is not in verse {verse}: {verses.get(verse)}")
        if len({answer, *wrong}) != 4:
            errors.append(f"{where}: needs four different choices")
        items.append({"prompt": text, "answer": answer, "wrong": wrong, "verse": verse, "proof": proof})
    if len(items) != 3:
        errors.append(f"{title}: needs three questions")
    out.append({"id": f"{book}.{chapter}.{first}-{last}", "title": title, "book": book,
                "chapter": chapter, "firstVerse": first, "lastVerse": last, "questions": items})

if len({p["id"] for p in out}) != len(out):
    errors.append("two passages share an id")
if errors:
    sys.exit("\n".join(errors))
(root / "Scripture_Unlock/Resources/Bible/passages.json").write_text(
    json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(len(out), "passages,", sum(len(p["questions"]) for p in out), "questions")
