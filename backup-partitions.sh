#!/bin/bash
# Full read-only partition backup over adb (root required).
# Companion script: back up before flashing anything, so a hard brick is recoverable.
#
# Usage: ./backup-partitions.sh [output_dir]
# Requires: adb in PATH, device rooted with Magisk (su available)

set -u

ADB="${ADB:-adb}"
OUT="${1:-./partition-backup/$(date +%Y%m%d)}"

mkdir -p "$OUT"

echo "[*] Enumerating partitions..."
"$ADB" shell "su -c 'ls /dev/block/by-name/'" 2>/dev/null | tr -d '\r' \
  | grep -E '^[a-zA-Z0-9_]+$' | grep -vE '^(sda|sdb|sdc|userdata)$' > "$OUT/partitions.txt"

TOTAL=$(wc -l < "$OUT/partitions.txt")
echo "[*] Backing up $TOTAL partitions (excluding userdata) into $OUT"
echo "partition,actual_size,expected_size,sha256,status" > "$OUT/manifest.csv"

DONE=0
FAILED=0
for n in $(cat "$OUT/partitions.txt"); do
  EXP=$("$ADB" shell "su -c 'blockdev --getsize64 /dev/block/by-name/$n'" 2>/dev/null | tr -d '\r' | head -1)
  [ -z "$EXP" ] && EXP=0

  "$ADB" exec-out "su -c 'dd if=/dev/block/by-name/$n bs=4M 2>/dev/null'" > "$OUT/$n.img" 2>/dev/null
  GOT=$(stat -c %s "$OUT/$n.img" 2>/dev/null || echo 0)

  if [ "$GOT" != "0" ] && [ "$GOT" = "$EXP" ]; then
    HASH=$(sha256sum "$OUT/$n.img" | awk '{print $1}')
    STATUS=OK
    DONE=$((DONE + 1))
  else
    HASH=""
    STATUS=FAIL
    FAILED=$((FAILED + 1))
  fi

  echo "$n,$GOT,$EXP,$HASH,$STATUS" >> "$OUT/manifest.csv"
  printf "[%s] %-20s %12s bytes  %s\n" "$(date +%H:%M:%S)" "$n" "$GOT" "$STATUS"
done

echo "[*] Done: $DONE OK, $FAILED failed"
echo "[*] Manifest: $OUT/manifest.csv"
echo "[!] Images contain IMEI / calibration data / device keys - keep them private."
