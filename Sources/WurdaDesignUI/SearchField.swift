import SwiftUI
import WurdaDesign

public struct SearchField: View {
    @Binding public var text: String
    public let prompt: String
    public let onSubmit: (() -> Void)?

    public init(text: Binding<String>, prompt: String = "Search lemma or meaning", onSubmit: (() -> Void)? = nil) {
        self._text = text
        self.prompt = prompt
        self.onSubmit = onSubmit
    }

    public var voiceOverLabel: String {
        prompt
    }

    public static let clearButtonVoiceOverLabel = "Clear search"

    public var body: some View {
        HStack(spacing: WurdaSpace.s2) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(WurdaColor.textMuted)
                .accessibilityHidden(true)

            TextField(prompt, text: $text)
                .font(WurdaTypography.body)
                .foregroundStyle(WurdaColor.textPrimary)
                .textFieldStyle(.plain)
                .onSubmit { onSubmit?() }
                .accessibilityLabel(Text(voiceOverLabel))

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(WurdaColor.textMuted)
                        .frame(minWidth: WurdaLayout.minTouchTarget, minHeight: WurdaLayout.minTouchTarget)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(Self.clearButtonVoiceOverLabel))
            }
        }
        .padding(.leading, WurdaSpace.s3)
        .padding(.trailing, text.isEmpty ? WurdaSpace.s3 : 0)
        .frame(minHeight: WurdaLayout.minTouchTarget + 4)
        .background(
            RoundedRectangle(cornerRadius: WurdaRadius.control, style: .continuous)
                .fill(WurdaColor.bgCard)
        )
        .overlay(
            RoundedRectangle(cornerRadius: WurdaRadius.control, style: .continuous)
                .stroke(WurdaColor.textPrimary, lineWidth: 1.5)
        )
    }
}

#Preview("Light default") {
    SearchField(text: .constant(WurdaSampleData.wulfazLemma)).padding().background(WurdaColor.bgPage)
}

#Preview("Dark AX5") {
    SearchField(text: .constant(""))
        .padding()
        .background(WurdaColor.bgPage)
        .environment(\.colorScheme, .dark)
        .environment(\.dynamicTypeSize, .accessibility5)
}
