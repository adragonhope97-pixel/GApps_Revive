#!/bin/bash
# Install MindTheGapps on an already-booted LineageOS WITHOUT wiping /data.
#
# Key trick: `adb reboot sideload` jumps straight into recovery sideload mode,
# so no manual menu navigation is needed. Sideloading a GApps zip only writes
# to /system (and /system/product, /system/system_ext) - /data is untouched.
#
# Requirements:
#   - adb in PATH (or pass ADB=/path/to/adb)
#   - device running LineageOS with recovery that supports adb sideload
#   - unlocked bootloader (or at least a recovery that accepts unsigned zips)
#   - MindTheGapps zip matching your Android version and arch

set -euo pipefail

ADB="${ADB:-adb}"
ZIP="${1:-}"

if [ -z "$ZIP" ]; then
  echo "Usage: $0 /path/to/MindTheGapps-16.0.0-arm64-*.zip" >&2
  exit 1
fi

if [ ! -f "$ZIP" ]; then
  echo "File not found: $ZIP" >&2
  exit 1
fi

echo "[*] Checking device..."
"$ADB" devices | grep -E '[[:space:]]device$' || { echo "No device in adb mode" >&2; exit 1; }

echo "[*] Rebooting directly into sideload mode..."
"$ADB" reboot sideload

echo -n "[*] Waiting for sideload mode"
for i in $(seq 1 40); do
  sleep 2
  if "$ADB" devices 2>/dev/null | grep -q 'sideload'; then
    echo " ready"
    break
  fi
  echo -n "."
  if [ "$i" -eq 40 ]; then
    echo
    echo "Timeout. Recovery may not support 'adb reboot sideload'." >&2
    echo "Boot into recovery manually, choose 'Apply update -> Apply from ADB', then rerun without the reboot step." >&2
    exit 1
  fi
done

echo "[*] Sideloading $(basename "$ZIP") ... this takes a few minutes"
"$ADB" sideload "$ZIP"

echo "[*] Rebooting into system..."
"$ADB" reboot

echo "[*] Waiting for boot completion"
for i in $(seq 1 80); do
  sleep 3
  if "$ADB" devices 2>/dev/null | grep -qE '[[:space:]]device$'; then
    BOOTED=$("$ADB" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')
    if [ "$BOOTED" = "1" ]; then
      echo "[*] Booted. Google packages:"
      "$ADB" shell pm list packages | grep -E 'com.google.android.gms|com.android.vending|com.google.android.gsf' || true
      echo "[*] Your /data was never touched. Apps, settings and root are intact."
      exit 0
    fi
  fi
  echo -n "."
done

echo
echo "[!] Boot did not report completed in time. Check the device screen." >&2
exit 1
