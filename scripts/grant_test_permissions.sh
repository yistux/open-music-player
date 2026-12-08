#!/usr/bin/env bash
# Grants the runtime permissions the integration_test suite needs, the
# moment the app package appears on the device/emulator.
#
# Why this exists: `flutter test integration_test/*.dart` does a clean
# uninstall+install of the APK on every run (and uninstalls again on
# completion). That wipes any runtime permission grant from a previous
# run, so the app always boots into the permission-request screen unless
# something re-grants it between install and `app.main()` starting.
#
# Why a single `adb shell` with an ON-DEVICE loop, not a host-side bash
# loop calling `adb shell pm grant` repeatedly: a host-side loop spawns a
# new adb process/connection per attempt, and was observed to contend
# with `flutter test`'s own adb usage (VM service port-forward), killing
# the test run with a WebSocketChannelException. This script opens exactly
# ONE adb connection; the retry loop itself runs inside the device's shell,
# so there is no repeated host-side adb process spawning at all.
set -uo pipefail

# Not using $ANDROID_HOME: it's set to a stale/nonexistent path
# (/opt/android-sdk) in this environment. The actual SDK lives here.
ADB="$HOME/Android/Sdk/platform-tools/adb"
PACKAGE="com.example.open_music_player"
PERMISSION="android.permission.READ_MEDIA_AUDIO"

"$ADB" shell "while ! pm grant $PACKAGE $PERMISSION; do sleep 0.1; done" \
  && echo "Granted $PERMISSION to $PACKAGE"
