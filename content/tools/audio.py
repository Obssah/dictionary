"""Check recordings against the recording guide in docs/07-content-pipeline.md. Standard library only."""
import hashlib
import math
import re
import wave
from pathlib import Path

NAME = re.compile(r"[A-Z]\d{4}_[fm](_slow)?\.wav")
CONSENT = re.compile(r"C\d{3}")


def read(path):
    """Return (rate, bytes per sample, channels, samples from -1 to 1)."""
    with wave.open(str(path)) as w:
        rate, width, channels, raw = w.getframerate(), w.getsampwidth(), w.getnchannels(), w.readframes(w.getnframes())
    if width == 1:
        return rate, width, channels, [(b - 128) / 128 for b in raw]
    top = 1 << (8 * width - 1)
    return rate, width, channels, [int.from_bytes(raw[i:i + width], "little", signed=True) / top for i in range(0, len(raw), width)]


def decibels(value):
    return 20 * math.log10(value) if value else -120.0


def collect(folder):
    """Return (WAV files, problems). Each speaker has a folder named after their consent form: C001/W0001_f.wav"""
    folder, seen, problems, same = Path(folder), {}, [], {}
    for path in sorted(p for p in folder.rglob("*") if p.is_file() and p.name != "README.md" and not p.name.startswith(".")):
        shown = path.relative_to(folder).as_posix()
        if path.suffix.lower() != ".wav": problems.append(f"{shown}: only WAV files belong here")
        elif path.parent.parent != folder or not CONSENT.fullmatch(path.parent.name): problems.append(f"{shown}: put it in the folder of the speaker's consent form, such as C001")
        else:
            if path.name in seen: problems.append(f"{shown}: {seen[path.name].parent.name} has a file with this name too; keep one")
            seen[path.name] = path
            # Saved twice under different names, one word would get the sound of another.
            first = same.setdefault(hashlib.sha256(path.read_bytes()).hexdigest(), path)
            if first.name != path.name: problems.append(f"{shown}: the same recording as {first.relative_to(folder).as_posix()}")
            problems += check(path)
    voices = {}
    for path in seen.values():
        if NAME.fullmatch(path.name): voices.setdefault(path.parent.name, {}).setdefault(path.name[6], []).append(path.name)
    for speaker, by in voices.items():
        if len(by) > 1:
            few = min(by.values(), key=len)
            problems.append(f"{speaker}: one speaker has one voice, but {', '.join(few[:5])}{' and more' if len(few) > 5 else ''} is not named like the others")
    return list(seen.values()), problems


def check(path):
    path, problems = Path(path), []
    if not NAME.fullmatch(path.name): return [f"{path.name}: the name should look like W0001_f.wav"]
    try:
        rate, width, channels, samples = read(path)
    except (wave.Error, EOFError) as error:
        return [f"{path.name}: cannot be read as WAV ({error})"]
    if rate != 48000: problems.append(f"{path.name}: {rate} Hz, needs 48000")
    if width != 3: problems.append(f"{path.name}: {width * 8}-bit, needs 24-bit")
    if channels != 1: problems.append(f"{path.name}: {channels} channels, needs 1")
    seconds = len(samples) / channels / rate if rate else 0
    if not 0.8 <= seconds <= 20: problems.append(f"{path.name}: {seconds:.1f} seconds, expected 0.8 to 20")
    peak = decibels(max(map(abs, samples), default=0))
    if peak < -40: problems.append(f"{path.name}: silent or almost silent")
    elif peak > -1: problems.append(f"{path.name}: too loud, probably clipped (peak {peak:.0f} dB)")
    elif not -15 <= peak <= -3: problems.append(f"{path.name}: peak {peak:.0f} dB, aim for -12 to -6")
    edge = int(0.2 * rate) * channels
    for where, part in (("start", samples[:edge]), ("end", samples[-edge:])):
        if part and peak >= -40 and decibels(max(map(abs, part))) > peak - 20: problems.append(f"{path.name}: no silence at the {where}")
    return problems
