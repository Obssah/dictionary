"""What the tries on an Android emulator share. Needs APP.apk and maybe a picture folder on the command line."""
import base64, json, re, subprocess, sys, time
import xml.etree.ElementTree as ET
from pathlib import Path

APP = "com.obssah.harari_dictionary"
apk, pictures = sys.argv[1], Path(sys.argv[2]) if len(sys.argv) > 2 else None


def adb(*args, binary=False, seconds=120):
    done = subprocess.run(["adb", *args], capture_output=True, timeout=seconds)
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
        # Android 7 puts an empty line before the names of icons.
        words = " ".join(filter(None, (n.get("text"), n.get("content-desc")))).strip()
        if words and r > l and b > t: found.append((n.get("package"), words, ((l + r) // 2, (t + b) // 2)))
    return found


def size():
    return tuple(map(int, re.findall(r"(\d+)x(\d+)", shell("wm size"))[-1]))


def picture(name):
    if pictures:
        pictures.mkdir(parents=True, exist_ok=True)
        (pictures / f"{name}.png").write_bytes(adb("exec-out", "screencap", "-p", binary=True))


def show(name):
    """Puts a picture into the log, for those who cannot download the pictures."""
    print(f"picture {name}: {base64.b64encode(adb('exec-out', 'screencap', '-p', binary=True)).decode()}", flush=True)


def find(words, inside=APP, seconds=25, scroll=False, last=False):
    pattern, end, seen = re.compile(words), time.time() + seconds, []
    while time.time() < end:
        seen = screen()
        right = [centre for package, text, centre in seen if re.search(inside, package) and pattern.search(text)]
        if right: return right[-1 if last else 0]
        if scroll:
            w, h = size()
            shell(f"input swipe {w // 2} {h * 54 // 100} {w // 2} {h * 29 // 100} 400")
        time.sleep(0.5)
    picture("problem")
    show("problem")
    raise SystemExit(f"Not on the screen: {words}\nOn the screen: {seen}\n{shell('logcat -d -t 60 *:E')}")


def tap_field():
    """The first text field. Before Android 9 its hint cannot be seen from outside, so it has no words."""
    for _ in range(10):
        shell("rm -f /sdcard/s.xml; uiautomator dump /sdcard/s.xml")
        node = re.search(r'class="android.widget.EditText"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', shell("cat /sdcard/s.xml"))
        if node:
            l, t, r, b = map(int, node.groups())
            shell(f"input tap {(l + r) // 2} {(t + b) // 2}")
            return time.sleep(0.8)
        time.sleep(0.5)
    raise SystemExit("There is no text field.")


def hide_keyboard():
    if "mInputShown=true" in shell("dumpsys input_method"): shell("input keyevent BACK")


def tap(words, **options):
    x, y = find(words, **options)
    shell(f"input tap {x} {y}")
    time.sleep(0.8)


def start():
    shell(f"monkey -p {APP} -c android.intent.category.LAUNCHER 1")


def install():
    for kind in ("window_animation", "transition_animation", "animator_duration"): shell(f"settings put global {kind}_scale 0")
    # An old phone prepares the whole app now, and it may still be busy with switching on.
    begin = time.time()
    answer = adb("install", "-r", "-g", apk, seconds=600)
    if "Success" not in answer: raise SystemExit(answer)
    print(f"Installed in {time.time() - begin:.0f} seconds.", flush=True)


def first_run():
    for words in ("^Start learning", "^Continue", "^To speak with my family", "^Continue", "^A little", "^Create my plan"): tap(words, scroll=True)
    find("^Start lesson", scroll=True)


def open_a_copy():
    """Picks a copy of somebody's progress with the phone's own file window. Starts on the Me page."""
    card = {"cardId": 1, "state": 2, "step": None, "stability": 4.0, "difficulty": 5.0, "due": "2027-01-01T00:00:00.000Z", "lastReview": "2026-12-20T00:00:00.000Z"}
    copy = {"format": 1, "exported": "2026-12-20T18:00:00.000", "settings": {"language": "en"}, "finished": ["U01-1"], "saved": ["W0003"], "days": {"2026-12-20": 240},
            "cards": [{"item": f"W{n:04}", "skill": "read", "state": card} for n in range(1, 8)], "reviews": []}
    file = Path("try-copy.json")
    length = file.write_text(json.dumps(copy))
    adb("push", str(file), "/sdcard/Download/try-copy.json")
    file.unlink()
    shell("am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Download/try-copy.json")
    if int(shell("getprop ro.build.version.sdk")) < 29:
        # An old phone lists only what was downloaded, so say that this file was, as a mail or chat app does.
        # The length must be right: the app is given that much of the file, and refuses a file that is cut short.
        adb("root")
        time.sleep(3)
        adb("wait-for-device")
        told = shell("content insert --uri content://downloads/my_downloads --bind _data:s:/sdcard/Download/try-copy.json --bind title:s:try-copy.json --bind description:s:try"
                     f" --bind destination:i:6 --bind mimetype:s:application/json --bind status:i:200 --bind total_bytes:l:{length} --bind current_bytes:l:{length} --bind scanned:i:0"
                     " --bind is_public_api:i:1 --bind is_visible_in_downloads_ui:i:1 --bind visibility:i:2")
        print("Told the phone about the download.", told.strip()[:600], shell("content query --uri content://downloads/my_downloads --projection _id:title:_data:status")[:300], flush=True)
    tap("^Settings")
    tap("^Open a saved copy", scroll=True)
    other = r"^(?!com\.obssah)"
    time.sleep(3)
    there = lambda: any(re.search(other, p) and "try-copy" in t for p, t, _ in screen())
    if not there():
        tap("^Show roots", inside=other)
        time.sleep(1)
        # The last one, because the window behind the list may be called the same.
        tap("^Downloads?$", inside=other, last=True)
        time.sleep(1)
    if not there():
        # Otherwise go through the storage of the phone, which its menu shows first.
        menu = "^Show (internal storage|SD card)"
        for attempt in range(4):
            if attempt % 2: shell("input keyevent MENU")
            else: tap("^More options", inside=other)
            time.sleep(1.5)
            now = screen()
            if any(re.search(menu, t) for _, t, _ in now): break
            print("The menu is not open:", now, flush=True)
            show(f"menu {attempt}")
        tap(menu, inside=other)
        tap("^Show roots", inside=other)
        time.sleep(1)
        tap("(?i)android sdk|sdk_|internal storage", inside=other)
        tap("^Download$", inside=other, scroll=True)
    picture("pick-a-file")
    x, y = find("try-copy", inside=other)
    shell(f"input tap {x} {y}")
    time.sleep(3)
    if there():
        # The file window of Android 7 wants a finger. The emulator can pretend one, a command on the phone cannot.
        print("A finger is needed.", adb("emu", "event", "mouse", str(x), str(y), "0", "1").strip(), flush=True)
        time.sleep(0.1)
        adb("emu", "event", "mouse", str(x), str(y), "0", "0")
        time.sleep(3)
    if there():
        # The keyboard is the last way: go down until the file has the focus.
        for _ in range(8):
            shell("input keyevent DPAD_DOWN")
            shell("rm -f /sdcard/s.xml; uiautomator dump /sdcard/s.xml")
            focused = [n for n in ET.fromstring(shell("cat /sdcard/s.xml")).iter("node") if n.get("focused") == "true"]
            if any("try-copy" in (part.get("text") or "") for n in focused for part in n.iter("node")): break
        print("Focus:", [(n.get("class"), n.get("bounds")) for n in focused], flush=True)
        shell("input keyevent ENTER")
    find("Words: 7")
    picture("use-this-copy")
    tap("^Use the copy")
    find("^Your progress is back")
    print("A copy of the progress was opened from a file.")
