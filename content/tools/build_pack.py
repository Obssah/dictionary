"""Build a signed content pack from a filled-in workbook. Only approved rows go in.

Make a signing key once, and keep it out of every repository:
    python3 content/tools/build_pack.py --new-key ~/harari-pack.key
Build:
    python3 content/tools/build_pack.py workbook.xlsx --key ~/harari-pack.key --version 2027.03.1 --out packs/ [--audio recordings/] [--credits credits.txt]
Build a pack of stand-in letters, for making the app before the Harari exists. No key is needed:
    python3 content/tools/build_pack.py --sample app/assets/content
Put a finished pack into the app, in place of the stand-in letters. It is checked first:
    python3 content/tools/build_pack.py --install packs/2027.03.1 --public-key <printed by --new-key> --app app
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
import sample as stand_in
import validate

SCHEMA = """
CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);
CREATE TABLE unit (id TEXT PRIMARY KEY, position INTEGER NOT NULL, title_en TEXT NOT NULL);
CREATE TABLE item (id TEXT PRIMARY KEY, kind TEXT NOT NULL, unit_id TEXT REFERENCES unit(id), part_of_speech TEXT, gender TEXT, tone TEXT, details TEXT NOT NULL);
CREATE TABLE text (item_id TEXT NOT NULL REFERENCES item(id), language TEXT NOT NULL, script TEXT NOT NULL, role TEXT NOT NULL, value TEXT NOT NULL);
CREATE INDEX text_item ON text(item_id);
CREATE TABLE audio (item_id TEXT NOT NULL REFERENCES item(id), voice TEXT NOT NULL, slow INTEGER NOT NULL, file TEXT NOT NULL UNIQUE, consent_id TEXT NOT NULL);
"""
KINDS = {"Latin spelling": "spelling", "Words": "word", "Sentences": "sentence", "Verb forms": "verb_form", "Grammar": "grammar", "Alphabet": "letter", "Dialogues": "dialogue", "Culture notes": "note", "Proverbs": "proverb"}
TEXTS = {"english": ("en", "Latn", "main"), "amharic": ("am", "Ethi", "main"), "afaan_oromo": ("om", "Latn", "main"),
         "harari_ethiopic": ("har", "Ethi", "main"), "harari_latin": ("har", "Latn", "main"), "harari_arabic": ("har", "Arab", "main"), "plural_ethiopic": ("har", "Ethi", "plural")}
# Everything else goes into the pack, which anybody can open. A name goes in only from the credits.
OWN = {"id", "unit", "part_of_speech", "gender", "tone", "reviewer", "harari_status", "translation_status", "audio_file", "notes", "your_source", *TEXTS}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read_credits(path):
    """Names to thank, one on each line, as written on the consent forms. Lines that start with # are notes."""
    lines = [l.strip() for l in Path(path).read_text("utf-8-sig").splitlines()]
    names = [l for l in lines if l and not l.startswith("#")]
    # Only names belong here, so a phone number or an address is a mistake.
    if bad := [n for n in names if "@" in n or len(re.findall(r"\d", n)) > 4]: raise SystemExit("The credits are shown to everyone. Remove contact details from: " + "; ".join(bad))
    return names


def rows_to_publish(workbook):
    wb = load_workbook(workbook)
    return [r for sheet in KINDS for _, r, _ in validate.read(wb[sheet], sheet) if r["harari_status"] == "approved"]


def build(workbook, key, version, out, recordings=None, credits=None):
    if not re.fullmatch(r"\d{4}\.\d{2}\.\d+", version): raise SystemExit("The version should look like 2027.03.1")
    problems, _, approved = validate.check(workbook)
    if problems: raise SystemExit("Fix these first:\n" + "\n".join(problems[:50]))
    if not approved: raise SystemExit("No approved rows, so there is nothing to publish.")
    for note in validate.look(workbook): print("Please look:", note)
    folder = Path(out) / version
    if folder.exists(): raise SystemExit(f"{folder} exists already. Published versions never change; use a new number.")
    names, sounds = read_credits(credits) if credits else [], {}
    if recordings:
        files, problems = audio.collect(recordings)
        for f in files: sounds.setdefault(f.name[:5], []).append(f)
        used = {r["id"] for r in rows_to_publish(workbook)}
        if extra := sorted(f.name for i, fs in sounds.items() if i not in used for f in fs): print(f"Please look: recordings without an approved row, which the app will not have ({len(extra)}):", validate.few(extra))
    if problems: raise SystemExit("Fix these recordings first:\n" + "\n".join(problems[:50]))
    if sounds and not shutil.which("ffmpeg"): raise SystemExit("ffmpeg is needed to convert recordings.")
    work = Path(out) / f".{version}.unfinished"
    shutil.rmtree(work, ignore_errors=True)
    work.mkdir(parents=True)
    count = write_content(work, workbook, version, sounds, credits=names)
    files = [{"path": p.relative_to(work).as_posix(), "size": p.stat().st_size, "sha256": sha(p)} for p in sorted(work.rglob("*")) if p.is_file()]
    manifest = json.dumps({"format": 1, "version": version, "items": count, "files": files}, indent=1).encode()
    (work / "manifest.json").write_bytes(manifest)
    (work / "manifest.sig").write_text(Ed25519PrivateKey.from_private_bytes(bytes.fromhex(Path(key).expanduser().read_text().strip())).sign(manifest).hex())
    work.rename(folder)
    return folder, count


