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
    public let term: String
    public let level: Int

    public init(languageCode: String, term: String, level: Int) {
        self.id = "\(languageCode):\(term):\(level)"
        self.languageCode = languageCode
        self.term = term
        self.level = level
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
        WurdaDescendantNode(languageCode: "gmw-pro", term: "*wulf", level: 0),
        WurdaDescendantNode(languageCode: "ang", term: "wulf", level: 1),
        WurdaDescendantNode(languageCode: "goh", term: "wolf", level: 1),
        WurdaDescendantNode(languageCode: "non", term: "ulfr", level: 0),
        WurdaDescendantNode(languageCode: "got", term: "𐍅𐌿𐌻𐍆𐍃", level: 0),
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
