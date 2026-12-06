# gapps-no-wipe

[English](#english) · [简体中文](#简体中文) · [繁體中文（中國台灣省）](#繁體中文中國台灣省)

---

<a id="english"></a>

## English

Install Google Apps on an **already-booted, already-set-up** LineageOS device **without wiping `/data`**.

> I don't know if I'm the first person to do it this way.

Most guides insist that GApps must be flashed immediately after the ROM, before the first boot — otherwise you have to factory-reset. That is bad news if you have already spent hours setting up your phone, restoring apps, and configuring root.

It turns out you can skip all of that.

### The trick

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

### Why bother

| | Traditional guide | This method |
|---|---|---|
| When to flash GApps | Right after ROM, before first boot | Any time, even months later |
| Data | Must be wiped | Untouched |
| Setup | Redo everything | Keep everything |
| Root | Must be re-applied | Survives |

### Tested on

- Device: Redmi Note 11 Pro (`pissarro`, 21091116C, MediaTek Dimensity 920)
- ROM: LineageOS 23.2 (`lineage-23.2-20261116-UNOFFICIAL-pissarro`, Android 16 / SDK 36, A/B + dynamic partitions)
- Recovery: LineageOS Recovery (supports `adb sideload`)
- Root: Magisk 31.1 with Zygisk enabled
- GApps: `MindTheGapps-16.0.0-arm64-20261023_034858.zip` (523,923,293 bytes)

Verified after flashing: 207 app data directories intact, Fcitx5 still default IME, both Magisk modules still active, `su` still returns `uid=0(root)`.

### Usage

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

### Requirements

- A device with an A/B partition layout and LineageOS Recovery (or any recovery supporting `adb sideload`).
- Unlocked bootloader / recovery that accepts unsigned zips.
- A GApps package matching your Android version **and** CPU architecture.
- `adb` available on the host.

### Before you flash

Back up your partitions. If something goes wrong, a full image set is the only real safety net — no Magisk module can fix a hard brick.

```bash
./backup-partitions.sh ./partition-backup/20261206
```

This dumps every block device under `/dev/block/by-name/` except `userdata` over `adb exec-out`, with a `manifest.csv` containing sizes and SHA-256 hashes. It is read-only and does not consume space on the phone.

**Warning:** those images contain your IMEI, radio calibration data, and device keys. Keep them private — never upload them to a public repo or cloud drive.

### A note on Play Integrity

This gets you working Google services, but it does **not** make your device pass Play Integrity. An unlocked bootloader plus `test-keys` builds are hardware-level signals that no module can fake. Expect:

- Working: Play Store downloads, Gmail, YouTube, Maps, contact/calendar sync
- Not working: Google Pay, banking apps' safety checks, anti-cheat in some games

### License

Scripts: MIT. MindTheGapps is distributed under its own terms — this project does not redistribute the zip.

---

*I genuinely don't know whether anyone else has written this up as a standalone project. If you did it earlier, fair enough — tell me and I'll credit you.*

---

<a id="简体中文"></a>

## 简体中文

在**已经开机、已经设置好**的 LineageOS 设备上安装 Google 服务，**不清除 `/data`**。

> 我不知道我是不是第一个这么做的。

大多数教程都要求：刷完 ROM 后必须立刻刷 GApps，要在首次开机前完成，否则只能恢复出厂设置。如果你已经花了几小时设置手机、恢复应用、配置 root，这消息就很糟糕了。

结果发现完全不必如此。

### 原理

两个事实叠加：

1. `adb reboot sideload` 会让 Android 直接重启进入 recovery 的 sideload 模式。不用音量键导航，也不用点「Apply update → Apply from ADB」菜单。
2. GApps 包（比如 MindTheGapps）只会往 `/system`、`/system/product`、`/system/system_ext` 写文件，从不碰 `/data`。

所以：

```bash
adb reboot sideload
adb sideload MindTheGapps-16.0.0-arm64-*.zip
adb reboot
```

结果：Google Play 服务装好了，你的应用、设置和 root 全都还在。不用恢复出厂，不用重新设置。

### 为什么这么做

| | 传统教程 | 本方法 |
|---|---|---|
| 刷 GApps 的时机 | 刷完 ROM 立刻、首次开机前 | 任何时候，几个月后也行 |
| 数据 | 必须清除 | 原样保留 |
| 设置 | 全部重来 | 保持原样 |
| Root | 需要重新刷 | 不受影响 |

### 测试环境

- 设备：Redmi Note 11 Pro（`pissarro`，21091116C，联发科天玑 920）
- 系统：LineageOS 23.2（`lineage-23.2-20261116-UNOFFICIAL-pissarro`，Android 16 / SDK 36，A/B 分区 + 动态分区）
- Recovery：LineageOS Recovery（支持 `adb sideload`）
- Root：Magisk 31.1，已开启 Zygisk
- GApps：`MindTheGapps-16.0.0-arm64-20261023_034858.zip`（523,923,293 字节）

刷入后验证：207 个应用数据目录完好，Fcitx5 仍是默认输入法，两个 Magisk 模块仍然生效，`su` 依旧返回 `uid=0(root)`。

### 用法

从 [MindTheGapps releases](https://github.com/MindTheGapps) 下载匹配你系统版本和架构的包，然后：

```bash
# 如果 adb 不在 PATH 里，用 ADB 变量指过去
ADB=/path/to/platform-tools/adb ./sideload-gapps.sh /path/to/MindTheGapps-16.0.0-arm64-*.zip
```

脚本会等待设备进入 sideload 模式、推送刷机包、重启并等待开机完成，最后列出已安装的 Google 包。

如果你的 recovery **不支持** `adb reboot sideload`：

1. 手动进入 recovery。
2. 选择 **Apply update → Apply from ADB**。
3. 自己执行 `adb sideload <zip>`。

保留数据的效果完全一样。

### 前置要求

- A/B 分区布局的设备，以及 LineageOS Recovery（或任何支持 `adb sideload` 的 recovery）。
- 已解锁 BootLoader / recovery 接受未签名 zip。
- GApps 包必须匹配你的 Android 版本**和** CPU 架构。
- 电脑上有 `adb`。

### 动手之前

先备份分区。万一出问题，完整镜像是唯一真正的安全网——没有哪个 Magisk 模块能救硬砖。

```bash
./backup-partitions.sh ./partition-backup/20261206
```

脚本会通过 `adb exec-out` 把 `/dev/block/by-name/` 下除 `userdata` 外的所有块设备读出来，并生成含大小和 SHA-256 的 `manifest.csv`。全程只读，不占手机空间。

**警告：** 这些镜像包含你的 IMEI、射频校准数据和设备密钥。务必妥善保管——绝不要上传到公开仓库或网盘。

### 关于 Play Integrity

这个方案能让 Google 服务正常工作，但**不能**让你的设备通过 Play Integrity。已解锁 BootLoader 加上 `test-keys` 签名是硬件级信号，任何模块都伪造不了。预期：

- 能用：Play 商店下载、Gmail、YouTube、地图、联系人/日历同步
- 不能用：Google Pay、银行 App 的安全检测、部分游戏反作弊

### 许可

脚本：MIT。MindTheGapps 遵循其自身条款——本项目不分发该 zip。

---

*说真的，我不知道之前有没有人把这件事写成一个独立项目。如果你早就做过了，那算我孤陋寡闻——告诉我，我把你加上。*

---

<a id="繁體中文中國台灣省"></a>

## 繁體中文（中國台灣省）

在**已經開機、已經設定好**的 LineageOS 裝置上安裝 Google 服務，**不清空 `/data`**。

> 我不知道我是不是第一個這麼做的。

大多數教學都要求：刷完 ROM 後必須立刻刷 GApps，要在首次開機前完成，否則只能回復出廠設定。如果你已經花了好幾小時設定手機、還原應用程式、設定 root，這消息實在很糟。

結果發現完全不必如此。

### 原理

兩個事實疊加：

1. `adb reboot sideload` 會讓 Android 直接重開進入 recovery 的 sideload 模式。不用音量鍵導航，也不用點「Apply update → Apply from ADB」選單。
2. GApps 套件（例如 MindTheGapps）只會寫入 `/system`、`/system/product`、`/system/system_ext`，從不碰 `/data`。

所以：

```bash
adb reboot sideload
adb sideload MindTheGapps-16.0.0-arm64-*.zip
adb reboot
```

結果：Google Play 服務裝好了，你的應用程式、設定和 root 全都還在。不用回復出廠，不用重新設定。

### 為什麼這麼做

| | 傳統教學 | 本方法 |
|---|---|---|
| 刷 GApps 的時機 | 刷完 ROM 立刻、首次開機前 | 任何時候，幾個月後也行 |
| 資料 | 必須清除 | 原樣保留 |
| 設定 | 全部重來 | 保持原樣 |
| Root | 需要重新刷 | 不受影響 |

### 測試環境

- 裝置：Redmi Note 11 Pro（`pissarro`，21091116C，聯發科天璣 920）
- 系統：LineageOS 23.2（`lineage-23.2-20261116-UNOFFICIAL-pissarro`，Android 16 / SDK 36，A/B 分割區 + 動態分割區）
- Recovery：LineageOS Recovery（支援 `adb sideload`）
- Root：Magisk 31.1，已開啟 Zygisk
- GApps：`MindTheGapps-16.0.0-arm64-20261023_034858.zip`（523,923,293 位元組）

刷入後驗證：207 個應用程式資料目錄完好，Fcitx5 仍是預設輸入法，兩個 Magisk 模組仍然生效，`su` 依舊回傳 `uid=0(root)`。

### 用法

從 [MindTheGapps releases](https://github.com/MindTheGapps) 下載匹配你系統版本和架構的套件，然後：

```bash
# 如果 adb 不在 PATH 裡，用 ADB 變數指過去
ADB=/path/to/platform-tools/adb ./sideload-gapps.sh /path/to/MindTheGapps-16.0.0-arm64-*.zip
```

指令碼會等待裝置進入 sideload 模式、推送刷機包、重開並等待開機完成，最後列出已安裝的 Google 套件。

如果你的 recovery **不支援** `adb reboot sideload`：

1. 手動進入 recovery。
2. 選擇 **Apply update → Apply from ADB**。
3. 自己執行 `adb sideload <zip>`。

保留資料的效果完全一樣。

### 前置需求

- A/B 分割區配置的裝置，以及 LineageOS Recovery（或任何支援 `adb sideload` 的 recovery）。
- 已解鎖 BootLoader / recovery 接受未簽名 zip。
- GApps 套件必須匹配你的 Android 版本**和** CPU 架構。
- 電腦上有 `adb`。

### 動手之前

先備份分割區。萬一出問題，完整映像檔是唯一真正的安全網——沒有哪個 Magisk 模組能救硬磚。

```bash
./backup-partitions.sh ./partition-backup/20261206
```

指令碼會透過 `adb exec-out` 把 `/dev/block/by-name/` 下除 `userdata` 外的所有區塊裝置讀出來，並產生含大小和 SHA-256 的 `manifest.csv`。全程唯讀，不佔手機空間。

**警告：** 這些映像檔包含你的 IMEI、射頻校準資料和裝置金鑰。務必妥善保管——絕不要上傳到公開倉庫或雲端硬碟。

### 關於 Play Integrity

這個方案能讓 Google 服務正常運作，但**不能**讓你的裝置通過 Play Integrity。已解鎖 BootLoader 加上 `test-keys` 簽章是硬體層級的訊號，任何模組都偽造不了。預期：

- 可用：Play 商店下載、Gmail、YouTube、地圖、聯絡人/日曆同步
- 不可用：Google Pay、銀行 App 的安全檢測、部分遊戲防作弊

### 授權

指令碼：MIT。MindTheGapps 遵循其自身條款——本專案不分發該 zip。

---

*說真的，我不知道之前有沒有人把這件事寫成一個獨立專案。如果你早就做過了，那算我孤陋寡聞——告訴我，我把你加上。*
