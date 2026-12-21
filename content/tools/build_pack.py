"""Build a signed content pack from a filled-in workbook. Only approved rows go in.

Make a signing key once, and keep it out of every repository:
    python3 content/tools/build_pack.py --new-key ~/harari-pack.key
Build:
    python3 content/tools/build_pack.py workbook.xlsx --key ~/harari-pack.key --version 2027.03.1 --out packs/ [--audio recordings/]
Check a finished pack:
    python3 content/tools/build_pack.py --check packs/2027.03.1 --public-key <printed by --new-key>
"""
import argparse
import hashlib
import json
import os
import re
import shutil
import sqlite3
import subprocess
import sys
from pathlib import Path

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey, Ed25519PublicKey
from openpyxl import load_workbook

import audio
import drafts
import validate

SCHEMA = """
CREATE TABLE unit (id TEXT PRIMARY KEY, position INTEGER NOT NULL, title_en TEXT NOT NULL);
CREATE TABLE item (id TEXT PRIMARY KEY, kind TEXT NOT NULL, unit_id TEXT REFERENCES unit(id), part_of_speech TEXT, gender TEXT, tone TEXT, details TEXT NOT NULL, reviewer TEXT NOT NULL);
CREATE TABLE text (item_id TEXT NOT NULL REFERENCES item(id), language TEXT NOT NULL, script TEXT NOT NULL, role TEXT NOT NULL, value TEXT NOT NULL);
CREATE INDEX text_item ON text(item_id);
CREATE TABLE audio (item_id TEXT NOT NULL REFERENCES item(id), voice TEXT NOT NULL, slow INTEGER NOT NULL, file TEXT NOT NULL UNIQUE, consent_id TEXT);
"""
KINDS = {"Latin spelling": "spelling", "Words": "word", "Sentences": "sentence", "Verb forms": "verb_form", "Grammar": "grammar", "Alphabet": "letter", "Dialogues": "dialogue", "Culture notes": "note", "Proverbs": "proverb"}
TEXTS = {"english": ("en", "Latn", "main"), "amharic": ("am", "Ethi", "main"), "afaan_oromo": ("om", "Latn", "main"),
         "harari_ethiopic": ("har", "Ethi", "main"), "harari_latin": ("har", "Latn", "main"), "harari_arabic": ("har", "Arab", "main"), "plural_ethiopic": ("har", "Ethi", "plural")}
