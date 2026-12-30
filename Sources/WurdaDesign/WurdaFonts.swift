import CoreText
import Foundation

public struct WurdaFontFace: Sendable, Hashable {
    public let fileName: String
    public let postScriptName: String

    public init(fileName: String, postScriptName: String) {
        self.fileName = fileName
        self.postScriptName = postScriptName
    }
}

/// Registers the bundled Wurda fonts once per process on first use.
public enum WurdaFonts {
    public static let interRegular = WurdaFontFace(fileName: "Inter-Regular", postScriptName: "Inter-Regular")
    public static let interMedium = WurdaFontFace(fileName: "Inter-Medium", postScriptName: "Inter-Medium")
    public static let interSemiBold = WurdaFontFace(fileName: "Inter-SemiBold", postScriptName: "Inter-SemiBold")
    public static let interBold = WurdaFontFace(fileName: "Inter-Bold", postScriptName: "Inter-Bold")
    public static let sourceSerifRegular = WurdaFontFace(fileName: "SourceSerif4-Regular", postScriptName: "SourceSerif4-Regular")
    public static let sourceSerifSemibold = WurdaFontFace(fileName: "SourceSerif4-Semibold", postScriptName: "SourceSerif4-Semibold")
    public static let sourceSerifItalic = WurdaFontFace(fileName: "SourceSerif4-It", postScriptName: "SourceSerif4-It")
    public static let wurdaRunes = WurdaFontFace(fileName: "WurdaRunes-Regular", postScriptName: "WurdaRunes-Regular")
    public static let wurdaRunesBold = WurdaFontFace(fileName: "WurdaRunes-Bold", postScriptName: "WurdaRunes-Bold")
    public static let notoSansRunic = WurdaFontFace(fileName: "NotoSansRunic-Regular", postScriptName: "NotoSansRunic-Regular")
    public static let notoSansGothic = WurdaFontFace(fileName: "NotoSansGothic-Regular", postScriptName: "NotoSansGothic-Regular")

    public static let allFaces: [WurdaFontFace] = [
        interRegular,
        interMedium,
        interSemiBold,
        interBold,
        sourceSerifRegular,
        sourceSerifSemibold,
        sourceSerifItalic,
        wurdaRunes,
        wurdaRunesBold,
        notoSansRunic,
        notoSansGothic,
    ]

    private static let registrationOnce: Bool = {
        for face in allFaces {
            guard let url = fontURL(for: face) else {
                continue
            }
            var error: Unmanaged<CFError>?
            _ = CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
        }
        return true
    }()

    @discardableResult
    public static func registerAll() -> Bool {
        registrationOnce
    }

    public static func fontURL(for face: WurdaFontFace) -> URL? {
        Bundle.module.url(forResource: face.fileName, withExtension: "ttf", subdirectory: "Fonts")
            ?? Bundle.module.url(forResource: face.fileName, withExtension: "ttf")
    }
}