def build_sample(folder):
    """Stand-in letters in every Harari cell, and draft translations. For development only: never signed."""
    folder = Path(folder)
    folder.mkdir(parents=True, exist_ok=True)
    empty(folder)
    return write_content(folder, validate.OUT / "harari-content-template.xlsx", "sample", {}, stand_in.Sample())


def write_content(work, workbook, version, sounds, sample=None, credits=()):
    db = sqlite3.connect(work / "content.sqlite")
    db.executescript(SCHEMA)
    db.executemany("INSERT INTO meta VALUES (?,?)", [("version", version), ("sample", str(int(sample is not None))), ("credits", "\n".join(credits))])
    db.executemany("INSERT INTO unit VALUES (?,?,?)", [(u, i, t) for i, (u, t) in enumerate(drafts.UNITS, 1)])
    wb = load_workbook(workbook, read_only=True)
    count = 0
    # A conversation with a missing line makes no sense, so it waits until every line is approved.
    unfinished = {r["dialogue"] for _, r, _ in validate.read(wb["Dialogues"], "Dialogues") if r["harari_status"] != "approved"} if not sample else set()
    for sheet, kind in KINDS.items():
        for _, row, _ in validate.read(wb[sheet], sheet):
            row = {h: v for h, v in row.items() if v}
            if not (sample.fill(kind, row) if sample else row.get("harari_status") == "approved"): continue
            if row.get("used_in_harari") == "no": continue  # A letter Harari does not use is not taught.
            if row.get("dialogue") in unfinished: continue
            count += 1
            details = {h: v for h, v in row.items() if h not in OWN}
            if row.get("your_source") in credits: details["your_source"] = row["your_source"]
            db.execute("INSERT INTO item VALUES (?,?,?,?,?,?,?)", (row["id"], kind, row.get("unit"), row.get("part_of_speech"), row.get("gender"), row.get("tone"), json.dumps(details, ensure_ascii=False)))
            for column, where in TEXTS.items():
                unread = column in ("amharic", "afaan_oromo") and not sample and row.get("translation_status") != "approved"
                if column in row and not unread: db.execute("INSERT INTO text VALUES (?,?,?,?,?)", (row["id"], *where, row[column]))
            for f in sounds.get(row["id"], []):
                (work / "audio").mkdir(exist_ok=True)
                target = work / "audio" / (f.stem + ".opus")
                subprocess.run(["ffmpeg", "-v", "error", "-i", f, "-af", "loudnorm=I=-19:TP=-2", "-ar", "48000", "-c:a", "libopus", "-b:a", "32k", "-map_metadata", "-1", target], check=True)
                db.execute("INSERT INTO audio VALUES (?,?,?,?,?)", (row["id"], f.stem[6], int(f.stem.endswith("_slow")), f"audio/{target.name}", f.parent.name))
    db.commit()
    db.execute("VACUUM")
    db.close()
    return count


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


def empty(folder):
    """Remove the old content, and nothing else."""
    for old in [folder / "content.sqlite", *(folder / "audio").glob("*.opus")]: old.unlink(missing_ok=True)


def install(folder, public_key, app):
    """Replace the content inside the app. An app folder never holds a mix of two packs."""
    folder, target = Path(folder), Path(app) / "assets" / "content"
    problems = check(folder, public_key)
    if problems: raise SystemExit("This pack is not safe to use:\n" + "\n".join(problems))
    if not target.is_dir(): raise SystemExit(f"{target} does not exist. Is {app} the app folder?")
    empty(target)
    (target / "audio").mkdir(exist_ok=True)
    for f in [folder / "content.sqlite", *(folder / "audio").glob("*.opus")]: shutil.copy(f, target / f.relative_to(folder))
    return len(list((target / "audio").glob("*.opus")))


def new_key(path):
    key = Ed25519PrivateKey.generate()
    with os.fdopen(os.open(Path(path).expanduser(), os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), "w") as f:
        f.write(key.private_bytes_raw().hex())
    return key.public_key().public_bytes_raw().hex()


if __name__ == "__main__":
    p = argparse.ArgumentParser(description="Build or check a content pack.")
    p.add_argument("workbook", nargs="?")
    for name in ("--key", "--version", "--out", "--audio", "--new-key", "--check", "--public-key", "--sample", "--install", "--app", "--credits"): p.add_argument(name)
    a = p.parse_args()
    if a.new_key:
        print("Public key for the app:", new_key(a.new_key))
    elif a.sample:
        print("Built a sample pack with %d items in %s" % (build_sample(a.sample), a.sample))
    elif a.install and a.public_key and a.app:
        print("The app now has the content of %s, with %d recordings." % (a.install, install(a.install, a.public_key, a.app)))
    elif a.check and a.public_key:
        bad = check(a.check, a.public_key)
        print("\n".join(bad) or "The pack is complete and signed.")
        sys.exit(bool(bad))
    elif a.workbook and a.key and a.version and a.out:
        print("Built %s with %d items" % build(a.workbook, a.key, a.version, a.out, a.audio, a.credits))
        if not a.credits: print("Nobody is thanked by name. If somebody asked to be, add --credits.")
    else:
        p.error("see the examples at the top of this file")
