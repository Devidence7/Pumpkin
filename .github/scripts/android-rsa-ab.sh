#!/usr/bin/env bash
set -euo pipefail
"$ANDROID_HOME/emulator/emulator" -accel-check
adb shell 'uname -a; getprop ro.build.fingerprint; cat /sys/devices/system/cpu/online; head /proc/meminfo'
adb push assets /data/local/tmp/
adb push "$(cat binaries.txt)" /data/local/tmp/probe
adb shell chmod 755 /data/local/tmp/probe
tests="java_observer_receives_attack_event_for_the_warden restored_vibration_retries_particle_once_and_delivers_after_pose_change a_plugin_scoreboard_is_isolated_from_shared_updates"
failures=0
for round in {1..12}; do
    order="A B"
    if (( (round + REPLICA) % 2 )); then order="B A"; fi
    for arm in $order; do
        echo "BEGIN $round $arm"
        status=0
        adb shell "RSA_ARM=$arm /data/local/tmp/probe $tests --nocapture" > sample.log 2>&1 || status=$?
        cat sample.log
        echo "END $round $arm $status"
        grep -q 'running 3 tests' sample.log
        grep -q 'test result:' sample.log
        grep -q 'rsa_start' sample.log
        if (( status != 0 )); then failures=$((failures+1)); fi
    done
done
echo "Failed samples across both arms: $failures"
exit "$failures"
