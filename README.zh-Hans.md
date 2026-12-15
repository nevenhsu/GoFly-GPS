# GoFly GPS

<img src="app/GoFly/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png" alt="GoFly GPS App Logo" width="112" height="112">

[English](README.md) · [繁體中文](README.zh-Hant.md) · **简体中文**

GoFly GPS 是一个让你在自己的 iPhone 上选择并移动模拟 GPS 位置的 App。**GoFly GPS for Mac** 使用你在 Xcode 登录的 Apple 账号，通过 USB 安装 iPhone App，并可更新签名，让 App 持续可用。

[**下载最新版 GoFly GPS for Mac（DMG）**](https://github.com/nevenhsu/GoFly-GPS/releases/tag/v1.2.2)

**开发状态（2026-11-02）：GoFly GPS iOS App 已开发完成。** 可通过 GoFly GPS for Mac 安装，或使用 SideStore／AltStore 安装 IPA。已知限制与尚待验证项目见下方说明。

## 三种安装方式

| 安装方式 | 配对 | 续签 |
| --- | --- | --- |
| [GoFly GPS for Mac](#安装dmg) | Mac App 通过 USB 安装并交付配对数据。 | 在 Mac App 点 **Renew Signing**，或保持打开以自动延长签名。 |
| [SideStore Nightly + LiveContainer](#livecontainer-与内置-sidestore-nightly-安装设置) | 用 **idevice_pair** 创建 Remote Pairing 文件，供内置 SideStore 和 GoFly 导入。 | 快捷指令使用 [**LiveContainer → Refresh All Apps**](#每天晚上自动刷新内置-sidestore)。 |
| [独立版 SideStore Nightly](#用独立版-sidestore-nightly-安装) | 用 **idevice_pair** 创建 Remote Pairing 文件，供 SideStore 和 GoFly 导入。 | 快捷指令使用 [**SideStore → Refresh All Apps**](#每天晚上自动续签独立版-sidestore-nightly)。 |

## iPhone App 的功能

**Light 外观**

<div style="overflow-x: auto; white-space: nowrap;">
  <img src="docs/images/ios/map-teleport.png" alt="地图与瞬移" width="180">&nbsp;&nbsp;<img src="docs/images/ios/routes.png" alt="路线规划" width="180">&nbsp;&nbsp;<img src="docs/images/ios/joystick.png" alt="摇杆与漫步" width="180">
</div>

**Dark 外观**

<div style="overflow-x: auto; white-space: nowrap;">
  <img src="docs/images/ios/map-teleport-dark.png" alt="地图与瞬移" width="180">&nbsp;&nbsp;<img src="docs/images/ios/routes-dark.png" alt="路线规划" width="180">&nbsp;&nbsp;<img src="docs/images/ios/joystick-dark.png" alt="摇杆与漫步" width="180">
</div>

<br>

- **地图与搜索**：搜索地点并跳转过去，界面参考 Google Maps 的版面。
- **瞬移**：把模拟位置移到指定的点，并保持在那里。
- **路线**：在多个点之间规划路线（含道路路线）、保存、导入 GPX，并以步行、自行车、摩托车或汽车的速度执行。
- **摇杆**：用屏幕上的摇杆手动操控移动。
- **漫步**：沿着道路自动行走，可随时手动接管。
- **收藏与已存路线**：保存在手机上，重新签名时数据会保留。
- **状态与恢复**：状态胶囊显示连接状态；App 会自动重新连接，也可手动重试、停止或**还原真实 GPS**。
- **语言**：英文、繁体中文、简体中文。

## 设置 Clash Mi

从 1.2.0 起，GoFly 默认使用 [Clash Mi](https://apps.apple.com/app/clash-mi/id6744321968) 搭配专用的 Loopback 配置。此配置只将发往 `10.7.0.1` 的 TCP 连接环回 iPhone，其余流量直连，无需代理节点或付费订阅。

**LocalDevVPN 一样可以连接。** GoFly 使用同一个 `10.7.0.1` 地址，已装 LocalDevVPN 的 iPhone 可以继续使用。改用 Clash Mi 后不需要 LocalDevVPN，也不必在两个 VPN 之间切换：同一个 Clash Mi 连接就能让 SideStore 续签、GoFly GPS 定位。LocalDevVPN 已从 App Store 下架，新用户请设置 Clash Mi。如果你用 LocalDevVPN 一切正常，可以留在当前的 GoFly 版本，不必更新到 1.2.0。

### iPhone 设置步骤

以下在 iPhone 上进行，全程连接 **Wi‑Fi**。第 2–6 步只需做一次。

1. **安装 Clash Mi**：从 [App Store](https://apps.apple.com/app/clash-mi/id6744321968) 安装，版本需 **1.0.34.2000** 或更高。
2. **打开导入界面**，三种方式任选其一：
   - **从 Mac App**：iPhone 通过 USB 连着 Mac 时，在设置界面点 **在 iPhone 上打开导入界面**，iPhone 会打开 Clash Mi 并带入配置。请先解锁 iPhone。
   - **从 GoFly**：在首次引导的“连接 VPN 通道”，或“设置 → VPN 通道”，点 **导入 Loopback 配置**。
   - **在 Clash Mi 手动导入**：打开 **我的配置（My Profiles）→ ＋ → 添加配置链接（Add Profile Link）**，粘贴下方链接，命名为 **GoFly Loopback**。此配置已内含 DNS 设置。

     ```text
     https://iamgasgass.github.io/iLoaderX/Loopback.yaml
     ```
3. **确认内核覆写**：在添加界面，把“内核覆写”设为 **内置-覆写**，再点“添加”。从 Mac App 或 GoFly 导入时会自动选好；手动导入请自行选择。
4. **连接**：在“我的配置”选择 **GoFly Loopback**，回 Clash Mi 首页打开连接开关。
5. **允许 VPN**：iOS 询问是否允许添加 VPN 配置时，点“允许”并输入 iPhone 密码。
6. **打开始终保持连接**：到 Clash Mi“应用设置”打开 **始终保持连接**。之后 VPN 意外断开（例如网络切换）会自动重连；自己关闭连接开关则不会，需在 Clash Mi 重新打开。
7. **回 GoFly 检查**：在首次引导点 **检查连接**，或到“设置 → VPN 通道”确认显示“已连接”。配对和设备支持就绪后，可以试一次瞬移，再到 Apple 地图确认定位。测完回 GoFly 点“停止服务”。

之后可从 GoFly 点 **打开 Clash Mi**，使用同一份配置连接。

### 连不上时

- **Clash Mi 已连接但 GoFly 连不上**：确认已选择 **GoFly Loopback**、Wi‑Fi 仍保持连接，并到“设置 → 隐私与安全性 → 本地网络”允许 GoFly。若从 LiveContainer 启动 GoFly，请在该处允许 **LiveContainer**。重新连接 Clash Mi 后再检查。
- **地图空白或其他 App 无法上网**：在 Clash Mi 打开这份配置，确认“内核覆写”是 **内置-覆写** 后重新连接。仍不行时，删除旧的 GoFly Loopback 配置，重新导入上方链接再连接。
- **没有出现添加界面**：把 Clash Mi 更新至 1.0.34.2000 或更高版本，或改用手动导入。

## Mac App 的功能

GoFly GPS for Mac 不是定位工具。它用**你的** Xcode 签名 Team 重新签署已验证的 IPA、安装到你连接的 iPhone、交付 iPhone App 需要的配对与设备支持，并且要等 iPhone 回报后才显示完成。之后可以通过 USB 或 Wi‑Fi **延长签名**；Mac App 开着时，签名快到期会自动延长。延长签名时 App 内的数据会保留。

## 需求

| 项目 | 需求 |
| --- | --- |
| Mac | Apple Silicon，macOS 15 以上（需符合你 Xcode 的要求）。 |
| Xcode | 从 App Store 安装完整 Xcode 并下载 iOS 平台。全新 Mac 上 GoFly GPS 会逐步引导。 |
| Apple 账号 | 你自己的账号，在 Xcode → Settings → Apple Accounts 登录。免费 Personal Team 即可。GoFly GPS 不会获取你的密码。 |
| iPhone | iOS 26 以上、已解锁；首次安装需 USB 数据线、开启**开发者模式**，并信任这台 Mac。 |
| iPhone App | 已安装 [Clash Mi](https://apps.apple.com/app/clash-mi/id6744321968) 并导入 Loopback 配置、允许添加 VPN。 |
| 网络 | Apple 签名与地图搜索需要。 |

免费 Personal Team 的签名通常约七天到期；让 Mac App 保持打开会自动延长，也可按 **Renew Signing**。Mac App 显示的到期日在你于自己的设备验证前，仅供参考。

## 安装（DMG）

1. 到[最新版 Mac Release](https://github.com/nevenhsu/GoFly-GPS/releases/tag/v1.2.2)，把 `GoFly-GPS-1.2.2-arm64.dmg` 与 `GoFly-GPS-1.2.2-arm64.dmg.sha256` 下载到同一个文件夹。
2. 核对下载文件，结果必须是 `OK`：

   ```sh
   shasum -a 256 -c GoFly-GPS-1.2.2-arm64.dmg.sha256
   ```
3. 打开 DMG，然后**在“终端”运行安装脚本**（macOS 会拦下双击 `install.sh`）：

   ```sh
   bash /Volumes/GoFly/install.sh
   ```

   它只会安装 `/Applications/GoFly.app`，已有旧版时会先询问，并移除该 App 的下载隔离属性后打开。不使用 `sudo`、不改动 Gatekeeper、不动 GoFly GPS 的数据。出现提示时输入 `y` 并按 **Enter**。
4. 在 GoFly GPS for Mac 按画面步骤准备 Xcode，然后用 USB 连接 iPhone、信任这台 Mac、开启开发者模式。选择 GitHub 最新版，或选择本机 IPA 与对应的 `.ipa.sig`。验证通过后即可安装 GoFly GPS。
5. 在 iPhone 上信任开发者（设置 › 通用 › VPN 与设备管理）、按“设置 Clash Mi”导入 Loopback 配置并在 Wi‑Fi 上连接，再打开 GoFly GPS。Mac App 读回 iPhone 的确认后才算完成。

这个 App 使用 ad-hoc 签名、**未经公证**，所以不能直接双击打开，请用上面的安装脚本。若你自己拖动 App，请运行 `xattr -dr com.apple.quarantine /Applications/GoFly.app`。

## 用 SideStore Nightly 安装 IPA

不想用 Mac App 时，可以用 [SideStore](https://sidestore.io) 或 [AltStore](https://altstore.io) 以自己的 Apple ID 重新签名并安装同一份 IPA。独立版 SideStore 请按下方步骤安装。也可以[在 LiveContainer 内运行 GoFly](#在-livecontainer-内运行-gofly-gps)。

**准备**

- iPhone：iOS 26 以上，已打开**开发者模式**。
- 已安装 [Clash Mi](https://apps.apple.com/app/clash-mi/id6744321968) 并导入 Loopback 配置、允许添加 VPN；使用 GoFly GPS 时连接 Wi‑Fi。
- 一台装有 [iloader](https://github.com/nab138/iloader/releases/latest) 2.4.3 或更高版本及 [idevice_pair](https://github.com/jkcoxson/idevice_pair/releases/latest) 的电脑和一条 USB 数据线。

### 用独立版 SideStore Nightly 安装

1. 用 USB 连接并解锁 iPhone。在 iloader 选择这台 iPhone，点 **Reset Anisette State**，登录 Apple Account 后安装 **SideStore (Nightly)**。到“设置 → 通用 → VPN 与设备管理”信任开发者，并按提示重启。
2. 完成 [SideStore Nightly 共用设置](#sidestore-nightly-共用设置)，从导入 Remote Pairing 文件开始，直到第一次 **Refresh All** 成功。
3. 保持 Wi‑Fi 与 **Clash Mi** 连接，选择一种方式安装 GoFly GPS。

   - **通过 URL 安装**。到[最新 GoFly GPS Release](https://github.com/nevenhsu/GoFly-GPS/releases/latest) 的 **Assets** 复制 **`com.neven.gofly.ipa`** 的下载链接。到 **SideStore → My Apps → ＋ → Install from URL** 粘贴，再点 **Continue**。
   - **直接打开 SideStore**。从[最新 Release 说明](https://github.com/nevenhsu/GoFly-GPS/releases/latest)的“SideStore Nightly 网址安装”复制 `sidestore://` 网址，在 iPhone 的 Safari 粘贴，并确认打开 SideStore。

   - **从“文件”安装**。从 [GoFly GPS 1.2.2 Release](https://github.com/nevenhsu/GoFly-GPS/releases/tag/v1.2.2) 下载 `GoFly-GPS-1.2.2.ipa` 和 `GoFly-GPS-1.2.2.ipa.sha256`。校验结果为 `OK` 后，将 IPA 传到 iPhone，再到 **My Apps → ＋ → Choose from Files** 选择。

     ```sh
     shasum -a 256 -c GoFly-GPS-1.2.2.ipa.sha256
     ```

   在 SideStore 确认安装，完成后按 [GoFly 首次设置](#第一次打开-gofly-gps)操作。
4. 免费 Apple Account 的签名约 7 天。保持 Wi‑Fi 与 Clash Mi 连接，定期在 SideStore 刷新 SideStore 与 GoFly GPS，或[设置自动续签](#每天晚上自动续签独立版-sidestore-nightly)。刷新会保留 App 内的数据。

若改用 **AltStore**：按 [AltStore 说明](https://faq.altstore.io/)在电脑安装 AltServer、在 iPhone 安装 AltStore，同样在 **My Apps → ＋** 选择已核对的 `.ipa` 安装，并定期刷新。

### 在 LiveContainer 内运行 GoFly GPS

1. 完成 [LiveContainer 与内置 SideStore Nightly 设置](#livecontainer-与内置-sidestore-nightly-安装设置)并导入签名证书。请使用包含 LiveContainer 本地网络修复的 GoFly IPA。
2. 在 **LiveContainer → Apps → ＋** 选择已校验的 GoFly IPA。在 **Apps** 长按 GoFly，打开 **Settings**，启用导入配对文件所需的 **Fix File Picker**，以及后台路线与漫步所需的 **Fix Background Processing Tasks**。如果 GoFly 已在运行，保存后重新打开。[LiveContainer 兼容性修复](https://github.com/LiveContainer/LiveContainer/issues/1710)
3. 连接 **Clash Mi**，从 LiveContainer 的 Apps 列表打开 GoFly，再按下方步骤完成首次引导。如果本地网络步骤跳到设置，请到 **设置 → 隐私与安全性 → 本地网络 → LiveContainer** 开启权限，返回 GoFly，必要时再点一次 **Allow**。[LiveContainer 安装和兼容性说明](https://github.com/LiveContainer/LiveContainer#features--guides)

本版 IPA 包含 LiveContainer 本地网络修复，仍待本版完整真机验证。

### 第一次打开 GoFly GPS

1. 按屏幕提示处理定位与本地网络权限，连接 **Clash Mi** 并通过 VPN 检查。
2. GoFly GPS 提示**导入配对文件**时，可以选择这台 iPhone 的 **Remote Pairing** 文件（由 **idevice_pair** 创建），或通过 **iloader → Manage Pairing File → Export (Not Recommended)** 导出的 `pairingFile.plist`。先将文件传到 iPhone 的“文件”App，再从 GoFly 选择。
3. 若 GoFly GPS 提示下载设备支持（DDI），请保持网络连接并按屏幕提示完成。

Remote Pairing 文件若未包含设备 UDID，GoFly 会通过 VPN 通道验证这台 iPhone 后才保存。本版的配对文件导入流程尚待真机验证。IPA 版不需要 Mac App；Mac 安装版仍使用原来的 USB 配对流程。2026-11-02 已用 SideStore 实机验证导入、瞬移、路线后台移动，以及手机重启后的定位；已修正自动漫步在后台运行的问题（后台中一段走完时，原地等待下一条道路规划完成，不再暂停），已实机测试成功。

### LiveContainer 与内置 SideStore Nightly 安装设置

在电脑下载最新版 [iloader](https://github.com/nab138/iloader/releases/latest) 和 [idevice_pair](https://github.com/jkcoxson/idevice_pair/releases/latest)，并在 iPhone 安装 [Clash Mi](https://apps.apple.com/app/clash-mi/id6744321968)。Remote Pairing 需要 iOS 17.4 或更新版。GoFly GPS 仍需要 iOS 26 或更新版。

#### 安装 Nightly

1. 若已有 LiveContainer 数据，先备份并保留原 App。
2. 用 USB 将 iPhone 连接到电脑，解锁后按提示点击“信任这台电脑”。
3. 打开 iloader（2.4.3 或更高版本），选择 iPhone，先点 **Reset Anisette State**，再登录 Apple ID，安装 **LiveContainer + SideStore（Nightly）**。[官方安装说明](https://livecontainer.github.io/docs/installation/lc_sidestore#method-2-iloader)
4. 在 iPhone 的“设置 → 通用 → VPN 与设备管理”信任开发者，并按提示重启。若尚未启用开发者模式，到“设置 → 隐私与安全性 → 开发者模式”启用并按提示重启。
5. 完成 [SideStore Nightly 共用设置](#sidestore-nightly-共用设置)，再[将签名证书导入 LiveContainer](#将签名证书导入-livecontainer)。

### SideStore Nightly 共用设置

独立版和 LiveContainer 内置版都按以下顺序设置。

#### 使用 idevice_pair 建立并导入 Remote Pairing 配对文件

1. 保持 USB 连接，让 iPhone 解锁并停在主屏幕。如果 SideStore 或 LiveContainer 已打开，先完全关闭。
2. 在 **idevice_pair** 选择已连接的 iPhone，切换到 **Remote Pairing／RPPairing**，点 **Create** 并完成 iPhone 上的提示。点 **Validate** 确认，再用 **Save to file…** 保存 Remote Pairing 文件，传到 iPhone 的“文件”App。
3. 打开独立版 SideStore，或从 LiveContainer 打开内置 SideStore。在配对提示中只选择第 2 步用 **idevice_pair** 创建的 **Remote Pairing** 文件，以免 SideStore 反复弹出导入配对文件的提示。
4. 跳过 SideStore 首次引导中的 Apple Account 登录，进入 **Settings**。将配对文件留在“文件”App，供 GoFly 提示导入时选择。

导入只包含 Remote Pairing 的文件，可避免混合格式的识别问题。[SideStore 配对说明](https://docs.sidestore.io/docs/troubleshooting/common-issues)

#### 登录前设置 Anisette

1. 在 **Settings → User Customizations** 关闭 **On-Device Anisette**。如果提示重启，完全关闭并重新打开 SideStore 或 LiveContainer。
2. 到 **Settings → Anisette Servers** 选择 **SideStore (New)**，关闭 **Enable Auto Rotation**。[SideStore 登录设置](https://docs.sidestore.io/docs/troubleshooting/common-issues)
3. 到 **Settings → User Customizations → Anisette Client Configuration**，填入以下两个值。

   **Client Info**

   ```text
   <Mac14,15> <Mac OS X;27.0.1;26A434> <com.apple.AuthKit/1 (com.apple.akd/1.0)>
   ```

   **User Agent**

   ```text
   akd/1.0 CFNetwork/3896.100.1.1.1 Darwin/27.0.0
   ```

   点 **Save Overrides**，接着回到 **User Customizations → Reset adi.pb**，保持 **Keep header customizations** 勾选，再点 **Reset & Sign Out**。

#### 让 SideStore 走 Clash Mi

登录 SideStore 前，先手动指定 Clash Mi 的环回地址。

1. 打开 SideStore → **Settings → Connection Config**。
2. 把 **Device IP** 设为 `10.7.0.1`。
3. **RemotePair Port** 保持原有设置或自动检测。
4. 点 **Confirm** 应用设置，接着登录。[Nightly 连接配置代码](https://github.com/SideStore/SideStore/blob/cd260851/SideStore/Views/Settings/Advanced/Connection/ConnectionConfigView.swift#L317-L345)

已于 iOS 27.2.1 实机验证（2026-12）：只连接 Clash Mi Loopback VPN，SideStore 续签与 GoFly GPS 虚拟定位均成功，不需要 LocalDevVPN，也不必切换 VPN。iPhone 15 实测有无“内置-覆写”都能正常上网，GoFly 默认仍采用内置-覆写。在同一份 Clash Mi 配置中同时运行普通代理订阅与 Loopback 尚未测试。参考：[Sidestore-ClashMi](https://github.com/tom-snow/Sidestore-ClashMi)、[LiveContainer #1478](https://github.com/LiveContainer/LiveContainer/issues/1478)、[Loopback 配置说明](https://iamgasgass.github.io/iLoaderX/loopback.html)。

#### 登录并确认签名

1. 连接 Wi‑Fi 和 [Clash Mi 的 Loopback 配置](#设置-clash-mi)。在 SideStore 使用与 iloader 相同的 Apple Account 登录，完成双重认证。
2. 点 **My Apps → Refresh All** 并确认成功。如果显示配对文件缺失、无效或无法取得 UDID，先到 **Pairing File Management** 确认仍选用 Remote Pairing 文件，必要时用 idevice_pair 验证后重新导入。
3. 如果刷新时仍出现配对或 UDID 错误，可在 SideStore 点 **Settings → Pairing File Management → Reset Pairing Files**，再完全关闭 SideStore 或 LiveContainer。[SideStore 配对疑难排解](https://docs.sidestore.io/docs/troubleshooting/common-issues)
4. 用 USB 连接并解锁 iPhone。到电脑上的 **iloader → Manage Pairing File → Export (Not Recommended)**，将 `pairingFile.plist` 保存到电脑，再传到 iPhone 的“文件”App。重新打开 SideStore，在配对提示中选择这份导出的配对文件，再重试 **Refresh All**。[iloader 导出代码](https://github.com/nab138/iloader/blob/main/src-tauri/src/pairing.rs#L251-L280)

   如果使用 iloader 的 **Place**，它会把同一份配对数据直接写入 App 的文档文件夹，文件名为 `ALTPairingFile.mobiledevicepairing`。[iloader 配对文件说明](https://docs.sidestore.io/docs/advanced/pairing-file) · [iloader 配对代码](https://github.com/nab138/iloader/blob/main/src-tauri/src/pairing.rs#L38-L46)

### 将签名证书导入 LiveContainer

1. 第一次刷新成功后，退出内置 SideStore。回到 LiveContainer，前往 **Settings → Import Certificate from SideStore** 并确认。按钮变成 **Remove Certificate** 代表导入成功。
2. 打开 **JIT-Less Mode Diagnose** 确认设置状态。[官方安装后设置](https://livecontainer.github.io/docs/installation/lc_sidestore#setup-after-installing)

开发者运行 `bash app/GoFly/scripts/package-ipa.sh` 生成未签名 IPA 与 SHA-256（需要 Mac、安装在 `/Applications/Xcode.app` 的 Xcode 与网络）。首次运行（或原生库版本固定值变更后）会自动获取固定版本的 idevice、下载经 SHA-256 校验的 Rust 工具链，并在 `work/gofly-ios/` 构建原生库；之后会重复使用。输出一律放在 `work/dist/ipa/`；同版本的旧 IPA 与校验文件会先移到 `work/dist/ipa/archive/<UTC 时间>/`，不会被覆盖或删除。脚本不修改 Mac 构建。

## 每天晚上自动续签独立版 SideStore Nightly

先打开并登录独立版 SideStore，按[让 SideStore 走 Clash Mi](#让-sidestore-走-clash-mi) 完成设置，并手动连接一次 Loopback 配置。在“快捷指令”中搜索 **SideStore**，确认有 **Refresh All Apps** 操作。[SideStore 的 Refresh All Apps 操作](https://github.com/SideStore/SideStore/blob/develop/AltStore/Intents/App%20Intents/RefreshAllAppsIntent.swift)

在“快捷指令”App 打开 **自动化**，创建新的自动化，并将下方提示词粘贴给“快捷指令”的 AI。

```text
创建名为“SideStore 自动续签”的快捷指令。
1. 每天晚上 10 点运行。
2. 获取当前连接的 Wi-Fi 网络名称（SSID）。如果没有名称，就结束快捷指令。
3. 执行 Clash Mi 的“ON/OFF”操作，设为“ON”，然后等 5 秒。
4. 执行 SideStore App 提供的“Refresh All Apps”操作。
5. 刷新成功后添加“显示通知（Show Notification）”，文字为“All apps have been refreshed”。
```

先手动运行一次快捷指令并允许 iOS 提示的权限，再确认 iPhone 锁定时的定时运行确实延长 SideStore 显示的到期日。快捷指令失败时，可从 **SideStore → My Apps → Refresh All** 手动续签。[Apple 快捷指令自动化说明](https://support.apple.com/guide/shortcuts/add-automations-apdfbdbd7123/ios)

## 每天晚上自动刷新内置 SideStore

### 1. 先按照官方说明手动创建 Refresh All Apps 快捷指令

1. 请先从 LiveContainer 内打开并登录内置的 SideStore（未登录前，快捷指令中可能不会出现 **Refresh All Apps** 操作）。
2. 在“快捷指令”App 创建新快捷指令。
3. 点 **搜索操作**，搜索 **LiveContainer** 并添加 **Refresh All Apps**。如果仍找不到这个操作，请确认已在 LiveContainer 内打开并登录内置 SideStore 后再重新搜索。[LiveContainer 自动刷新说明](https://livecontainer.github.io/docs/installation/lc_sidestore#auto-refresh-shortcut)
4. 展开 **Refresh All Apps** 操作的选项，关闭 **Show When Run**（运行时显示）。

### 2. 用 prompt 创建自动化

运行自动化前，先在 Clash Mi 选择 Loopback 配置并手动连接一次，允许 iOS 添加 VPN 配置。

在“快捷指令”App 打开 **自动化**，创建新的自动化并粘贴这段 prompt：

```text
创建一个名为“LiveContainer 自动重签”的自动化快捷指令。
1. 每天晚上10点
2. 获取当前连接的 Wi‑Fi 网络名称（SSID）。如果没有获取到名称，就结束快捷指令。
3. 添加 Clash Mi 的“ON/OFF”操作，将选项设为“ON”，然后等待 5 秒。
4. 执行 LiveContainer App 提供的“Refresh All Apps”操作。
5. 刷新成功后添加“显示通知（Show Notification）”，文字为“All apps have been refreshed”。
```

创建好之后先手动运行一次，iOS 会弹出确认，询问是否允许这个自动化快捷指令运行其他快捷指令（Refresh All Apps），请点允许，否则定时运行时无法调用。之后再在 iPhone 锁定时测试定时运行。LiveContainer 有反馈指出，如果没有打开过内置 SideStore，刷新操作可能失败。[LiveContainer issue #1572](https://github.com/LiveContainer/LiveContainer/issues/1572)

## 把 LiveContainer 内的 App 添加到主屏幕

### 1. 准备

- 在 LiveContainer 长按要添加的 App（例如 GoFly GPS），点 **Save App Icon**（保存 App 图标）存到 iCloud 云盘。
- 再长按同一个 App，点 **Copy Launch URL**（拷贝启动网址）。

### 2. 创建 iOS 快捷指令

- 打开 iPhone 自带的“快捷指令”App，点右上角“+”新建快捷指令。
- 在下方搜索栏查找并添加 **Launch App**（LiveContainer 专属操作，安装 LiveContainer 时需勾选启用 `LaunchAppExtension` 扩展）。
- 点操作中的字段，粘贴刚才拷贝的启动网址。[LiveContainer 说明](https://livecontainer.github.io/zh-CN/docs/guides/add-to-home-screen)
- 点上方的快捷指令名称，改成 App 名称（例如 GoFly GPS）。

### 3. 添加到主屏幕并设置图标

- 点快捷指令下方的分享按钮，选择“添加到主屏幕”。
- 点默认图标并选择“选取文件”，挑选刚才保存的 App 图标，改成对应的名称后点“添加”即可完成。

## 让 AI 帮你安装

把 GitHub 网址连同下面的 prompt 贴给能运行 shell 命令（最好也能操作你的电脑）的 AI 助手：

**方式一：Mac App（DMG）＋ Clash Mi**

```text
请帮我从 https://github.com/nevenhsu/GoFly-GPS 安装 GoFly GPS。

1. 先读该项目的 README.md 与 docs/AI-INSTALL.md。
2. 不要从源码构建。把最新 Release 的 GoFly-GPS-<版本>-arm64.dmg 与 .sha256
   下载到一个全新的空文件夹（例如用 `gh release download`），运行
   `shasum -a 256 -c`，结果不是 OK 就停止。
3. 挂载 DMG，在终端运行 `bash /Volumes/GoFly/install.sh`。不要双击、不要用
   sudo、不要关闭 Gatekeeper。出现替换提示时，必须我确认才回答 y。
4. 打开 GoFly GPS for Mac，带着我逐步操作。Apple 登录、双重认证、钥匙串密码提示、
   iPhone 信任、开发者模式、VPN 权限与安装 Clash Mi 由我自己处理。不要要求我把
   密码、配对文件或 token 贴到聊天里。
5. Mac App 进入 iPhone 步骤时，按 README“设置 Clash Mi”带我完成：iPhone 通过 USB
   连接并解锁后，在 Mac App 点“在 iPhone 上打开导入界面”。我在 iPhone 上确认
   “内核覆写”是内置-覆写、点添加、选择 GoFly Loopback、连接、允许 VPN，并在
   Clash Mi“应用设置”打开始终保持连接，再打开 GoFly。
6. 不要卸载任何东西、不要删除 App 数据。中断时使用 App 内的“重新开始”，不要自行
   想办法接续。
7. 报告已完成的项目、我还要在 iPhone 上做的事，以及阻碍。安装成功不代表模拟定位
   一定可用，请另外说明。
```

**方式二：LiveContainer ＋ SideStore（`.ipa`）＋ Clash Mi**（不需要 Mac App）

```text
请帮我用 LiveContainer、内置的 SideStore 与 Clash Mi，从
https://github.com/nevenhsu/GoFly-GPS 安装 GoFly GPS（IPA）。

1. 先读该项目的 README.zh-Hans.md 与 docs/AI-INSTALL.md。
2. 不要从源码构建。把最新 Release 的 GoFly-GPS-<版本>.ipa 与 .sha256
   下载到一个全新的空文件夹，运行 `shasum -a 256 -c`，结果不是 OK 就停止。
3. 先按 README“设置 Clash Mi”带我在 iPhone 上完成：安装 Clash Mi、手动导入
   GoFly Loopback 链接并让“内核覆写”保持内置-覆写、连接、允许 VPN，再打开
   始终保持连接。
4. 按 README“LiveContainer 与内置 SideStore Nightly 安装设置”带我完成：
   a. 用 iloader 通过 USB 安装 LiveContainer + SideStore（Nightly）。
   b. iPhone 通过 USB 连接并解锁，在 idevice_pair 创建 Remote Pairing（RPPairing）
      配对文件，点 Validate 确认、保存后传到 iPhone。
   c. 在配对提示中只选择这份由 idevice_pair 创建的 Remote Pairing 文件，并跳过首次引导登录。
   d. 按 SideStore Nightly 共用设置，登录前先设置 Anisette，再到 Connection Config
      把 Device IP 设为 10.7.0.1，点 Confirm 保存。登录后在 Clash Mi 连接状态下
      确认 Refresh All 成功，再把证书导入 LiveContainer。
   e. 在 LiveContainer 安装 GoFly GPS IPA，于 Clash Mi 连接状态下打开，
      并在 GoFly GPS 导入这台 iPhone 的 Remote Pairing 文件或 iloader 导出的 pairingFile.plist。
5. 若 Apple ID 登录失败，按 README 中对应的疑难排解处理（电脑上的 iloader 或内置 SideStore）。
6. Apple ID 登录、双重认证、iPhone 信任、开发者模式与 VPN 权限由我自己处理；不要要求我
   在聊天里提供密码、配对文件或 token。
7. 报告已完成的项目、我还要在 iPhone 上做的事，以及阻碍。安装成功与模拟定位可用请分开说明。
```

给 AI 助手的完整操作说明在 [docs/AI-INSTALL.md](docs/AI-INSTALL.md)。

**流程 3．独立版 SideStore Nightly + Clash Mi**

```text
请用独立版 SideStore (Nightly) 安装最新 GitHub Release 的 GoFly GPS。
1. 安装独立版 SideStore Nightly，按共用设置操作，直到第一次 Refresh All 成功。
2. 在 Clash Mi 连接状态下，按独立版指南通过 Install from URL、sidestore:// 链接或已校验的本地 IPA 安装 GoFly。
3. 若 GoFly 在 VPN 检查后要求配对文件，选择这台 iPhone 的 idevice_pair Remote Pairing 文件或 iloader 导出的 pairingFile.plist。
4. 如果我选择设置自动续签，请引导我在“快捷指令”App 的“自动化”中将 README“每天晚上自动续签独立版 SideStore Nightly”的提示词粘贴给“快捷指令”的 AI。
Apple 账号资料和验证码由我直接在设备上输入。
```

## 疑难排解

| 症状 | 处理方式 |
| --- | --- |
| “Apple 无法验证 install.sh…” | 不要双击。在终端运行 `bash /Volumes/GoFly/install.sh`。 |
| `/Volumes/GoFly/install.sh: No such file` | DMG 没有挂载，或挂着旧的。在 Finder 推出 `GoFly GPS` 磁碟映像，再打开新的 DMG。 |
| `install.sh` 停在提示不动 | 输入 `y` **后要按 Enter**。 |
| 找不到 iPhone | 使用数据线、解锁手机、点“信任”、开启开发者模式（需重启）。 |
| “无法完成安装前检查” | 按**再检查一次**。若手机上已有 GoFly GPS，点侧栏的设备，使用 **Renew Signing**。 |
| iPhone 上的 App 打不开 | 签名已过期。从 Mac App 或 SideStore／AltStore 延长签名，数据会保留。 |
| Clash Mi 已开但 GoFly GPS 无法继续 | 确认已选择 Loopback 配置，且 VPN 已允许并连接，再回 GoFly GPS 重试。 |
| 在 LiveContainer 内使用 GoFly 时出现“后台运行被拒绝” | 在 LiveContainer 的 **Apps** 长按 **GoFly GPS**，点 **Settings**，开启 **Fix Background Processing Tasks**。重新打开 GoFly，再启动路线或漫步。如果找不到开关，请更新 [LiveContainer Nightly](https://github.com/LiveContainer/LiveContainer/releases/tag/nightly)。 |
| SideStore 登录出现 HTTP 403、HTTP 503 或 `-22410` | 按[登录前的 Anisette 设置](#登录前设置-anisette)核对已保存的 **Client Info** 和 **User Agent**，并确认已导入 **idevice_pair** 创建的 **Remote Pairing** 文件。 |
| SideStore 显示 **Failed to Sign In**，并提示“Your Apple ID can only be used on devices running iOS 16.2 or later…” | 按[手动设置 Anisette](#登录前设置-anisette)填入 **Client Info**，保存设置并在保留标头设置的情况下重置 `adi.pb`，再登录一次。 |
| 电脑上的 iloader 无法登录 Apple ID | 请更新到 [iloader 2.4.3 或更高版本](https://github.com/nab138/iloader/releases/latest)，已修复 2.4.1–2.4.2 的 HTTP 503、`-22410`、`-23782` 登录错误。登录前先在 iloader 点 **Reset Anisette State**。 |
| SideStore 安装或刷新时出现“Operation Failed … unable to reach the device endpoint … `DeviceEndpointNotInitialized`” | Clash Mi 显示已连接，但 SideStore 通过它连不到这台 iPhone。**重启 iPhone**，重新连接 Wi‑Fi 与 Clash Mi 后，再回 SideStore 重试。 |

## 从源码构建

只有开发时需要。在安装了完整 Xcode 的 Apple Silicon Mac 上：

```sh
bash app/GoFlyMac/make-dmg.sh <你的_XCODE_TEAM_ID>
```

会生成 `work/dist/GoFly-GPS-<版本>-arm64.dmg` 与 `.sha256`（不纳入版本控制）。详见 [app/GoFlyMac/README.md](app/GoFlyMac/README.md)、[app/GoFly/README.md](app/GoFly/README.md) 与 [docs/MAC-INSTALLER-SPEC.md](docs/MAC-INSTALLER-SPEC.md)。

## 现状与限制

- 第一版只支持 Apple Silicon Mac；不含 Intel Mac、公证、备份／还原。
- 干净 Mac 验收与长时间真机测试尚未完成；安装成功不代表每台设备的后台运行、重新连接或 GPS 还原都正常。请在自己的 iPhone 上测试，并确认事后真实位置已还原。
- 只在你自己拥有的设备上使用 GoFly GPS，并遵守当地法律与你测试的 App 的服务条款。

## 文档

| 路径 | 用途 |
| --- | --- |
| [docs/AI-INSTALL.md](docs/AI-INSTALL.md) | 给 AI 助手的安装操作说明。 |
| [docs/MAC-INSTALLER-SPEC.md](docs/MAC-INSTALLER-SPEC.md) | Mac App 流程与行为。 |
| [docs/IOS-UI-DESIGN.md](docs/IOS-UI-DESIGN.md) | iOS UI 设计与验收。 |
| [docs/LICENSING.md](docs/LICENSING.md) | 授权与来源。 |

## 授权

新撰写、独立拥有的内容（根目录 README 与 `docs/` 下的指南）采用 **0BSD**，见 [LICENSE](LICENSE)。这不会重新授权既有的 App 代码或依赖。源自 LocalGo/StikDebug 的部分保留 AGPL-3.0 声明，Mac App 内附 GPL-3.0 的 `pymobiledevice3`，因此合并发行不能说成完全免署名。详见 [docs/LICENSING.md](docs/LICENSING.md) 与 [app/GoFly/Legal/SOURCES.txt](app/GoFly/Legal/SOURCES.txt)。GoFly GPS 不使用也不分发 AnyGo／iToolab 的代码、素材或服务。
