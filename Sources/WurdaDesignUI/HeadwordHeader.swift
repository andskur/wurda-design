import SwiftUI
import WurdaDesign

public struct HeadwordHeader: View {
    public let lemma: String
    public let status: WurdaAttestationStatus
    public let classLine: String

    public init(lemma: String, status: WurdaAttestationStatus, classLine: String) {
        self.lemma = lemma
        self.status = status
        self.classLine = classLine
    }

    public var displayLemma: String {
        let stripped = lemma.hasPrefix("*") ? String(lemma.dropFirst()) : lemma
        return status == .reconstructed ? "*\(stripped)" : stripped
    }

    public var voiceOverLabel: String {
        "\(displayLemma), \(status.displayName)"
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: WurdaSpace.s2) {
            Text(WurdaTypography.lemmaDisplayString(displayLemma))
                .font(WurdaTypography.headwordCompact)
                .foregroundStyle(WurdaColor.textPrimary)
                .textSelection(.enabled)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel(Text(voiceOverLabel))

            LabelPill(status)

            Text(classLine)
                .font(WurdaTypography.body)
                .foregroundStyle(WurdaColor.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview("Light default") {
    HeadwordHeader(
        lemma: WurdaSampleData.wulfazLemma,
        status: .reconstructed,
        classLine: WurdaSampleData.wulfazClass
    )
    .padding()
    .background(WurdaColor.bgPage)
}

#Preview("Dark AX5") {
    HeadwordHeader(
        lemma: WurdaSampleData.hornaLemma,
        status: .attested,
        classLine: WurdaSampleData.hornaInscription
    )
    .padding()
    .background(WurdaColor.bgPage)
    .environment(\.colorScheme, .dark)
    .environment(\.dynamicTypeSize, .accessibility5)
}
