import SnapshotTesting
import SwiftUI
import XCTest
import WurdaDesign
@testable import WurdaDesignUI

#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit) && !os(watchOS)
import UIKit
#endif

@MainActor
final class ComponentSnapshotTests: XCTestCase {
    private let recordMode = ProcessInfo.processInfo.environment["RECORD_SNAPSHOTS"] == "1"
    private let iosScreenshotsDir = ProcessInfo.processInfo.environment["IOS_SCREENSHOTS_DIR"]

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
            hosting.appearance = NSAppearance(named: variant.scheme == .dark ? .darkAqua : .aqua)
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
            #elseif canImport(UIKit) && !os(watchOS)
            if variant.size == .large, let outDir = iosScreenshotsDir {
                let mode = variant.scheme == .dark ? "dark" : "light"
                let renderer = ImageRenderer(content: view)
                renderer.scale = 2.0
                let traits = UITraitCollection(userInterfaceStyle: variant.scheme == .dark ? .dark : .light)
                var rendered: UIImage?
                traits.performAsCurrent {
                    rendered = renderer.uiImage
                }
                if let png = rendered?.pngData() {
                    let dirURL = URL(fileURLWithPath: outDir, isDirectory: true)
                    try? FileManager.default.createDirectory(at: dirURL, withIntermediateDirectories: true)
                    try? png.write(to: dirURL.appendingPathComponent("ios-\(componentName)-\(mode).png"))
                }
            }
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
            #if canImport(UIKit) && !os(watchOS)
            FormsTableGrid(rows: WurdaSampleData.wulfazForms)
            #else
            FormsTable(rows: WurdaSampleData.wulfazForms)
            #endif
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