OWN = {"id", "unit", "part_of_speech", "gender", "tone", "reviewer", "harari_status", "translation_status", "audio_file", *TEXTS}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def build(workbook, key, version, out, recordings=None):
    if not re.fullmatch(r"\d{4}\.\d{2}\.\d+", version): raise SystemExit("The version should look like 2027.03.1")
    problems, _, approved = validate.check(workbook)
    if problems: raise SystemExit("Fix these first:\n" + "\n".join(problems[:50]))
    if not approved: raise SystemExit("No approved rows, so there is nothing to publish.")
    folder = Path(out) / version
    if folder.exists(): raise SystemExit(f"{folder} exists already. Published versions never change; use a new number.")
    sounds = {}
    for f in sorted(Path(recordings).glob("*.wav")) if recordings else []:
        problems += audio.check(f)
        sounds.setdefault(f.name[:5], []).append(f)
    if problems: raise SystemExit("Fix these recordings first:\n" + "\n".join(problems[:50]))
    if sounds and not shutil.which("ffmpeg"): raise SystemExit("ffmpeg is needed to convert recordings.")
    work = Path(out) / f".{version}.unfinished"
    shutil.rmtree(work, ignore_errors=True)
    work.mkdir(parents=True)
    db = sqlite3.connect(work / "content.sqlite")
    db.executescript(SCHEMA)
    db.executemany("INSERT INTO unit VALUES (?,?,?)", [(u, i, t) for i, (u, t) in enumerate(drafts.UNITS, 1)])
    wb = load_workbook(workbook, read_only=True)
    count = 0
    for sheet, kind in KINDS.items():
        rows = wb[sheet].iter_rows(values_only=True)
        heads = next(rows)
        for values in rows:
            row = {h: str(v) for h, v in zip(heads, values) if v not in (None, "")}
            if row.get("harari_status") != "approved": continue
            count += 1
            details = {h: v for h, v in row.items() if h not in OWN and h != "notes"}
            db.execute("INSERT INTO item VALUES (?,?,?,?,?,?,?,?)", (row["id"], kind, row.get("unit"), row.get("part_of_speech"), row.get("gender"), row.get("tone"), json.dumps(details, ensure_ascii=False), row["reviewer"]))
            for column, where in TEXTS.items():
                unread = column in ("amharic", "afaan_oromo") and row.get("translation_status") != "approved"
                if column in row and not unread: db.execute("INSERT INTO text VALUES (?,?,?,?,?)", (row["id"], *where, row[column]))
            for f in sounds.get(row["id"], []):
                (work / "audio").mkdir(exist_ok=True)
                target = work / "audio" / (f.stem + ".opus")
                subprocess.run(["ffmpeg", "-v", "error", "-i", f, "-af", "loudnorm=I=-19:TP=-2", "-ar", "48000", "-c:a", "libopus", "-b:a", "32k", "-map_metadata", "-1", target], check=True)
                db.execute("INSERT INTO audio VALUES (?,?,?,?,NULL)", (row["id"], f.stem[6], int(f.stem.endswith("_slow")), f"audio/{target.name}"))
    db.commit()
    db.execute("VACUUM")
    db.close()
    files = [{"path": p.relative_to(work).as_posix(), "size": p.stat().st_size, "sha256": sha(p)} for p in sorted(work.rglob("*")) if p.is_file()]
    manifest = json.dumps({"format": 1, "version": version, "items": count, "files": files}, indent=1).encode()
    (work / "manifest.json").write_bytes(manifest)
    (work / "manifest.sig").write_text(Ed25519PrivateKey.from_private_bytes(bytes.fromhex(Path(key).expanduser().read_text().strip())).sign(manifest).hex())
    work.rename(folder)
    return folder, count


def check(folder, public_key):
    """Return a list of problems. The app makes the same checks before it uses a pack."""
    folder = Path(folder)
    manifest = (folder / "manifest.json").read_bytes()
    try:
        Ed25519PublicKey.from_public_bytes(bytes.fromhex(public_key)).verify(bytes.fromhex((folder / "manifest.sig").read_text()), manifest)
    except (InvalidSignature, ValueError):
        return ["the signature is not valid"]
    listed = {f["path"]: f for f in json.loads(manifest)["files"]}
    found = {p.relative_to(folder).as_posix() for p in folder.rglob("*") if p.is_file()} - {"manifest.json", "manifest.sig"}
    problems = [f"{p}: not listed" for p in sorted(found - set(listed))]
    return problems + [f"{p}: missing or changed" for p, f in listed.items() if p not in found or sha(folder / p) != f["sha256"]]


def new_key(path):
    key = Ed25519PrivateKey.generate()
    with os.fdopen(os.open(Path(path).expanduser(), os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), "w") as f:
        f.write(key.private_bytes_raw().hex())
    return key.public_key().public_bytes_raw().hex()


if __name__ == "__main__":
    p = argparse.ArgumentParser(description="Build or check a content pack.")
    p.add_argument("workbook", nargs="?")
    for name in ("--key", "--version", "--out", "--audio", "--new-key", "--check", "--public-key"): p.add_argument(name)
    a = p.parse_args()
    if a.new_key:
        print("Public key for the app:", new_key(a.new_key))
    elif a.check and a.public_key:
        bad = check(a.check, a.public_key)
        print("\n".join(bad) or "The pack is complete and signed.")
        sys.exit(bool(bad))
    elif a.workbook and a.key and a.version and a.out:
        print("Built %s with %d items" % build(a.workbook, a.key, a.version, a.out, a.audio))
    else:
        p.error("see the examples at the top of this file")
