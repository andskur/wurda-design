import SwiftUI
import WurdaDesign

public struct FormsTableGrid: View {
    public let rows: [WurdaFormRow]
    public let singularHeader: String
    public let pluralHeader: String

    public init(
        rows: [WurdaFormRow],
        singularHeader: String = "Singular",
        pluralHeader: String = "Plural"
    ) {
        self.rows = rows
        self.singularHeader = singularHeader
        self.pluralHeader = pluralHeader
    }

    public func voiceOverLabel(for row: WurdaFormRow) -> String {
        "\(row.label), \(singularHeader) \(row.singular), \(pluralHeader) \(row.plural)"
    }

    public var body: some View {
        Grid(alignment: .leading, horizontalSpacing: WurdaSpace.s4, verticalSpacing: WurdaSpace.s2) {
            GridRow {
                Text("Case").wurdaSectionHeadingStyle()
                Text(singularHeader).wurdaSectionHeadingStyle()
                Text(pluralHeader).wurdaSectionHeadingStyle()
            }
            Divider().gridCellUnsizedAxes(.horizontal).overlay(WurdaColor.border)
            ForEach(rows) { row in
                GridRow {
                    Text(row.label)
                        .font(WurdaTypography.small)
                        .fontWeight(.medium)
                        .foregroundStyle(WurdaColor.textSecondary)
                    Text(WurdaTypography.lemmaDisplayString(row.singular))
                        .font(WurdaTypography.lemmaForm)
                        .foregroundStyle(WurdaColor.textPrimary)
                        .textSelection(.enabled)
                    Text(WurdaTypography.lemmaDisplayString(row.plural))
                        .font(WurdaTypography.lemmaForm)
                        .foregroundStyle(WurdaColor.textPrimary)
                        .textSelection(.enabled)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel(Text(voiceOverLabel(for: row)))
                if row.id != rows.last?.id {
                    Divider().gridCellUnsizedAxes(.horizontal).overlay(WurdaColor.border)
                }
            }
        }
        .padding(.vertical, WurdaSpace.s1)
    }
}

public struct FormsTable: View {
    public let rows: [WurdaFormRow]
    public let singularHeader: String
    public let pluralHeader: String

    public init(
        rows: [WurdaFormRow],
        singularHeader: String = "Singular",
        pluralHeader: String = "Plural"
    ) {
        self.rows = rows
        self.singularHeader = singularHeader
        self.pluralHeader = pluralHeader
    }

    public static let tableVoiceOverLabel = "Inflected forms table"

    public var body: some View {
        ScrollView(.horizontal, showsIndicators: true) {
            FormsTableGrid(rows: rows, singularHeader: singularHeader, pluralHeader: pluralHeader)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(Self.tableVoiceOverLabel))
    }
}

#Preview("Light default") {
    FormsTable(rows: WurdaSampleData.wulfazForms).padding().background(WurdaColor.bgCard)
}

#Preview("Dark AX5") {
    FormsTable(rows: WurdaSampleData.wulfazForms)
        .padding()
        .background(WurdaColor.bgCard)
        .environment(\.colorScheme, .dark)
        .environment(\.dynamicTypeSize, .accessibility5)
}
