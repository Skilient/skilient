#!/usr/bin/env bash
# Installs the preview APK on the running emulator, starts it and looks at it: the first time this code runs as a release
# build, with R8, the native plugins and the real start-up. Writes smoke.png and smoke.log to $OUT.
#   tool/ci/smoke.sh <apk>
set -euo pipefail
apk=$1
out=${OUT:-.}
app=com.skilient.app.preview

adb install -r "$apk" > /dev/null
adb logcat -c
adb shell am start -W -n "$app/com.skilient.app.MainActivity" | grep -E 'Status|TotalTime'

# Flutter names what is on screen to accessibility tools, which is how TalkBack and this script read it.
seen() { adb shell uiautomator dump /sdcard/screen.xml > /dev/null 2>&1 && adb shell cat /sdcard/screen.xml | grep -q "$1"; }
shown=no
for _ in $(seq 1 20); do
  if seen 'Skip'; then shown=yes; break; fi
  sleep 3
done
adb exec-out screencap -p > "$out/smoke.png"

# Through the welcome pages to signing in.
if [ "$shown" = yes ]; then
  read -r x y < <(adb shell cat /sdcard/screen.xml | tr '>' '\n' | grep 'Skip' | grep -oE 'bounds="\[[0-9]+,[0-9]+\]\[[0-9]+,[0-9]+\]"' | grep -oE '[0-9]+' | tr '\n' ' ' | awk '{print int(($1+$3)/2), int(($2+$4)/2)}')
  adb shell input tap "$x" "$y"
  shown=stuck
  for _ in $(seq 1 5); do
    sleep 3
    if seen 'I have an account'; then shown=yes; break; fi
  done
  adb exec-out screencap -p > "$out/smoke-start.png"
fi

adb logcat -d > "$out/smoke.log"
if grep -E 'FATAL EXCEPTION|E/flutter|E flutter' -A 12 "$out/smoke.log" | head -40 | grep .; then
  echo "::error::The app reported an error while starting."
  exit 1
fi
if ! adb shell pidof "$app" > /dev/null; then
  echo "::error::The app is no longer running."
  exit 1
fi
if [ "$shown" != yes ]; then
  echo "::error::The welcome pages didn't show, or Skip didn't lead to the last one ($shown)."
  grep -iE "flutter|skilient" "$out/smoke.log" | tail -20
  exit 1
fi
echo "It starts, shows the welcome and gets to signing in."
