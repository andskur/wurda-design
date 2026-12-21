import SwiftUI
import WurdaDesign

public struct RunePanel: View {
    public let runes: String
    public let transliteration: String
    public let scriptName: String
    public let status: WurdaAttestationStatus?
    public let actionTitle: String?
    public let action: (() -> Void)?

    public init(
        runes: String,
        transliteration: String,
        scriptName: String,
        status: WurdaAttestationStatus? = nil,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.runes = runes
        self.transliteration = transliteration
        self.scriptName = scriptName
        self.status = status
        self.actionTitle = actionTitle
        self.action = action
    }

    public var runesVoiceOverLabel: String {
        "\(scriptName) runes: \(transliteration)"
    }

    public var transliterationVoiceOverLabel: String {
        "Transliteration: \(transliteration)"
    }

    public var voiceOverLabel: String {
        if let status {
            return "\(scriptName) rune panel, \(transliteration), \(status.displayName)"
        }
        return "\(scriptName) rune panel, \(transliteration)"
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: WurdaSpace.s2) {
            Text(runes)
                .wurdaRunePanelFont(compact: true)
                .foregroundStyle(WurdaColor.runePanelFg)
                .textSelection(.enabled)
                .accessibilityLabel(Text(runesVoiceOverLabel))

            Text(transliteration)
                .font(WurdaTypography.lemmaForm)
                .foregroundStyle(WurdaColor.runePanelMeta)
                .textSelection(.enabled)
                .accessibilityLabel(Text(transliterationVoiceOverLabel))

            HStack(spacing: WurdaSpace.s2) {
                if let status {
                    LabelPill(status)
                }
                Text(scriptName)
                    .font(WurdaTypography.small)
                    .foregroundStyle(WurdaColor.runePanelMeta)
            }

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(.plain)
                    .font(WurdaTypography.small)
                    .fontWeight(.semibold)
                    .foregroundStyle(WurdaColor.runePanelLink)
                    .frame(minHeight: WurdaLayout.minTouchTarget, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(WurdaSpace.s5)
        .background(
            RoundedRectangle(cornerRadius: WurdaRadius.runePanel, style: .continuous)
                .fill(WurdaColor.runePanelBg)
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(voiceOverLabel))
    }
}

#Preview("Light default") {
    RunePanel(
        runes: WurdaSampleData.wulfazRunes,
        transliteration: WurdaSampleData.wulfazTransliteration,
        scriptName: WurdaSampleData.wulfazScriptName,
        status: .reconstructed,
        actionTitle: "Open in Runes",
        action: {}
    )
    .padding()
    .background(WurdaColor.bgPage)
}

#Preview("Dark AX5") {
    RunePanel(
        runes: WurdaSampleData.hornaRunes,
        transliteration: WurdaSampleData.hornaTransliteration,
        scriptName: WurdaSampleData.hornaScriptName,
        status: .attested
    )
    .padding()
    .background(WurdaColor.bgPage)
    .environment(\.colorScheme, .dark)
    .environment(\.dynamicTypeSize, .accessibility5)
}
