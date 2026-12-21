import SwiftUI
import WurdaDesign
import WurdaDesignUI

@main
struct WurdaDesignGalleryApp: App {
    init() {
        WurdaFonts.registerAll()
        WurdaNavigationAppearance.apply()
    }

    var body: some Scene {
        WindowGroup {
            GalleryRootView()
        }
    }
}

public struct GalleryRootView: View {
    @State private var query = WurdaSampleData.wulfazLemma
    @State private var selectedTab: WurdaTab = .search
    @State private var typedRunes = ""

    public init() {}

    public var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: WurdaSpace.s5) {
                        SearchField(text: $query)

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
                            actionTitle: "Open in Runes"
                        ) {
                            selectedTab = .runes
                        }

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
                            FormsTable(rows: WurdaSampleData.wulfazForms)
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
                    }
                    .padding(WurdaSpace.s4)
                }
                .background(WurdaColor.bgPage)
                .navigationTitle("Wurda Design")
            }
            .tabItem { Label(WurdaTab.search.rawValue, systemImage: WurdaTab.search.systemImage) }
            .tag(WurdaTab.search)

            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: WurdaSpace.s4) {
                        RunePanel(
                            runes: typedRunes.isEmpty ? WurdaSampleData.hornaRunes : typedRunes,
                            transliteration: typedRunes.isEmpty ? WurdaSampleData.hornaTransliteration : "Elder Futhark input",
                            scriptName: "Elder Futhark",
                            status: typedRunes.isEmpty ? .attested : .reconstructed,
                            actionTitle: "Clear"
                        ) {
                            typedRunes = ""
                        }
                        SectionCard {
                            RuneKeyboardGrid(keys: WurdaSampleData.elderFutharkSampleKeys) { key in
                                typedRunes.append(key.rune)
                            }
                        }
                    }
                    .padding(WurdaSpace.s4)
                }
                .background(WurdaColor.bgPage)
                .navigationTitle("Runes")
            }
            .tabItem { Label(WurdaTab.runes.rawValue, systemImage: WurdaTab.runes.systemImage) }
            .tag(WurdaTab.runes)

            Text("Verse").tabItem { Label(WurdaTab.verse.rawValue, systemImage: WurdaTab.verse.systemImage) }.tag(WurdaTab.verse)
            Text("Saved").tabItem { Label(WurdaTab.saved.rawValue, systemImage: WurdaTab.saved.systemImage) }.tag(WurdaTab.saved)
            Text("More").tabItem { Label(WurdaTab.more.rawValue, systemImage: WurdaTab.more.systemImage) }.tag(WurdaTab.more)
        }
        .tint(WurdaColor.accent)
    }
}
