import SwiftUI
import Testing
import WurdaDesign
@testable import WurdaDesignUI

#if canImport(AppKit)
import AppKit
#endif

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
        #expect(WurdaSampleData.wulfazDescendants.count == 3)
        #expect(WurdaSampleData.wulfazDescendants.last?.languageCode == "got")
        #expect(WurdaSampleData.wulfazDescendants.last?.terms.first?.term == "𐍅𐌿𐌻𐍆𐍃")
        #expect(WurdaSampleData.wulfazDescendants.last?.terms.first?.roman == "wulfs")
        #expect(WurdaSampleData.hurnaDescendants.count == 3)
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

    @Test("Every component defines clear VoiceOver labels including status, transliteration, and script name")
    @MainActor
    func componentsExposeVoiceOverLabels() {
        #expect(LabelPill(.attested).voiceOverLabel == "Status: attested")
        #expect(LabelPill(.reconstructed).voiceOverLabel == "Status: reconstructed")

        let panel = RunePanel(
            runes: WurdaSampleData.wulfazRunes,
            transliteration: WurdaSampleData.wulfazTransliteration,
            scriptName: WurdaSampleData.wulfazScriptName,
            status: .reconstructed,
            actionTitle: "Open in Runes",
            action: {}
        )
        #expect(panel.runesVoiceOverLabel == "Elder Futhark runes: wulfaz")
        #expect(panel.transliterationVoiceOverLabel == "Transliteration: wulfaz")
        #expect(panel.voiceOverLabel.contains("Elder Futhark"))
        #expect(panel.voiceOverLabel.contains("wulfaz"))
        #expect(panel.voiceOverLabel.contains("reconstructed"))

        let header = HeadwordHeader(
            lemma: WurdaSampleData.wulfazLemma,
            status: .reconstructed,
            classLine: WurdaSampleData.wulfazClass
        )
        #expect(header.voiceOverLabel == "*wulfaz, reconstructed")

        let attestedHeader = HeadwordHeader(
            lemma: WurdaSampleData.hornaLemma,
            status: .attested,
            classLine: WurdaSampleData.hornaInscription
        )
        #expect(attestedHeader.voiceOverLabel == "horna, attested")

        let tableGrid = FormsTableGrid(rows: WurdaSampleData.wulfazForms)
        #expect(FormsTable.tableVoiceOverLabel == "Inflected forms table")
        #expect(tableGrid.voiceOverLabel(for: WurdaSampleData.wulfazForms[0]) == "Nominative, Singular wulfaz, Plural wulfōz, wulfōs")

        let row = ResultRow(
            lemma: WurdaSampleData.hornaLemma,
            gloss: "horn",
            partOfSpeech: WurdaSampleData.hornaInscription,
            status: .attested
        )
        #expect(row.voiceOverLabel == "horna, horn, Gallehus horn (DR 12), attested")

        #expect(DescendantsTree.treeVoiceOverLabel == "Descendants tree")
        let gothicNode = WurdaSampleData.wulfazDescendants.last!
        #expect(
            DescendantsTree.voiceOverLabel(for: gothicNode, level: 1, isExpanded: true, isCollapsible: false)
                == "Gothic, 𐍅𐌿𐌻𐍆𐍃, spelled wulfs, level 1"
        )
        let pwgNode = WurdaSampleData.hurnaDescendants.first!
        #expect(
            DescendantsTree.voiceOverLabel(for: pwgNode, level: 1, isExpanded: true, isCollapsible: true)
                == "Proto-West Germanic, *horn, level 1, open"
        )
        #expect(
            DescendantsTree.voiceOverLabel(for: pwgNode, level: 1, isExpanded: false, isCollapsible: true)
                == "Proto-West Germanic, *horn, level 1, closed"
        )
        #expect(DescendantsTree.containsRTL("האָרן"))
        #expect(DescendantsTree.isolateRTL("האָרן") == "\u{2068}האָרן\u{2069}")
        #expect(DescendantsTree.isolateRTL("horn") == "horn")
        #expect(DescendantsTree.containsRunic("ᚺᛟᚱᚾᚨ"))
        #expect(DescendantsTree.containsGothic("𐌷𐌰𐌿𐍂𐌽"))

        #expect(WurdaNameStatus.allCases.map(\.displayName) == ["attested", "known", "new", "guessed"])
        #expect(LabelPill(nameStatus: .new).voiceOverLabel == "Status: new")
        let namePanel = RunePanel(
            runes: "ᚹᚢᛚᚠᚨᚺᚨᚱᛃᚨᛉ",
            transliteration: "Wulfaharjaz",
            scriptName: "masculine, ja-stem",
            badgeText: WurdaNameStatus.new.displayName,
            badgeTone: WurdaNameStatus.new.labelTone
        )
        #expect(namePanel.voiceOverLabel.contains("Wulfaharjaz"))
        #expect(namePanel.voiceOverLabel.contains("new"))

        let runeKey = RuneKey(rune: "ᚠ", letter: "f") {}
        #expect(runeKey.voiceOverLabel == "Elder Futhark rune f")
        let grid = RuneKeyboardGrid(keys: Array(WurdaSampleData.elderFutharkSampleKeys.prefix(6))) { _ in }
        #expect(grid.voiceOverLabel == "Elder Futhark rune keyboard")

        let search = SearchField(text: .constant(WurdaSampleData.wulfazLemma))
        #expect(search.voiceOverLabel == "Search lemma or meaning")
        #expect(SearchField.clearButtonVoiceOverLabel == "Clear search")

        // Verify navigation/tab appearance helper runs cleanly with default and blue accents
        WurdaNavigationAppearance.apply()
        WurdaNavigationAppearance.apply(accent: .blue)

        // Verify optional custom runic font names are preserved
        let customPanel = RunePanel(
            runes: "ᚹᚢᛚᚠ",
            transliteration: "uulf",
            scriptName: "Staveless runes",
            status: .reconstructed,
            runicFontName: "BabelStoneRunicStaveless"
        )
        #expect(customPanel.runicFontName == "BabelStoneRunicStaveless")
        let customKey = RuneKey(
            rune: "ᚠ",
            letter: "f",
            scriptName: "Staveless runes",
            runicFontName: "BabelStoneRunicStaveless"
        ) {}
        #expect(customKey.runicFontName == "BabelStoneRunicStaveless")
    }

    @Test("All component views render non-zero hosted layouts")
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
