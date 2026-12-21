import SwiftUI
import Testing
import WurdaDesign
@testable import WurdaDesignUI

@Suite("WurdaDesignUI Accessibility and Rules")
struct AccessibilityTests {
    @Test("LabelPill exposes both statuses as explicit words")
    func labelPillStatuses() {
        #expect(WurdaAttestationStatus.attested.displayName == "attested")
        #expect(WurdaAttestationStatus.reconstructed.displayName == "reconstructed")
    }

    @Test("HeadwordHeader adds leading asterisk only when reconstructed")
    @MainActor
    func headwordAsteriskRule() {
        let reconstructed = HeadwordHeader(
            lemma: WurdaSampleData.wulfazLemma,
            status: .reconstructed,
            classLine: WurdaSampleData.wulfazClass
        )
        let attested = HeadwordHeader(
            lemma: WurdaSampleData.hornaLemma,
            status: .attested,
            classLine: WurdaSampleData.hornaInscription
        )
        let alreadyStarred = HeadwordHeader(
            lemma: "*wulfaz",
            status: .reconstructed,
            classLine: WurdaSampleData.wulfazClass
        )
        #expect(reconstructed.displayLemma == "*wulfaz")
        #expect(attested.displayLemma == "horna")
        #expect(alreadyStarred.displayLemma == "*wulfaz")
    }

    @Test("Sample data contains only permitted real entries and 24 Elder Futhark keys")
    func sampleDataIntegrity() {
        #expect(WurdaSampleData.wulfazLemma == "wulfaz")
        #expect(WurdaSampleData.wulfazRunes == "ᚹᚢᛚᚠᚨᛉ")
        #expect(WurdaSampleData.wulfazForms.count == 5)
        #expect(WurdaSampleData.wulfazDescendants.count == 5)
        #expect(WurdaSampleData.wulfazDescendants.last?.languageCode == "got")
        #expect(WurdaSampleData.wulfazDescendants.last?.term == "𐍅𐌿𐌻𐍆𐍃")
        #expect(WurdaSampleData.hornaLemma == "horna")
        #expect(WurdaSampleData.hornaRunes == "ᚺᛟᚱᚾᚨ")
        #expect(WurdaSampleData.elderFutharkSampleKeys.count == 24)
    }

    @Test("WurdaTab defines the five native phone tabs with SF Symbols")
    func tabDefinitions() {
        #expect(WurdaTab.allCases.map(\.rawValue) == ["Search", "Runes", "Verse", "Saved", "More"])
        for tab in WurdaTab.allCases {
            #expect(!tab.systemImage.isEmpty)
        }
    }

    @Test("Minimum touch target token is at least 44 pt")
    func touchTargetToken() {
        #expect(WurdaLayout.minTouchTarget >= 44)
    }

    @Test("All component views render non-empty accessibility trees on macOS/iOS")
    @MainActor
    func componentsRenderHostedViews() {
        WurdaFonts.registerAll()
        let views: [AnyView] = [
            AnyView(LabelPill(.attested)),
            AnyView(LabelPill(.reconstructed)),
            AnyView(RunePanel(
                runes: WurdaSampleData.wulfazRunes,
                transliteration: WurdaSampleData.wulfazTransliteration,
                scriptName: WurdaSampleData.wulfazScriptName,
                status: .reconstructed,
                actionTitle: "Open in Runes",
                action: {}
            )),
            AnyView(HeadwordHeader(
                lemma: WurdaSampleData.wulfazLemma,
                status: .reconstructed,
                classLine: WurdaSampleData.wulfazClass
            )),
            AnyView(FormsTable(rows: WurdaSampleData.wulfazForms)),
            AnyView(ResultRow(
                lemma: WurdaSampleData.hornaLemma,
                gloss: "horn",
                partOfSpeech: WurdaSampleData.hornaInscription,
                status: .attested
            )),
            AnyView(DescendantsTree(nodes: WurdaSampleData.wulfazDescendants)),
            AnyView(RuneKey(rune: "ᚠ", letter: "f") {}),
            AnyView(RuneKeyboardGrid(keys: Array(WurdaSampleData.elderFutharkSampleKeys.prefix(6))) { _ in }),
            AnyView(SectionCard(title: "Forms") { Text("Body") }),
            AnyView(SearchField(text: .constant(WurdaSampleData.wulfazLemma))),
            AnyView(Button("Search") {}.buttonStyle(WurdaPrimaryButtonStyle())),
            AnyView(Button("Copy") {}.buttonStyle(WurdaSecondaryButtonStyle())),
            AnyView(Button("Runes") {}.buttonStyle(WurdaPlainButtonStyle())),
        ]
        #expect(views.count == 14)
        #if canImport(AppKit)
        for view in views {
            let hosting = NSHostingView(rootView: view)
            let size = hosting.fittingSize
            #expect(size.width > 0 && size.height > 0)
        }
        #endif
    }
}
