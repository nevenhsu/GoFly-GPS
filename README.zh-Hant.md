# GoFly GPS

<img src="app/GoFly/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png" alt="GoFly GPS App Logo" width="112" height="112">

[English](README.md) · **繁體中文** · [简体中文](README.zh-Hans.md)

GoFly GPS 是一個讓你在自己的 iPhone 上選擇並移動模擬 GPS 位置的 App。**GoFly GPS for Mac** 使用你在 Xcode 登入的 Apple 帳號，透過 USB 安裝 iPhone App，並可更新簽名，讓 App 持續可用。

[**下載最新版 GoFly GPS for Mac（DMG）**](https://github.com/nevenhsu/GoFly-GPS/releases/tag/v1.2.2)

**開發狀態（2026-11-02）：GoFly GPS iOS App 已開發完成。** 可透過 GoFly GPS for Mac 安裝，或使用 SideStore／AltStore 安裝 IPA。已知限制與尚待驗證項目見下方說明。

## 三種安裝方式

| 安裝方式 | 配對 | 續簽 |
| --- | --- | --- |
| [GoFly GPS for Mac](#安裝dmg) | Mac App 透過 USB 安裝並交付配對資料。 | 在 Mac App 按 **Renew Signing**，或保持開啟以自動延長簽名。 |
| [SideStore Nightly + LiveContainer](#livecontainer-與內建-sidestore-nightly-安裝設定) | 用 **idevice_pair** 建立 Remote Pairing 檔，供內建 SideStore 和 GoFly 匯入。 | 捷徑使用 [**LiveContainer → Refresh All Apps**](#每天晚上自動刷新內建-sidestore)。 |
| [獨立版 SideStore Nightly](#用獨立版-sidestore-nightly-安裝) | 用 **idevice_pair** 建立 Remote Pairing 檔，供 SideStore 和 GoFly 匯入。 | 捷徑使用 [**SideStore → Refresh All Apps**](#每天晚上自動續簽獨立版-sidestore-nightly)。 |

## iPhone App 的功能

**Light 外觀**

<div style="overflow-x: auto; white-space: nowrap;">
  <img src="docs/images/ios/map-teleport.png" alt="地圖與瞬移" width="180">&nbsp;&nbsp;<img src="docs/images/ios/routes.png" alt="路線規劃" width="180">&nbsp;&nbsp;<img src="docs/images/ios/joystick.png" alt="搖桿與漫步" width="180">
</div>

<br>

**Dark 外觀**

<div style="overflow-x: auto; white-space: nowrap;">
  <img src="docs/images/ios/map-teleport-dark.png" alt="地圖與瞬移" width="180">&nbsp;&nbsp;<img src="docs/images/ios/routes-dark.png" alt="路線規劃" width="180">&nbsp;&nbsp;<img src="docs/images/ios/joystick-dark.png" alt="搖桿與漫步" width="180">
</div>

<br>

- **地圖與搜尋**：搜尋地點並跳轉過去，介面參考 Google Maps 的版面。
- **瞬移**：把模擬位置移到指定的點，並維持在那裡。
- **路線**：在多個點之間規劃路線（含道路路線）、儲存、匯入 GPX，並以步行、自行車、機車或汽車的速度執行。
- **搖桿**：用畫面上的搖桿手動操控移動。
- **漫步**：沿著道路自動行走，可隨時手動接管。
- **最愛與已存路線**：保存在手機上，重新簽名時資料會保留。
- **狀態與復原**：狀態膠囊顯示連線狀態；App 會自動重新連線，也可手動重試、停止或**還原真實 GPS**。
- **語言**：英文、繁體中文、簡體中文。

## 設定 Clash Mi

從 1.2.0 起，GoFly 預設使用 [Clash Mi](https://apps.apple.com/app/clash-mi/id6744321968) 搭配專用的 Loopback 設定檔。這份設定只把送往 `10.7.0.1` 的 TCP 連線繞回 iPhone，其餘流量直連，無需代理節點或付費訂閱。

**LocalDevVPN 一樣可以連線。** GoFly 走的是同一個 `10.7.0.1` 位址，已裝 LocalDevVPN 的 iPhone 可以繼續使用。改用 Clash Mi 後不需要 LocalDevVPN，也不必在兩個 VPN 之間切換：同一個 Clash Mi 連線就能讓 SideStore 續簽、GoFly GPS 定位。LocalDevVPN 已從 App Store 下架，新使用者請設定 Clash Mi。如果你用 LocalDevVPN 一切正常，可以留在目前的 GoFly 版本，不必更新到 1.2.0。

### iPhone 設定步驟

以下在 iPhone 上進行，全程連著 **Wi‑Fi**。第 2–6 步只需做一次。

1. **安裝 Clash Mi**：從 [App Store](https://apps.apple.com/app/clash-mi/id6744321968) 安裝，版本需 **1.0.34.2000** 以上。
2. **打開匯入畫面**，三種方式擇一：
   - **從 Mac App**：iPhone 以 USB 連著 Mac 時，在設定畫面點 **在 iPhone 上打開匯入畫面**，iPhone 會開啟 Clash Mi 並帶入設定檔。請先解鎖 iPhone。
   - **從 GoFly**：在首次引導的「連接 VPN 通道」，或「設定 → VPN 通道」，點 **匯入 Loopback 設定**。
   - **在 Clash Mi 手動匯入**：開啟 **我的設定檔（My Profiles）→ ＋ → 新增設定檔網址（Add Profile Link）**，貼上下方網址，命名為 **GoFly Loopback**。這份設定檔已內含 DNS 設定。

     ```text
     https://iamgasgass.github.io/iLoaderX/Loopback.yaml
     ```
3. **確認核心覆寫**：在新增畫面，把「核心覆寫」設為 **內置-覆寫**，再點「新增」。從 Mac App 或 GoFly 匯入時會自動選好；手動匯入請自行選取。
4. **連線**：在「我的設定檔」選取 **GoFly Loopback**，回 Clash Mi 首頁打開連線開關。
5. **允許 VPN**：iOS 詢問是否允許加入 VPN 設定時，點「允許」並輸入 iPhone 密碼。
6. **打開始終保持連線**：到 Clash Mi「應用設定」打開 **始終保持連線**。之後 VPN 意外斷線（例如網路切換）會自動接回；自己按掉連線開關則不會，要在 Clash Mi 再打開。
7. **回 GoFly 檢查**：在首次引導點 **檢查連線**，或到「設定 → VPN 通道」確認顯示「已連線」。配對與裝置支援就緒後，可以試一次瞬移，再到 Apple 地圖確認定位。測完回 GoFly 點「停止服務」。

之後可從 GoFly 點 **開啟 Clash Mi**，用同一份設定檔連線。

### 連不上時

- **Clash Mi 已連線但 GoFly 接不上**：確認選的是 **GoFly Loopback**、Wi‑Fi 仍連著，並到「設定 → 隱私權與安全性 → 區域網路」允許 GoFly。若從 LiveContainer 啟動 GoFly，請在該處允許 **LiveContainer**。重新連接 Clash Mi 後再檢查。
- **地圖空白或其他 App 上不了網**：到 Clash Mi 打開這份設定檔，確認「核心覆寫」是 **內置-覆寫** 後重新連線。仍不行時，刪除舊的 GoFly Loopback 設定檔，重新匯入上方網址再連線。
- **沒有出現新增畫面**：把 Clash Mi 更新至 1.0.34.2000 以上，或改用手動匯入。

## Mac App 的功能

GoFly GPS for Mac 不是定位工具。它用**你的** Xcode 簽名 Team 重新簽署已驗證的 IPA、安裝到你連接的 iPhone、交付 iPhone App 需要的配對與裝置支援，並且要等 iPhone 回報後才顯示完成。之後可以經由 USB 或 Wi‑Fi **延長簽名**；Mac App 開著時，簽名快到期會自動延長。延長簽名時 App 內的資料會保留。

## 需求

| 項目 | 需求 |
| --- | --- |
| Mac | Apple Silicon，macOS 15 以上（需符合你 Xcode 的要求）。 |
| Xcode | 從 App Store 安裝完整 Xcode 並下載 iOS 平台。全新 Mac 上 GoFly GPS 會逐步引導。 |
| Apple 帳號 | 你自己的帳號，在 Xcode → Settings → Apple Accounts 登入。免費 Personal Team 即可。GoFly GPS 不會取得你的密碼。 |
| iPhone | iOS 26 以上、已解鎖；首次安裝需 USB 資料線、開啟**開發者模式**，並信任這部 Mac。 |
| iPhone App | 已安裝 [Clash Mi](https://apps.apple.com/app/clash-mi/id6744321968) 並匯入 Loopback 設定、允許新增 VPN。 |
| 網路 | Apple 簽名與地圖搜尋需要。 |

免費 Personal Team 的簽名通常約七天到期；讓 Mac App 保持開啟會自動延長，也可按 **Renew Signing**。Mac App 顯示的到期日在你於自己的裝置驗證前，僅供參考。

## 安裝（DMG）

1. 到[最新版 Mac Release](https://github.com/nevenhsu/GoFly-GPS/releases/tag/v1.2.2)，把 `GoFly-GPS-1.2.2-arm64.dmg` 與 `GoFly-GPS-1.2.2-arm64.dmg.sha256` 下載到同一個資料夾。
2. 核對下載檔案，結果必須是 `OK`：

   ```sh
   shasum -a 256 -c GoFly-GPS-1.2.2-arm64.dmg.sha256
   ```
3. 開啟 DMG，然後**在「終端機」執行安裝腳本**（macOS 會擋下雙擊 `install.sh`）：

   ```sh
   bash /Volumes/GoFly/install.sh
   ```

   它只會安裝 `/Applications/GoFly.app`，已有舊版時會先詢問，並移除該 App 的下載隔離屬性後開啟。不使用 `sudo`、不更動 Gatekeeper、不動 GoFly GPS 的資料。出現提示時輸入 `y` 並按 **Enter**。
4. 在 GoFly GPS for Mac 依畫面步驟準備 Xcode，然後用 USB 連接 iPhone、信任這部 Mac、開啟開發者模式。選取 GitHub 最新版，或選擇本機 IPA 與對應的 `.ipa.sig`。驗證通過後即可安裝 GoFly GPS。
5. 在 iPhone 上信任開發者（設定 › 一般 › VPN 與裝置管理）、依「設定 Clash Mi」匯入 Loopback 設定並在 Wi‑Fi 上連線，再開啟 GoFly GPS。Mac App 讀回 iPhone 的確認後才算完成。

這個 App 使用 ad-hoc 簽署、**未經公證**，所以不能直接雙擊開啟，請用上面的安裝腳本。若你自己拖曳 App，請執行 `xattr -dr com.apple.quarantine /Applications/GoFly.app`。

## 用 SideStore Nightly 安裝 IPA

不想用 Mac App 時，可以用 [SideStore](https://sidestore.io) 或 [AltStore](https://altstore.io) 以自己的 Apple ID 重新簽名並安裝同一份 IPA。獨立版 SideStore 請依下方步驟安裝。也可以[在 LiveContainer 內執行 GoFly](#在-livecontainer-內執行-gofly-gps)。

**準備**

- iPhone：iOS 26 以上，已開啟**開發者模式**。
- 已安裝 [Clash Mi](https://apps.apple.com/app/clash-mi/id6744321968) 並匯入 Loopback 設定、允許新增 VPN；使用 GoFly GPS 時連上 Wi‑Fi。
- 一台裝有 [iloader](https://github.com/nab138/iloader/releases/latest) 2.4.3 以上及 [idevice_pair](https://github.com/jkcoxson/idevice_pair/releases/latest) 的電腦和一條 USB 資料線。

### 用獨立版 SideStore Nightly 安裝

1. 用 USB 連接並解鎖 iPhone。在 iloader 選取這支 iPhone，點 **Reset Anisette State**，登入 Apple Account 後安裝 **SideStore (Nightly)**。到「設定 → 一般 → VPN 與裝置管理」信任開發者，並依提示重新啟動。
2. 完成 [SideStore Nightly 共用設定](#sidestore-nightly-共用設定)，從匯入 Remote Pairing 檔開始，直到第一次 **Refresh All** 成功。
3. 保持 Wi‑Fi 與 **Clash Mi** 連線，選一種方式安裝 GoFly GPS。

   - **用 URL 安裝**。到[最新 GoFly GPS Release](https://github.com/nevenhsu/GoFly-GPS/releases/latest) 的 **Assets** 複製 **`com.neven.gofly.ipa`** 的下載連結。到 **SideStore → My Apps → ＋ → Install from URL** 貼上，再按 **Continue**。
   - **直接開啟 SideStore**。從[最新 Release 說明](https://github.com/nevenhsu/GoFly-GPS/releases/latest)的「SideStore Nightly 網址安裝」複製 `sidestore://` 網址，在 iPhone 的 Safari 貼上，並確認開啟 SideStore。

   - **從「檔案」安裝**。從 [GoFly GPS 1.2.2 Release](https://github.com/nevenhsu/GoFly-GPS/releases/tag/v1.2.2) 下載 `GoFly-GPS-1.2.2.ipa` 與 `GoFly-GPS-1.2.2.ipa.sha256`。校驗結果為 `OK` 後，將 IPA 傳到 iPhone，再到 **My Apps → ＋ → Choose from Files** 選取。

     ```sh
     shasum -a 256 -c GoFly-GPS-1.2.2.ipa.sha256
     ```

   在 SideStore 確認安裝，完成後依 [GoFly 首次設定](#第一次開啟-gofly-gps)操作。
4. 免費 Apple Account 的簽名約 7 天。保持 Wi‑Fi 與 Clash Mi 連線，定期在 SideStore 刷新 SideStore 與 GoFly GPS，或[設定自動續簽](#每天晚上自動續簽獨立版-sidestore-nightly)。刷新會保留 App 內的資料。

若改用 **AltStore**：依 [AltStore 說明](https://faq.altstore.io/)在電腦安裝 AltServer、在 iPhone 安裝 AltStore，同樣在 **My Apps → ＋** 選擇已核對的 `.ipa` 安裝，並定期重新整理。

### 在 LiveContainer 內執行 GoFly GPS

1. 完成 [LiveContainer 與內建 SideStore Nightly 設定](#livecontainer-與內建-sidestore-nightly-安裝設定)並匯入簽署憑證。請使用包含 LiveContainer 區域網路修正的 GoFly IPA。
2. 在 **LiveContainer → Apps → ＋** 選取已校驗的 GoFly IPA。在 **Apps** 長按 GoFly，開啟 **Settings**，啟用匯入配對檔所需的 **Fix File Picker**，以及背景路線與漫步所需的 **Fix Background Processing Tasks**。若 GoFly 已在執行，儲存後重開。[LiveContainer 相容性修正](https://github.com/LiveContainer/LiveContainer/issues/1710)
3. 連上 **Clash Mi**，從 LiveContainer 的 Apps 清單開啟 GoFly，再依下方步驟完成首次引導。如果區域網路步驟跳到設定，請到 **設定 → 隱私權與安全性 → 區域網路 → LiveContainer** 開啟權限，回到 GoFly，必要時再點一次 **Allow**。[LiveContainer 安裝與相容性說明](https://github.com/LiveContainer/LiveContainer#features--guides)

本版 IPA 包含 LiveContainer 區域網路修正，仍待本版完整實機驗收。

### 第一次開啟 GoFly GPS

1. 依畫面處理定位與區域網路權限，連上 **Clash Mi** 並通過 VPN 檢查。
2. GoFly GPS 提示**匯入配對檔**時，可選取這支 iPhone 的 **Remote Pairing** 檔（由 **idevice_pair** 建立），或透過 **iloader → Manage Pairing File → Export (Not Recommended)** 匯出的 `pairingFile.plist`。先將檔案傳到 iPhone 的「檔案」App，再從 GoFly 選取。
3. 若 GoFly GPS 提示下載裝置支援（DDI），請保持網路連線並依畫面指示完成。

Remote Pairing 檔若未包含裝置 UDID，GoFly 會透過 VPN 通道驗證這支 iPhone 後才儲存。本版的配對檔匯入流程尚待實機驗收。IPA 版不需要 Mac App；Mac 安裝版仍使用原本的 USB 配對流程。2026-11-02 已用 SideStore 實機驗證匯入、瞬移、路線背景移動，以及手機重開機後的定位；已修正自動漫步在背景運行的問題（背景中一段走完時，原地等待下一條道路規劃完成，不再暫停），已實機測試成功。

### LiveContainer 與內建 SideStore Nightly 安裝設定

在電腦下載最新版 [iloader](https://github.com/nab138/iloader/releases/latest) 和 [idevice_pair](https://github.com/jkcoxson/idevice_pair/releases/latest)，並在 iPhone 安裝 [Clash Mi](https://apps.apple.com/app/clash-mi/id6744321968)。Remote Pairing 需要 iOS 17.4 或更新版。GoFly GPS 仍需要 iOS 26 或更新版。

#### 安裝 Nightly

1. 若已有 LiveContainer 資料，先備份並保留原 App。
2. 用 USB 將 iPhone 接到電腦，解鎖後依提示點「信任這部電腦」。
3. 開啟 iloader（2.4.3 以上），選取 iPhone，先點 **Reset Anisette State**，再登入 Apple ID，安裝 **LiveContainer + SideStore（Nightly）**。[官方安裝說明](https://livecontainer.github.io/docs/installation/lc_sidestore#method-2-iloader)
4. 在 iPhone 的「設定 → 一般 → VPN 與裝置管理」信任開發者，並依提示重新啟動。若尚未啟用開發者模式，到「設定 → 隱私權與安全性 → 開發者模式」啟用並依提示重新啟動。
5. 完成 [SideStore Nightly 共用設定](#sidestore-nightly-共用設定)，再[將簽署憑證匯入 LiveContainer](#將簽署憑證匯入-livecontainer)。

### SideStore Nightly 共用設定

獨立版和 LiveContainer 內建版都依下列順序設定。

#### 使用 idevice_pair 建立並匯入 Remote Pairing 配對檔

1. 保持 USB 連線，讓 iPhone 解鎖並停在主畫面。若 SideStore 或 LiveContainer 已開啟，先完全關閉。
2. 在 **idevice_pair** 選取已連接的 iPhone，切到 **Remote Pairing／RPPairing**，按 **Create** 並完成 iPhone 上的提示。按 **Validate** 確認，再用 **Save to file…** 儲存 Remote Pairing 檔，傳到 iPhone 的「檔案」App。
3. 開啟獨立版 SideStore，或從 LiveContainer 開啟內建 SideStore。在配對提示只選取第 2 步用 **idevice_pair** 建立的 **Remote Pairing** 檔，以免 SideStore 反覆跳出匯入配對檔的提示。
4. 跳過 SideStore 首次引導的 Apple Account 登入，進入 **Settings**。配對檔留在「檔案」App，供 GoFly 提示匯入時選取。

匯入只包含 Remote Pairing 的檔案，可避免混合格式的辨識問題。[SideStore 配對說明](https://docs.sidestore.io/docs/troubleshooting/common-issues)

#### 登入前設定 Anisette

1. 在 **Settings → User Customizations** 關閉 **On-Device Anisette**。若有重啟提示，完全關閉並重開 SideStore 或 LiveContainer。
2. 到 **Settings → Anisette Servers** 選 **SideStore (New)**，關閉 **Enable Auto Rotation**。[SideStore 登入設定](https://docs.sidestore.io/docs/troubleshooting/common-issues)
3. 到 **Settings → User Customizations → Anisette Client Configuration**，填入以下兩個值。

   **Client Info**

   ```text
   <Mac14,15> <Mac OS X;27.0.1;26A434> <com.apple.AuthKit/1 (com.apple.akd/1.0)>
   ```

   **User Agent**

   ```text
   akd/1.0 CFNetwork/3896.100.1.1.1 Darwin/27.0.0
   ```

   按 **Save Overrides**，接著回到 **User Customizations → Reset adi.pb**，保留 **Keep header customizations** 的勾選，再按 **Reset & Sign Out**。

#### 讓 SideStore 走 Clash Mi

登入 SideStore 前，先手動指定 Clash Mi 的回環位址。

1. 開啟 SideStore → **Settings → Connection Config**。
2. 把 **Device IP** 設為 `10.7.0.1`。
3. **RemotePair Port** 維持原本設定或自動偵測。
4. 點 **Confirm** 套用設定，接著登入。[Nightly 連線設定程式碼](https://github.com/SideStore/SideStore/blob/cd260851/SideStore/Views/Settings/Advanced/Connection/ConnectionConfigView.swift#L317-L345)

已於 iOS 27.2.1 實機驗證（2026-12）：只連 Clash Mi Loopback VPN，SideStore 續簽與 GoFly GPS 虛擬定位都成功，不需要 LocalDevVPN，也不必切換 VPN。iPhone 15 實測有無「內置-覆寫」都能正常上網，GoFly 預設仍採用內置-覆寫。在同一份 Clash Mi 設定檔同時跑一般代理訂閱與 Loopback 尚未測試。參考：[Sidestore-ClashMi](https://github.com/tom-snow/Sidestore-ClashMi)、[LiveContainer #1478](https://github.com/LiveContainer/LiveContainer/issues/1478)、[Loopback 設定檔說明](https://iamgasgass.github.io/iLoaderX/loopback.html)。

#### 登入並確認簽名

1. 連上 Wi‑Fi 和 [Clash Mi 的 Loopback 設定檔](#設定-clash-mi)。在 SideStore 使用與 iloader 相同的 Apple Account 登入，完成雙重認證。
2. 點 **My Apps → Refresh All** 並確認成功。若顯示配對檔遺失、無效或無法取得 UDID，先到 **Pairing File Management** 確認仍選用 Remote Pairing 檔，必要時用 idevice_pair 驗證後重新匯入。
3. 若刷新時仍出現配對或 UDID 錯誤，可在 SideStore 點 **Settings → Pairing File Management → Reset Pairing Files**，再完全關閉 SideStore 或 LiveContainer。[SideStore 配對疑難排解](https://docs.sidestore.io/docs/troubleshooting/common-issues)
4. 用 USB 連接並解鎖 iPhone。到電腦上的 **iloader → Manage Pairing File → Export (Not Recommended)**，將 `pairingFile.plist` 存到電腦，再傳到 iPhone 的「檔案」App。重開 SideStore，在配對提示選取這份匯出的配對檔，再重試 **Refresh All**。[iloader 匯出程式碼](https://github.com/nab138/iloader/blob/main/src-tauri/src/pairing.rs#L251-L280)

   如果使用 iloader 的 **Place**，它會把同一份配對資料直接寫入 App 的文件資料夾，檔名為 `ALTPairingFile.mobiledevicepairing`。[iloader 配對檔說明](https://docs.sidestore.io/docs/advanced/pairing-file) · [iloader 配對程式碼](https://github.com/nab138/iloader/blob/main/src-tauri/src/pairing.rs#L38-L46)

### 將簽署憑證匯入 LiveContainer

1. 第一次刷新成功後，退出內建 SideStore。回到 LiveContainer，前往 **Settings → Import Certificate from SideStore** 並確認。按鈕變成 **Remove Certificate** 代表匯入成功。
2. 開啟 **JIT-Less Mode Diagnose** 確認設定狀態。[官方安裝後設定](https://livecontainer.github.io/docs/installation/lc_sidestore#setup-after-installing)

開發者執行 `bash app/GoFly/scripts/package-ipa.sh` 產生未簽名 IPA 與 SHA-256（需要 Mac、安裝在 `/Applications/Xcode.app` 的 Xcode 與網路）。首次執行（或原生程式庫固定版本變更後）會自動取得固定版本的 idevice、下載經 SHA-256 校驗的 Rust 工具鏈，並在 `work/gofly-ios/` 建置原生程式庫；之後會重複使用。輸出一律放在 `work/dist/ipa/`；同版本的舊 IPA 與校驗檔會先移到 `work/dist/ipa/archive/<UTC 時間>/`，不會被覆蓋或刪除。腳本不更動 Mac 建置。

## 每天晚上自動續簽獨立版 SideStore Nightly

先開啟並登入獨立版 SideStore，依[讓 SideStore 走 Clash Mi](#讓-sidestore-走-clash-mi) 完成設定，並手動連線一次 Loopback 設定檔。在「捷徑」搜尋 **SideStore**，確認有 **Refresh All Apps** 動作。[SideStore 的 Refresh All Apps 動作](https://github.com/SideStore/SideStore/blob/develop/AltStore/Intents/App%20Intents/RefreshAllAppsIntent.swift)

在「捷徑」App 開啟 **自動化**，建立新的自動化，並將下方提示詞貼給「捷徑」的 AI。

```text
建立名為「SideStore 自動續簽」的捷徑。
1. 每天晚上 10 點執行。
2. 取得目前連線的 Wi-Fi 網路名稱（SSID）。若沒有名稱，就結束捷徑。
3. 執行 Clash Mi 的「ON/OFF」動作，設為「ON」，然後等 5 秒。
4. 執行 SideStore App 提供的「Refresh All Apps」動作。
5. 刷新成功後加入「顯示通知（Show Notification）」，文字為「All apps have been refreshed」。
```

先手動執行一次捷徑並允許 iOS 提示的權限，再確認 iPhone 鎖定時的排程確實延長 SideStore 顯示的到期日。捷徑失敗時，可從 **SideStore → My Apps → Refresh All** 手動續簽。[Apple 捷徑自動化說明](https://support.apple.com/guide/shortcuts/add-automations-apdfbdbd7123/ios)

## 每天晚上自動刷新內建 SideStore

### 1. 先按照官方說明手動建立 Refresh All Apps 捷徑

1. 請先從 LiveContainer 內開啟並登入內建的 SideStore（未登入前，捷徑中可能不會出現 **Refresh All Apps** 動作）。
2. 在「捷徑」App 建立新捷徑。
3. 點 **搜尋動作**，搜尋 **LiveContainer** 並加入 **Refresh All Apps**。若仍找不到這個動作，請確認已在 LiveContainer 內開啟並登入內建 SideStore 後再重新搜尋。[LiveContainer 自動刷新說明](https://livecontainer.github.io/docs/installation/lc_sidestore#auto-refresh-shortcut)
4. 展開 **Refresh All Apps** 動作的選項，關閉 **Show When Run**（執行時顯示）。

### 2. 用 prompt 建立自動化

執行自動化前，先在 Clash Mi 選取 Loopback 設定檔並手動連線一次，允許 iOS 加入 VPN 設定。

在「捷徑」App 開啟 **自動化**，建立新的自動化並貼上這段 prompt：

```text
建立一個名為「LiveContainer 自動重簽」的自動化捷徑。
1. 每天晚上10點
2. 取得目前連線的 Wi‑Fi 網路名稱（SSID）。如果沒有取得名稱，就結束捷徑。
3. 加入 Clash Mi 的「ON/OFF」動作，將選項設為「ON」，然後等待 5 秒。
4. 執行 LiveContainer App 提供的「Refresh All Apps」動作。
5. 刷新成功後加入「顯示通知（Show Notification）」，文字為「All apps have been refreshed」。
```

建立好之後先手動執行一次，iOS 會跳出確認，詢問是否允許這個自動化捷徑執行其他捷徑（Refresh All Apps），請點允許，否則排程時無法呼叫。之後再在 iPhone 鎖定時測試排程執行。LiveContainer 有回報指出，若未開啟過內建 SideStore，刷新動作可能失敗。[LiveContainer issue #1572](https://github.com/LiveContainer/LiveContainer/issues/1572)

## 把 LiveContainer 內的 App 加到主畫面

### 1. 準備

- 在 LiveContainer 長按要加入的 App（例如 GoFly GPS），點 **Save App Icon**（儲存 App 圖示）存到 iCloud 雲碟。
- 再長按同一個 App，點 **Copy Launch URL**（複製啟動網址）。

### 2. 建立 iOS 捷徑

- 開啟 iPhone 內建的「捷徑」App，點右上角「+」新增捷徑。
- 在下方搜尋列尋找並加入 **Launch App**（LiveContainer 專屬動作，安裝 LiveContainer 時需勾選啟用 `LaunchAppExtension` 擴充功能）。
- 點動作中的欄位，貼上剛剛複製的啟動網址。[LiveContainer 說明](https://livecontainer.github.io/zh-CN/docs/guides/add-to-home-screen)
- 點上方的捷徑名稱，改成 App 名稱（例如 GoFly GPS）。

### 3. 加入主畫面並設定圖示

- 點捷徑下方的分享按鈕，選擇「加入主畫面」。
- 點預設圖示並選擇「選擇檔案」，挑選剛才存好的 App 圖示，改成對應的名稱後按「加入」即可完成。

## 讓 AI 幫你安裝

把 GitHub 網址連同下面的 prompt 貼給能執行 shell 指令（最好也能操作你的電腦）的 AI 助理：

**方式一：Mac App（DMG）＋ Clash Mi**

```text
請幫我從 https://github.com/nevenhsu/GoFly-GPS 安裝 GoFly GPS。

1. 先讀該專案的 README.md 與 docs/AI-INSTALL.md。
2. 不要從原始碼建置。把最新 Release 的 GoFly-GPS-<版本>-arm64.dmg 與 .sha256
   下載到一個全新的空資料夾（例如用 `gh release download`），執行
   `shasum -a 256 -c`，結果不是 OK 就停止。
3. 掛載 DMG，在終端機執行 `bash /Volumes/GoFly/install.sh`。不要雙擊、不要用
   sudo、不要關閉 Gatekeeper。出現取代提示時，必須我確認才回答 y。
4. 開啟 GoFly GPS for Mac，帶著我逐步操作。Apple 登入、雙重認證、鑰匙圈密碼提示、
   iPhone 信任、開發者模式、VPN 權限與安裝 Clash Mi 由我自己處理。不要要求我把
   密碼、配對檔或 token 貼到聊天裡。
5. Mac App 進到 iPhone 步驟時，依 README「設定 Clash Mi」帶我完成：iPhone 以 USB
   連著並解鎖後，在 Mac App 點「在 iPhone 上打開匯入畫面」。我在 iPhone 上確認
   「核心覆寫」是內置-覆寫、點新增、選取 GoFly Loopback、連線、允許 VPN，並在
   Clash Mi「應用設定」打開始終保持連線，再開啟 GoFly。
6. 不要卸載任何東西、不要刪除 App 資料。中斷時使用 App 內的「重新開始」，不要自行
   想辦法接續。
7. 回報已完成的項目、我還要在 iPhone 上做的事，以及阻礙。安裝成功不代表模擬定位
   一定可用，請另外說明。
```

**方式二：LiveContainer ＋ SideStore（`.ipa`）＋ Clash Mi**（不需要 Mac App）

```text
請幫我用 LiveContainer、內建的 SideStore 與 Clash Mi，從
https://github.com/nevenhsu/GoFly-GPS 安裝 GoFly GPS（IPA）。

1. 先讀該專案的 README.zh-Hant.md 與 docs/AI-INSTALL.md。
2. 不要從原始碼建置。把最新 Release 的 GoFly-GPS-<版本>.ipa 與 .sha256
   下載到一個全新的空資料夾，執行 `shasum -a 256 -c`，結果不是 OK 就停止。
3. 先依 README「設定 Clash Mi」帶我在 iPhone 上完成：安裝 Clash Mi、手動匯入
   GoFly Loopback 網址並讓「核心覆寫」保持內置-覆寫、連線、允許 VPN，再打開
   始終保持連線。
4. 依 README「LiveContainer 與內建 SideStore Nightly 安裝設定」帶我完成：
   a. 用 iloader 透過 USB 安裝 LiveContainer + SideStore（Nightly）。
   b. iPhone 以 USB 連著並解鎖，在 idevice_pair 建立 Remote Pairing（RPPairing）
      配對檔，按 Validate 確認、存檔後傳到 iPhone。
   c. 在配對提示只選取這份由 idevice_pair 建立的 Remote Pairing 檔，並跳過首次引導登入。
   d. 依 SideStore Nightly 共用設定，登入前先設定 Anisette，再到 Connection Config
      把 Device IP 設為 10.7.0.1，按 Confirm 儲存。登入後在 Clash Mi 連線下
      確認 Refresh All 成功，再把憑證匯入 LiveContainer。
   e. 在 LiveContainer 安裝 GoFly GPS IPA，於 Clash Mi 連線狀態下開啟，
      並在 GoFly GPS 匯入這支 iPhone 的 Remote Pairing 檔或 iloader 匯出的 pairingFile.plist。
5. 若 Apple ID 登入失敗，依 README 中對應的疑難排解處理（電腦上的 iloader 或內建 SideStore）。
6. Apple ID 登入、雙重認證、iPhone 信任、開發者模式與 VPN 權限由我自己處理；不要要求我
   在聊天裡提供密碼、配對檔或 token。
7. 回報已完成的項目、我還要在 iPhone 上做的事，以及阻礙。安裝成功與模擬定位可用請分開說明。
```

給 AI 助理的完整操作說明在 [docs/AI-INSTALL.md](docs/AI-INSTALL.md)。

**流程 3．獨立版 SideStore Nightly + Clash Mi**

```text
請用獨立版 SideStore (Nightly) 安裝最新 GitHub Release 的 GoFly GPS。
1. 安裝獨立版 SideStore Nightly，依共用設定操作，直到第一次 Refresh All 成功。
2. 在 Clash Mi 連線下，依獨立版指南用 Install from URL、sidestore:// 連結或已校驗的本機 IPA 安裝 GoFly。
3. 若 GoFly 在 VPN 檢查後要求配對檔，選取這支 iPhone 的 idevice_pair Remote Pairing 檔或 iloader 匯出的 pairingFile.plist。
4. 如果我選擇設定自動續簽，請引導我在「捷徑」App 的「自動化」將 README「每天晚上自動續簽獨立版 SideStore Nightly」的提示詞貼給「捷徑」的 AI。
Apple 帳號資料和驗證碼由我直接在裝置上輸入。
```

## 疑難排解

| 症狀 | 處理方式 |
| --- | --- |
| 「Apple 無法驗證 install.sh…」 | 不要雙擊。在終端機執行 `bash /Volumes/GoFly/install.sh`。 |
| `/Volumes/GoFly/install.sh: No such file` | DMG 沒有掛載，或掛著舊的。在 Finder 退出 `GoFly GPS` 磁碟映像，再開啟新的 DMG。 |
| `install.sh` 停在提示不動 | 輸入 `y` **後要按 Enter**。 |
| 找不到 iPhone | 使用資料線、解鎖手機、點「信任」、開啟開發者模式（需重新開機）。 |
| 「無法完成安裝前檢查」 | 按**再檢查一次**。若手機上已有 GoFly GPS，點側欄的裝置，使用 **Renew Signing**。 |
| iPhone 上的 App 打不開 | 簽名已過期。從 Mac App 或 SideStore／AltStore 延長簽名，資料會保留。 |
| Clash Mi 已開但 GoFly GPS 無法繼續 | 確認已選取 Loopback 設定檔，且 VPN 已允許並連線，再回 GoFly GPS 重試。 |
| 在 LiveContainer 內使用 GoFly 時出現「背景執行遭拒」 | 在 LiveContainer 的 **Apps** 長按 **GoFly GPS**，點 **Settings**，開啟 **Fix Background Processing Tasks**。重新開啟 GoFly，再啟動路線或漫步。若找不到開關，請更新 [LiveContainer Nightly](https://github.com/LiveContainer/LiveContainer/releases/tag/nightly)。 |
| SideStore 登入出現 HTTP 403、HTTP 503 或 `-22410` | 依[登入前 Anisette 設定](#登入前設定-anisette)核對已儲存的 **Client Info** 與 **User Agent**，並確認已匯入 **idevice_pair** 建立的 **Remote Pairing** 檔。 |
| SideStore 顯示 **Failed to Sign In**，並提示「Your Apple ID can only be used on devices running iOS 16.2 or later…」 | 依[手動設定 Anisette](#登入前設定-anisette)填入 **Client Info**，儲存設定並在保留標頭設定的情況下重設 `adi.pb`，再登入一次。 |
| 電腦上的 iloader 無法登入 Apple ID | 請更新到 [iloader 2.4.3 以上](https://github.com/nab138/iloader/releases/latest)，已修正 2.4.1–2.4.2 的 HTTP 503、`-22410`、`-23782` 登入錯誤。登入前先在 iloader 點 **Reset Anisette State**。 |
| SideStore 安裝或刷新時出現「Operation Failed … unable to reach the device endpoint … `DeviceEndpointNotInitialized`」 | Clash Mi 顯示已連線，但 SideStore 透過它連不到這支 iPhone。**重啟 iPhone**，重新連上 Wi‑Fi 與 Clash Mi 後，再回 SideStore 重試。 |

## 從原始碼建置

只有開發時需要。在安裝了完整 Xcode 的 Apple Silicon Mac 上：

```sh
bash app/GoFlyMac/make-dmg.sh <你的_XCODE_TEAM_ID>
```

會產生 `work/dist/GoFly-GPS-<版本>-arm64.dmg` 與 `.sha256`（不納入版本控制）。詳見 [app/GoFlyMac/README.md](app/GoFlyMac/README.md)、[app/GoFly/README.md](app/GoFly/README.md) 與 [docs/MAC-INSTALLER-SPEC.md](docs/MAC-INSTALLER-SPEC.md)。

## 現況與限制

- 第一版只支援 Apple Silicon Mac；不含 Intel Mac、公證、備份／還原。
- 乾淨 Mac 驗收與長時間實機測試尚未完成；安裝成功不代表每台裝置的背景運行、重新連線或 GPS 還原都正常。請在自己的 iPhone 上測試，並確認事後真實位置已還原。
- 只在你自己擁有的裝置上使用 GoFly GPS，並遵守當地法律與你測試的 App 的服務條款。

## 文件

| 路徑 | 用途 |
| --- | --- |
| [docs/AI-INSTALL.md](docs/AI-INSTALL.md) | 給 AI 助理的安裝操作說明。 |
| [docs/MAC-INSTALLER-SPEC.md](docs/MAC-INSTALLER-SPEC.md) | Mac App 流程與行為。 |
| [docs/IOS-UI-DESIGN.md](docs/IOS-UI-DESIGN.md) | iOS UI 設計與驗收。 |
| [docs/LICENSING.md](docs/LICENSING.md) | 授權與來源。 |

## 授權

新撰寫、獨立擁有的內容（根目錄 README 與 `docs/` 下的指南）採用 **0BSD**，見 [LICENSE](LICENSE)。這不會重新授權既有的 App 程式碼或相依套件。源自 LocalGo/StikDebug 的部分保留 AGPL-3.0 聲明，Mac App 內附 GPL-3.0 的 `pymobiledevice3`，因此合併發行不能說成完全免署名。詳見 [docs/LICENSING.md](docs/LICENSING.md) 與 [app/GoFly/Legal/SOURCES.txt](app/GoFly/Legal/SOURCES.txt)。GoFly GPS 不使用也不散布 AnyGo／iToolab 的程式碼、素材或服務。
