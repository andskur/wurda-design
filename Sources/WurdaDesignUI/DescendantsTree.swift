import SwiftUI
import WurdaDesign

public struct DescendantsTree: View {
    public let nodes: [WurdaDescendantNode]
    public let maxDepth: Int?
    public let collapsible: Bool
    public let initiallyExpanded: Bool

    @Environment(\.wurdaAccent) private var accent
    @State private var collapsedIDs: Set<String>

    public init(
        nodes: [WurdaDescendantNode],
        maxDepth: Int? = nil,
        collapsible: Bool = true,
        initiallyExpanded: Bool = true
    ) {
        self.nodes = nodes
        self.maxDepth = maxDepth
        self.collapsible = collapsible
        self.initiallyExpanded = initiallyExpanded
        if initiallyExpanded {
            _collapsedIDs = State(initialValue: [])
        } else {
            _collapsedIDs = State(initialValue: Self.collectBranchIDs(in: nodes))
        }
    }

    public static let treeVoiceOverLabel = "Descendants tree"

    public static func containsRunic(_ text: String) -> Bool {
        text.unicodeScalars.contains { (0x16A0...0x16FF).contains($0.value) }
    }

    public static func containsGothic(_ text: String) -> Bool {
        text.unicodeScalars.contains { (0x10330...0x1034F).contains($0.value) }
    }

    public static func containsRTL(_ text: String) -> Bool {
        text.unicodeScalars.contains { scalar in
            let v = scalar.value
            return (0x0590...0x05FF).contains(v) // Hebrew
                || (0x0600...0x06FF).contains(v) // Arabic
                || (0x0700...0x074F).contains(v) // Syriac
                || (0x0750...0x077F).contains(v) // Arabic Supplement
                || (0x08A0...0x08FF).contains(v) // Arabic Extended-A
                || (0xFB1D...0xFB4F).contains(v) // Hebrew Presentation Forms
                || (0xFB50...0xFDFF).contains(v) // Arabic Presentation Forms-A
                || (0xFE70...0xFEFF).contains(v) // Arabic Presentation Forms-B
        }
    }

    /// Wraps text containing RTL script scalars in Unicode bidi isolate marks (FSI ... PDI)
    /// so it renders right-to-left without reordering surrounding Latin text.
    public static func isolateRTL(_ text: String) -> String {
        containsRTL(text) ? "\u{2068}\(text)\u{2069}" : text
    }

    public static func collectBranchIDs(in nodes: [WurdaDescendantNode]) -> Set<String> {
        var ids = Set<String>()
        for node in nodes where !node.children.isEmpty {
            ids.insert(node.id)
            ids.formUnion(collectBranchIDs(in: node.children))
        }
        return ids
    }

    public static func voiceOverLabel(
        for node: WurdaDescendantNode,
        level: Int = 1,
        isExpanded: Bool = true,
        isCollapsible: Bool = false
    ) -> String {
        var parts: [String] = [node.displayLanguage]
        for entry in node.terms {
            if let roman = entry.roman, !roman.isEmpty, roman != entry.term {
                parts.append("\(entry.term), spelled \(roman)")
            } else {
                parts.append(entry.term)
            }
        }
        if node.uncertain {
            parts.append("uncertain")
        }
        parts.append("level \(level)")
        if isCollapsible {
            parts.append(isExpanded ? "open" : "closed")
        }
        return parts.joined(separator: ", ")
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: WurdaSpace.s1) {
            ForEach(nodes) { node in
                nodeBranch(node, level: 1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(Self.treeVoiceOverLabel))
    }

    private func visibleChildren(for node: WurdaDescendantNode, at level: Int) -> [WurdaDescendantNode] {
        if let maxDepth, level >= maxDepth {
            return []
        }
        return node.children
    }

    private func nodeBranch(_ node: WurdaDescendantNode, level: Int) -> AnyView {
        let children = visibleChildren(for: node, at: level)
        let hasChildren = !children.isEmpty
        let isCollapsible = collapsible && hasChildren
        let isExpanded = !isCollapsible || !collapsedIDs.contains(node.id)

        return AnyView(
            VStack(alignment: .leading, spacing: 0) {
                rowView(
                    for: node,
                    level: level,
                    isCollapsible: isCollapsible,
                    isExpanded: isExpanded
                )

                if hasChildren && isExpanded {
                    VStack(alignment: .leading, spacing: WurdaSpace.s1) {
                        ForEach(children) { child in
                            nodeBranch(child, level: level + 1)
                        }
                    }
                    .padding(.leading, WurdaSpace.s4)
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .fill(WurdaColor.border)
                            .frame(width: 1)
                            .padding(.leading, 7)
                    }
                }
            }
        )
    }

