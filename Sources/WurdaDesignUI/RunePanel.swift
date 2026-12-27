import SwiftUI
import WurdaDesign

public struct RunePanel: View {
    @Environment(\.wurdaAccent) private var accent

    public let runes: String
    public let transliteration: String
    public let scriptName: String
    public let badgeText: String?
    public let badgeTone: WurdaLabelTone
    public let runicFontName: String?
    public let actionTitle: String?
    public let action: (() -> Void)?

    public init(
        runes: String,
        transliteration: String,
        scriptName: String,
        status: WurdaAttestationStatus? = nil,
        runicFontName: String? = nil,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.runes = runes
        self.transliteration = transliteration
        self.scriptName = scriptName
        self.badgeText = status?.displayName
        self.badgeTone = status == .attested ? .attested : .reconstructed
        self.runicFontName = runicFontName
        self.actionTitle = actionTitle
        self.action = action
    }

    public init(
        runes: String,
        transliteration: String,
        scriptName: String,
        badgeText: String?,
        badgeTone: WurdaLabelTone = .reconstructed,
        runicFontName: String? = nil,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.runes = runes
        self.transliteration = transliteration
        self.scriptName = scriptName
        self.badgeText = badgeText
        self.badgeTone = badgeTone
        self.runicFontName = runicFontName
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
        if let badgeText {
            return "\(scriptName) rune panel, \(transliteration), \(badgeText)"
        }
        return "\(scriptName) rune panel, \(transliteration)"
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: WurdaSpace.s2) {
            Text(runes)
                .wurdaRunePanelFont(compact: true, fontName: runicFontName)
                .foregroundStyle(WurdaColor.runePanelFg)
                .wurdaSelectableText()
                .accessibilityLabel(Text(runesVoiceOverLabel))

            Text(transliteration)
                .font(WurdaTypography.lemmaForm)
                .foregroundStyle(WurdaColor.runePanelMeta)
                .wurdaSelectableText()
                .accessibilityLabel(Text(transliterationVoiceOverLabel))

            HStack(spacing: WurdaSpace.s2) {
                if let badgeText {
                    LabelPill(text: badgeText, tone: badgeTone)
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
                    .foregroundStyle(accent.runePanelLink)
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