    func testDescendantsTreeFullAndLimitedSnapshots() {
        assertMatrix("descendants-tree-hurna-full") {
            DescendantsTree(nodes: WurdaSampleData.hurnaDescendants)
        }
        assertMatrix("descendants-tree-hurna-2level") {
            DescendantsTree(nodes: WurdaSampleData.hurnaDescendants, maxDepth: 2, collapsible: false)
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
                #if canImport(UIKit) && !os(watchOS)
                FormsTableGrid(rows: Array(WurdaSampleData.wulfazForms.prefix(2)))
                #else
                FormsTable(rows: Array(WurdaSampleData.wulfazForms.prefix(2)))
                #endif
            }
        }
    }

    func testSearchFieldSnapshots() {
        assertMatrix("search-field") {
            #if canImport(UIKit) && !os(watchOS)
            SearchFieldStaticPreview(text: WurdaSampleData.wulfazLemma)
            #else
            SearchField(text: .constant(WurdaSampleData.wulfazLemma))
            #endif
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

    func testTabBarThemingSnapshots() {
        assertMatrix("tab-bar") {
            HStack(spacing: 0) {
                ForEach(WurdaTab.allCases) { tab in
                    VStack(spacing: WurdaSpace.s1) {
                        Image(systemName: tab.systemImage)
                            .foregroundStyle(tab == .search ? WurdaColor.accent : WurdaColor.textMuted)
                        Text(tab.rawValue)
                            .font(WurdaTypography.label)
                            .foregroundStyle(tab == .search ? WurdaColor.accent : WurdaColor.textMuted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .frame(maxWidth: .infinity, minHeight: WurdaLayout.minTouchTarget)
                }
            }
            .padding(.vertical, WurdaSpace.s2)
            .background(WurdaColor.bgSurface)
            .overlay(alignment: .top) { Divider().overlay(WurdaColor.border) }
        }
    }

    #if canImport(UIKit) && !os(watchOS)
    func testGalleryIOSScreenshots() throws {
        guard let outDir = iosScreenshotsDir else { return }
        WurdaNavigationAppearance.apply()
        let dirURL = URL(fileURLWithPath: outDir, isDirectory: true)
        try FileManager.default.createDirectory(at: dirURL, withIntermediateDirectories: true)

        for scheme in [ColorScheme.light, ColorScheme.dark] {
            let mode = scheme == .dark ? "dark" : "light"
            let gallery = VStack(alignment: .leading, spacing: WurdaSpace.s5) {
                HStack {
                    Text("Wurda Design")
                        .font(WurdaTypography.title)
                        .foregroundStyle(WurdaColor.textPrimary)
                    Spacer()
                }
                SearchFieldStaticPreview(text: WurdaSampleData.wulfazLemma)
                HeadwordHeader(
                    lemma: WurdaSampleData.wulfazLemma,
                    status: .reconstructed,
                    classLine: WurdaSampleData.wulfazClass
                )
                RunePanel(
                    runes: WurdaSampleData.wulfazRunes,
                    transliteration: WurdaSampleData.wulfazTransliteration,
                    scriptName: WurdaSampleData.wulfazScriptName,
                    status: .reconstructed,
                    actionTitle: "Open in Runes",
                    action: {}
                )
                SectionCard(title: "Attested example") {
                    ResultRow(
                        lemma: WurdaSampleData.hornaLemma,
                        gloss: "horn",
                        partOfSpeech: WurdaSampleData.hornaInscription,
                        status: .attested
                    )
                    RunePanel(
                        runes: WurdaSampleData.hornaRunes,
                        transliteration: WurdaSampleData.hornaTransliteration,
                        scriptName: WurdaSampleData.hornaScriptName,
                        status: .attested
                    )
                }
                SectionCard(title: "Forms") {
                    FormsTableGrid(rows: WurdaSampleData.wulfazForms)
                }
                SectionCard(title: "Descendants", isAside: true) {
                    DescendantsTree(nodes: WurdaSampleData.wulfazDescendants)
                }
                SectionCard(title: "Buttons") {
                    HStack(spacing: WurdaSpace.s3) {
                        Button("Search") {}.buttonStyle(WurdaPrimaryButtonStyle())
                        Button("Copy") {}.buttonStyle(WurdaSecondaryButtonStyle())
                        Button("Runes") {}.buttonStyle(WurdaPlainButtonStyle())
                    }
                }
                HStack {
                    ForEach(WurdaTab.allCases) { tab in
                        VStack(spacing: 4) {
                            Image(systemName: tab.systemImage)
                                .foregroundStyle(tab == .search ? WurdaColor.accent : WurdaColor.textMuted)
                            Text(tab.rawValue)
                                .font(WurdaTypography.label)
                                .foregroundStyle(tab == .search ? WurdaColor.accent : WurdaColor.textMuted)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, WurdaSpace.s3)
                .background(WurdaColor.bgSurface)
                .overlay(alignment: .top) { Divider().overlay(WurdaColor.border) }
            }
            .padding(WurdaSpace.s4)
            .frame(width: 393, alignment: .leading)
            .background(WurdaColor.bgPage)
            .tint(WurdaColor.accent)
            .environment(\.colorScheme, scheme)

            let renderer = ImageRenderer(content: gallery)
            renderer.scale = 2.0
            let traits = UITraitCollection(userInterfaceStyle: scheme == .dark ? .dark : .light)
            var rendered: UIImage?
            traits.performAsCurrent {
                rendered = renderer.uiImage
            }
            if let png = rendered?.pngData() {
                try png.write(to: dirURL.appendingPathComponent("ios-gallery-\(mode).png"))
            }
        }
    }
    #endif
}

#if canImport(UIKit) && !os(watchOS)
/// Pure SwiftUI mirror used solely by `ImageRenderer` because `UITextField` cannot be flattened offscreen.
private struct SearchFieldStaticPreview: View {
    let text: String

    var body: some View {
        HStack(spacing: WurdaSpace.s2) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(WurdaColor.textMuted)
            Text(text)
                .font(WurdaTypography.body)
                .foregroundStyle(WurdaColor.textPrimary)
            Spacer()
            Image(systemName: "xmark.circle.fill")
                .foregroundStyle(WurdaColor.textMuted)
                .frame(minWidth: WurdaLayout.minTouchTarget, minHeight: WurdaLayout.minTouchTarget)
        }
        .padding(.leading, WurdaSpace.s3)
        .frame(minHeight: WurdaLayout.minTouchTarget + 4)
        .background(
            RoundedRectangle(cornerRadius: WurdaRadius.control, style: .continuous)
                .fill(WurdaColor.bgCard)
        )
        .overlay(
            RoundedRectangle(cornerRadius: WurdaRadius.control, style: .continuous)
                .stroke(WurdaColor.textPrimary, lineWidth: 1.5)
        )
    }
}
#endif