    @ViewBuilder
    private func rowView(
        for node: WurdaDescendantNode,
        level: Int,
        isCollapsible: Bool,
        isExpanded: Bool
    ) -> some View {
        let label = Self.voiceOverLabel(
            for: node,
            level: level,
            isExpanded: isExpanded,
            isCollapsible: isCollapsible
        )
        if isCollapsible {
            Button {
                if collapsedIDs.contains(node.id) {
                    collapsedIDs.remove(node.id)
                } else {
                    collapsedIDs.insert(node.id)
                }
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: WurdaSpace.s2) {
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(accent.accent)
                        .frame(width: 14, alignment: .center)
                    nodeContent(for: node)
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, minHeight: WurdaLayout.minTouchTarget, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(label))
            .accessibilityAddTraits(.isButton)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: WurdaSpace.s2) {
                if collapsible {
                    Color.clear.frame(width: 14, height: 1)
                }
                nodeContent(for: node)
                Spacer(minLength: 0)
            }
            .padding(.vertical, WurdaSpace.s1)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(Text(label))
        }
    }

    @ViewBuilder
    private func nodeContent(for node: WurdaDescendantNode) -> some View {
        Text(attributedLine(for: node))
            .fixedSize(horizontal: false, vertical: true)
            .wurdaSelectableText()
            .environment(\.layoutDirection, .leftToRight)
    }

    private func attributedLine(for node: WurdaDescendantNode) -> AttributedString {
        var result = AttributedString(node.displayLanguage)
        result.font = WurdaTypography.small
        result.foregroundColor = WurdaColor.textMuted

        for (index, entry) in node.terms.enumerated() {
            var sep = AttributedString(index == 0 ? "  " : ", ")
            sep.font = WurdaTypography.small
            sep.foregroundColor = WurdaColor.textMuted
            result.append(sep)

            let displayTerm: String
            var termAttr: AttributedString
            if node.languageCode == "got" || Self.containsGothic(entry.term) {
                displayTerm = entry.term
                termAttr = AttributedString(displayTerm)
                termAttr.font = WurdaTypography.gothic()
            } else if Self.containsRunic(entry.term) {
                displayTerm = entry.term
                termAttr = AttributedString(displayTerm)
                termAttr.font = WurdaTypography.runeInline()
            } else if Self.containsRTL(entry.term) {
                displayTerm = Self.isolateRTL(entry.term)
                termAttr = AttributedString(displayTerm)
                termAttr.font = WurdaTypography.body
            } else {
                displayTerm = WurdaTypography.lemmaDisplayString(entry.term)
                termAttr = AttributedString(displayTerm)
                termAttr.font = WurdaTypography.lemmaForm
            }
            termAttr.foregroundColor = WurdaColor.textPrimary
            result.append(termAttr)

            if let roman = entry.roman, !roman.isEmpty, roman != entry.term {
                var romanAttr = AttributedString(" \(WurdaTypography.lemmaDisplayString(roman))")
                romanAttr.font = WurdaTypography.small
                romanAttr.foregroundColor = WurdaColor.textMuted
                result.append(romanAttr)
            }
        }

        if node.uncertain {
            var unc = AttributedString(" (uncertain)")
            unc.font = WurdaTypography.small
            unc.foregroundColor = WurdaColor.textMuted
            result.append(unc)
        }

        return result
    }
}

#Preview("Light full tree") {
    ScrollView {
        DescendantsTree(nodes: WurdaSampleData.hurnaDescendants)
            .padding()
            .background(WurdaColor.bgSurface)
    }
}

#Preview("Light 2-level preview") {
    DescendantsTree(nodes: WurdaSampleData.hurnaDescendants, maxDepth: 2, collapsible: false)
        .padding()
        .background(WurdaColor.bgSurface)
}

#Preview("Dark AX5") {
    ScrollView {
        DescendantsTree(nodes: WurdaSampleData.hurnaDescendants)
            .padding()
            .background(WurdaColor.bgSurface)
    }
    .environment(\.colorScheme, .dark)
    .environment(\.dynamicTypeSize, .accessibility5)
}
