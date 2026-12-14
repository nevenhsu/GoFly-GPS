# GoFly GPS Mac 安裝器規格

正式品牌標題使用 GoFly GPS，App 內一般句子保留 GoFly，README 統一使用 GoFly GPS；詳見 [命名規範](BRANDING.md)。識別碼與技術路徑維持相容。

這份文件定義 GoFly Mac 安裝器的現行規格。視覺以 Figma「05 · Mac Redesign（新版）」（`123-61504`）的「V1」section 渲染畫面為準。DMG 打包流程見 [Mac 開發說明](../app/GoFlyMac/DEVELOPMENT.md)。

> **規格變更（2026-11-28，已實作、尚未實機驗收）**：Mac App 不再內建 iOS 原始碼並在本機建置，改為由使用者選擇已簽章的 GoFly IPA，Mac 驗證來源後用使用者的 Team 重新簽名並安裝（§5.5）。iOS 可以常常發版，Mac App 只有在協定、Bridge 或公鑰改變時才需要更新。實作與驗證範圍見 §5.5 末「實作狀態」。2026-12-12 起 `scripts/install-ios-test.sh` 的維護者開發模式也只安裝重簽的 IPA（`--ipa <檔案>` 先匯入同目錄有 `.ipa.sig` 的 IPA，未指定時用 Mac App 已存的 IPA），簽名空殼同為 `app/GoFlyMac/SigningStub`；Mac 端不再有從原始碼建置 GoFly 的路徑。

## 1. 目標

一般使用者只需要：

1. 下載 GoFly Mac 的 DMG 並開啟。
2. 照 GoFly 的畫面，在**全新的 Mac** 上準備好 macOS、Xcode（含內建 iOS 裝置 SDK），並在 Xcode 登入**自己的** Apple 帳號（免費帳號即可）。
3. 在 GoFly Mac 取得要安裝的 IPA（§5.5）：預設已帶入 GitHub 最新 Release 的 IPA 網址，按「下載並驗證」即可；也可以改貼其他版本的網址，或切到「選擇檔案」分別選擇已下載的 `.ipa` 與 `.ipa.sig`。
4. 用 USB 連接 iPhone，按一次「安裝 GoFly」。GoFly 驗證 IPA 來源，用使用者自己的 Team 重新簽名，並完成配對交接。
5. 之後不需要再插線：Mac App 開著時，簽名剩不到 4 天會自動延長（USB 或同一個 Wi‑Fi）；也可以手動按「延長簽名」。

不提供備份、還原或重置功能；不支援 Intel Mac、付費 Developer ID 公證，也不代替使用者輸入密碼或接受條款。

### 1.1 與 SideStore IPA 的界線

Mac producer 安裝的 App 必須是 `GoFlyRequiresMacSetup=true`，安裝／renew 的 pairing、support 與精確 activation receipt 驗證均保留。SideStore IPA 由獨立打包腳本把 Payload 副本旗標改為 `false`，不修改來源。新規格（§5.5）中 Mac 與 SideStore 使用**同一個已簽章 IPA**：Mac 重新簽名前把副本旗標改回 `true`，不修改使用者選的原檔。兩者共用 iOS onboarding；權限授權與 VPN 可達不等於配對或定位就緒。Mac 不提供側載 Bundle ID 的準備能力；Team／Bundle ID 規則不變。驗收需區分 IPA 能啟動、正式 Mac setup 完成與定位成功。

## 2. iOS App 依賴

| iOS App 需要的東西 | 由誰提供 | 使用者要做什麼 |
| --- | --- | --- |
| 用使用者 Team 簽名的 GoFly.app（`com.neven.gofly.<teamid>`） | 使用者選擇的已簽章 IPA，Mac 驗證後以使用者 Team 重新簽名；描述檔與憑證由內建的簽名用空殼專案經 `xcodebuild` 取得 | 安裝 Xcode（含內建 iPhoneOS SDK）、登入 Apple 帳號 |
| 開發憑證與描述檔（免費 Team 7 天） | Xcode 自動管理（`-allowProvisioningUpdates`），需要連網 | 第一次簽名時，在鑰匙圈視窗輸入 Mac 登入密碼並點「永遠允許」 |
| 配對資料（GoFly 連 `10.7.0.1` 上的 remotepairingd 用；連接埠每次以 Bonjour `_remotepairing._tcp` 自動探索，不寫死） | 首次安裝時由 Mac 透過 USB 建立並交付 | 在 iPhone 點「信任」並輸入 iPhone 密碼 |
| 裝置支援檔（26.0–26.3 用 personalized DDI，26.4 起用 cryptex） | Mac 依實際 iOS 版本準備並交付；手機不自行下載。26.4 起若 `/System/Developer` 已掛著 Xcode 的 Personalized 映像（cryptex 無法再裝上去），Mac 與 iPhone 都視為裝置支援已就緒（支援身分記為 `Personalized`），不卸載也不重裝 | 無 |
| 開發者模式 | iOS 設定 | 開啟開發者模式 → 重新開機 → 點「開啟」 |
| 信任開發者（免費 Team） | iOS 設定 | 設定 › 一般 › VPN 與裝置管理 › 信任 |
| Clash Mi | App Store | 在 iPhone 安裝、匯入 Loopback 設定並允許 VPN |
| 啟用回報（activation receipt） | iOS App 開啟時提交，Mac 讀回 | 無；Mac 讀到之前不顯示「完成」 |

不同 Bundle ID 視為不同 App，資料不會自動移轉；換 Team 產生不同 Bundle ID 時亦同。免費 Team 每支手機最多 3 個自簽 App，7 天內新增 App ID 的數量受限。

Python、pymobiledevice3 和 Bridge 都打包在 App 內，**使用者不會看到 Python 步驟**。不另外安裝命令列工具：GoFly 直接用 Xcode.app 內的 `DEVELOPER_DIR`，不依賴 `xcode-select` 的設定。

## 3. 取得與開啟 GoFly Mac（App 外）

DMG 內含 `GoFly.app`、`install.sh` 與 `THIRD-PARTY-NOTICES.md`。建置器在忽略的 `work/dist/` 輸出版本化 arm64 DMG 及相符 `.sha256` sidecar；正式發行時需把同版 DMG 與 checksum 一起發布並在 README 提供核對方式。使用者核對 checksum 後，在「終端機」執行 `bash /Volumes/GoFly/install.sh`。腳本只替換 `/Applications/GoFly.app`，覆蓋前詢問、移除已安裝 App 的隔離屬性再開啟，不使用 sudo、不修改 Gatekeeper，也不移除 GoFly state 或手機資料。App 使用 ad-hoc 深度簽署，沒有 Developer ID 或 notarization。此步驟不設 Figma 畫面。

## 4. Mac 環境（預設是全新的 Mac）

