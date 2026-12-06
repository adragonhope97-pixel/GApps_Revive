# gapps-no-wipe

Install Google Apps on an **already-booted, already-set-up** LineageOS device **without wiping `/data`**.

> I don't know if I'm the first person to do it this way.

Most guides insist that GApps must be flashed immediately after the ROM, before the first boot — otherwise you have to factory-reset. That is bad news if you have already spent hours setting up your phone, restoring apps, and configuring root.

It turns out you can skip all of that.

## The trick

Two facts combined:

1. `adb reboot sideload` tells Android to reboot **directly into recovery's sideload mode**. No volume-key navigation, no "Apply update → Apply from ADB" menu dance.
2. A GApps zip (e.g. MindTheGapps) only writes files into `/system`, `/system/product`, and `/system/system_ext`. It never touches `/data`.

So:

```bash
adb reboot sideload
adb sideload MindTheGapps-16.0.0-arm64-*.zip
adb reboot
```

Result: Google Play services installed, all your apps/settings/root intact. No factory reset. No re-setup.

## Why bother

| | Traditional guide | This method |
|---|---|---|
| When to flash GApps | Right after ROM, before first boot | Any time, even months later |
| Data | Must be wiped | Untouched |
| Setup | Redo everything | Keep everything |
| Root | Must be re-applied | Survives |

## Tested on

- Device: Redmi Note 11 Pro (`pissarro`, 21091116C, MediaTek Dimensity 920)
- ROM: LineageOS 23.2 (`lineage-23.2-20261116-UNOFFICIAL-pissarro`, Android 16 / SDK 36, A/B + dynamic partitions)
- Recovery: LineageOS Recovery (supports `adb sideload`)
- Root: Magisk 31.1 with Zygisk enabled
- GApps: `MindTheGapps-16.0.0-arm64-20261023_034858.zip` (523,923,293 bytes)

Verified after flashing: 207 app data directories intact, Fcitx5 still default IME, both Magisk modules still active, `su` still returns `uid=0(root)`.

## Usage

Grab a matching MindTheGapps build from [MindTheGapps releases](https://github.com/MindTheGapps), then:

```bash
# if adb is not in PATH, point the script at it
ADB=/path/to/platform-tools/adb ./sideload-gapps.sh /path/to/MindTheGapps-16.0.0-arm64-*.zip
```

The script waits for sideload mode, pushes the zip, reboots, and waits for boot completion. It prints the installed Google packages at the end.

If your recovery does **not** support `adb reboot sideload`:

1. Boot into recovery manually.
2. Choose **Apply update → Apply from ADB**.
3. Run `adb sideload <zip>` yourself.

The data-preserving property is identical.

## Requirements

- A device with an A/B partition layout and LineageOS Recovery (or any recovery supporting `adb sideload`).
- Unlocked bootloader / recovery that accepts unsigned zips.
- A GApps package matching your Android version **and** CPU architecture.
- `adb` available on the host.

## Before you flash

Back up your partitions. If something goes wrong, a full image set is the only real safety net — no Magisk module can fix a hard brick.

```bash
./backup-partitions.sh ./partition-backup/20261206
```

This dumps every block device under `/dev/block/by-name/` except `userdata` over `adb exec-out`, with a `manifest.csv` containing sizes and SHA-256 hashes. It is read-only and does not consume space on the phone.

**Warning:** those images contain your IMEI,射频 calibration data, and device keys. Keep them private — never upload them to a public repo or cloud drive.

## A note on Play Integrity

This gets you working Google services, but it does **not** make your device pass Play Integrity. An unlocked bootloader plus `test-keys` builds are hardware-level signals that no module can fake. Expect:

- Working: Play Store downloads, Gmail, YouTube, Maps, contact/calendar sync
- Not working: Google Pay, banking apps' safety checks, anti-cheat in some games

## License

Scripts: MIT. MindTheGapps is distributed under its own terms — this project does not redistribute the zip.

---

*I genuinely don't know whether anyone else has written this up as a standalone project. If you did it earlier, fair enough — tell me and I'll credit you.*
