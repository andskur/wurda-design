import Foundation

public enum WurdaAttestationStatus: String, Sendable, CaseIterable {
    case attested
    case reconstructed

    public var displayName: String {
        rawValue
    }
}

public struct WurdaFormRow: Identifiable, Sendable, Hashable {
    public let id: String
    public let label: String
    public let singular: String
    public let plural: String

    public init(label: String, singular: String, plural: String) {
        self.id = label
        self.label = label
        self.singular = singular
        self.plural = plural
    }
}

public struct WurdaDescendantNode: Identifiable, Sendable, Hashable {
    public let id: String
    public let languageCode: String
    public let languageName: String?
    public let terms: [WurdaDescendantTerm]
    public let uncertain: Bool
    public let children: [WurdaDescendantNode]

    public var displayLanguage: String {
        if let languageName, !languageName.isEmpty {
            return languageName
        }
        return languageCode
    }

    public init(
        id: String? = nil,
        languageCode: String,
        languageName: String? = nil,
        terms: [WurdaDescendantTerm],
        uncertain: Bool = false,
        children: [WurdaDescendantNode] = []
    ) {
        self.languageCode = languageCode
        self.languageName = languageName
        self.terms = terms
        self.uncertain = uncertain
        self.children = children
        if let id {
            self.id = id
        } else {
            let termKey = terms.map { "\($0.term):\($0.roman ?? "")" }.joined(separator: ",")
            let childKey = children.map(\.id).joined(separator: "|")
            self.id = "\(languageCode):\(termKey):\(uncertain ? "u" : "c"):\(childKey)"
        }
    }

    /// Convenience initializer for a single-term descendant node.
    public init(
        languageCode: String,
        languageName: String? = nil,
        term: String,
        roman: String? = nil,
        uncertain: Bool = false,
        children: [WurdaDescendantNode] = []
    ) {
        self.init(
            languageCode: languageCode,
            languageName: languageName,
            terms: [WurdaDescendantTerm(term: term, roman: roman)],
            uncertain: uncertain,
            children: children
        )
    }
}

public struct WurdaDescendantTerm: Identifiable, Sendable, Hashable {
    public let id: String
    public let term: String
    public let roman: String?

    public init(id: String? = nil, term: String, roman: String? = nil) {
        self.term = term
        self.roman = roman
        self.id = id ?? "\(term):\(roman ?? "")"
    }
}

public enum WurdaLabelTone: Sendable, Hashable {
    case attested
    case reconstructed
    case neutral
}

public enum WurdaNameStatus: String, Sendable, CaseIterable, Hashable {
    case attested
    case known
    case new
    case guessed

    public var displayName: String {
        rawValue
    }

    public var labelTone: WurdaLabelTone {
        switch self {
        case .attested: return .attested
        case .known, .new: return .reconstructed
        case .guessed: return .neutral
        }
    }
}

public struct WurdaRuneKeyItem: Identifiable, Sendable, Hashable {
    public let id: String
    public let rune: String
    public let letter: String

    public init(rune: String, letter: String) {
        self.id = rune
        self.rune = rune
        self.letter = letter
    }
}

/// Permitted real sample entries only: `*wulfaz` and `horna` (DR 12).
public enum WurdaSampleData {
    public static let wulfazLemma = "wulfaz"
    public static let wulfazClass = "noun, masculine, a-stem"
    public static let wulfazGloss = "wolf"
    public static let wulfazRunes = "ᚹᚢᛚᚠᚨᛉ"
    public static let wulfazTransliteration = "wulfaz"
    public static let wulfazScriptName = "Elder Futhark"

    public static let wulfazForms: [WurdaFormRow] = [
        WurdaFormRow(label: "Nominative", singular: "wulfaz", plural: "wulfōz, wulfōs"),
        WurdaFormRow(label: "Accusative", singular: "wulfą", plural: "wulfanz"),
        WurdaFormRow(label: "Genitive", singular: "wulfas, wulfis", plural: "wulfǫ̂"),
        WurdaFormRow(label: "Dative", singular: "wulfai", plural: "wulfamaz"),
        WurdaFormRow(label: "Instrumental", singular: "wulfō", plural: "wulfamiz"),
    ]