每次開啟 GoFly 都先顯示 **E00 啟動畫面（loading）**：GoFly 圖示、「GoFly for Mac」、進度條與「正在檢查 Mac 環境…」，版面與 iOS 啟動畫面 R01 一致。畫面上不列檢查清單，也不會打勾後停留；背後以唯讀方式檢查（約 1–3 秒；500 ms 內完成就不顯示，避免閃一下）。檢查完直接跳轉：

- **全部通過** → 跳過整個 E 流程，直接進入裝置頁（依手機狀態顯示 D01／D02–D04／D08 等）。
- **有未完成的項目**：
  - 第一次開啟 GoFly、而且 Xcode 未安裝（全新 Mac）→ 先顯示 E01 總覽，按「開始準備」進入第一個未完成的步驟。
  - 其他情況（曾經設定過，或只差幾步）→ **直接跳到第一個未完成的步驟**，順序為 E02 → E03／E04 → E05 → E06 → E07 → E08。
- 每個步驟偵測到完成就自動前往下一個未完成的步驟；最後一步完成後進入裝置頁。
- 檢查本身讀不到結果時才停在 E00，並提供「重新檢查」。
- 檢查結果另外放在 **E09「Mac 環境」**，不在啟動流程中：使用者點裝置頁側欄底部的「Mac 環境已就緒」才打開，可以查看各項結果、重新檢查或更換 Team。

側欄顯示步驟清單（完成＝綠色 ✓，目前＝黑底）。每一步都保留「重新檢查」。Figma 的「Flow · 啟動流程」畫出了這段跳轉。

| 畫面 | 檢查／步驟 | 使用者要做的事 | 會用到的密碼 |
| --- | --- | --- | --- |
| E00 啟動畫面（loading） | 每次開啟時的唯讀檢查 | 等待 | — |
| E01 準備這部 Mac | 第一次開啟且 Xcode 未安裝時的總覽：macOS 版本、可用空間（安裝 Xcode 提示）、Xcode、Xcode 元件、iOS 裝置 SDK、Apple 帳號、開發團隊；首次安裝 Xcode 約需 30–60 分鐘 | 點「開始準備」 | — |
| E02 更新 macOS | macOS 版本低於 Xcode 的最低需求時才出現 | 系統設定 › 一般 › 軟體更新 › 立即更新 | Mac 登入密碼 |
| E03 取得 Xcode | 未安裝 Xcode | 開啟 App Store → 尚未登入 App Store 時先登入 → 點「取得」→「安裝」 | Apple 帳號密碼 |
| E04 等待 Xcode 安裝 | 偵測 `/Applications/Xcode.app` 出現 | 等待（約 3 GB 下載、30–60 分鐘）；期間可以先在 iPhone 安裝 Clash Mi | — |
| E05 第一次開啟 Xcode | 未同意授權條款或元件未安裝 | 點「開啟 Xcode」→ 授權條款點「同意」→ 輸入 Mac 登入密碼 → 等元件安裝完 | Mac 登入密碼 |
| E06 取得 iOS 裝置 SDK | 僅在 `xcrun --sdk iphoneos --show-sdk-path` 失敗時才出現 | 修復與下載指引：點「開啟 Xcode」在平台視窗或 Xcode › Settings › Components 下載 iOS 元件（或於 App Store 確認 Xcode 完整安裝），完成後回到 GoFly 自動偵測或點「重新檢查」（GoFly 不自動呼叫 `xcodebuild -downloadPlatform iOS`） | — |
| E07 在 Xcode 登入 Apple 帳號 | Xcode 沒有 Apple 帳號 | Xcode › Settings › Apple Accounts › + › Apple Account → 登入、雙重認證；沒有帳號時提供「免費建立 Apple 帳號」連結 | Apple 帳號密碼、雙重認證碼 |
| E08 選擇開發團隊 | 有多個 Team 時才出現；只有 1 個時自動選取 | 選一個，各項標示「個人（免費・7 天）」或「團隊」 | — |
| E09 Mac 環境（檢查結果） | 從側欄底部打開，不在啟動流程中 | 查看結果、重新檢查、更換 Team | — |

唯讀 `environment` 依序回報 macOS 版本、可用空間、Xcode 安裝、Xcode 初次啟動／授權、iOS 裝置 SDK 及 Apple 帳號六項檢查，另回報 Team 清單。檢查狀態為通過、未通過或未知；無法讀取時不得當成通過。E01 是否第一次開啟以本機偏好旗標判斷。macOS 最低版本取已安裝 Xcode 的 `LSMinimumSystemVersion`；尚未安裝時依目前規劃的 Xcode 27.1（最低 macOS 26.6）判斷。iOS 裝置 SDK 以選定 Xcode 的 `DEVELOPER_DIR` 執行 `xcrun --sdk iphoneos --show-sdk-path` 檢查（iPhoneOS SDK 隨 Xcode 提供，用於 IPA 重新簽名；模擬器 runtime 不需要，不可呼叫 `xcodebuild -downloadPlatform iOS`），通過即直接前往下一個未完成步驟。可用空間以 `/Applications` 所在磁碟為準：**取消固定 40 GB 的全域阻擋**——未安裝 Xcode 時，低於 40 GB 僅作為安裝提示（不鎖住 E01「開始準備」）；Xcode 與 iOS 裝置 SDK 已可用且其他條件通過時，即使可用空間低於 40 GB，`environment.ready` 仍為 `true` 並可進入裝置頁。IPA 匯入或重新簽名實際遇到磁碟空間不足（`ENOSPC`）時，在對應步驟分別回報 `ipa-import-space-insufficient`（D16）與 `ipa-resign-space-insufficient`（安裝／續簽錯誤頁）。只讀檢查不執行 `-runFirstLaunch`、不接受授權、不下載平台。若 GoFly 內建資源驗證失敗，只顯示「GoFly 無法啟動，請重新安裝」。

> **Figma 設計稿已同步（2026-11-28）**：`05 · Mac Redesign（新版）` 的 Light／Dark E01、E03、E05、E06、E09 已同步更新為「iOS 裝置 SDK」、移除 E06「設計待驗證」標籤與「約 8 GB」舊文案，並將 E01 可用空間改為安裝 Xcode 提示。

Bridge、Python 與 iOS 專案都打包在 DMG 內，沒有「App 資源」或「Python 環境」的設定步驟。新規格（§5.5）中 DMG 改為內建 Bridge、Python、簽名用空殼專案與 IPA 簽章公鑰，不再內建 iOS 原始碼或 `libidevice_ffi.a`。萬一 App 內建檔案被修改或刪除，只顯示通用錯誤視窗「GoFly 無法啟動，請重新安裝」，不另外設計畫面。

