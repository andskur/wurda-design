import SwiftUI
import WurdaDesign

public struct DescendantsTree: View {
    public let nodes: [WurdaDescendantNode]

    public init(nodes: [WurdaDescendantNode]) {
        self.nodes = nodes
    }

    private func containsRunic(_ text: String) -> Bool {
        text.unicodeScalars.contains { (0x16A0...0x16FF).contains($0.value) }
    }

    private func containsGothic(_ text: String) -> Bool {
        text.unicodeScalars.contains { (0x10330...0x1034F).contains($0.value) }
    }

    @ViewBuilder
    private func termText(for node: WurdaDescendantNode) -> some View {
        if node.languageCode == "got" || containsGothic(node.term) {
            Text(node.term).wurdaGothicFont()
        } else if containsRunic(node.term) {
            Text(node.term).wurdaRunicFont()
        } else {
            Text(WurdaTypography.lemmaDisplayString(node.term)).font(WurdaTypography.lemmaForm)
        }
    }

    public static let treeVoiceOverLabel = "Descendants tree"

    public static func voiceOverLabel(for node: WurdaDescendantNode) -> String {
        "\(node.languageCode), \(node.term)"
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: WurdaSpace.s2) {
            ForEach(nodes) { node in
                HStack(alignment: .firstTextBaseline, spacing: WurdaSpace.s2) {
                    Text(node.languageCode)
                        .font(WurdaTypography.small)
                        .foregroundStyle(WurdaColor.textMuted)
                    termText(for: node)
                        .foregroundStyle(WurdaColor.textPrimary)
                        .textSelection(.enabled)
                }
                .padding(.leading, CGFloat(node.level) * WurdaSpace.s4)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(Text(Self.voiceOverLabel(for: node)))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(Self.treeVoiceOverLabel))
    }
}

#Preview("Light default") {
    DescendantsTree(nodes: WurdaSampleData.wulfazDescendants).padding().background(WurdaColor.bgSurface)
}

#Preview("Dark AX5") {
    DescendantsTree(nodes: WurdaSampleData.wulfazDescendants)
        .padding()
        .background(WurdaColor.bgSurface)
        .environment(\.colorScheme, .dark)
        .environment(\.dynamicTypeSize, .accessibility5)
}
