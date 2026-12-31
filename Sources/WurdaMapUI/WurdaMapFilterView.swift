#if os(iOS) || os(macOS)
import SwiftUI
import WurdaDesign

/// Shared multi-facet filter sheet (iPhone) or panel (iPad/Mac) matching the website's filter rules.
///
/// - Automatically hides any group with only one possible choice in the app.
/// - Omits "With photo" under More by default because it remains in the top chip row.
/// - Sorts Object and Material choices with "Other" last, then by count descending, then label ascending.
/// - Allows expanding a region's subregions without selecting the parent region.
/// - Uses `WurdaLayout.minTouchTarget` (44 pt) and `WurdaTypography` for Dynamic Type.
public struct WurdaMapFilterView: View {
    @Binding public var filters: InscriptionsFilterState
    public let prepared: [PreparedMapInscription]
    public let counts: InscriptionsFacetCounts
    public let resultCount: Int
    public let hidePhotoInMore: Bool
    public let showApplyButton: Bool
    public let onApply: (() -> Void)?

    @Environment(\.wurdaAccent) private var wurdaAccent
    @Environment(\.dismiss) private var dismiss
    @State private var expandedRegions: Set<String> = []

    public init(
        filters: Binding<InscriptionsFilterState>,
        prepared: [PreparedMapInscription],
        counts: InscriptionsFacetCounts,
        resultCount: Int,
        hidePhotoInMore: Bool = true,
        showApplyButton: Bool = true,
        onApply: (() -> Void)? = nil
    ) {
        self._filters = filters
        self.prepared = prepared
        self.counts = counts
        self.resultCount = resultCount
        self.hidePhotoInMore = hidePhotoInMore
        self.showApplyButton = showApplyButton
        self.onApply = onApply
    }

    private var visibleGroups: [MapFacetGroup] {
        InscriptionsFilterEngine.visibleFacetGroups(in: prepared, hidePhotoInMore: hidePhotoInMore)
    }

    private var hasAnySelectedFacet: Bool {
        let relevantMore = hidePhotoInMore ? filters.more.filter { $0 != "photo" } : filters.more
        return !filters.regions.isEmpty
            || !filters.objects.isEmpty
            || !filters.materials.isEmpty
            || !filters.runes.isEmpty
            || !relevantMore.isEmpty
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Filters")
                    .font(WurdaTypography.heading)
                    .foregroundStyle(WurdaColor.textPrimary)
                Spacer()
                Button(WurdaMapCopy.clearAll) {
                    filters.clearFacets(keepingPhoto: hidePhotoInMore)
                }
                .font(WurdaTypography.body)
                .foregroundStyle(hasAnySelectedFacet ? wurdaAccent.accent : WurdaColor.textMuted)
                .disabled(!hasAnySelectedFacet)
                .frame(minHeight: WurdaLayout.minTouchTarget)
                .buttonStyle(.plain)
            }
            .padding(.horizontal, WurdaSpace.s4)
            .padding(.top, WurdaSpace.s2)
            .padding(.bottom, WurdaSpace.s1)

            Divider()
                .background(WurdaColor.border)

            ScrollView {
                VStack(alignment: .leading, spacing: WurdaSpace.s5) {
                    ForEach(visibleGroups, id: \.self) { group in
                        sectionView(for: group)
                    }
                }
                .padding(.horizontal, WurdaSpace.s4)
                .padding(.vertical, WurdaSpace.s3)
            }

