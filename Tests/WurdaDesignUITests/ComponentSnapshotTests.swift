import SnapshotTesting
import SwiftUI
import XCTest
import WurdaDesign
@testable import WurdaDesignUI

#if canImport(AppKit)
import AppKit
#endif

@MainActor
final class ComponentSnapshotTests: XCTestCase {
    private let recordMode = ProcessInfo.processInfo.environment["RECORD_SNAPSHOTS"] == "1"

    private let matrix: [(name: String, scheme: ColorScheme, size: DynamicTypeSize)] = [
        ("light-default", .light, .large),
        ("dark-default", .dark, .large),
        ("light-ax5", .light, .accessibility5),
        ("dark-ax5", .dark, .accessibility5),
    ]

    override func setUp() {
        super.setUp()
        WurdaFonts.registerAll()
    }

    private func assertMatrix<V: View>(
        _ componentName: String,
        width: CGFloat = 390,
        file: StaticString = #filePath,
        testName: String = #function,
        @ViewBuilder makeView: () -> V
    ) {
        for variant in matrix {
            let view = makeView()
                .padding(WurdaSpace.s4)
                .frame(width: width, alignment: .leading)
                .background(WurdaColor.bgPage)
                .environment(\.colorScheme, variant.scheme)
                .environment(\.dynamicTypeSize, variant.size)

            #if canImport(AppKit)
            let hosting = NSHostingView(rootView: view)
            let appearance = NSAppearance(named: variant.scheme == .dark ? .darkAqua : .aqua)
            hosting.appearance = appearance
            let fitting = hosting.fittingSize
            hosting.frame = NSRect(origin: .zero, size: CGSize(width: width, height: max(fitting.height, 44)))
            hosting.layoutSubtreeIfNeeded()

            assertSnapshot(
                of: hosting,
                as: .image,
                named: "\(componentName)-\(variant.name)",
                record: recordMode ? .all : .never,
                file: file,
                testName: testName
            )
            #endif
        }
    }

    func testLabelPillSnapshots() {
        assertMatrix("label-pill") {
            HStack(spacing: WurdaSpace.s2) {
                LabelPill(.attested)
                LabelPill(.reconstructed)
            }
        }
    }

    func testRunePanelSnapshots() {
        assertMatrix("rune-panel") {
            VStack(spacing: WurdaSpace.s3) {
                RunePanel(
                    runes: WurdaSampleData.wulfazRunes,
                    transliteration: WurdaSampleData.wulfazTransliteration,
                    scriptName: WurdaSampleData.wulfazScriptName,
                    status: .reconstructed,
                    actionTitle: "Open in Runes",
                    action: {}
                )
                RunePanel(
                    runes: WurdaSampleData.hornaRunes,
                    transliteration: WurdaSampleData.hornaTransliteration,
                    scriptName: WurdaSampleData.hornaScriptName,
                    status: .attested
                )
            }
        }
    }

    func testHeadwordHeaderSnapshots() {
        assertMatrix("headword-header") {
            HeadwordHeader(
                lemma: WurdaSampleData.wulfazLemma,
                status: .reconstructed,
                classLine: WurdaSampleData.wulfazClass
            )
        }
    }

    func testFormsTableSnapshots() {
        assertMatrix("forms-table") {
            FormsTable(rows: WurdaSampleData.wulfazForms)
        }
    }

    func testResultRowSnapshots() {
        assertMatrix("result-row") {
            ResultRow(
                lemma: "*\(WurdaSampleData.wulfazLemma)",
                gloss: WurdaSampleData.wulfazGloss,
                partOfSpeech: WurdaSampleData.wulfazClass,
                status: .reconstructed
            )
        }
    }

    func testDescendantsTreeSnapshots() {
        assertMatrix("descendants-tree") {
            DescendantsTree(nodes: WurdaSampleData.wulfazDescendants)
        }
    }

    func testRuneKeyboardSnapshots() {
        assertMatrix("rune-keyboard") {
            RuneKeyboardGrid(keys: Array(WurdaSampleData.elderFutharkSampleKeys.prefix(12)), columns: 6) { _ in }
        }
    }

    func testSectionCardSnapshots() {
        assertMatrix("section-card") {
            SectionCard(title: "Forms") {
                FormsTable(rows: Array(WurdaSampleData.wulfazForms.prefix(2)))
            }
        }
    }

    func testSearchFieldSnapshots() {
        assertMatrix("search-field") {
            SearchField(text: .constant(WurdaSampleData.wulfazLemma))
        }
    }

    func testButtonStylesSnapshots() {
        assertMatrix("buttons") {
            VStack(alignment: .leading, spacing: WurdaSpace.s2) {
                Button("Search") {}.buttonStyle(WurdaPrimaryButtonStyle())
                Button("Copy table") {}.buttonStyle(WurdaSecondaryButtonStyle())
                Button("Open in Runes") {}.buttonStyle(WurdaPlainButtonStyle())
            }
        }
    }
}
