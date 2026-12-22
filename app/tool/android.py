"""What the tries on an Android emulator share. Needs APP.apk and maybe a picture folder on the command line."""
import re, subprocess, sys, time
import xml.etree.ElementTree as ET
from pathlib import Path

APP = "com.obssah.harari_dictionary"
apk, pictures = sys.argv[1], Path(sys.argv[2]) if len(sys.argv) > 2 else None


def adb(*args, binary=False):
    done = subprocess.run(["adb", *args], capture_output=True, timeout=120)
    return done.stdout if binary else done.stdout.decode(errors="replace") + done.stderr.decode(errors="replace")


def shell(command): return adb("shell", command)


def screen():
    """Everything a screen reader would find: (package, words, centre)."""
    shell("rm -f /sdcard/s.xml; uiautomator dump /sdcard/s.xml")
    try:
        tree = ET.fromstring(shell("cat /sdcard/s.xml"))
    except ET.ParseError:
        return []
    found = []
    for n in tree.iter("node"):
        l, t, r, b = map(int, re.findall(r"-?\d+", n.get("bounds")))
        words = " ".join(filter(None, (n.get("text"), n.get("content-desc"))))
        if words and r > l and b > t: found.append((n.get("package"), words, ((l + r) // 2, (t + b) // 2)))
    return found


def size():
    return tuple(map(int, re.findall(r"(\d+)x(\d+)", shell("wm size"))[-1]))


def picture(name):
    if pictures:
        pictures.mkdir(parents=True, exist_ok=True)
        (pictures / f"{name}.png").write_bytes(adb("exec-out", "screencap", "-p", binary=True))


def find(words, inside=APP, seconds=25, scroll=False):
    pattern, end, seen = re.compile(words), time.time() + seconds, []
    while time.time() < end:
        seen = screen()
        for package, text, centre in seen:
            if re.search(inside, package) and pattern.search(text): return centre
        if scroll:
            w, h = size()
            shell(f"input swipe {w // 2} {h * 54 // 100} {w // 2} {h * 29 // 100} 400")
        time.sleep(0.5)
    picture("problem")
    raise SystemExit(f"Not on the screen: {words}\nOn the screen: {[(p, t) for p, t, _ in seen]}\n{shell('logcat -d -t 60 *:E')}")


def tap(words, **options):
    x, y = find(words, **options)
    shell(f"input tap {x} {y}")
    time.sleep(0.8)


def start():
    shell(f"monkey -p {APP} -c android.intent.category.LAUNCHER 1")


def install():
    for kind in ("window_animation", "transition_animation", "animator_duration"): shell(f"settings put global {kind}_scale 0")
    answer = adb("install", "-r", "-g", apk)
    if "Success" not in answer: raise SystemExit(answer)


def first_run():
    for words in ("^Start learning", "^Continue", "^To speak with my family", "^Continue", "^A little", "^Create my plan"): tap(words, scroll=True)
    find("^Start lesson", scroll=True)
