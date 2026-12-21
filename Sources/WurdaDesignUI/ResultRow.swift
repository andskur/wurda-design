import SwiftUI
import WurdaDesign

public struct ResultRow: View {
    public let lemma: String
    public let gloss: String
    public let partOfSpeech: String
    public let status: WurdaAttestationStatus

    public init(
        lemma: String,
        gloss: String,
        partOfSpeech: String,
        status: WurdaAttestationStatus
    ) {
        self.lemma = lemma
        self.gloss = gloss
        self.partOfSpeech = partOfSpeech
        self.status = status
    }

    public var voiceOverLabel: String {
        "\(lemma), \(gloss), \(partOfSpeech), \(status.displayName)"
    }

    public var body: some View {
        HStack(alignment: .top, spacing: WurdaSpace.s3) {
            VStack(alignment: .leading, spacing: WurdaSpace.s1) {
                Text(WurdaTypography.lemmaDisplayString(lemma))
                    .font(WurdaTypography.lemmaList)
                    .foregroundStyle(WurdaColor.textPrimary)
                Text(gloss)
                    .font(WurdaTypography.body)
                    .foregroundStyle(WurdaColor.textPrimary)
                Text(partOfSpeech)
                    .font(WurdaTypography.small)
                    .foregroundStyle(WurdaColor.textMuted)
            }
            Spacer(minLength: WurdaSpace.s2)
            LabelPill(status)
        }
        .padding(.vertical, WurdaSpace.s3)
        .frame(maxWidth: .infinity, minHeight: WurdaLayout.minTouchTarget, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(voiceOverLabel))
    }
}

#Preview("Light default") {
    ResultRow(
        lemma: "*\(WurdaSampleData.wulfazLemma)",
        gloss: WurdaSampleData.wulfazGloss,
        partOfSpeech: WurdaSampleData.wulfazClass,
        status: .reconstructed
    )
    .padding()
    .background(WurdaColor.bgCard)
}

#Preview("Dark AX5") {
    ResultRow(
        lemma: WurdaSampleData.hornaLemma,
        gloss: "horn",
        partOfSpeech: WurdaSampleData.hornaInscription,
        status: .attested
    )
    .padding()
    .background(WurdaColor.bgCard)
    .environment(\.colorScheme, .dark)
    .environment(\.dynamicTypeSize, .accessibility5)
}