            if showApplyButton {
                Divider()
                    .background(WurdaColor.border)
                Button {
                    if let onApply {
                        onApply()
                    } else {
                        dismiss()
                    }
                } label: {
                    Text(WurdaMapCopy.showFindsButton(resultCount))
                        .font(WurdaTypography.body)
                        .foregroundStyle(wurdaAccent.onAccent)
                        .frame(maxWidth: .infinity, minHeight: max(48, WurdaLayout.minTouchTarget))
                        .background(wurdaAccent.accent)
                        .clipShape(RoundedRectangle(cornerRadius: WurdaRadius.card, style: .continuous))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, WurdaSpace.s4)
                .padding(.top, WurdaSpace.s3)
                .padding(.bottom, WurdaSpace.s4)
            }
        }
        .background(WurdaColor.bgPage)
    }

    @ViewBuilder
    private func sectionView(for group: MapFacetGroup) -> some View {
        let baseChoices = InscriptionsFilterEngine.availableChoices(
            in: prepared,
            group: group,
            hidePhotoInMore: hidePhotoInMore
        )
        let choices = InscriptionsFilterEngine.sortedChoices(
            for: group,
            choices: baseChoices,
            counts: counts
        )
        let selected = Set(filters.selectedValues(for: group))

        VStack(alignment: .leading, spacing: WurdaSpace.s2) {
            Text(group.title)
                .font(WurdaTypography.sectionHeading)
                .foregroundStyle(WurdaColor.textPrimary)
                .accessibilityAddTraits(.isHeader)

            if group == .region {
                regionChoicesView(choices: choices, selected: selected)
            } else {
                WrappingChipFlow(horizontalSpacing: WurdaSpace.s2, verticalSpacing: WurdaSpace.s2) {
                    ForEach(choices) { choice in
                        let count = countFor(group: group, id: choice.id)
                        let isSelected = selected.contains(choice.id)
                        FilterPillButton(
                            label: choice.label,
                            count: count,
                            isSelected: isSelected,
                            isIndented: choice.indent,
                            accent: wurdaAccent
                        ) {
                            filters.toggle(group, value: choice.id)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func regionChoicesView(choices: [MapFacetChoice], selected: Set<String>) -> some View {
        VStack(alignment: .leading, spacing: WurdaSpace.s2) {
            ForEach(choices) { choice in
                let count = counts.region[choice.id] ?? 0
                let isDirectSelected = selected.contains(choice.id)
                let subs = (counts.subregionsByMain[choice.id] ?? []).filter {
                    $0.count > 0 || selected.contains($0.key)
                }
                let hasChildSelected = subs.contains { selected.contains($0.key) }
                let isExpanded = expandedRegions.contains(choice.id) || isDirectSelected || hasChildSelected

                VStack(alignment: .leading, spacing: WurdaSpace.s2) {
                    HStack(spacing: WurdaSpace.s1) {
                        FilterPillButton(
                            label: choice.label,
                            count: count,
                            isSelected: isDirectSelected || hasChildSelected,
                            isIndented: false,
                            accent: wurdaAccent
                        ) {
                            filters.toggle(.region, value: choice.id)
                        }

                        if !subs.isEmpty {
                            Button {
                                if expandedRegions.contains(choice.id) {
                                    expandedRegions.remove(choice.id)
                                } else {
                                    expandedRegions.insert(choice.id)
                                }
                            } label: {
                                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                    .font(WurdaTypography.small)
                                    .foregroundStyle(WurdaColor.textSecondary)
                                    .frame(width: WurdaLayout.minTouchTarget, height: WurdaLayout.minTouchTarget)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Parts of \(choice.label)")
                            .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
                        }
                        Spacer(minLength: 0)
                    }

                    if isExpanded && !subs.isEmpty {
                        WrappingChipFlow(horizontalSpacing: WurdaSpace.s2, verticalSpacing: WurdaSpace.s2) {
                            ForEach(subs) { sub in
                                FilterPillButton(
                                    label: sub.label,
                                    count: sub.count,
                                    isSelected: selected.contains(sub.key),
                                    isIndented: false,
                                    accent: wurdaAccent
                                ) {
                                    filters.toggle(.region, value: sub.key)
                                }
                            }
                        }
                        .padding(.leading, WurdaSpace.s3)
                        .overlay(alignment: .leading) {
                            Rectangle()
                                .fill(WurdaColor.border)
                                .frame(width: 2)
                                .padding(.vertical, 2)
                        }
                    }
                }
            }
        }
    }

    private func countFor(group: MapFacetGroup, id: String) -> Int {
        switch group {
        case .region: return counts.region[id] ?? 0
        case .object: return counts.object[id] ?? 0
        case .material: return counts.material[id] ?? 0
        case .runes: return counts.runes[id] ?? 0
        case .more: return counts.more[id] ?? 0
        }
    }
}

private struct FilterPillButton: View {
    let label: String
    let count: Int
    let isSelected: Bool
    let isIndented: Bool
    let accent: WurdaAccent
    let action: () -> Void

    private var isDisabled: Bool {
        count == 0 && !isSelected
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: WurdaSpace.s1) {
                Text(label)
                    .font(WurdaTypography.small)
                    .foregroundStyle(isSelected ? accent.onAccent : WurdaColor.textPrimary)
                Text(WurdaMapCopy.number(count))
                    .font(WurdaTypography.label)
                    .foregroundStyle(isSelected ? accent.onAccent.opacity(0.8) : WurdaColor.textMuted)
            }
            .padding(.horizontal, WurdaSpace.s3)
            .padding(.vertical, WurdaSpace.s2)
            .frame(minHeight: WurdaLayout.minTouchTarget)
            .background(isSelected ? accent.accent : WurdaColor.bgCard)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(isSelected ? accent.accent : WurdaColor.border, lineWidth: 1)
            )
            .opacity(isDisabled ? 0.38 : 1.0)
            .padding(.leading, isIndented ? WurdaSpace.s2 : 0)
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .accessibilityLabel("\(label), \(WurdaMapCopy.number(count))")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

/// Wrapping flow layout for filter pills that scales with Dynamic Type.
private struct WrappingChipFlow: Layout {
    let horizontalSpacing: CGFloat
    let verticalSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(ProposedViewSize(width: maxWidth, height: nil))
            if x > 0 && x + size.width > maxWidth {
                x = 0
                y += rowHeight + verticalSpacing
                rowHeight = 0
            }
            x += size.width + horizontalSpacing
            totalWidth = max(totalWidth, x - horizontalSpacing)
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth.isFinite ? maxWidth : totalWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            if x > bounds.minX && x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + verticalSpacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + horizontalSpacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
#endif
