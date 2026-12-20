#!/usr/bin/env bash
set -euo pipefail
"$ANDROID_HOME/emulator/emulator" -accel-check
adb shell 'uname -a; getprop ro.build.fingerprint; cat /sys/devices/system/cpu/online; head /proc/meminfo'
adb push assets /data/local/tmp/
adb push "probe" /data/local/tmp/probe
adb shell chmod 755 /data/local/tmp/probe
echo "BEGIN 1 $ARM"
status=0
adb shell "RSA_ARM=$ARM /data/local/tmp/probe --nocapture" 2>&1 | tee sample.log || status=$?
echo "END 1 $ARM $status"
grep -q 'test result:' sample.log
grep -q 'RESOURCE' sample.log
exit "$status"