GoFly 只打開 App Store、Xcode、系統設定和網頁，不代替使用者點擊、接受條款或輸入密碼。文案必須說清楚要輸入哪一種密碼：Mac 登入密碼、iPhone 密碼或 Apple 帳號密碼。

### Mac 色彩系統

- Mac App 的色彩 token 集中在 `app/GoFlyMac/Sources/GoFlyMac/MacColorSystem.swift`，以語意角色提供畫布、側欄、卡片、文字、分隔線、互動、狀態與品牌色，依 macOS 淺／深外觀解析。
- 所有 Mac 畫面都使用這套 Mac 專屬 token；View 不直接指定 hex、RGB 或 `Color.black`／`Color.green` 等原始色值。新增顏色或更換 Mac theme 時只改這套 palette，逐頁檢查外觀。
- 色值依 Figma「05 · Mac Redesign（新版）」V1 淺／深色渲染稿；不從 `app/GoFly` 匯入色彩程式或 token。iOS App 與 Mac App 各自維護平台色彩系統。
- V1 不新增 theme 選擇器；色彩跟隨系統外觀。驗收需檢查淺／深色畫面，並確認 Mac 色彩修改不改變 iOS 色彩。

## 5. 裝置（日常唯一的畫面）

**簽署有效期**：剩餘天數取自描述檔到期日（以安裝時間點簽出）。免費 Personal Team 為 7 天，到期後須重新安裝；付費開發者帳號依其描述檔（約 1 年）顯示，不壓成 7 天。Mac 與 iOS 顯示同一個值。免費或付費以 Xcode 帳號記錄的 `isFreeProvisioningTeam` 判斷，不以描述檔有效期間長短判斷：免費 Team 的到期日 = 簽名時間（`codesign` 的 Signed Time，讀不到時用描述檔建立時間）+ 7 天，且不晚於描述檔到期日；付費或無法判斷時用描述檔到期日。setup producer 檢查 App 時就套用這條規則，所以交給 iPhone 的啟用收據、Mac 顯示與自動延長簽名都用同一個日期。

App 以**裝置為中心**。側欄列出看得到的 iPhone（USB／Wi‑Fi 標章、剩餘天數）和「↻ 重新搜尋」。裝置名稱用手機「設定 › 一般 › 關於本機 › 名稱」：掃描時透過既有 USB 配對讀取（不配對、不跳信任），檢查手機後依手機記住；讀不到（未信任）才顯示「iPhone · …末六碼」。底部顯示 Mac 環境狀態（例：「Mac 環境已就緒 · Neven（個人）」，點了可以看檢查結果或換 Team）。右側顯示選取那支手機的狀態，**同一時間只有一個主要按鈕**：

| 手機狀態 | 連線 | 主要按鈕 | 畫面 |
| --- | --- | --- | --- |
| 沒有手機 | — | 無 | D01 |
| 未信任／未開開發者模式 | USB | 無；準備清單 | D02、D03 |
| 已準備、沒有 GoFly | USB | **安裝 GoFly** | D04 |
| 沒有 GoFly | Wi‑Fi | 停用：「第一次安裝需要 USB 連接」 | D12 |
| 已準備、尚未選擇 IPA（§5.5） | USB | 「IPA 來源」切換網址／檔案：網址模式 **下載並驗證**（預設最新 Release）；檔案模式 **驗證**。驗證通過後改為「安裝 GoFly」 | D15、D15b；失敗時 D16 |
| 已安裝 GoFly，GitHub 有更新的 build（§5.5） | USB 或 Wi‑Fi | **下載新版並更新**；次要「只延長簽名」 | D17 |
| 已安裝 GoFly | USB 或 Wi‑Fi | **延長簽名**；Mac 上有新版時改為「更新並延長簽名」。「新版」是指已選 IPA 比手機上的新（先比版本號，再比 build；每個新版本的 build 從 1 開始）；另有次要動作「選擇其他 IPA」 | D08、D09 |
| 簽名已過期 | USB 或 Wi‑Fi | **延長簽名**；說明「過期只是暫時無法開啟，資料還在」 | D08 的狀態 |
| 選取的 Wi‑Fi 手機找不到 | Wi‑Fi | 無；列出 Wi‑Fi 條件與「改用 USB」 | D13 |

### 5.1 首次安裝（只限 USB）

