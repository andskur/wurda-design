import SwiftUI
import WurdaDesign

public struct SectionCard<Content: View>: View {
    public let title: String?
    public let isAside: Bool
    private let content: Content

    public init(title: String? = nil, isAside: Bool = false, @ViewBuilder content: () -> Content) {
        self.title = title
        self.isAside = isAside
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: WurdaSpace.s3) {
            if let title {
                Text(title)
                    .wurdaSectionHeadingStyle()
                    .accessibilityAddTraits(.isHeader)
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(WurdaSpace.s5)
        .background(
            RoundedRectangle(cornerRadius: WurdaRadius.card, style: .continuous)
                .fill(isAside ? WurdaColor.bgSurface : WurdaColor.bgCard)
        )
        .overlay(
            RoundedRectangle(cornerRadius: WurdaRadius.card, style: .continuous)
                .stroke(WurdaColor.border, lineWidth: 1)
        )
    }
}

#Preview("Light default") {
    SectionCard(title: "Forms") {
        FormsTable(rows: Array(WurdaSampleData.wulfazForms.prefix(2)))
    }
    .padding()
    .background(WurdaColor.bgPage)
}

#Preview("Dark AX5") {
    SectionCard(title: "Descendants", isAside: true) {
        DescendantsTree(nodes: Array(WurdaSampleData.wulfazDescendants.prefix(3)))
    }
    .padding()
    .background(WurdaColor.bgPage)
    .environment(\.colorScheme, .dark)
    .environment(\.dynamicTypeSize, .accessibility5)
}
