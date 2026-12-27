import SwiftUI
import Testing
import WurdaDesign
@testable import WurdaDesignUI

#if canImport(AppKit)
import AppKit

@Suite("WurdaAccent Rendering")
@MainActor
struct AccentRenderingTests {
    private static func renderRGBA<V: View>(
        _ view: V,
        appearanceName: NSAppearance.Name,
        width: CGFloat = 390
    ) throws -> (bytes: [UInt8], width: Int, height: Int) {
        WurdaFonts.registerAll()
        let scheme: ColorScheme = appearanceName == .darkAqua ? .dark : .light
        let root = view
            .padding(WurdaSpace.s4)
            .frame(width: width, alignment: .leading)
            .background(WurdaColor.bgPage)
            .environment(\.colorScheme, scheme)

        let hosting = NSHostingView(rootView: root)
        let appearance = try #require(NSAppearance(named: appearanceName))
        hosting.appearance = appearance

        var rep: NSBitmapImageRep?
        var size = NSSize.zero
        appearance.performAsCurrentDrawingAppearance {
            let fitting = hosting.fittingSize
            size = NSSize(width: width, height: max(fitting.height, 44))
            hosting.frame = NSRect(origin: .zero, size: size)
            hosting.layoutSubtreeIfNeeded()
            rep = hosting.bitmapImageRepForCachingDisplay(in: hosting.bounds)
            if let rep {
                hosting.cacheDisplay(in: hosting.bounds, to: rep)
            }
        }

        let bitmap = try #require(rep)
        let cgImage = try #require(bitmap.cgImage)
        let w = cgImage.width
        let h = cgImage.height
        var bytes = [UInt8](repeating: 0, count: w * h * 4)
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        let context = try #require(CGContext(
            data: &bytes,
            width: w,
            height: h,
            bitsPerComponent: 8,
            bytesPerRow: w * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: w, height: h))
        return (bytes, w, h)
    }

    private static func parseHex(_ hex: String) -> (r: Int, g: Int, b: Int) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        let value = UInt32(cleaned, radix: 16)!
        return (
            Int((value >> 16) & 0xFF),
            Int((value >> 8) & 0xFF),
            Int(value & 0xFF)
        )
    }

    private static func containsColor(
        in bytes: [UInt8],
        hex: String,
        tolerance: Int
    ) -> Bool {
        let target = parseHex(hex)
        var i = 0
        while i + 3 < bytes.count {
            let r = Int(bytes[i])
            let g = Int(bytes[i + 1])
            let b = Int(bytes[i + 2])
            if abs(r - target.r) <= tolerance
                && abs(g - target.g) <= tolerance
                && abs(b - target.b) <= tolerance
            {
                return true
            }
            i += 4
        }
        return false
    }

    @ViewBuilder
    private static func sampleContent() -> some View {
        VStack(alignment: .leading, spacing: WurdaSpace.s3) {
            HStack(spacing: WurdaSpace.s2) {
                Button("Search") {}.buttonStyle(WurdaPrimaryButtonStyle())
                Button("Open in Runes") {}.buttonStyle(WurdaPlainButtonStyle())
            }
            RunePanel(
                runes: WurdaSampleData.wulfazRunes,
                transliteration: WurdaSampleData.wulfazTransliteration,
                scriptName: WurdaSampleData.wulfazScriptName,
                status: .reconstructed,
                actionTitle: "Why these runes",
                action: {}
            )
            DescendantsTree(nodes: Array(WurdaSampleData.hurnaDescendants.prefix(1)), maxDepth: 2)
        }
    }

    @Test("Default accent matches explicit WurdaAccent.red pixel-for-pixel in light and dark")
    func defaultAccentMatchesExplicitRed() throws {
        for appearance in [NSAppearance.Name.aqua, NSAppearance.Name.darkAqua] {
            let defaultImage = try Self.renderRGBA(Self.sampleContent(), appearanceName: appearance)
            let explicitRed = try Self.renderRGBA(
                Self.sampleContent().wurdaAccent(.red),
                appearanceName: appearance
            )
            #expect(defaultImage.width == explicitRed.width)
            #expect(defaultImage.height == explicitRed.height)
            #expect(defaultImage.bytes == explicitRed.bytes)
        }
    }

    @Test("WurdaAccent.blue renders expected light and dark blue button and rune panel link shades")
    func blueAccentRendersBlueShades() throws {
        let lightRed = try Self.renderRGBA(Self.sampleContent().wurdaAccent(.red), appearanceName: .aqua)
        let lightBlue = try Self.renderRGBA(Self.sampleContent().wurdaAccent(.blue), appearanceName: .aqua)
        #expect(lightRed.bytes != lightBlue.bytes)
        #expect(Self.containsColor(in: lightBlue.bytes, hex: "#1F5673", tolerance: 4))
        #expect(Self.containsColor(in: lightBlue.bytes, hex: "#A9CFE3", tolerance: 12))

        let darkRed = try Self.renderRGBA(Self.sampleContent().wurdaAccent(.red), appearanceName: .darkAqua)
        let darkBlue = try Self.renderRGBA(Self.sampleContent().wurdaAccent(.blue), appearanceName: .darkAqua)
        #expect(darkRed.bytes != darkBlue.bytes)
        #expect(Self.containsColor(in: darkBlue.bytes, hex: "#8DBBD6", tolerance: 4))
        #expect(Self.containsColor(in: darkBlue.bytes, hex: "#A9CFE3", tolerance: 12))
    }
}
#endif
