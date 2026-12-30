#!/usr/bin/env bash
# Photographs the demo world's screens on the running emulator, in light and dark (tool/shots/app.dart says when).
#   tool/shots/take.sh <apk> <out dir>
set -euo pipefail
apk=$1
out=$2
app=com.skilient.app.dev

adb install -r "$apk" > /dev/null
# Web, the file server and realtime run on this machine.
for port in 3000 58100 18111; do adb reverse "tcp:$port" "tcp:$port" > /dev/null; done
adb shell pm grant "$app" android.permission.POST_NOTIFICATIONS 2> /dev/null || true
# A tidy status bar: full signal and battery, no notices.
adb shell settings put global sysui_demo_allowed 1
bar() { adb shell am broadcast -a com.android.systemui.demo -e command "$@" > /dev/null; }

missed=0
for scheme in light dark; do
  mkdir -p "$out/$scheme"
  adb shell cmd uimode night "$([ "$scheme" = dark ] && echo yes || echo no)" > /dev/null
  adb shell am force-stop "$app"
  adb logcat -c
  adb shell am start -W -n "$app/com.skilient.app.MainActivity" > /dev/null
  bar enter; bar clock -e hhmm 0941; bar battery -e level 100 -e plugged false; bar network -e wifi show -e level 4 -e mobile show -e datatype none -e level 4; bar notifications -e visible false
  taken=" "
  for _ in $(seq 1 420); do
    name=$(adb logcat -d -s flutter | grep -oE 'SHOT [a-z0-9-]+' | tail -1 | cut -d' ' -f2 || true)
    if [ "$name" = done ]; then break; fi
    if [ -n "$name" ] && [[ "$taken" != *" $name "* ]]; then
      adb exec-out screencap -p > "$out/$scheme/$name.png"
      taken="$taken$name "
      echo "$scheme $name"
    fi
    sleep 1
  done
  if [ "$name" != done ]; then missed=1; adb logcat -d -s flutter | tail -40; fi
done
exit $missed
