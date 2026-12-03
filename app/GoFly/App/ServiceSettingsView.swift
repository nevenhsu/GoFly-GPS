import GoFlyCore
import Observation
import SwiftUI
import UIKit

struct ServiceSettingsView: View {
    @ObservedObject var service: ServiceController
    @ObservedObject var movement: GoFlyMovementModel
    @ObservedObject var continuation: MovementContinuationController
    @ObservedObject var recovery: ConnectionRecoveryController
    let setupMetadata: GoFlySetupMetadata?
    @StateObject private var systemStatus = GoFlySystemStatus()
    @ObservedObject private var network = GoFlyNetworkMonitor.shared
    @ObservedObject private var localNetwork = GoFlyLocalNetworkAuthorization.shared
    @State private var serviceNoticeDismissed = false
    @State private var showingPairingImport = false
    /// The ✕ hides the continuation notice until a different notice appears.
    @State private var dismissedContinuationNotice: String?

    var body: some View {
        VStack(spacing: 0) {
            GoFlySheetNavBar(title: goFlyString("settings.title")) {
                GoFlyNavBackButton(title: goFlyString("settings.backToMap"), identifier: "settings.back")
            } trailing: {
                EmptyView()
            }
            .padding(.horizontal, 16)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    serviceCard
                    settingsGroups
                }
                .padding(16)
            }
        }
        .background(GoFlyStyle.canvas)
        .goFlyToastOverlay(topInset: 54) { topStatusToasts }
        .goFlyPushedFullScreen()
        .navigationDestination(isPresented: $showingPairingImport) {
            GoFlyPairingImportView(
                context: .settings,
                service: service,
                onImported: {
                    service.verifiedPairingImported()
                    systemStatus.refresh()
                }
            )
        }
        .onAppear {
            systemStatus.refresh()
            recovery.requestForegroundCheck()
        }
        .onChange(of: bannerFailure) { _, newFailure in
            if newFailure != nil { serviceNoticeDismissed = false }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            systemStatus.refresh()
            recovery.requestForegroundCheck()
        }
    }

    @ViewBuilder
    private var topStatusToasts: some View {
        if let failure = bannerFailure, !serviceNoticeDismissed, failure.requiresPairingImport {
            GoFlyStatusBanner(
                tone: .danger, title: goFlyIssueTitle(for: failure.rawValue), message: goFlyString(failure.rawValue),
                actionTitle: goFlyString("issue.action.importPairing"), onAction: { showingPairingImport = true },
                onDismiss: { serviceNoticeDismissed = true }, identifier: "service.error",
                actionEnabled: !service.nativeBusy, isFloating: true
            )
        } else if bannerFailure == .tunnelUnavailable, !serviceNoticeDismissed,
           let issue = ConnectionIssue.first(isWiFiConnected: network.isWiFiConnected, checkFailed: true,
                                             localNetworkDenied: localNetwork.authorization == .denied) {
            GoFlyConnectionIssueBanner(issue: issue, identifier: "service.error",
                                       onDismiss: { serviceNoticeDismissed = true })
        } else if let failure = bannerFailure, !serviceNoticeDismissed {
            GoFlyStatusBanner(
                tone: .danger,
                title: goFlyIssueTitle(for: failure.rawValue),
                message: goFlyString(failure.rawValue),
                actionTitle: goFlyString("operation.retry"),
                onAction: retryBannerFailure,
                onDismiss: { serviceNoticeDismissed = true },
                identifier: "service.error",
                actionEnabled: !service.nativeBusy,
                isFloating: true
            )
        }
        if continuation.visibleNoticeKey == MovementContinuationController.rejectionNoticeKey {
            GoFlyBackgroundRejectionToast(onDismiss: continuation.dismissBackgroundRejection)
        } else if let key = continuation.visibleNoticeKey, dismissedContinuationNotice != key {
            GoFlyStatusBanner(
                tone: .warning,
                title: goFlyString(key),
                message: goFlyString("background.systemDecidesRuntime"),
                onDismiss: { dismissedContinuationNotice = key },
                identifier: "background.notice.compact",
                isFloating: true
            )
        }
    }

    /// A cancelled operation never raises a Settings notice.
    private var bannerFailure: DeviceServiceFailure? {
        let failure: DeviceServiceFailure?
        if case .failed(let preparedFailure)? = service.preparedOperation?.state {
            failure = preparedFailure
        } else if service.preparedOperation == nil {
            failure = service.error
        } else {
            failure = nil
        }
        if service.pairingVerified, failure?.requiresPairingImport == true { return nil }
        if let failure { return failure == .operationCancelled ? nil : failure }
        switch recovery.connectionState {
        case .unavailable, .timedOut: return .tunnelUnavailable
        default: return nil
        }
    }

    private func retryBannerFailure() {
        if let operation = service.preparedOperation, operation.source != .start {
            _ = service.retryPreparedOperation(id: operation.id)
        } else {
            recovery.startService()
        }
    }

    private var settingsGroups: some View {
        VStack(alignment: .leading, spacing: 20) {
            settingsSection("settings.permissionsAndConnection") {
                settingsLink(title: "settings.location", trailing: locationStatusDot,
                             destination: { GoFlyLocationSettingsPage() })
                settingsDivider
                settingsLink(title: "settings.network", trailing: networkStatusDot,
                             destination: { GoFlyNetworkSettingsPage() })
                settingsDivider
                settingsLink(title: "settings.vpn", trailing: vpnStatusDot,
                             destination: { GoFlyVPNSettingsPage(recovery: recovery) })
                settingsDivider
                settingsLink(title: "settings.pairingFile", trailing: pairingFileStatusDot, identifier: "settings.pairingFile",
                             destination: {
                                 GoFlyPairingImportView(
                                     context: .settings,
                                     service: service,
                                     onImported: {
                                         service.verifiedPairingImported()
                                         systemStatus.refresh()
                                     }
                                 )
                             })
                settingsDivider
                settingsLink(title: "settings.backgroundTitle", trailing: backgroundStatusDot, identifier: "settings.background",
                             destination: { GoFlyBackgroundSettingsPage(continuation: continuation) })
            }
            settingsSection("settings.preferences") {
                settingsLink(title: "settings.language", trailing: .text(GoFlyPreferences.shared.language.title),
                             destination: { GoFlyLanguageSettingsPage() })
                settingsDivider
                settingsLink(title: "settings.appearance", trailing: .text(GoFlyPreferences.shared.appearance.title),
                             destination: { GoFlyAppearanceSettingsPage() })
            }
            settingsSection("settings.deviceSection") {
                settingsLink(title: "settings.device", trailing: .none,
                             destination: { GoFlyDeviceSettingsPage(service: service, setupMetadata: setupMetadata) })
                settingsDivider
                settingsLink(title: "settings.support", trailing: .none,
                             destination: { GoFlyDeviceSupportSettingsPage() })
            }
        }
    }

    private enum SettingsRowTrailing {
        case none
        case text(String)
        case statusDot(tone: GoFlyStatusTone?, accessibilityValue: String?)
    }

    private var locationStatusDot: SettingsRowTrailing {
        let label = goFlyString(systemStatus.locationStatusKey)
        guard let enabled = systemStatus.locationServicesEnabled else {
            return .statusDot(tone: nil, accessibilityValue: label)
        }
        guard enabled else {
            return .statusDot(tone: .warning, accessibilityValue: label)
        }
        let tone: GoFlyStatusTone? = switch systemStatus.locationAuthorization {
        case .authorizedAlways, .authorizedWhenInUse: .success
        case .restricted: .danger
        case .denied, .notDetermined: nil
        @unknown default: nil
        }
        return .statusDot(tone: tone, accessibilityValue: label)
    }

    private var networkStatusDot: SettingsRowTrailing {
        if !network.isWiFiConnected {
            return .statusDot(tone: .danger, accessibilityValue: goFlyString("settings.wifi.notConnected"))
        }
        if localNetwork.authorization == .denied {
            return .statusDot(tone: .danger, accessibilityValue: goFlyString("settings.status.denied"))
        }
        return .statusDot(tone: .success, accessibilityValue: goFlyString("settings.wifi.connected"))
    }

    private var vpnStatusDot: SettingsRowTrailing {
        let tone: GoFlyStatusTone? = switch recovery.connectionState {
        case .reachable: .success
        case .unavailable: .warning
        case .timedOut: .danger
        case .unknown, .checking: nil
        }
        return .statusDot(tone: tone, accessibilityValue: goFlyString(recovery.connectionState.settingsStatusKey))
    }

    private var pairingFileStatusDot: SettingsRowTrailing {
        if service.pairingVerification == .pairingRejected {
            return .statusDot(tone: .danger, accessibilityValue: goFlyString("settings.pairingFile.invalid"))
        }
        if service.pairingVerification == .pairingRequired {
            return .statusDot(tone: .danger, accessibilityValue: goFlyString("setup.pairingImport.notImported"))
        }
        if service.pairingVerified || systemStatus.pairingReady == true {
            return .statusDot(tone: .success, accessibilityValue: goFlyString("settings.pairingFile.ready"))
        }
        if systemStatus.pairingReady == false {
            return .statusDot(tone: .danger, accessibilityValue: goFlyString("setup.pairingImport.notImported"))
        }
        return .statusDot(tone: nil, accessibilityValue: goFlyString("settings.status.unknown"))
    }

    private var backgroundStatusDot: SettingsRowTrailing {
        let label = systemStatus.backgroundStatusText
        if GoFlyLiveContainerHost.usesSpoofedBundleIdentifier {
            return .statusDot(tone: nil, accessibilityValue: label)
        }
        let tone: GoFlyStatusTone? = switch systemStatus.backgroundRefreshStatus {
        case .available: .success
        case .restricted: .danger
        case .denied: nil
        @unknown default: nil
        }
        return .statusDot(tone: tone, accessibilityValue: label)
    }

    @ViewBuilder
    private func settingsSection<Content: View>(
        _ titleKey: String,
        footerKey: String? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(goFlyString(titleKey))
                .goFlyFont(GoFlyFont.footnote)
                .foregroundStyle(GoFlyTextColor.secondary)
                .padding(.horizontal, 16)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                content()
            }
            .goFlyCard(radius: 14)
            if let footerKey {
                Text(goFlyString(footerKey))
                    .goFlyFont(GoFlyFont.footnote)
                    .foregroundStyle(GoFlyTextColor.secondary)
                    .padding(.horizontal, 16)
            }
        }
    }

    private func settingsLink<Destination: View>(
        title titleKey: String,
        trailing: SettingsRowTrailing,
        identifier: String? = nil,
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            settingsRow(titleKey: titleKey, trailing: trailing)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier ?? "settings.\(titleKey.replacingOccurrences(of: "settings.", with: ""))")
    }

    private func settingsRow(titleKey: String, trailing: SettingsRowTrailing) -> some View {
        HStack(spacing: 12) {
            GoFlySettingsBadgeIcon(kind: settingsIconKind(for: titleKey))
                .frame(width: 32, height: 32)
                .accessibilityHidden(true)
            switch trailing {
            case .text(let value):
                GoFlySettingsValueRow {
                    Text(goFlyString(titleKey))
                        .goFlyFont(GoFlyFont.body)
                        .foregroundStyle(GoFlyTextColor.primary)
                        .multilineTextAlignment(.leading)
                } value: {
                    Text(value)
                        .goFlyFont(GoFlyFont.subheadline)
                        .foregroundStyle(GoFlyTextColor.secondary)
                }
            case .statusDot(let tone, _):
                Text(goFlyString(titleKey))
                    .goFlyFont(GoFlyFont.body)
                    .foregroundStyle(GoFlyTextColor.primary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let tone {
                    Circle()
                        .fill(tone.pillDot)
                        .frame(width: 8, height: 8)
                        .accessibilityHidden(true)
                }
            case .none:
                Text(goFlyString(titleKey))
                    .goFlyFont(GoFlyFont.body)
                    .foregroundStyle(GoFlyTextColor.primary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            GoFlyIcon(GoFlySymbols.disclosure)
                .goFlyIconSize(size: 12, maximum: 16)
                .foregroundStyle(GoFlyTextColor.secondary)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .padding(.horizontal, 16)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(statusAccessibilityValue(for: trailing))
    }

    private func statusAccessibilityValue(for trailing: SettingsRowTrailing) -> String {
        if case .statusDot(_, let value) = trailing, let value {
            return value
        }
        return ""
    }

    private var settingsDivider: some View {
        Divider().padding(.leading, 60)
    }

    private func settingsIconKind(for key: String) -> GoFlySettingsIconKind {
        switch key {
        case "settings.location": .location
        case "settings.pairingFile": .pairingFile
        case "settings.background", "settings.backgroundTitle": .background
        case "settings.vpn": .vpn
        case "settings.network": .wifi
        case "settings.language": .language
        case "settings.appearance": .appearance
        case "settings.support": .support
        default: .device
        }
    }

    private var serviceCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(goFlyString("service.title")).goFlyFont(GoFlyFont.headline)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                GoFlyStatusPill(text: goFlyString(statusPillTextKey), tone: statusPillTone,
                                action: nil, identifier: "service.statusPill")
                    .accessibilityValue(goFlyString(statusPillTextKey))
            }
            serviceActionButton

        }
        .padding(16)
        .goFlyCard(radius: 14)
    }

    private var statusPillTextKey: String {
        if shouldReset { return "status.pill.disconnected" }
        if service.phase == .preparing { return "status.pill.connecting" }
        if movement.status == .started && service.phase != .ready { return "status.pill.stopped" }
        if GoFlyUITestOverrides.frame == "F1" { return "status.pill.started" }
        return movement.status.textKey
    }

    private var statusPillTone: GoFlyStatusTone {
        if shouldReset { return .danger }
        if service.phase == .preparing { return .warning }
        if movement.status == .started && service.phase != .ready { return GoFlySessionStatus.stopped.tone }
        if GoFlyUITestOverrides.frame == "F1" { return .success }
        return movement.status.tone
    }

    private var serviceActionButton: some View {
        let isReset = shouldReset
        let isStop = offersStop && !isReset
        return Button {
            if isReset {
                _ = service.forceReset()
            } else if isStop {
                _ = service.stop()
            } else {
                recovery.startService()
            }
        } label: {
            HStack(spacing: 8) {
                if service.nativeBusy {
                    ProgressView()
                } else if isReset {
                    GoFlyIcon(GoFlySymbols.reset).goFlyIconSize(size: 18)
                } else if isStop {
                    GoFlyIcon(.stop).goFlyIconSize(size: 18)
                } else {
                    GoFlyIcon(GoFlySymbols.play).goFlyIconSize(size: 18)
                }
                Text(buttonTitle(isReset: isReset, isStop: isStop))
            }
        }
        .buttonStyle(GoFlyButtonStyle(variant: isReset ? .neutral : .primary))
        .disabled(actionDisabled(isReset: isReset, isStop: isStop))
        .accessibilityHint(isReset ? goFlyString("service.resetHint") : "")
        .accessibilityIdentifier(isReset ? "service.reset" : "service.primary")
    }

    private var shouldReset: Bool {
        service.phase == .repairRequired || service.canForceReset || GoFlyUITestOverrides.frame == "F1.a"
    }

    /// Prepared but not moving: the button reports readiness; Stop appears once a task runs.
    private var isIdleReady: Bool { service.phase == .ready && !service.hasSimulated }

    private func buttonTitle(isReset: Bool, isStop: Bool) -> String {
        if isReset { return goFlyString("service.reset") }
        if service.phase == .preparing { return goFlyString("service.connecting") }
        if isIdleReady { return goFlyString("service.readyButton") }
        if isStop { return goFlyString("service.stop") }
        return goFlyString("service.start")
    }

    private func actionDisabled(isReset: Bool, isStop: Bool) -> Bool {
        if isReset { return service.nativeBusy }
        if isStop { return !service.canStop }
        return !recovery.canStartService
    }

    private var status: some View {
        Text(goFlyString(service.statusKey))
            .goFlyFont(GoFlyFont.subheadline)
            .foregroundStyle(GoFlyTextColor.secondary)
            .accessibilityIdentifier("service.status")
    }

    private var offersStop: Bool {
        movement.status == .simulating || movement.status == .paused
            || service.phase == .preparing || service.phase == .repairRequired || service.isRecoveringConnection
            || GoFlyUITestOverrides.frame == "F1"
    }
}
