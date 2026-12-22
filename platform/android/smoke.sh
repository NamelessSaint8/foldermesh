#!/usr/bin/env bash
set -euo pipefail

apk_dir=platform/android/build/outputs/apk
app=dev.foldermesh.smoke
adb install -r "$apk_dir/debug/Foldermesh-debug.apk"
adb install -r "$apk_dir/androidTest/debug/Foldermesh-debug-androidTest.apk"
adb shell pm clear "$app"
adb shell am start -W "$app/android.app.NativeActivity"
for _ in {1..60}; do
    if adb shell run-as "$app" cat files/smoke.txt 2>/dev/null | grep -Fxq 'Foldermesh database reopened successfully'; then
        adb shell input keyevent KEYCODE_HOME
        result=$(adb shell am instrument -w -r "$app.test/$app.ProviderSmoke")
        printf '%s\n' "$result"
        grep -Fq 'Foldermesh provider smoke passed' <<< "$result"
        grep -Fq 'INSTRUMENTATION_CODE: -1' <<< "$result"
        exit 0
    fi
    sleep 1
done
adb logcat -d -s AndroidRuntime NativeActivity
exit 1