    public static let wulfazDescendants: [WurdaDescendantNode] = [
        WurdaDescendantNode(
            languageCode: "gmw-pro",
            languageName: "Proto-West Germanic",
            term: "*wulf",
            children: [
                WurdaDescendantNode(languageCode: "ang", languageName: "Old English", term: "wulf"),
                WurdaDescendantNode(languageCode: "goh", languageName: "Old High German", term: "wolf"),
            ]
        ),
        WurdaDescendantNode(languageCode: "non", languageName: "Old Norse", term: "ulfr"),
        WurdaDescendantNode(languageCode: "got", languageName: "Gothic", term: "𐍅𐌿𐌻𐍆𐍃", roman: "wulfs"),
    ]

    /// Real sample descendant branches from `*hurną` (Runic, Gothic, and RTL Yiddish with Wiktionary Latin spellings).
    public static let hurnaDescendants: [WurdaDescendantNode] = [
        WurdaDescendantNode(
            languageCode: "gmw-pro",
            languageName: "Proto-West Germanic",
            term: "*horn",
            children: [
                WurdaDescendantNode(
                    languageCode: "ang",
                    languageName: "Old English",
                    term: "horn",
                    children: [
                        WurdaDescendantNode(languageCode: "en", languageName: "English", term: "horn"),
                    ]
                ),
                WurdaDescendantNode(
                    languageCode: "goh",
                    languageName: "Old High German",
                    term: "horn",
                    children: [
                        WurdaDescendantNode(
                            languageCode: "gmh",
                            languageName: "Middle High German",
                            term: "horn",
                            children: [
                                WurdaDescendantNode(languageCode: "de", languageName: "German", term: "Horn"),
                                WurdaDescendantNode(languageCode: "yi", languageName: "Yiddish", term: "האָרן", roman: "horn"),
                            ]
                        ),
                    ]
                ),
            ]
        ),
        WurdaDescendantNode(
            languageCode: "gmq-pro",
            languageName: "Proto-Norse",
            term: "ᚺᛟᚱᚾᚨ",
            roman: "horna",
            children: [
                WurdaDescendantNode(languageCode: "non", languageName: "Old Norse", term: "horn"),
            ]
        ),
        WurdaDescendantNode(languageCode: "got", languageName: "Gothic", term: "𐌷𐌰𐌿𐍂𐌽", roman: "haurn"),
    ]

    public static let hornaLemma = "horna"
    public static let hornaInscription = "Gallehus horn (DR 12)"
    public static let hornaRunes = "ᚺᛟᚱᚾᚨ"
    public static let hornaTransliteration = "horna"
    public static let hornaScriptName = "Elder Futhark"

    public static let elderFutharkSampleKeys: [WurdaRuneKeyItem] = [
        WurdaRuneKeyItem(rune: "ᚠ", letter: "f"),
        WurdaRuneKeyItem(rune: "ᚢ", letter: "u"),
        WurdaRuneKeyItem(rune: "ᚦ", letter: "þ"),
        WurdaRuneKeyItem(rune: "ᚨ", letter: "a"),
        WurdaRuneKeyItem(rune: "ᚱ", letter: "r"),
        WurdaRuneKeyItem(rune: "ᚲ", letter: "k"),
        WurdaRuneKeyItem(rune: "ᚷ", letter: "g"),
        WurdaRuneKeyItem(rune: "ᚹ", letter: "w"),
        WurdaRuneKeyItem(rune: "ᚺ", letter: "h"),
        WurdaRuneKeyItem(rune: "ᚾ", letter: "n"),
        WurdaRuneKeyItem(rune: "ᛁ", letter: "i"),
        WurdaRuneKeyItem(rune: "ᛃ", letter: "j"),
        WurdaRuneKeyItem(rune: "ᛇ", letter: "ï"),
        WurdaRuneKeyItem(rune: "ᛈ", letter: "p"),
        WurdaRuneKeyItem(rune: "ᛉ", letter: "z"),
        WurdaRuneKeyItem(rune: "ᛊ", letter: "s"),
        WurdaRuneKeyItem(rune: "ᛏ", letter: "t"),
        WurdaRuneKeyItem(rune: "ᛒ", letter: "b"),
        WurdaRuneKeyItem(rune: "ᛖ", letter: "e"),
        WurdaRuneKeyItem(rune: "ᛗ", letter: "m"),
        WurdaRuneKeyItem(rune: "ᛚ", letter: "l"),
        WurdaRuneKeyItem(rune: "ᛜ", letter: "ŋ"),
        WurdaRuneKeyItem(rune: "ᛞ", letter: "d"),
        WurdaRuneKeyItem(rune: "ᛟ", letter: "o"),
    ]
}
