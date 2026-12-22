"""Uses the release app on an Android emulator as a person would: python3 app/tool/try_android.py APP.apk [picture folder]

Looks at what only the phone can show: the widget on the home screen, the changed icon, a saved picture and a reminder.
It changes the clock of the phone, so do not run it on your own.
"""
import re, time

from android import APP, adb, find, first_run, install, open_a_copy, picture, screen, shell, start, tap

install()
start()
first_run()

tap("^Me\\b")
tap("^Settings")
tap("^Home-screen widget", scroll=True)
time.sleep(1.5)
picture("widget-page")
tap("^Add widget")
# The phone itself asks for a yes.
tap("(?i)^add( automatically| to home screen)?$", inside=r"^(?!com\.obssah)")
shell("input keyevent HOME")
time.sleep(2)
for _ in range(3):
    texts = [t for _, t, _ in screen()]
    if any("[" not in t and re.search("[\u1200-\u137f]", t) for t in texts): break
    shell("input swipe 900 1200 100 1200 200")
    time.sleep(1)
else:
    picture("no-widget")
    raise SystemExit(f"The widget has no word: {texts}")
picture("widget")
print("The widget shows a word on the home screen.")

start()
shell("input keyevent BACK")
tap("^App icon", scroll=True)
tap("^Night gate")
tap("^Use this icon")
time.sleep(3)
now = shell(f"cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER {APP}")
if "Icon_night" not in now: raise SystemExit(f"The icon did not change: {now}")
shell("input keyevent HOME")
start()
find("Settings|App icon|Start lesson")
picture("after-icon")
print("The icon changed, and the app still opens.")

shell(f"am force-stop {APP}")
start()
tap("^Me\\b")
tap("^Settings")
tap("^Reminder", scroll=True)
tap("^OK$")
find("Every day at")
time.sleep(3)
adb("root")
time.sleep(3)
adb("wait-for-device")
planned = shell("dumpsys alarm").count(f"{APP}/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver")
if planned < 13: raise SystemExit(f"Only {planned} reminders are planned.")
shell("input keyevent HOME")
shell("settings put global auto_time 0")
# One minute after eight tomorrow evening. Android may take up to an hour, which has then just passed.
# Not later: a time before the phone was switched on has no limit, and the emulator is only minutes old.
tomorrow = int(shell("date +%s")) + 86400
shell(f"date {shell(f'date -d @{tomorrow} +%m%d').strip()}2001{shell(f'date -d @{tomorrow} +%Y').strip()}")
shell("am broadcast -a android.intent.action.TIME_SET")
for _ in range(40):
    if "Time for a little Harari" in shell("dumpsys notification --noredact"): break
    time.sleep(3)
else:
    raise SystemExit(f"No reminder came. It is {shell('date')}{shell('dumpsys alarm | grep -A4 harari | head -30')}")
shell("cmd statusbar expand-notifications")
time.sleep(2)
picture("reminder")
shell("cmd statusbar collapse")
print("The reminder came.")

start()
tap("^Back")
tap("^Learn")
tap("^Word of the day")
tap("^Share this word")
time.sleep(1)
tap("^Save to phone")
find("^Saved to your photos")
if "harari-" not in shell("content query --uri content://media/external/images/media --projection _display_name"): raise SystemExit("The picture is not among the photos.")
picture("share")
print("The picture is among the photos.")

shell("input keyevent BACK")
shell("input keyevent BACK")
tap("^Me\\b")
open_a_copy()
