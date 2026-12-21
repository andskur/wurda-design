import SwiftUI
import WurdaDesign

public struct LabelPill: View {
    public let status: WurdaAttestationStatus

    public init(_ status: WurdaAttestationStatus) {
        self.status = status
    }

    private var background: Color {
        status == .attested ? WurdaColor.labelAttestedBg : WurdaColor.labelReconstructedBg
    }

    private var foreground: Color {
        status == .attested ? WurdaColor.labelAttestedFg : WurdaColor.labelReconstructedFg
    }

    public var voiceOverLabel: String {
        "Status: \(status.displayName)"
    }

    public var body: some View {
        Text(status.displayName)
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
