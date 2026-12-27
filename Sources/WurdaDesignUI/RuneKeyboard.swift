import SwiftUI
import WurdaDesign

public struct RuneKey: View {
    public let rune: String
    public let letter: String
    public let scriptName: String
    public let runicFontName: String?
    public let action: () -> Void

    public init(
        rune: String,
        letter: String,
        scriptName: String = "Elder Futhark",
        runicFontName: String? = nil,
        action: @escaping () -> Void
    ) {
        self.rune = rune
        self.letter = letter
        self.scriptName = scriptName
        self.runicFontName = runicFontName
        self.action = action
    }

    public var voiceOverLabel: String {
        "\(scriptName) rune \(letter)"
    }

    public var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(rune)
                    .wurdaRunicFont(baseSize: WurdaFontMetrics.headingSize, relativeTo: .title3, fontName: runicFontName)
                    .foregroundStyle(WurdaColor.textPrimary)
                Text(letter)
                    .font(WurdaTypography.label)
                    .foregroundStyle(WurdaColor.textMuted)
            }
            .frame(maxWidth: .infinity, minHeight: WurdaLayout.minTouchTarget)
            .padding(.vertical, WurdaSpace.s1)
            .background(
                RoundedRectangle(cornerRadius: WurdaRadius.navPill, style: .continuous)
                    .fill(WurdaColor.bgSurface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: WurdaRadius.navPill, style: .continuous)
                    .stroke(WurdaColor.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(voiceOverLabel))
    }
}

public struct RuneKeyboardGrid: View {
    public let scriptName: String
    public let keys: [WurdaRuneKeyItem]
    public let columns: Int
    public let runicFontName: String?
    public let onKeyTap: (WurdaRuneKeyItem) -> Void

    public init(
        scriptName: String = "Elder Futhark",
        keys: [WurdaRuneKeyItem],
        columns: Int = 6,
        runicFontName: String? = nil,
        onKeyTap: @escaping (WurdaRuneKeyItem) -> Void
    ) {
        self.scriptName = scriptName
        self.keys = keys
        self.columns = columns
        self.runicFontName = runicFontName
        self.onKeyTap = onKeyTap
    }

    public var voiceOverLabel: String {
        "\(scriptName) rune keyboard"
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: WurdaSpace.s2) {
            Text(scriptName)
                .wurdaSectionHeadingStyle()
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: WurdaSpace.s1), count: columns),
                spacing: WurdaSpace.s1
            ) {
                ForEach(keys) { item in
                    RuneKey(rune: item.rune, letter: item.letter, scriptName: scriptName, runicFontName: runicFontName) {
                        onKeyTap(item)
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(voiceOverLabel))
    }
}

#Preview("Light default") {
    RuneKeyboardGrid(keys: WurdaSampleData.elderFutharkSampleKeys) { _ in }
        .padding()
        .background(WurdaColor.bgCard)
}

#Preview("Dark AX5") {
    RuneKeyboardGrid(keys: Array(WurdaSampleData.elderFutharkSampleKeys.prefix(6)), columns: 3) { _ in }
        .padding()
        .background(WurdaColor.bgCard)
        .environment(\.colorScheme, .dark)
        .environment(\.dynamicTypeSize, .accessibility5)
}
