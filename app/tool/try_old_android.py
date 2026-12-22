"""Uses the release app on an old, small Android phone: python3 app/tool/try_old_android.py APP.apk [picture folder]

The phone in phones.yml is Android 7, the oldest one the app installs on, with a small screen and little memory.
It has no real sound and its speed says little about a real phone, so the times here only catch something very wrong.
"""
import re, time

from android import APP, adb, find, first_run, hide_keyboard, install, open_a_copy, picture, screen, shell, show, start, tap, tap_field


def seconds_to_open(words):
    shell(f"am force-stop {APP}")
    begin = time.time()
    start()
    find(words, seconds=60)
    return time.time() - begin


install()
shell("logcat -c")
print(f"Android {shell('getprop ro.build.version.release').strip()}, {shell('wm size').strip()}")
print(f"First screen after {seconds_to_open('^Start learning'):.1f} seconds, looking included.")
picture("old-welcome")
first_run()
picture("old-home")

tap("^Start lesson", scroll=True)
tap("^Continue")
picture("old-lesson")
shell("input keyevent BACK")
tap("^Leave$")

tap("^Dictionary")
tap_field()
shell("input text wter")
# A slip: the app offers the right word, and then finds it.
tap("^water$")
print("After the tap:", [(t, at) for _, t, at in screen()], "keyboard:", "mInputShown=true" in shell("dumpsys input_method"))
show("after the tap")
picture("old-search")
hide_keyboard()
tap(r"[\u1200-\u137f][\s\S]*water", scroll=True)
find("(?i)^share this word", scroll=True)
picture("old-word")
tap("(?i)^share this word", scroll=True)
time.sleep(1)
tap("^Save to phone")
find("^Saved to your photos")
picture("old-share")

shell("input keyevent BACK")
shell("input keyevent BACK")
time.sleep(1)
hide_keyboard()
tap("^Me\\b")
open_a_copy()

taken = seconds_to_open("^Start lesson|^Me\\b")
print(f"Opens again after {taken:.1f} seconds, looking included. The first run is not asked again.")
memory = re.search(r"TOTAL\s+(\d+)", shell(f"dumpsys meminfo {APP}"))
if not memory: raise SystemExit("The app is not running.")
print(f"Uses {int(memory[1]) // 1024} MB of memory.")
if int(memory[1]) > 400 * 1024: raise SystemExit("That is too much for a phone with little memory.")
crashes = [line for line in shell("logcat -d").splitlines() if "FATAL EXCEPTION" in line or re.search(r"\bE/flutter|\bE flutter", line) or f"ANR in {APP}" in line]
if crashes: raise SystemExit("\n".join(crashes[:20]))
print("No crash.")
