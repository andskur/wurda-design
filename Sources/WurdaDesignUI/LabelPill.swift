import SwiftUI
import WurdaDesign

public struct LabelPill: View {
    public let text: String
    public let tone: WurdaLabelTone

    public init(_ status: WurdaAttestationStatus) {
        self.text = status.displayName
        self.tone = status == .attested ? .attested : .reconstructed
    }

    public init(nameStatus: WurdaNameStatus) {
        self.text = nameStatus.displayName
        self.tone = nameStatus.labelTone
    }

    public init(text: String, tone: WurdaLabelTone) {
        self.text = text
        self.tone = tone
    }

    private var background: Color {
        switch tone {
        case .attested: return WurdaColor.labelAttestedBg
        case .reconstructed: return WurdaColor.labelReconstructedBg
        case .neutral: return WurdaColor.bgHover
        }
    }

    private var foreground: Color {
        switch tone {
        case .attested: return WurdaColor.labelAttestedFg
        case .reconstructed: return WurdaColor.labelReconstructedFg
        case .neutral: return WurdaColor.textSecondary
        }
    }

    public var voiceOverLabel: String {
        "Status: \(text)"
    }

    public var body: some View {
        Text(text)
            .font(WurdaTypography.label)
            .foregroundStyle(foreground)
            .padding(.horizontal, WurdaSpace.s2 + 2)
            .padding(.vertical, WurdaSpace.s1)
            .background(Capsule().fill(background))
            .accessibilityLabel(Text(voiceOverLabel))
    }
}

#Preview("Light default") {
    HStack { LabelPill(.attested); LabelPill(.reconstructed) }.padding().background(WurdaColor.bgPage)
}

#Preview("Dark AX5") {
    HStack { LabelPill(.attested); LabelPill(.reconstructed) }
        .padding()
        .background(WurdaColor.bgPage)
        .environment(\.colorScheme, .dark)
        .environment(\.dynamicTypeSize, .accessibility5)
}
