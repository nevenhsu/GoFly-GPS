# GoFly GPS

<img src="app/GoFly/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png" alt="GoFly GPS App Logo" width="112" height="112">

**English** · [繁體中文](README.zh-Hant.md) · [简体中文](README.zh-Hans.md)

GoFly GPS is an iPhone app for choosing and moving a simulated GPS location on your own device. **GoFly GPS for Mac** installs the iPhone app over USB with your own Apple Account in Xcode and renews its signing so you can keep using it.

[**Download the latest GoFly GPS for Mac (DMG)**](https://github.com/nevenhsu/GoFly-GPS/releases/tag/v1.2.2)

**Development status (2026-11-02): GoFly GPS iOS app development is complete.** It supports installation through GoFly GPS for Mac or as an IPA through SideStore / AltStore. Known limitations and remaining verification are listed below.

## Three ways to install GoFly GPS

| Installation | Pairing | Signing renewal |
| --- | --- | --- |
| [GoFly GPS for Mac](#install-dmg) | The Mac app installs GoFly and delivers pairing over USB. | **Renew Signing** in the Mac app, or keep it open for automatic renewal. |
| [SideStore Nightly + LiveContainer](#set-up-livecontainer-with-built-in-sidestore-nightly) | Use **idevice_pair** to create a Remote Pairing file for the built-in SideStore and for GoFly. | [**LiveContainer → Refresh All Apps**](#refresh-built-in-sidestore-every-evening) in Shortcuts. |
| [Standalone SideStore Nightly](#install-with-standalone-sidestore-nightly) | Use **idevice_pair** to create a Remote Pairing file for SideStore and GoFly. | [**SideStore → Refresh All Apps**](#refresh-standalone-sidestore-nightly-every-evening) in Shortcuts. |

## What the iPhone app does

**Light**

<div style="overflow-x: auto; white-space: nowrap;">
  <img src="docs/images/ios/map-teleport.png" alt="Map and teleport" width="180">&nbsp;&nbsp;<img src="docs/images/ios/routes.png" alt="Route planning" width="180">&nbsp;&nbsp;<img src="docs/images/ios/joystick.png" alt="Joystick and wander" width="180">
</div>

<br>

**Dark**

<div style="overflow-x: auto; white-space: nowrap;">
  <img src="docs/images/ios/map-teleport-dark.png" alt="Map and teleport" width="180">&nbsp;&nbsp;<img src="docs/images/ios/routes-dark.png" alt="Route planning" width="180">&nbsp;&nbsp;<img src="docs/images/ios/joystick-dark.png" alt="Joystick and wander" width="180">
</div>

<br>

- **Map and search** — find a place and jump to it; the map follows a Google Maps–style layout.
- **Teleport** — move the simulated location to a chosen point and hold it there.
- **Routes** — plan a route between points (including road routing), save it, import GPX files, and run it at walking, bicycle, scooter or car speed.
- **Joystick** — steer manually with an on-screen joystick.
- **Wander** — walk along roads automatically, with manual takeover.
- **Favorites and saved routes** — kept on the phone and preserved when the app is re-signed.
- **Session status and recovery** — a status pill shows connection state; the app reconnects automatically and lets you retry, stop, or **restore your real GPS**.
- **Languages** — English, Traditional Chinese and Simplified Chinese.

## Set up Clash Mi

Starting with 1.2.0, GoFly uses [Clash Mi](https://apps.apple.com/app/clash-mi/id6744321968) by default, with a dedicated Loopback profile. The profile sends TCP connections to `10.7.0.1` back to the iPhone and sends other traffic directly. It requires no proxy server or paid subscription.

**LocalDevVPN still works.** GoFly connects through the same `10.7.0.1` address, so an iPhone that already has LocalDevVPN can keep using it. With Clash Mi you do not need LocalDevVPN at all, and you do not switch between two VPNs: one Clash Mi connection serves SideStore refresh and GoFly GPS. LocalDevVPN was removed from the App Store, so new users should set up Clash Mi. If LocalDevVPN works for you, you can stay on your current GoFly version and skip 1.2.0.

### Set up on iPhone

Do these steps on the iPhone with **Wi-Fi** connected. Steps 2–6 are needed only once.

1. **Install Clash Mi** from the [App Store](https://apps.apple.com/app/clash-mi/id6744321968). Use version **1.0.34.2000** or later.
2. **Open the import screen.** Use any one of these:
   - **From the Mac app:** with the iPhone on USB, click **Open Import on iPhone** on the setup screen. Clash Mi opens on the iPhone with the profile filled in. Unlock the iPhone first.
   - **From GoFly:** in **Connect VPN Tunnel** during onboarding, or **Settings → VPN Tunnel**, tap **Import Loopback Profile**.
   - **Manually in Clash Mi:** go to **My Profiles → + → Add Profile Link** (or **Add profile URL**), paste the URL below, and name the profile **GoFly Loopback**. This profile includes its own DNS settings.

     ```text
     https://iamgasgass.github.io/iLoaderX/Loopback.yaml
     ```
3. **Check Core Override.** On the add screen, set **Core Override** to the built-in override (shown as 內置-覆寫), then tap **Add**. The Mac app and GoFly imports select it for you; for a manual import, choose it yourself.
4. **Connect.** In **My Profiles**, select **GoFly Loopback**. Return to the Clash Mi home screen and turn on the connection switch.
5. **Allow the VPN.** When iOS asks to add a VPN configuration, tap **Allow** and enter the iPhone passcode.
6. **Turn on Always Connected.** In Clash Mi's **App Settings**, turn on **Always Connected** (始終保持連線). The VPN then reconnects on its own after an unexpected drop, such as a network change. If you turn the connection off yourself, it stays off until you turn it on again in Clash Mi.
7. **Check in GoFly.** Open GoFly and tap **Check connection** in onboarding, or check that **Settings → VPN Tunnel** shows **Connected**. After pairing and device setup are complete, try a teleport and check the location in Apple Maps. Tap **Stop Service** in GoFly when finished.

For later use, tap **Open Clash Mi** in GoFly and connect with the same profile.

### If it does not connect

- **Clash Mi is connected but GoFly is not:** confirm **GoFly Loopback** is selected, Wi-Fi is connected, and **Settings → Privacy & Security → Local Network** allows GoFly. If GoFly runs inside LiveContainer, allow **LiveContainer** there instead. Reconnect Clash Mi and check again.
- **The map is blank or other apps lose internet:** open the profile in Clash Mi, confirm **Core Override** is the built-in override (內置-覆寫), and reconnect. If it still fails, delete the old GoFly Loopback profile, import the link above again, and reconnect.
- **The import screen does not appear:** update Clash Mi to 1.0.34.2000 or later, or import manually.

## What the Mac app does

GoFly GPS for Mac is not a location tool. It re-signs the verified IPA with **your** Xcode signing Team, installs it on the iPhone you connect, hands over the pairing and device support the iPhone app needs, and confirms completion only after the iPhone reports back. Afterwards it can **renew signing** over USB or Wi-Fi, automatically when the signature is close to expiry while the Mac app is open. Existing app data is kept on renewal.

## Requirements

| Item | Requirement |
| --- | --- |
| Mac | Apple Silicon, macOS 15 or later (new enough for your Xcode). |
| Xcode | Full Xcode from the App Store with the iOS platform installed. GoFly GPS guides you through this on a fresh Mac. |
| Apple Account | Your own, signed in under Xcode → Settings → Apple Accounts. A free Personal Team works. GoFly GPS never sees your password. |
| iPhone | iOS 26 or later, unlocked, USB data cable for the first install, **Developer Mode** on, and this Mac trusted. |
| iPhone app | [Clash Mi](https://apps.apple.com/app/clash-mi/id6744321968) installed with the Loopback profile and allowed to add a VPN. |
| Network | Needed for Apple signing and map search. |

Free Personal Team signing normally expires after about seven days; keep the Mac app open and it renews automatically, or press **Renew Signing**. Treat the expiry date shown in the Mac app as informational until you have verified it on your own device.

## Install (DMG)

1. Download `GoFly-GPS-1.2.2-arm64.dmg` and `GoFly-GPS-1.2.2-arm64.dmg.sha256` from the [latest Mac release](https://github.com/nevenhsu/GoFly-GPS/releases/tag/v1.2.2) into the same folder.
2. Verify the download. The result must be `OK`:

   ```sh
   shasum -a 256 -c GoFly-GPS-1.2.2-arm64.dmg.sha256
   ```
3. Open the DMG, then **run the installer from Terminal** (double-clicking `install.sh` is blocked by macOS):

   ```sh
   bash /Volumes/GoFly/install.sh
   ```

   It installs only `/Applications/GoFly.app`, asks before replacing an existing copy, removes the download quarantine from that app, and opens it. It does not use `sudo`, change Gatekeeper, or touch GoFly GPS data. Type `y` and press **Enter** when asked.
4. In GoFly GPS for Mac, follow the on-screen steps to prepare Xcode, then connect the iPhone by USB, trust the Mac, and enable Developer Mode. Select the latest IPA from GitHub or choose a local IPA with its matching `.ipa.sig`. After verification, install GoFly GPS.
5. On the iPhone, trust the developer (Settings → General → VPN & Device Management), set up the Loopback profile and connect Clash Mi on Wi-Fi, then open GoFly GPS. The Mac app finishes when it reads back the iPhone's confirmation.

The app is ad-hoc signed, **not notarized**, so macOS will not open it by double-click; use the installer above. If you copy the app yourself, run `xattr -dr com.apple.quarantine /Applications/GoFly.app`.

## Install the IPA with SideStore Nightly

If you'd rather not use the Mac app, [SideStore](https://sidestore.io) or [AltStore](https://altstore.io) can re-sign and install the same IPA with your Apple ID. For a standalone SideStore installation, follow the steps below. You can also [run GoFly inside LiveContainer](#run-gofly-gps-inside-livecontainer).

**Before you start**

- iPhone on iOS 26 or later with **Developer Mode** on.
- [Clash Mi](https://apps.apple.com/app/clash-mi/id6744321968) installed with the Loopback profile and allowed to add a VPN; stay on Wi‑Fi while using GoFly GPS.
- A computer with [iloader](https://github.com/nab138/iloader/releases/latest) 2.4.3 or later, [idevice_pair](https://github.com/jkcoxson/idevice_pair/releases/latest), and a USB data cable.

### Install with standalone SideStore Nightly

1. Connect and unlock the iPhone over USB. In iloader, select the iPhone, choose **Reset Anisette State**, sign in with your Apple Account, and install **SideStore (Nightly)**. Trust the developer in **Settings → General → VPN & Device Management** and restart if prompted.
2. Complete the [shared SideStore Nightly setup](#shared-sidestore-nightly-setup) from Remote Pairing through the first successful **Refresh All**.
3. Keep Wi‑Fi and **Clash Mi** connected and install GoFly GPS using one of these options.

   - **From a URL.** Copy the link to **`com.neven.gofly.ipa`** from **Assets** in the [latest GoFly GPS release](https://github.com/nevenhsu/GoFly-GPS/releases/latest). In **SideStore → My Apps → + → Install from URL**, paste it and tap **Continue**.
   - **Open directly in SideStore.** Copy the `sidestore://` URL from **SideStore Nightly URL install** in the [latest release notes](https://github.com/nevenhsu/GoFly-GPS/releases/latest). Paste it into Safari on the iPhone and confirm opening it in SideStore.

   - **From Files.** Download `GoFly-GPS-1.2.2.ipa` and `GoFly-GPS-1.2.2.ipa.sha256` from the [GoFly GPS 1.2.2 release](https://github.com/nevenhsu/GoFly-GPS/releases/tag/v1.2.2). Verify that the checksum command prints `OK`, transfer the IPA to the iPhone, and select it under **My Apps → + → Choose from Files**.

     ```sh
     shasum -a 256 -c GoFly-GPS-1.2.2.ipa.sha256
     ```

   Confirm installation in SideStore. Once it finishes, follow the [GoFly first-launch steps](#first-launch-of-gofly-gps).
4. Free Apple Account signing lasts about 7 days. Keep Wi‑Fi and Clash Mi connected and refresh SideStore and GoFly GPS regularly, or [schedule automatic refresh](#refresh-standalone-sidestore-nightly-every-evening). Refreshing keeps your GoFly GPS data.

If using **AltStore** instead: follow the [AltStore guide](https://faq.altstore.io/) to install AltServer on your computer and AltStore on your iPhone, then choose the verified `.ipa` under **My Apps → +** and keep it refreshed.

### Run GoFly GPS inside LiveContainer

1. Set up [LiveContainer + SideStore Nightly](#set-up-livecontainer-with-built-in-sidestore-nightly) and import the signing certificate. Use a GoFly IPA that includes the LiveContainer Local Network fix.
2. In **LiveContainer → Apps → +**, select the verified GoFly IPA. In **Apps**, hold GoFly and open **Settings**. Turn on **Fix File Picker** for pairing file import and **Fix Background Processing Tasks** for background routes and wandering. If GoFly is already running, reopen it after saving. [LiveContainer compatibility fix](https://github.com/LiveContainer/LiveContainer/issues/1710)
3. Connect **Clash Mi**, open GoFly from the LiveContainer Apps list, and follow the first-launch steps below. If iOS opens Settings at the Local Network step, enable **Settings → Privacy & Security → Local Network → LiveContainer**, return to GoFly, and tap **Allow** again if needed. [LiveContainer install and compatibility guide](https://github.com/LiveContainer/LiveContainer#features--guides)

This IPA includes the LiveContainer Local Network fix. Full device validation for this release is pending.

### First launch of GoFly GPS

1. Follow the Location and Local Network prompts, connect **Clash Mi**, and complete the VPN check.
2. If GoFly GPS shows **Import pairing file**, select this iPhone's **Remote Pairing** file created with **idevice_pair** or its `pairingFile.plist` exported from **iloader → Manage Pairing File → Export (Not Recommended)**. Transfer the file to the iPhone's Files app first.
3. If GoFly GPS prompts to download device support (DDI), stay online and follow the on-screen instructions.

GoFly verifies a Remote Pairing export without a device UDID through the VPN tunnel before saving it. The import flow is pending device validation in this release. The IPA does not need the Mac app; the Mac installer keeps its USB pairing flow. On 2026-11-02, import, teleport, background route movement, and positioning after an iPhone restart were verified on a device installed with SideStore; auto-wander in the background was fixed and device-tested (when a segment ends in the background it keeps running in place while the next road is planned, instead of pausing).

To build the unsigned IPA and SHA-256 file, run `bash app/GoFly/scripts/package-ipa.sh` on a Mac with Xcode in `/Applications/Xcode.app` and internet access. On the first run (or after the native pin changes) it fetches the pinned idevice commit, downloads the checksum-verified Rust toolchain, and builds the native library under `work/gofly-ios/`; later runs reuse it. Output always goes to `work/dist/ipa/`; an earlier IPA and checksum of the same version move to `work/dist/ipa/archive/<UTC time>/` instead of being overwritten or deleted. The Mac build is unchanged.

### Set up LiveContainer with built-in SideStore (Nightly)

Download the latest [iloader](https://github.com/nab138/iloader/releases/latest) and [idevice_pair](https://github.com/jkcoxson/idevice_pair/releases/latest) on your computer, and install [Clash Mi](https://apps.apple.com/app/clash-mi/id6744321968) on your iPhone. Remote Pairing requires iOS 17.4 or later. GoFly GPS still requires iOS 26 or later.

#### Install the Nightly

1. Back up any existing LiveContainer data before updating. Keep the original app installed.
2. Connect the iPhone over USB, unlock it, and tap **Trust** if prompted.
3. Open iloader (2.4.3 or later), select the iPhone, choose **Reset Anisette State**, sign in with your Apple ID, and install **LiveContainer + SideStore (Nightly)**. See the [official installation guide](https://livecontainer.github.io/docs/installation/lc_sidestore#method-2-iloader).
4. On the iPhone, trust the developer in **Settings → General → VPN & Device Management** and follow any restart prompt. If needed, enable **Developer Mode** in **Settings → Privacy & Security** and restart as prompted.
5. Complete the [shared SideStore Nightly setup](#shared-sidestore-nightly-setup), then [import the signing certificate into LiveContainer](#import-the-signing-certificate-into-livecontainer).

### Shared SideStore Nightly setup

Follow these sections in order for standalone SideStore and SideStore built into LiveContainer.

#### Create and import a Remote Pairing file with idevice_pair

1. Keep the iPhone connected over USB, unlocked, and on the Home Screen. If SideStore or LiveContainer is open, force-close it.
2. In **idevice_pair**, select the connected iPhone and choose **Remote Pairing** (**RPPairing**). Click **Create** and follow the prompts on the iPhone. Click **Validate**, then use **Save to file…** and transfer the file to the iPhone's Files app.
3. Open SideStore, either directly or from LiveContainer. At the pairing prompt, select only the **Remote Pairing** file created with **idevice_pair** in step 2 to avoid repeated prompts to import a pairing file.
4. Skip Apple Account sign-in in SideStore onboarding and go to **Settings**. Keep the file in Files so you can select it again if GoFly displays **Import pairing file**.

Use a Remote Pairing-only file here to avoid mixed-format import errors. [SideStore pairing guide](https://docs.sidestore.io/docs/troubleshooting/common-issues)

#### Configure Anisette before signing in

1. In **Settings → User Customizations**, turn off **On-Device Anisette**. Force-close and reopen SideStore or LiveContainer if prompted.
2. In **Settings → Anisette Servers**, select **SideStore (New)** and turn off **Enable Auto Rotation**. [Server setup](https://docs.sidestore.io/docs/troubleshooting/common-issues)
3. Open **Settings → User Customizations → Anisette Client Configuration** and enter these two values.

   **Client Info**

   ```text
   <Mac14,15> <Mac OS X;27.0.1;26A434> <com.apple.AuthKit/1 (com.apple.akd/1.0)>
   ```

   **User Agent**

   ```text
   akd/1.0 CFNetwork/3896.100.1.1.1 Darwin/27.0.0
   ```

   Tap **Save Overrides**, then go back to **User Customizations → Reset adi.pb**. Keep **Keep header customizations** checked and tap **Reset & Sign Out**.

#### Point SideStore at Clash Mi

Set the loopback address in SideStore before signing in.

1. Open SideStore → **Settings → Connection Config**.
2. Set **Device IP** to `10.7.0.1`.
3. Leave **RemotePair Port** as it is, or on auto-detect.
4. Tap **Confirm** to apply the settings, then continue to sign-in. [Nightly Connection Config](https://github.com/SideStore/SideStore/blob/cd260851/SideStore/Views/Settings/Advanced/Connection/ConnectionConfigView.swift#L317-L345)

Verified on a device with iOS 27.2.1 (2026-12): with only the Clash Mi Loopback VPN connected, SideStore refresh and GoFly GPS location simulation both worked, with no LocalDevVPN and no switching between VPNs. On an iPhone 15, internet access worked with and without the built-in core override; GoFly keeps 內置-覆寫 as the default. Running a normal proxy subscription and the loopback in the same Clash Mi profile has not been tested. References: [Sidestore-ClashMi](https://github.com/tom-snow/Sidestore-ClashMi), [LiveContainer #1478](https://github.com/LiveContainer/LiveContainer/issues/1478), [Loopback profile notes](https://iamgasgass.github.io/iLoaderX/loopback.html).

#### Sign in and verify signing

1. Connect Wi‑Fi and the [Clash Mi Loopback profile](#set-up-clash-mi). Sign in to SideStore with the same Apple Account you used in iloader and complete two-factor authentication.
2. Tap **My Apps → Refresh All** and confirm the refresh succeeds. If SideStore reports a missing or invalid pairing file or UDID, check **Pairing File Management** and confirm the Remote Pairing file is still selected. If necessary, validate and reimport it with idevice_pair.
3. If the pairing or UDID error persists during refresh, try **Settings → Pairing File Management → Reset Pairing Files** in SideStore, then force-close SideStore or LiveContainer. [SideStore pairing troubleshooting](https://docs.sidestore.io/docs/troubleshooting/common-issues)
4. Connect and unlock the iPhone over USB. In **iloader → Manage Pairing File → Export (Not Recommended)**, save `pairingFile.plist` to your computer and transfer it to the iPhone's Files app. Reopen SideStore and select the exported file at the pairing prompt, then retry **Refresh All**. [iloader export source](https://github.com/nab138/iloader/blob/main/src-tauri/src/pairing.rs#L251-L280)

   The **Place** option in iloader transfers the same pairing data directly into the app's Documents folder as `ALTPairingFile.mobiledevicepairing`. [iloader pairing file guide](https://docs.sidestore.io/docs/advanced/pairing-file) · [iloader pairing source](https://github.com/nab138/iloader/blob/main/src-tauri/src/pairing.rs#L38-L46)

### Import the signing certificate into LiveContainer

1. After the first successful refresh, exit built-in SideStore. In LiveContainer, go to **Settings → Import Certificate from SideStore** and confirm. The button changes to **Remove Certificate** when the import succeeds.
2. Open **JIT-Less Mode Diagnose** to confirm the setup status. [Official post-install setup](https://livecontainer.github.io/docs/installation/lc_sidestore#setup-after-installing)

## Refresh standalone SideStore Nightly every evening

Open and sign in to the standalone SideStore first. Set up Clash Mi as described in [Point SideStore at Clash Mi](#point-sidestore-at-clash-mi), and connect the Loopback profile once. In Shortcuts, search for **SideStore** and check that it offers **Refresh All Apps**. [SideStore’s Refresh All Apps action](https://github.com/SideStore/SideStore/blob/develop/AltStore/Intents/App%20Intents/RefreshAllAppsIntent.swift)

In the Shortcuts app, open **Automation**, create a new automation, and paste this prompt into the AI in Shortcuts.

```text
Create a shortcut named "SideStore Auto Re-sign".
1. Run every evening at 10:00 PM.
2. Get the connected Wi-Fi network name (SSID). If there is no name, stop the shortcut.
3. Run Clash Mi's "ON/OFF" action with "ON" selected, then wait 5 seconds.
4. Run "Refresh All Apps" from the SideStore app.
5. When refresh succeeds, add "Show Notification" with the text "All apps have been refreshed".
```

Run the shortcut manually once and allow any iOS prompts. Then check that a scheduled run while the iPhone is locked extends the expiry shown in SideStore. If the shortcut fails, refresh manually from **SideStore → My Apps → Refresh All**. [Apple’s guide to Shortcuts automations](https://support.apple.com/guide/shortcuts/add-automations-apdfbdbd7123/ios)

## Refresh built-in SideStore every evening

### 1. Create the Refresh All Apps shortcut manually (official steps)

1. Make sure you have already opened and signed in to the built-in SideStore inside LiveContainer (otherwise the **Refresh All Apps** action may not appear in Shortcuts).
2. In the Shortcuts app, create a new shortcut.
3. Tap **Search Actions**, search for **LiveContainer**, and add **Refresh All Apps**. If the action is still missing, open and sign in to built-in SideStore from inside LiveContainer, then search again. [LiveContainer auto-refresh guide](https://livecontainer.github.io/docs/installation/lc_sidestore#auto-refresh-shortcut)
4. Tap the arrow on the **Refresh All Apps** action and turn off **Show When Run**.

### 2. Create the automation with a prompt

Before running the automation, select the Loopback profile in Clash Mi and connect once to allow the VPN configuration.

In the Shortcuts app, open **Automation**, create a new automation and paste this prompt:

```text
Create an automation shortcut named "LiveContainer Auto Re-sign".
1. Every day at 10:00 PM.
2. Get the name (SSID) of the connected Wi‑Fi network. If no name is returned, stop the shortcut.
3. Add the Clash Mi “ON/OFF” action, set it to “ON”, then wait 5 seconds.
4. Run "Refresh All Apps" from the LiveContainer app in Shortcuts.
5. When refresh succeeds, add "Show Notification" with the text "All apps have been refreshed".
```

After creating the automation, run it manually once. iOS asks you to confirm that the automation may run another shortcut (Refresh All Apps); allow it, or the scheduled run cannot call it. Then try a scheduled run with the iPhone locked. LiveContainer has a reported issue where the refresh action can fail if the built-in SideStore has not been opened. [LiveContainer issue #1572](https://github.com/LiveContainer/LiveContainer/issues/1572)

## Add a LiveContainer app to the Home Screen

### 1. Prepare

- In LiveContainer, long-press the app (for example GoFly GPS), choose **Save App Icon** and save it to iCloud Drive.
- Long-press the app again and choose **Copy Launch URL**.

### 2. Create the iOS shortcut

- Open the Shortcuts app and tap **+** in the top-right corner to create a shortcut.
- Search for and add **Launch App**. This action is provided by LiveContainer and requires the `LaunchAppExtension` extension to be enabled when you install LiveContainer.
- Tap the field in the action and paste the launch URL you copied. [LiveContainer guide](https://livecontainer.github.io/docs/guides/add-to-home-screen)
- Tap the shortcut name at the top and rename it to the app name (for example GoFly GPS).

### 3. Add it to the Home Screen and set the icon

- Tap the share button at the bottom of the shortcut and choose **Add to Home Screen**.
- Tap the default icon, choose **Choose File**, pick the app icon you saved, rename it to match the app, and tap **Add**.

## Let an AI install it for you

Paste a GitHub link and one of the prompts below into an AI assistant that can run shell commands (and, ideally, operate your computer):

**Route 1: Mac app (DMG) + Clash Mi**

```text
Install GoFly GPS for me from https://github.com/nevenhsu/GoFly-GPS.

1. Read README.md and docs/AI-INSTALL.md in that repository first.
2. Do not build from source. Download the newest release's
   GoFly-GPS-<version>-arm64.dmg and its .sha256 file into a new empty folder
   (for example with `gh release download`), run `shasum -a 256 -c` and stop
   if the result is not OK.
3. Mount the DMG and run `bash /Volumes/GoFly/install.sh` in Terminal. Do not
   double-click it, use sudo, or disable Gatekeeper. Answer the replace prompt
   only if I confirm.
4. Open GoFly GPS for Mac and walk me through its steps. I will do Apple sign-in,
   2FA, the Keychain password prompt, iPhone trust, Developer Mode, the VPN
   permission and the Clash Mi install. Never ask me to paste passwords,
   pairing files or tokens into the chat.
5. When the Mac app reaches the iPhone steps, walk me through the README's
   "Set up Clash Mi" section: with the iPhone on USB and unlocked, click
   "Open Import on iPhone" in the Mac app. On the iPhone I keep Core Override
   on 內置-覆寫, tap Add, select GoFly Loopback, connect, allow the VPN, and
   turn on Always Connected in Clash Mi's App Settings. Then I open GoFly.
6. Do not uninstall anything or delete app data. If something is interrupted,
   use the app's "Start over" instead of improvising.
7. Report what is done, what I still need to do on the iPhone, and any
   blocker. Installation success does not prove location simulation works;
   say that separately.
```

**Route 2: LiveContainer + SideStore (`.ipa`) + Clash Mi** — no Mac app needed

```text
Help me install GoFly GPS on my iPhone with LiveContainer, its built-in SideStore,
and Clash Mi from https://github.com/nevenhsu/GoFly-GPS.

1. Read README.md and docs/AI-INSTALL.md in that repository first.
2. Do not build from source. Download the latest release's GoFly-GPS-<version>.ipa
   and its .sha256 file into a new empty folder, run `shasum -a 256 -c`, and stop
   if the result is not OK.
3. First walk me through the README's "Set up Clash Mi" section on the iPhone:
   install Clash Mi, import the GoFly Loopback link manually with Core Override
   on 內置-覆寫, connect, allow the VPN, and turn on Always Connected.
4. Walk me through the README's "Set up LiveContainer with built-in SideStore
   (Nightly)" section:
   a. Install LiveContainer + SideStore (Nightly) with iloader over USB.
   b. With the iPhone on USB and unlocked, create a Remote Pairing (RPPairing)
      file in idevice_pair, Validate it, save it, and transfer it to the iPhone.
   c. At the pairing prompt, select only the Remote Pairing file from
      idevice_pair. Skip Apple Account sign-in in SideStore onboarding.
   d. Follow the shared SideStore Nightly setup. Configure Anisette, set
      Connection Config -> Device IP to 10.7.0.1, and tap Confirm before
      signing in. After Refresh All succeeds over Clash Mi, import the
      certificate into LiveContainer.
   e. Install the GoFly GPS IPA in LiveContainer, open it with Clash Mi
      connected, and import the idevice_pair Remote Pairing file or the iloader
      export for this iPhone in GoFly GPS.
5. If Apple ID sign-in fails, use the README troubleshooting entry for the app
   showing the error (desktop iloader or built-in SideStore).
6. I will handle Apple ID sign-in, 2FA, iPhone trust, Developer Mode, and VPN
   permissions myself. Never ask for passwords, pairing files, or tokens in chat.
7. Report what is done, what I still need to do on the iPhone, and any
   blocker. Installation success does not prove location simulation works;
   say that separately.
```

The full runbook for AI assistants is in [docs/AI-INSTALL.md](docs/AI-INSTALL.md).

**Route 3. Standalone SideStore Nightly + Clash Mi**

```text
Help me install GoFly GPS from the latest GitHub Release using standalone SideStore (Nightly).
1. Install standalone SideStore Nightly and follow the shared SideStore Nightly setup through the first successful Refresh All.
2. With Clash Mi connected, install GoFly using the standalone guide's Install from URL, sidestore:// link, or verified local IPA.
3. If GoFly asks for a pairing file after its VPN check, select this iPhone's Remote Pairing file from idevice_pair or pairingFile.plist from iloader.
4. If I choose scheduled renewal, guide me to Automation in the Shortcuts app and have me paste the prompt from the README section "Refresh standalone SideStore Nightly every evening" into the AI in Shortcuts.
Let me enter my Apple Account credentials and verification codes directly on my device.
```

## Troubleshooting

| Symptom | What to do |
| --- | --- |
| "Apple could not verify install.sh…" | Do not double-click. Run `bash /Volumes/GoFly/install.sh` in Terminal. |
| `/Volumes/GoFly/install.sh: No such file` | The DMG is not mounted, or an old one is. Eject the `GoFly GPS` volume in Finder and open the new DMG again. |
| `install.sh` seems stuck at the prompt | Type `y` **and press Enter**. |
| No iPhone appears | Use a data cable, unlock the phone, tap Trust, enable Developer Mode (needs a restart). |
| "The installation check failed" | Press **Check again**. If GoFly GPS is already on the phone, open the device in the sidebar and use **Renew Signing**. |
| The iPhone app no longer opens | Signing expired. Renew from the Mac app or SideStore / AltStore; data is kept. |
| Clash Mi is on but GoFly GPS cannot continue | Select the Loopback profile and check that the VPN is connected and allowed, then retry in GoFly GPS. |
| GoFly in LiveContainer shows “Background mode declined” | In LiveContainer, hold **GoFly GPS** on the **Apps** tab, tap **Settings**, then turn on **Fix Background Processing Tasks**. Reopen GoFly and start the route or wander again. If the switch is missing, update [LiveContainer Nightly](https://github.com/LiveContainer/LiveContainer/releases/tag/nightly). |
| SideStore sign-in shows HTTP 403, HTTP 503, or `-22410` | Check the saved **Client Info** and **User Agent** against the [shared Anisette setup](#configure-anisette-before-signing-in), and confirm you imported the **idevice_pair** Remote Pairing file. |
| SideStore shows **Failed to Sign In** with “Your Apple ID can only be used on devices running iOS 16.2 or later…” | Follow the [manual Anisette setup](#configure-anisette-before-signing-in) to enter **Client Info**, save the overrides, and reset `adi.pb` with header customizations kept. Then retry sign-in. |
| Apple ID sign-in fails in desktop iloader | Update to [iloader 2.4.3 or later](https://github.com/nab138/iloader/releases/latest), which fixes the HTTP 503, `-22410` and `-23782` sign-in errors of 2.4.1–2.4.2. Choose **Reset Anisette State** in iloader before signing in. |
| SideStore shows “Operation Failed … unable to reach the device endpoint … `DeviceEndpointNotInitialized`” when installing or refreshing | Clash Mi shows connected but SideStore can't reach the iPhone through it. **Restart your iPhone**, reconnect Wi‑Fi and Clash Mi, then try again in SideStore. |

## Build from source

Only needed for development. On an Apple Silicon Mac with full Xcode:

```sh
bash app/GoFlyMac/make-dmg.sh <YOUR_XCODE_TEAM_ID>
```

This produces `work/dist/GoFly-GPS-<version>-arm64.dmg` and a `.sha256` file (not committed). See [app/GoFlyMac/README.md](app/GoFlyMac/README.md), [app/GoFly/README.md](app/GoFly/README.md) and [docs/MAC-INSTALLER-SPEC.md](docs/MAC-INSTALLER-SPEC.md).

## Status and limits

- Version 1 targets Apple Silicon Macs. Intel Macs, notarization and backup/restore are not included.
- Verification on a clean Mac and a long-running device soak are still pending; a successful install does not prove background behavior, reconnection or GPS restoration on every device. Test on your own iPhone and confirm your real location is restored afterwards.
- Use GoFly GPS only on devices you own, and follow the laws and the terms of the apps you test with.

## Documentation

| Path | Purpose |
| --- | --- |
| [docs/AI-INSTALL.md](docs/AI-INSTALL.md) | Install runbook for AI assistants. |
| [docs/MAC-INSTALLER-SPEC.md](docs/MAC-INSTALLER-SPEC.md) | Mac app flow and behavior. |
| [docs/IOS-UI-DESIGN.md](docs/IOS-UI-DESIGN.md) | iOS UI design and acceptance. |
| [docs/LICENSING.md](docs/LICENSING.md) | Licenses and provenance. |

## License

Newly authored, independently owned material (the root READMEs and the guides under `docs/`) is **0BSD** — see [LICENSE](LICENSE). This does not relicense existing app code or dependencies. LocalGo/StikDebug-derived parts retain AGPL-3.0 notices, and the Mac app bundles GPL-3.0 `pymobiledevice3`, so a combined release is not wholly attribution-free. See [docs/LICENSING.md](docs/LICENSING.md) and [app/GoFly/Legal/SOURCES.txt](app/GoFly/Legal/SOURCES.txt). GoFly GPS does not use or distribute AnyGo/iToolab code, assets or services.
