import SwiftUI
import GoFlyMacCore

/// "Open import on iPhone": Mac opens Clash Mi's add-profile screen with the
/// GoFly Loopback link over USB. Saving, connecting and allowing the VPN stay on
/// the iPhone, so the result line says what to tap next.
struct ClashMiImportControl: View {
    @Bindable var model: MacAppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button { model.openClashMiImport() } label: {
                HStack(spacing: 6) {
                    if model.clashMiImport == .opening { ProgressView().controlSize(.mini) }
                    Text(MacLocalization.text("clashmi.import.button"))
                        .font(GoFlyStyle.font(12, bold: true)).lineLimit(1)
                }
                .padding(.horizontal, 12).frame(height: 28)
                .foregroundStyle(GoFlyStyle.ink)
                .background(GoFlyStyle.secondarySurface, in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(model.clashMiImport == .opening)
            if let message {
                Text(MacLocalization.text(message))
                    .font(GoFlyStyle.font(11)).foregroundStyle(GoFlyStyle.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var message: String? {
        switch model.clashMiImport {
        case .idle: nil
        case .opening: "clashmi.import.opening"
        case .opened: "clashmi.import.opened"
        case .failed("clashmi-not-installed"): "clashmi.import.notInstalled"
        case .failed("device-locked"): "clashmi.import.locked"
        case .failed: "clashmi.import.failed"
        }
    }
}
