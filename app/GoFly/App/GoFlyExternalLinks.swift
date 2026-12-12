import UIKit

enum GoFlyLiveContainerHost {
    /// LiveContainer hooks both `Bundle.main` and `_NSGetExecutablePath` to
    /// spoof the guest app bundle, while preserving the real host container
    /// bundle on `+[NSUserDefaults lcMainBundle]`.
    nonisolated static func hostBundle() -> Bundle? {
        let selector = NSSelectorFromString("lcMainBundle")
        guard UserDefaults.responds(to: selector) else { return nil }
        guard let bundle = UserDefaults.perform(selector)?.takeUnretainedValue() as? Bundle,
              bundle.bundleURL != Bundle.main.bundleURL else {
            return nil
        }
        return bundle
    }

    /// Real bundle identifier of the hosting LiveContainer app, or `nil` when
    /// running as a normal standalone install.
    nonisolated static var hostBundleIdentifier: String? {
        guard let hostID = hostBundle()?.bundleIdentifier?.trimmingCharacters(in: .whitespacesAndNewlines),
              !hostID.isEmpty else {
            return nil
        }
        return hostID
    }

    /// True when running inside LiveContainer with a spoofed guest bundle ID
    /// (i.e. "Use LiveContainer's Bundle ID" is off).
    nonisolated static var usesSpoofedBundleIdentifier: Bool {
        guard let hostID = hostBundleIdentifier else { return false }
        return hostID != Bundle.main.bundleIdentifier
    }

    /// Display name of the hosting container (e.g. "LiveContainer" or
    /// "LiveContainer2"), or `nil` when running as a standalone install.
    nonisolated static var hostDisplayName: String? {
        guard let bundle = hostBundle() else { return nil }
        let name = (bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String)
            ?? (bundle.object(forInfoDictionaryKey: "CFBundleName") as? String)
        let trimmed = name?.trimmingCharacters(in: .whitespacesAndNewlines)
        return (trimmed?.isEmpty == false) ? trimmed : "LiveContainer"
    }
}

@MainActor
enum GoFlyExternalLinks {
    private static let clashMiStoreURL = URL(string: "https://apps.apple.com/app/clash-mi/id6744321968")!
    // Pin the reviewed direct-only profile so an upstream edit cannot change its routes.
    private static let loopbackProfileURL =
        "https://raw.githubusercontent.com/barismd/BariStore/d1fa8c85faa0cd9a80e0cd4ca34092eaa0086cab/docs/loopback.yaml"

    static func openClashMi(completion: @escaping @MainActor (Bool) -> Void) {
        openClashMiURL(URL(string: "clashmi://")!, completion: completion)
    }

    static func importLoopbackProfile(completion: @escaping @MainActor (Bool) -> Void) {
        var link = URLComponents()
        link.scheme = "clashmi"
        link.host = "install-config"
        link.queryItems = [
            URLQueryItem(name: "name", value: "GoFly Loopback"),
            URLQueryItem(name: "url", value: loopbackProfileURL),
            // Clash Mi's built-in core override supplies DNS. The profile has no
            // dns section, so without it every lookup through the tunnel fails.
            URLQueryItem(name: "overwrite", value: "true")
        ]
        guard let url = link.url else { return completion(false) }
        openClashMiURL(url, completion: completion)
    }

    private static func openClashMiURL(_ url: URL, completion: @escaping @MainActor (Bool) -> Void) {
        UIApplication.shared.open(url, options: [:]) { accepted in
            Task { @MainActor in
                if accepted { completion(true) } else { openStore(completion: completion) }
            }
        }
    }

    static func openStore(completion: @escaping @MainActor (Bool) -> Void) {
        UIApplication.shared.open(clashMiStoreURL, options: [:]) { accepted in
            Task { @MainActor in completion(accepted) }
        }
    }

    /// Opens the Settings page for the app identity that owns system permissions.
    /// Inside LiveContainer, `Bundle.main` is spoofed to the guest app, so plain
    /// `openSettingsURLString` can land on a standalone GoFly install or the root
    /// Settings screen; try targeting the real LiveContainer host bundle ID first.
    static func openAppSettings(completion: @escaping @MainActor (Bool) -> Void) {
        let candidates = appSettingsCandidateURLs()
        guard !candidates.isEmpty else { return completion(false) }

        func tryCandidate(at index: Int) {
            guard index < candidates.count else { return completion(false) }
            UIApplication.shared.open(candidates[index], options: [:]) { accepted in
                Task { @MainActor in
                    if accepted {
                        completion(true)
                    } else {
                        tryCandidate(at: index + 1)
                    }
                }
            }
        }

        tryCandidate(at: 0)
    }

    private static func appSettingsCandidateURLs() -> [URL] {
        var rawStrings: [String] = []
        if let hostID = GoFlyLiveContainerHost.hostBundleIdentifier,
           hostID != Bundle.main.bundleIdentifier {
            rawStrings.append("App-Prefs:\(hostID)")
            rawStrings.append("App-Prefs:root=\(hostID)")
            rawStrings.append("app-settings:\(hostID)")
        }
        rawStrings.append(UIApplication.openSettingsURLString)
        return rawStrings.compactMap(URL.init(string:))
    }
}