1. **準備清單**（D02–D04，同一頁）：USB 已連接 → 已信任這部 Mac → 開發者模式已開啟。卡住的那一項顯示 iPhone 畫面示意圖與「點這裡」。全部打勾後出現「安裝 GoFly」，按下就開始；**沒有另外的確認頁**，裝置名稱、iOS 版本與 Team 在同一頁顯示。安裝前的唯讀檢查（preflight）通過後直接進入安裝，不再要求第二次按「安裝」；「重新開始」相同。Mac App 的安裝、延長簽名、重新開始與重試一律帶 `allowProvisioningUpdates: true`，讓 Xcode 更新描述檔；USB 時另以 `-destination platform=iOS,id=<UDID>` 指名這支手機並加 `-allowProvisioningDeviceRegistration`，Xcode 才會把新手機登記到所選 Team（單靠 `-allowProvisioningUpdates` 不會登記）；Apple 回報 Team 登記的 iPhone 已達上限時，建置以 `device-limit-reached` 停在建置階段並說明要改用已登記的手機或先移除一支，不歸為一般失敗；Bundle ID 為每個 Team 專屬，不沿用其他 Team 的 ID：新安裝一開始就用 `com.neven.gofly.<teamid>.ios`，不先試別的 ID；手機上已用舊格式 `com.neven.gofly.<teamid>` 安裝的 App，延長簽名與重新開始沿用舊 ID 以保留資料（Bridge 依手機上實際安裝的 App 決定，查不到時停止，不會重複安裝）；進行中交易的狀態查詢沿用交易開始時記錄的 ID；App ID 在 Apple 是全域唯一，Apple 仍回報該 ID 已被其他 Team 註冊（`cannot be registered to your development team`）時，建置以 `bundle-id-unavailable` 停在建置階段並請使用者改用其他 Apple 帳號；同一頁列出佔用名額的手機（唯讀 `registeredDevices`：取自這部 Mac 上該 Team 的 Xcode 描述檔，名稱來自 Xcode 裝置清單或 GoFly 記住的名稱，未知時顯示「名稱不明」與末六碼）。GoFly 不提供刪除：免費 Team 沒有 Apple 的裝置管理頁或 API，私有 Apple 服務需要 GoFly 接手 Apple ID 登入，違反本規格；空出名額後按「重新開始」；描述檔不含這支手機時建置會以 `identity-mismatch` 停在建置階段。
2. **安裝中**（D05）：建置 GoFly → 簽名 → 安裝到 iPhone → 交付配對 → 準備裝置支援。第一次簽名跳出鑰匙圈視窗時，在同一頁顯示示意圖（Mac 登入密碼、點「永遠允許」）。
3. **在 iPhone 完成設定**（D06）：信任開發者（免費 Team）→ 安裝 Clash Mi → 開啟 GoFly 並匯入 Loopback 設定 → 在 Clash Mi 選取設定檔、允許 VPN 並連線 → 回 GoFly 檢查通道。Mac 以啟用回報判定安裝完成。「信任開發者」一律列在第 1 步（第一次安裝或換 Apple 帳號後都要做，不再只在免費 Team 顯示）；等不到啟用回報（`handoff-unknown`）而轉到「安裝未完成」時，同一頁再列出這三個 iPhone 步驟與示意圖，請使用者完成後按「重新開始」（App 已裝時改走延長簽名並保留資料）。第 2 步「安裝 Clash Mi」下有「在 iPhone 上打開匯入畫面」（Bridge `openClashMiImport`）：Mac 以 Xcode `devicectl device process launch --payload-url` 打開 Clash Mi，帶入與 GoFly「匯入 Loopback 設定」相同的 `clashmi://install-config` 連結（`https://iamgasgass.github.io/iLoaderX/Loopback.yaml`，帶 `overwrite=true`，即 Clash Mi「核心覆寫：內置-覆寫」）。按鈕只打開預填好的新增畫面；儲存、選設定檔、連線與 iOS 加入 VPN 的同意（含手機密碼）仍須使用者在 iPhone 上完成，Mac 無法代為操作，也不改寫 Clash Mi 資料。失敗時分別提示未安裝 Clash Mi（`clashmi-not-installed`）、iPhone 未解鎖（`device-locked`），其他情況改請使用者在 GoFly 點「匯入 Loopback 設定」。第 2 步同時請使用者在 Clash Mi「應用設定」打開「始終保持連線」：2026-12-12 實機結束 Clash Mi 主程式與 VPN 擴充程序後，約 10 秒內 iOS 自動重啟擴充程序並恢復通道（DNS 正常），不需打開 Clash Mi；使用者自己按掉連線開關時，iOS 隨選 VPN 會停用自動接回，打開 Clash Mi 也不會自動連線，需再手動打開。因此 Mac 不另提供「啟動 Clash Mi」按鈕。Clash Mi 的設定與連線開關 Mac 無法代為操作：Clash Mi 沒有公開連線用的 URL，iOS 也拒絕 Mac 經 USB 讀寫其 App 資料（house_arrest `InstallationLookupFailed`）。DVT ProcessControl 的啟動選項無法可靠帶入網址（`__PayloadURL` 會讓 Clash Mi 卡在黑畫面），不採用。按鈕與文案已同步到 Figma 05 的 D06.a 對照稿；2026-12-12 在 iPhone 13（iOS 26.5）以相同 `devicectl` 指令實測可打開預填畫面，Mac App 內按鈕待實機驗收。裝置總覽查詢 iOS App Store 的 Clash Mi（`com.nebula.clashmi`），只表示 App 安裝狀態；連線需由 iPhone 上的 GoFly 檢查。新版 Mac 文案及 USB 讀取結果待實機驗收。

   D06.a 交接回報（[Figma 05 對照稿](https://www.figma.com/design/RtPV8PXCQJ2WXK3jk3kPrq/GoFly?node-id=421-25304)，已實作，待實機驗收）：唯讀進度觀察確認本次交易已安裝並進入交接後，分開顯示「已安裝到 iPhone」和「等待 GoFly 回報」。等待區內提示保持 iPhone 解鎖並開著 GoFly，且可按「重新檢查」立即喚醒既有進度觀察；若已有查詢在執行，就等同一筆結果。驗收：查詢等待中仍顯示交接卡片；唯讀進度只更新畫面，安裝程序驗證有效回報並確認完成後才顯示 D07。如果安裝程序逾時或失敗，顯示 D14。
4. **完成**（D07）：顯示實際讀回的到期日，以及「Mac App 開著時會自動延長簽名」。

首次安裝若在建置與簽名階段中斷，且沒有安裝成功的證明，可在 Mac App 的環境總覽換 Team。回到原 iPhone 的中斷畫面按「重新開始」時，應保留已選的 Team、用新的 setupID 執行唯讀檢查，並在正式寫入時由 producer 封存舊交易。若所選 Team 的 GoFly 已存在，換 Team 後的首次安裝不會自動轉成續簽；已進入安裝或延長簽名的交易仍遵循既有 Team 與裝置資料保護規則。

### 5.2 延長簽名（USB 或 Wi‑Fi）

- 流程：建置 → 簽名 → 覆蓋安裝（保留資料）→ 核對配對與裝置支援 → 讀回啟用回報 → 完成（D11：新的到期日、「手機上的資料和設定已保留」）。
- 手動：在 D08／D09 按主要按鈕就開始，不另設確認頁。版本不同時，按鈕上方寫明「build 21 → build 24，資料保留」。
- **Wi‑Fi 時只核對手機上現有的配對**，不重新建立；核對失敗時要求接 USB。USB 時照首次安裝的規則重新交付配對。
- Wi‑Fi 續簽驗收時，Mac 與 iPhone 需在同一個網路，iPhone 必須已解鎖，並曾以 USB 配對這部 Mac。拔除 USB 後，以既有配對建立的 Lockdown TLS 工作階段確認信任，再核對 GoFly 已保存的配對。發佈新交接資料前會封存上一筆交易的控制檔，保留活動啟用回報、配對和使用者資料。現有配對交付或控制檔寫入仍進行中時，停止本次交接。

### 5.3 自動延長簽名

- 時機：Mac App 開著時，啟動時檢查一次，之後每 24 小時檢查一次。
- 條件：已安裝 GoFly、**簽名剩不到 4 天**（含已過期）、手機可以用 USB 或 Wi‑Fi 連上（兩者都有時用 USB）、Mac 能連網、目前沒有其他操作進行中。
- 裝置頁有「自動延長簽名」開關，預設開啟。
- 執行中顯示 D10「正在自動延長簽名」，並發出 macOS 通知。畫面上的警告：**不要拔掉 USB、不要關閉 Wi‑Fi、不要讓 Mac 睡眠或關閉 GoFly**。執行期間 GoFly 會讓 Mac 保持喚醒。使用者可以按「取消」。
- 失敗或找不到手機時顯示 D14／D13，不立刻自動重試；下一次 24 小時檢查時從頭再試。使用者隨時可以按「重新開始」或「延長簽名」。剩不到 4 天才觸發，所以到期前至少有三次自動檢查。

### 5.4 中斷與失敗

- 安裝或延長簽名中斷、失敗（USB 拔掉、Wi‑Fi 斷線、Mac 睡眠、App 被關閉）時顯示 D14。唯一的動作是「**重新開始**」，會從頭重新安裝或重新簽名，**不做接續**。
- 重新開始前，先重新觀察手機狀態。手機上已經有 GoFly 就用覆蓋安裝（保留資料）；USB 時重新產生配對，並先作廢舊的、還沒用掉的配對，不套用舊交易的配對。
- Setup producer 以一筆全域現行 journal 序列化交易。`apply` 遇到任何裝置留下的未完成 journal 時，會先在原交易資料夾中耐久封存為 `journal.abandoned.json`，再移除現行指標並建立新交易；封存步驟不刪除 App、配對檔或原交易資料夾，歷史交易另依下列保留策略回收。只有已證明完成的交易可封存為 `journal.completed.json`；同一 setupID 重送仍衝突。iOS 消費者在讀取前原子 rename `incoming.plist` 為 `incoming.plist.consuming`；Mac 作廢舊交接時原子 rename 到以舊交易 ID 標記的隔離路徑，再驗證並只刪除該隔離檔。若 iOS 已認領、出現替換檔或狀態不明，producer fail closed，不封存舊交易或刪除使用者資料。
- 手機上遺留的握手控制檔（`readback-request.json`、`readback-response.json`、`incoming.json`）：「重新開始」時自動處理，不需使用者操作。完整且屬於現行啟用收據的一組封存到 `retired/<setupID>-<nonce>`；不完整（中斷）、不屬於現行收據、或封存名稱已被先前嘗試佔用的，**移入 `retired/abandoned-<uuid>` 後以全新握手檔繼續**，只搬移、不刪除，啟用收據、配對檔、支援映像與使用者資料不動；沒有控制檔時直接繼續。待消費的配對信封（`incoming.plist`）或任何 `.staging` 檔仍須 fail closed。
- Mac 本機交易保留策略（RET-1／RET-3／RET-6）：新交易完成最終 receipt 耐久寫入、結果為 `complete=true`，且上一筆已於本次 `apply` 開始時封存後，在同一把 `operation.lock` 內先回收大型產物，再回收整筆歷史。不另開排程；第一次成功安裝也對所有既有封存交易套用相同規則。失敗只記錄並留待下一次成功交易重試，不改變本次安裝成功結果。
  - 整筆保留：`journal.json` 指向的現行交易、其 `intent.pairingSourceSetupID` 配對來源，以及每個 `deviceID` 最近一筆 `journal.completed.json`（包含全域最近一筆）。有 `incoming.plist` 隔離檔、`.consuming`、交易根目錄未符合已知命名的 `.staging`、無有效封存 journal 或狀態不明的交易也保留並記錄。保護優先，因此多裝置／舊配對來源／待處理交接檔可能讓完整產物超過兩筆。例外：已封存交易中 Mac 本機的支援映像暫存（交易根目錄的 `.support.<hex>.staging`、`.support.actual.<hex>.staging`，以及大型產物目錄內的所有 `.staging` 暫存檔）沒有人會接續，視為大型產物回收。其他目錄內的巢狀 `.staging` 不會單憑名稱阻擋大型產物回收，但未列名的頂層內容仍阻擋整筆回收。
  - 其他有效封存交易先只刪列名的 `build/`、`artifact/`、`support/`、`support.actual/`，寫入私有 `pruned.json`（時間、待刪路徑與已刪路徑；先記待刪意圖，刪後再記完成，證據寫入中斷可重試補記）；此階段保留配對、journal 和其他項目。遇到 symlink、非預期型別或無法確認的內容，略過並記錄，不追蹤連結。
  - 整筆回收階段：在其餘可回收交易中保留最近 10 筆，以及封存未滿 90 天的交易；兩者都不符合才連同 journal、`pruned.json`、配對檔回收。排序與年齡使用封存 journal 的檔案修改時間，不使用清理會改動的交易目錄修改時間；建立時間使用檔案系統 birthtime，缺少時記 `null`。建置失敗留下的 `xcodebuild-error.txt` 隨整筆回收；其他未列名的頂層內容阻擋整筆回收。同一交易的同一種略過或失敗結果只記一次，避免擠掉刪除摘要。
  - 刪除前耐久寫入 `state/retention-log.jsonl` 摘要（setupID、deviceID、mode、結果、建立／封存時間、配對 SHA-256；最近 1000 行），再寫 `state/retention-pending.json` 待刪意圖，原子 rename 為 `transactions/.deleting-<setupID>`、fsync 後刪除。待刪意圖不隨 log 輪替消失，直到目錄刪除完成才移除；下次清理會續刪中斷殘骸，包括檔案已刪但目錄尚在的情況。沒有待刪意圖的 `.deleting-*` 視為未知並保留。
  - 僅處理 Mac 的 `state/transactions` 和上述保留紀錄；啟用收據、活動 `PairingFileStore`、已安裝的 App、使用者資料與手機上的任何檔案皆不動。journal 歷史依保留策略自動回收，不可手動刪除；也不可手動刪除配對或 App。DDI 共用快取與 DerivedData 策略未改動。
- 重新開 Mac App 時，如果上次有未完成的操作，同樣顯示 D14，不提供「繼續」。
- 安裝、延長簽名或「重新開始」進行中，以及 D14 時，操作中的那支手機一律留在側欄，即使這次還沒掃描到它。
- D14 側欄狀態依操作類型：首次安裝顯示「安裝未完成」，延長簽名顯示「延長簽名未完成」。
- 未完成的操作只鎖住它自己那支手機。D14 時「重新搜尋」仍會更新清單；若原手機已拔掉、改接另一支 USB 手機，就自動選取新手機並從頭檢查（右側回到 D02–D04，不停在「重新開始」）；也可以直接點側欄的另一支手機。原交易的 journal 不在 Mac App 端改動，由下一次 `apply` 依上列規則封存為 `journal.abandoned.json`；若在那之前重開 Mac App，仍顯示原手機的 D14。

### 5.5 選擇 IPA 與來源驗證

**目的**：iOS 常常發版，Mac App 很少更新。Mac App 不綁定任何一個 iOS 版本，而是安裝使用者選的 GoFly IPA。只要 IPA 用 GoFly 的私鑰簽過，而且協定版本相容，舊的 Mac App 也能安裝新版 IPA。

**為什麼一定要驗證來源**：安裝時 Mac 會把這支手機的配對資料交給裝上的 App，拿到配對資料就能使用這支手機的開發者服務。所以 Mac 只安裝驗得到 GoFly 簽章的 IPA；只看 Info.plist 防不了被竄改的檔案。

#### 簽章金鑰

- 演算法 Ed25519。**只有一把現用金鑰**，不內建備用金鑰。
- 私鑰只存在維護者的 Mac：`~/.ssh/gofly-ipa-signing.pem`（PKCS#8 PEM，權限 `600`）。不進版控、不放 `work/`、不上傳到任何服務。
- 公鑰內建在 Mac App，以 raw 32 bytes 的 base64 表示：`83Z/8TxN24aGZCX0jVLiPLdRrIA3+tVbUH5S1nnzY3c=`。
- Key ID = 公鑰 raw bytes 的 SHA-256 前 16 個十六進位字元：`dacaa532bcd9b2e7`。
- OpenSSL 產生的簽章已確認可由 CryptoKit `Curve25519.Signing.PublicKey.isValidSignature` 驗證（2026-11-28）。
- **私鑰遺失或外流**：產生新的金鑰對，發布內建新公鑰的 Mac App，之後的 IPA 改用新私鑰簽。舊版 Mac App 驗不過新 IPA，使用者需要更新 Mac App；外流時這一步同時讓 Mac 不再接受舊私鑰簽的檔案。不提供線上撤銷或金鑰清單下載。

#### 簽章檔

打包 IPA 時（`app/GoFly/scripts/package-ipa.sh`）在 `GoFly-GPS-<version>.ipa` 與 `.ipa.sha256` 旁邊另外輸出 `GoFly-GPS-<version>.ipa.sig`，三個檔案一起發布到 GitHub Release。找不到私鑰時打包失敗，不輸出未簽章的成品。`.sig` 是 UTF-8 JSON：

```json
{
  "format": "gofly-ipa-signature-v1",
  "keyID": "dacaa532bcd9b2e7",
  "ipaSHA256": "<IPA 檔案的 SHA-256，小寫十六進位>",
  "version": "<CFBundleShortVersionString>",
  "build": "<CFBundleVersion>",
  "macProtocol": 1,
  "signature": "<Ed25519 簽章的 base64>"
}
```

簽章的訊息不是 JSON 本身，而是以下各欄位用 `\n` 串接、結尾也有 `\n` 的 UTF-8 文字，避免 JSON 排序或空白造成差異：

```
gofly-ipa-signature-v1
<keyID>
<ipaSHA256>
<version>
<build>
<macProtocol>
```

#### 協定版本

- iOS App 的 Info.plist 加入整數 `GoFlyMacProtocol`，代表 Mac 與 iOS 之間配對交接、裝置支援交付、啟用回報與 readback 的格式版本。第一版為 `1`。
- 只有這些格式改變且舊 Mac 無法處理時才把數字加一；一般 iOS 功能更新不改。
- Mac App 內建自己支援的版本範圍。IPA 的 `GoFlyMacProtocol` 不在範圍內時拒絕，提示「這個 IPA 需要更新版的 GoFly Mac」（不同於來源驗證失敗）。

#### 選擇與驗證流程

1. 取得 IPA（D15；已安裝時從 D04／D08／D09 的「選擇其他 IPA…」回到同一個選擇畫面）。IPA 是這部 Mac 共用的，不分手機。畫面上以「IPA 來源」切換兩種模式，預設「從網址下載」：
   - **網址（預設最新版，D15）**：D15 開啟時，GoFly 以匿名請求查詢 GitHub API `repos/nevenhsu/GoFly-GPS/releases`（同一個 repo 也發 Mac DMG，所以不用 `releases/latest`），略過草稿與預發布，取第一個同時有 `GoFly-GPS-<版本>.ipa` 與同名 `.ipa.sig` 的 Release；`.sig` 先下載並驗證簽章後，才預先帶入 IPA 下載網址，狀態列顯示「已帶入最新版：GoFly GPS <版本>（build <n>）・<發布日>」。查不到（離線、API 限制、Release 缺少任一檔案）時欄位留空，狀態列寫「無法取得最新版，請貼上網址或選擇檔案」，不阻擋其他來源。使用者可以改貼任何 `https` 的 `.ipa` 網址；GoFly 在同一位置加 `.sig` 下載簽章檔。主要按鈕「下載並驗證」下載兩個檔案到暫存區，下載中顯示進度與「取消」。repo 名稱與網址只決定從哪裡下載，信任一律來自下列簽章驗證。Mac App **不內建任何版本的 IPA 網址或檔名**：每次顯示選擇畫面（包括從「選擇其他 IPA…」回來）都重新查詢，所以發布新 Release 後，舊版 Mac App 也會帶入新的網址；使用者已手動改過欄位時不覆蓋。
   - **選擇檔案（D15b）**：兩個獨立欄位，各有「選擇…」按鈕，也可以把檔案拖到對應欄位。「IPA 檔案（.ipa）」只能選 `.ipa`；「簽章檔（.ipa.sig）」只能選 `.ipa.sig`。選好 IPA 時，同資料夾有同名 `.ipa.sig` 就自動帶入簽章檔欄位；沒有時，連網則到 GitHub Release 找同版本（依 IPA 檔名的版本）的 `.ipa.sig` 下載並帶入；都找不到時簽章檔欄位顯示「尚未選擇」，需手動選擇。使用者隨時可以手動換掉自動帶入的簽章檔。兩個欄位都有檔案才能按主要按鈕「驗證」。簽章檔的來源不影響安全性：沒有私鑰無法偽造，配錯檔案只會驗證失敗。
   下載失敗、缺少簽章檔或驗證失敗時顯示 D16 並說明原因。
2. 依序驗證，任何一項失敗就拒絕（D16），不進入安裝，也不保留檔案：
   - `.sig` 格式為 `gofly-ipa-signature-v1`，`keyID` 等於內建公鑰的 Key ID，Ed25519 簽章正確。
   - IPA 實際 SHA-256 等於 `ipaSHA256`。
   - IPA 結構只有 `Payload/GoFly.app/…`，沒有絕對路徑、`..`、指向 App 外的 symlink；解壓總大小有上限（1 GB）。
   - `Payload/GoFly.app/Info.plist` 的 `CFBundleIdentifier` 為 `com.neven.gofly`，`CFBundleShortVersionString`／`CFBundleVersion`／`GoFlyMacProtocol` 等於 `.sig` 內的值，且協定版本在 Mac 支援範圍內。
3. **保存**：驗證通過後把 IPA 與 `.sig` 複製到 Mac 的 GoFly state（`state/ipa/current/`），複製後再驗一次。之後的安裝（含其他手機的首次安裝、D14「重新開始」、App 被刪除後重新安裝）、手動延長簽名與自動延長簽名**都直接使用這份副本，不重新下載，也不要求重新選擇檔案**；每次使用前重新核對 SHA-256 與簽章，不符時視為沒有已保存的 IPA（顯示 D15），不安裝。
   - 已保存的 IPA 一直保留，直到被取代：使用者按 D17「下載新版並更新」、在選擇畫面下載或選擇了另一個 IPA，且**新檔案驗證通過**後，才以原子替換換掉舊副本。新檔案下載失敗、驗證失敗（D16）或使用者取消時，舊副本不動，原本的安裝與延長簽名照常可用。
   - 有已保存的 IPA 時，D04 直接顯示它的版本並可按「安裝 GoFly」，不經過 D15；D15 只在這部 Mac 還沒有已保存的 IPA 時出現，或由「選擇其他 IPA…」打開。
   - 使用者之後移動或刪除原檔不影響 GoFly。已保存的 IPA 不隨交易保留策略（§5.4）回收。
4. 畫面顯示已選 IPA 的版本與 build，例如「GoFly GPS 1.0.15（build 42）· 已驗證」。

**GitHub 有新版的提示（D17）**：Mac App 開著時，啟動時與每 24 小時（和 §5.3 自動延長簽名同一次檢查）用同一個 Release 查詢取得最新版；Release 須同時有 `.ipa` 與 `.ipa.sig`，版本與 build 取自 Release 的 IPA 檔名與 `.sig`（只下載 `.sig`，不先下載 IPA）。最新版比手機上的 GoFly 與已選 IPA 都新時（先比版本號再比 build），D08／D09 改為 D17：說明「build 42 → build 45」，主要按鈕「下載新版並更新」依序下載、驗證、設為已選 IPA，再覆蓋安裝並延長簽名（保留資料）；次要按鈕「只延長簽名」沿用目前已選的 IPA。查詢失敗時不提示，畫面照舊。自動延長簽名**不自動下載或改用新版**，只沿用已選 IPA；發現新版時另發一次 macOS 通知「GitHub 上有新版 GoFly」（同一個 build 只通知一次）。`.sig` 在使用者按下更新、下載 IPA 後才做完整驗證，提示本身不代表已驗證。

**降版**：已選 IPA 比手機上已安裝的 GoFly 舊（先比版本號再比 build）時不允許安裝；選擇畫面把手機上的版本傳給 Bridge 當下限（`ipa-downgrade`），已保存的 IPA 若比手機舊，裝置頁改顯示 D15 並提示選擇同版或更新版，自動延長簽名也會略過（舊版可能讀不懂新版的資料），提示選擇同版或更新版本。同一個 build 可以用來延長簽名。

#### 重新簽名

在交易資料夾內進行，不修改 `state/ipa/current/` 的副本：

1. 解開 IPA，`Info.plist` 的 `CFBundleIdentifier` 改為這個 Team 的 Bundle ID（新安裝 `com.neven.gofly.<teamid>.ios`；已用舊格式 `com.neven.gofly.<teamid>` 安裝者沿用，見 §5.1），`GoFlyRequiresMacSetup` 改為 `true`。
2. 用內建的簽名用空殼專案（Bundle ID 與上一步相同）執行 `xcodebuild`，沿用 §5.1 的 `-allowProvisioningUpdates`、`-allowProvisioningDeviceRegistration`、`device-limit-reached`／`identity-mismatch` 規則取得描述檔與簽名憑證。空殼專案不含 GoFly 程式。
3. 移除原本的 `_CodeSignature`，放入 `embedded.mobileprovision`，依描述檔產生 entitlements（`application-identifier`、`com.apple.developer.team-identifier`、`get-task-allow`），先由內而外簽 `Frameworks/` 內的每個 framework／dylib，最後簽 App。
4. 接著照原本流程安裝、交付配對與裝置支援、讀回啟用回報。完成條件與到期日規則（§5）不變。

IPA 不可含 App Extension 或額外 entitlements；未來若加入，須先更新本規格與 Mac App。

#### 實作狀態（2026-11-28）

- 打包：`app/GoFly/scripts/package-ipa.sh` → `package_ipa.py` 檢查 `GoFlyMacProtocol`（`GoFly-Info.plist` 整數 1），呼叫 `sign_ipa.py` 以 OpenSSL 3（Homebrew）與 `~/.ssh/gofly-ipa-signing.pem` 產生 `.ipa.sig`；私鑰不符內建公鑰或找不到時打包失敗。
- Bridge：`Bridge/Setup/ipa_store.py`（驗簽、結構檢查、保存與原子替換、GitHub Release 查詢與下載）、`Bridge/Setup/ipa_resign.py`（`IpaResignProcessAdapter`：建置 `SigningStub` 取得描述檔與憑證後重新簽名）；新動作 `ipaRelease`、`ipaImport`，`environment` 回報 `ipa`。錯誤碼：`ipa-missing`、`ipa-invalid`、`ipa-signature-missing`、`ipa-signature-invalid`、`ipa-protocol-unsupported`、`ipa-downgrade`、`ipa-download-failed`、`release-unavailable`、`ipa-import-space-insufficient`、`ipa-resign-space-insufficient`。
- Mac App：D15（網址）／D15b（`.ipa` 與 `.ipa.sig` 兩個欄位，支援拖放）／D16／D17、D04/D08/D09 的「選擇其他 IPA…」、24 小時檢查的 macOS 新版通知。DMG 不再含 `iOSProject/` 與 `native/`，並移除執行時不載入的 Tk/Tcl、pip、jedi、IPython、Pillow：開發產物由 282 MB 降到約 144 MB。
- 已驗證（模擬 iPhone，不連 Apple、不連手機）：`Bridge/Setup/Tests/test_ipa_e2e.py` 以真的簽章、保存、xcodebuild 空殼、重新簽名、嚴格成品驗證與 producer 交易，跑完首次安裝 → 刪除原檔後延長簽名 → 拒絕竄改／降版／缺簽章 → 新版取代並更新；同一測試也以打包後的精簡 Python 執行通過。Bridge 106 項與 Swift 78 項單元測試通過；示範模式截圖確認 D15、D15b、D16、D17、D04、D09 與「選擇其他 IPA…」流程（淺／深色、中英文）。
- E2E 複驗：以現有 App bundle 的 Python 與 Swift `ProcessBridge`，在隔離的本機狀態中完成模擬 USB 首次安裝、刪除來源檔後延長簽名、讀回完成交易，以及已保存副本缺失時回傳 `ipa-missing`。GitHub Release 查詢與下載使用模擬回應，覆蓋查詢只下載 `.sig`、更新再下載 IPA 並重新簽名。另修正匯入與讀取並行時可能誤清除匯入暫存檔，並補上回歸測試。
- 實機複驗：iOS 27.2.1（`iPhone16,1`）使用 1.0.14 build 5 的已簽章 IPA，完成 USB 首次安裝、USB 覆蓋續簽及拔線後的純 Wi‑Fi 覆蓋續簽。USB 確認安裝、配對匯入和裝置支援，Wi‑Fi 核對並沿用既有配對。各流程均讀到完成的啟用回報。測試使用內含本次 Bridge 修正的隔離 bundle 副本與現有本機描述檔。
- v1.1 發布驗證：從發行 DMG 內的 Bridge 查到 GitHub 最新已簽章 IPA，Swift 選擇畫面模型帶入 `GoFly-GPS-1.1.ipa` 的下載網址，並以隔離狀態下載及驗證了 IPA 與 `.ipa.sig`。
- 未驗證：`allowProvisioningUpdates` 連 Apple 建立描述檔。

## 6. 畫面清單（Figma V1）

> §5.5 的畫面在 05 頁「V1 · D 選擇 IPA（§5.5）」（`413:16903`）與「Dark · V1 · D 選擇 IPA（§5.5）」（`413:17120`），2026-11-28 新增：D15、D15b（本機檔案，兩個檔案欄位）、D04（已選 IPA）、D09（已選 IPA 比較新）、D16、D17（GitHub 有新版，同一 section 第二列）。仍未畫成獨立畫面、只寫在畫面註解中的：D08 加上「選擇其他 IPA…」、下載中的進度與「取消」、查不到最新版時的空白欄位，以及 D16 的其他失敗原因（缺少簽章檔、無法下載、需要更新 GoFly Mac、不允許降版）。

以下畫面各有淺色與深色版本，另附啟動流程圖：

| 編號 | 畫面 |
| --- | --- |
| E00 | 啟動畫面（loading，每次開啟） |
| E01 | 準備這部 Mac（總覽，只在全新 Mac 第一次開啟時） |
| E02 | 更新 macOS |
| E03 | 取得 Xcode（App Store） |
| E04 | 等待 Xcode 安裝 |
| E05 | 第一次開啟 Xcode（同意條款） |
| E06 | 下載 iOS 平台 |
| E07 | 在 Xcode 登入 Apple 帳號 |
| E08 | 選擇開發團隊 |
| E09 | Mac 環境（檢查結果，從側欄打開） |
| D01 | 尚未連接 iPhone |
| D02 | 準備 iPhone：信任這部 Mac |
| D03 | 準備 iPhone：開啟開發者模式 |
| D04 | 可以安裝 |
| D05 | 正在安裝（鑰匙圈提示） |
| D06 | 在 iPhone 完成設定 |
| D07 | 安裝完成 |
| D08 | 已安裝：延長簽名 |
| D09 | 有新版：更新並延長簽名 |
| D10 | 正在自動延長簽名 |
| D11 | 延長簽名完成 |
| D12 | 需要 USB 連接 |
| D13 | 找不到這支 iPhone（Wi‑Fi） |
| D14 | 未完成：重新開始 |
| D15 | 選擇 IPA：從網址下載（預設帶入最新版網址；§5.5） |
| D15b | 選擇 IPA：本機檔案（.ipa 與 .ipa.sig 兩個欄位；§5.5） |
| D16 | IPA 無法使用（驗證或下載失敗；§5.5） |
| D17 | GitHub 有新版：下載新版並更新（§5.5） |

## 7. 驗收條件

- 每次開啟都先顯示 E00 啟動畫面（或 500 ms 內完成而略過），畫面上不出現檢查清單或打勾。全部通過時直接進入裝置頁；有未完成時直接跳到第一個未完成的步驟，只有全新 Mac 第一次開啟時才先顯示 E01。
- Xcode 與 iPhoneOS SDK（`xcrun --sdk iphoneos --show-sdk-path`）可用、其他條件也通過時，即使可用空間低於 40 GB，仍可進入裝置頁。缺少 SDK 時顯示 E06 修復指引，重新檢查通過後直接往下走，過程不下載模擬器。缺少 Xcode、尚未完成初次設定或沒有可用 Team 時，仍停在對應步驟。IPA 匯入或重新簽名遇到空間不足時，分別回報 `ipa-import-space-insufficient` 與 `ipa-resign-space-insufficient`，可明確辨識是哪一步失敗。
- 全新 Mac：照畫面能完成所有步驟；每一步都能自動偵測完成，不需要手動重新啟動 GoFly。
- 環境已就緒的 Mac：開啟後直接看到裝置頁。只有 1 個 Team 時不出現 E08。全程沒有 Python 或命令列工具步驟。
- 首次安裝從插上 USB 到開始安裝，使用者在 Mac 上只按一個按鈕。
- 已安裝 GoFly 的手機只有一個主要按鈕；Wi‑Fi 連接時可以延長簽名。
- 自動延長簽名：啟動時與每 24 小時檢查；剩不到 4 天且手機連得到時，會自動開始並顯示 D10；剩 4 天以上不觸發；失敗後等下一次檢查才再試。
- 只有讀回啟用回報後才顯示「完成」與新的到期日；讀不到時寫「待確認」。
- 中斷後只能「重新開始」；重新開始不會套用舊交易的配對，覆蓋安裝保留資料。
- 1000 × 700 pt 下內容可捲動、底部按鈕可按到；深淺色都清楚可讀。
- 選擇 IPA（§5.5）：連網時 D15 預先帶入 GitHub 最新 Release 的 IPA 網址與版本，按「下載並驗證」後不需其他操作即可進入 D04；離線或查不到時欄位留空，仍可貼網址或選檔案。網址與檔案兩種來源走同一套驗證。檔案模式有 `.ipa` 與 `.ipa.sig` 兩個欄位，同資料夾或 GitHub 找得到簽章檔時自動帶入，兩個欄位都有檔案才能驗證。發布新 Release 後，不更新 Mac App，已安裝手機的頁面在下一次檢查（啟動或 24 小時內）顯示 D17；按「下載新版並更新」完成後手機為新 build、資料保留；「只延長簽名」不改版本；自動延長簽名不會自動換成新版。用正確私鑰簽的新版 IPA，不更新 Mac App 也能安裝與延長簽名；IPA 或 `.sig` 被改任何一個 byte、缺少 `.sig`、Key ID 不符、協定版本超出範圍、IPA 含路徑穿越或 App 外 symlink、或 build 低於手機上的版本時一律拒絕，且不開始交易。重新簽名後手機上的 App 為 `com.neven.gofly.<teamid>`、`GoFlyRequiresMacSetup=true`，資料保留。安裝成功後，自動延長簽名、手動延長簽名、重新開始與重新安裝都使用 `state/ipa/current/` 的已保存副本，不重新下載或選檔，原檔被移走仍可執行；只有新版或新檔案驗證通過才取代它，新檔案驗證失敗時舊副本仍可用。打包 IPA 時找不到私鑰會失敗；私鑰不在版控中。
- Mac 所有色彩都來自 Mac 專屬語意 token；淺／深色符合 Figma，檢視畫面程式時沒有散落的原始色值，iOS 色彩程式不受影響。
