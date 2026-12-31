import CoreGraphics
import CoreText
import Foundation
import WurdaDesign

/// Cached offscreen base-layer image so panning blits pixels instead of re-rasterizing coastline rings.
/// Rebuilds happen off the main thread while continuing to draw the previous image transformed to the
/// current camera so panning never stalls on iPhone or iPad.
public final class MapBaseLayerCache: @unchecked Sendable {
    private let lock = NSLock()
    private let queue = DispatchQueue(label: "net.wurda.map.base-layer-cache", qos: .userInitiated)

    private struct Snapshot {
        let image: CGImage
        let width: Double
        let height: Double
        let margin: Double
        let scale: CGFloat
        let cx: Double
        let cy: Double
        let zoom: Double
        let palette: WurdaMapPalette
        let geometry: MapOutlineGeometry
    }

    private var snapshot: Snapshot?
    private var generation: UInt64 = 0
    private var isBuilding = false
    private var pendingRebuild: (@Sendable () -> Void)?

    public init() {}

    public var image: CGImage? {
        lock.lock()
        defer { lock.unlock() }
        return snapshot?.image
    }

    public static func adaptiveMargin(width: Double, height: Double, isMini: Bool) -> Double {
        if isMini { return 0 }
        return max(200.0, min(420.0, max(width, height) * 0.35))
    }

    public func imageFor(
        geometry: MapOutlineGeometry,
        camera: MapCamera,
        width: Double,
        height: Double,
        scale: CGFloat,
        palette: WurdaMapPalette,
        margin: Double,
        allowStaleZoom: Bool,
        preferAsync: Bool = false,
        onReady: (@Sendable () -> Void)? = nil
    ) -> (image: CGImage, drawRect: CGRect)? {
        lock.lock()
        let current = snapshot
        let currentGen = generation
        lock.unlock()

        if let s = current {
            let zoomMatches = abs(s.zoom - camera.zoom) <= 1e-7
            let panFits = abs((s.cx - camera.cx) * camera.zoom) <= s.margin
                && abs((s.cy - camera.cy) * camera.zoom) <= s.margin
            let exact = s.geometry === geometry
                && s.width == width
                && s.height == height
                && s.margin == margin
                && s.scale == scale
                && s.palette == palette
                && zoomMatches
                && panFits
            if exact {
                let cacheW = s.width + s.margin * 2.0
                let cacheH = s.height + s.margin * 2.0
                let dx = (s.cx - camera.cx) * camera.zoom
                let dy = (s.cy - camera.cy) * camera.zoom
                return (s.image, CGRect(x: dx - s.margin, y: dy - s.margin, width: cacheW, height: cacheH))
            }

            // If we have a valid previous snapshot of the same geometry & palette and either
            // zooming is active or async rebuild is enabled, keep drawing it transformed and
            // rebuild the crisp tile off the main thread.
            if (allowStaleZoom || preferAsync),
               s.geometry === geometry,
               s.palette == palette,
               s.zoom > 0 {
                if !allowStaleZoom {
                    scheduleAsyncBuild(
                        generation: currentGen,
                        geometry: geometry,
                        camera: camera,
                        width: width,
                        height: height,
                        scale: scale,
                        palette: palette,
                        margin: margin,
                        onReady: onReady
                    )
                }
                let ratio = camera.zoom / s.zoom
                let cacheW = (s.width + s.margin * 2.0) * ratio
                let cacheH = (s.height + s.margin * 2.0) * ratio
                let originX = width / 2.0 + (s.cx - camera.cx) * camera.zoom - cacheW / 2.0
                let originY = height / 2.0 + (s.cy - camera.cy) * camera.zoom - cacheH / 2.0
                return (s.image, CGRect(x: originX, y: originY, width: cacheW, height: cacheH))
            }
        }

        // First render (no snapshot yet) or synchronous path (tests/mini maps): build immediately.
        guard let built = Self.rasterize(
            geometry: geometry,
            camera: camera,
            width: width,
            height: height,
            scale: scale,
            palette: palette,
            margin: margin
        ) else {
            return nil
        }
        lock.lock()
        if generation == currentGen {
            snapshot = built
        }
        lock.unlock()
        return (built.image, CGRect(x: -margin, y: -margin, width: width + margin * 2.0, height: height + margin * 2.0))
    }

    private func scheduleAsyncBuild(
        generation reqGen: UInt64,
        geometry: MapOutlineGeometry,
        camera: MapCamera,
        width: Double,
        height: Double,
        scale: CGFloat,
        palette: WurdaMapPalette,
        margin: Double,
        onReady: (@Sendable () -> Void)?
    ) {
        let work: @Sendable () -> Void = { [weak self] in
            guard let self else { return }
            let built = Self.rasterize(
                geometry: geometry,
                camera: camera,
                width: width,
                height: height,
                scale: scale,
                palette: palette,
                margin: margin
            )
            var nextWork: (@Sendable () -> Void)?
            var notify = false
            self.lock.lock()
            if let built, self.generation == reqGen {
                self.snapshot = built
                notify = true
            }
            if let queued = self.pendingRebuild {
                self.pendingRebuild = nil
                nextWork = queued
            } else {
                self.isBuilding = false
            }
            self.lock.unlock()
            if notify {
                onReady?()
            }
            if let nextWork {
                self.queue.async(execute: nextWork)
            }
        }

        lock.lock()
        if isBuilding {
            pendingRebuild = work
            lock.unlock()
            return
        }
        isBuilding = true
        lock.unlock()
        queue.async(execute: work)
    }

    private static func rasterize(
        geometry: MapOutlineGeometry,
        camera: MapCamera,
        width: Double,
        height: Double,
        scale: CGFloat,
        palette: WurdaMapPalette,
        margin: Double
    ) -> Snapshot? {
        let cacheW = width + margin * 2.0
        let cacheH = height + margin * 2.0
        let pxW = max(1, Int((cacheW * Double(scale)).rounded()))
        let pxH = max(1, Int((cacheH * Double(scale)).rounded()))
        guard let ctx = CGContext(
            data: nil,
            width: pxW,
            height: pxH,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ) else {
            return nil
        }

        ctx.translateBy(x: 0, y: CGFloat(pxH))
        ctx.scaleBy(x: scale, y: -scale)

        ctx.setFillColor(palette.sea)
        ctx.fill(CGRect(x: 0, y: 0, width: cacheW, height: cacheH))

        ctx.saveGState()
        ctx.translateBy(x: CGFloat(cacheW / 2.0), y: CGFloat(cacheH / 2.0))
        ctx.scaleBy(x: CGFloat(camera.zoom), y: CGFloat(camera.zoom))
        ctx.translateBy(x: CGFloat(-camera.cx), y: CGFloat(-camera.cy))

        ctx.setFillColor(palette.land)
        ctx.addPath(geometry.landPath)
        ctx.fillPath(using: .evenOdd)

        ctx.setStrokeColor(palette.coast)
        ctx.setLineWidth(CGFloat(max(0.6, 1.0 / camera.zoom)))
        ctx.setLineJoin(.round)
        ctx.addPath(geometry.landPath)
        ctx.strokePath()

        ctx.setFillColor(palette.lake)
        ctx.addPath(geometry.lakesPath)
        ctx.fillPath(using: .evenOdd)
        ctx.restoreGState()

        guard let img = ctx.makeImage() else { return nil }
        return Snapshot(
            image: img,
            width: width,
            height: height,
            margin: margin,
            scale: scale,
            cx: camera.cx,
            cy: camera.cy,
            zoom: camera.zoom,
            palette: palette,
            geometry: geometry
        )
    }

    public func invalidate() {
        lock.lock()
        generation &+= 1
        snapshot = nil
        pendingRebuild = nil
        lock.unlock()
    }
}

/// Shared CoreGraphics renderer used by both the interactive map and static mini maps.
public enum MapCanvasRenderer {
    /// Draw the complete map frame into a top-left-origin CoreGraphics context.
    public static func render(
        in ctx: CGContext,
        width: Double,
        height: Double,
        scale: CGFloat,
        geometry: MapOutlineGeometry,
        spots: [MapSpot],
        camera: MapCamera,
        palette: WurdaMapPalette,
        selectedSpotKey: String?,
        highlightedSpotKey: String?,
        hoveredSpotKey: String?,
        excludedRects: [CGRect],
        isMini: Bool,
        baseCache: MapBaseLayerCache?,
        allowStaleZoom: Bool = false,
        preferAsyncCacheRebuild: Bool = false,
        onCacheReady: (@Sendable () -> Void)? = nil
    ) {
        guard width > 0, height > 0 else { return }
        ctx.saveGState()

        // Background sea fill
        ctx.setFillColor(palette.sea)
        ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))

        // Cached land / coast / lakes
        if let baseCache {
            let margin = MapBaseLayerCache.adaptiveMargin(width: width, height: height, isMini: isMini)
            if let layer = baseCache.imageFor(
                geometry: geometry,
                camera: camera,
                width: width,
                height: height,
                scale: scale,
                palette: palette,
                margin: margin,
                allowStaleZoom: allowStaleZoom,
                preferAsync: preferAsyncCacheRebuild,
                onReady: onCacheReady
            ) {
                ctx.saveGState()
                ctx.translateBy(x: layer.drawRect.minX, y: layer.drawRect.maxY)
                ctx.scaleBy(x: 1, y: -1)
                ctx.draw(layer.image, in: CGRect(x: 0, y: 0, width: layer.drawRect.width, height: layer.drawRect.height))
                ctx.restoreGState()
            }
        } else {
            ctx.saveGState()
            ctx.translateBy(x: CGFloat(width / 2.0), y: CGFloat(height / 2.0))
            ctx.scaleBy(x: CGFloat(camera.zoom), y: CGFloat(camera.zoom))
            ctx.translateBy(x: CGFloat(-camera.cx), y: CGFloat(-camera.cy))
            ctx.setFillColor(palette.land)
            ctx.addPath(geometry.landPath)
            ctx.fillPath(using: .evenOdd)
            ctx.setStrokeColor(palette.coast)
            ctx.setLineWidth(CGFloat(max(0.6, 1.0 / camera.zoom)))
            ctx.addPath(geometry.landPath)
            ctx.strokePath()
            ctx.setFillColor(palette.lake)
            ctx.addPath(geometry.lakesPath)
            ctx.fillPath(using: .evenOdd)
            ctx.restoreGState()
        }

        let pad = 24.0
        func screenPos(_ s: MapSpot) -> CGPoint? {
            let sx = width / 2.0 + (s.x - camera.cx) * camera.zoom
            let sy = height / 2.0 + (s.y - camera.cy) * camera.zoom
            if sx < -pad || sx > width + pad || sy < -pad || sy > height + pad { return nil }
            return CGPoint(x: sx, y: sy)
        }

        // Pass 1a: earlier / nearby exact grey dots (direct fillEllipse beats CGImage blitting for solid discs)
        var didSetEarlierExact = false
        for s in spots where s.activeIds.isEmpty && !s.earlierIds.isEmpty && !s.allPlacedByHand && !s.allPlacedBySite {
            guard let p = screenPos(s) else { continue }
            if !didSetEarlierExact {
                ctx.saveGState()
                ctx.setAlpha(0.85)
                ctx.setFillColor(palette.earlier)
                didSetEarlierExact = true
            }
            let r = MapClustering.spotRadius(activeCount: 0)
            ctx.fillEllipse(in: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2))
        }
        if didSetEarlierExact {
            ctx.restoreGState()
        }

        // Pass 1b: earlier / nearby village/parish hollow circles (origin 2)
        var didSetEarlierHollow = false
        for s in spots where s.activeIds.isEmpty && !s.earlierIds.isEmpty && s.allPlacedByHand {
            guard let p = screenPos(s) else { continue }
            if !didSetEarlierHollow {
                ctx.saveGState()
                ctx.setAlpha(0.9)
                ctx.setFillColor(palette.land)
                ctx.setStrokeColor(palette.earlier)
                ctx.setLineWidth(1.6)
                didSetEarlierHollow = true
            }
            let r = isMini ? 3.4 : 3.2
            let rect = CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)
            ctx.fillEllipse(in: rect)
            ctx.strokeEllipse(in: rect)
        }
        if didSetEarlierHollow {
            ctx.restoreGState()
        }

        // Pass 1c: earlier / nearby town/site dashed rings (origin 3)
        var didSetEarlierSite = false
        for s in spots where s.activeIds.isEmpty && !s.earlierIds.isEmpty && s.allPlacedBySite {
            guard let p = screenPos(s) else { continue }
            if !didSetEarlierSite {
                ctx.saveGState()
                ctx.setStrokeColor(palette.earlier.copy(alpha: 0.9) ?? palette.earlier)
                ctx.setFillColor(palette.earlier.copy(alpha: 0.28) ?? palette.earlier)
                ctx.setLineWidth(1.5)
                ctx.setLineDash(phase: 0, lengths: [2.5, 2.0])
                didSetEarlierSite = true
            }
            let r = isMini ? 3.8 : 3.4
            let rect = CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)
            ctx.fillEllipse(in: rect)
            ctx.strokeEllipse(in: rect)
        }
        if didSetEarlierSite {
            ctx.restoreGState()
        }

        // Pass 2: active exact filled dots (direct fillEllipse beats CGImage blitting for solid discs)
        let activeExactFill = palette.accent.copy(alpha: isMini ? 0.88 : 0.82) ?? palette.accent
        var didSetActiveExact = false
        for s in spots where !s.activeIds.isEmpty && !s.allPlacedByHand && !s.allPlacedBySite {
            guard let p = screenPos(s) else { continue }
            if !didSetActiveExact {
                ctx.saveGState()
                ctx.setFillColor(activeExactFill)
                didSetActiveExact = true
            }
            let rawR = MapClustering.spotRadius(activeCount: s.activeIds.count)
            let r = isMini ? min(8.0, rawR * 0.72) : rawR
            ctx.fillEllipse(in: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2))
        }
        if didSetActiveExact {
            ctx.restoreGState()
        }

        // Pass 3a: active village/parish hollow circles (origin 2)
        var didSetActiveHollow = false
        for s in spots where !s.activeIds.isEmpty && s.allPlacedByHand {
            guard let p = screenPos(s) else { continue }
            if !didSetActiveHollow {
                ctx.saveGState()
                ctx.setFillColor(palette.land)
                ctx.setStrokeColor(palette.accent)
                ctx.setLineWidth(2.0)
                didSetActiveHollow = true
            }
            let r = isMini ? 4.2 : max(4.5, MapClustering.spotRadius(activeCount: s.activeIds.count))
            let rect = CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)
            ctx.fillEllipse(in: rect)
            ctx.strokeEllipse(in: rect)
        }
        if didSetActiveHollow {
            ctx.restoreGState()
        }

        // Pass 3b: active town/site circles with soft fill and dashed ring (origin 3)
        var didSetActiveSite = false
        for s in spots where !s.activeIds.isEmpty && s.allPlacedBySite {
            guard let p = screenPos(s) else { continue }
            if !didSetActiveSite {
                ctx.saveGState()
                ctx.setFillColor(palette.accent.copy(alpha: 0.28) ?? palette.accent)
                ctx.setStrokeColor(palette.accent.copy(alpha: 0.92) ?? palette.accent)
                ctx.setLineWidth(1.8)
                ctx.setLineDash(phase: 0, lengths: [3.0, 2.5])
                didSetActiveSite = true
            }
            let rawR = MapClustering.spotRadius(activeCount: s.activeIds.count)
            let r = isMini ? min(8.0, rawR * 0.72) : rawR
            let rect = CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)
            ctx.fillEllipse(in: rect)
            ctx.strokeEllipse(in: rect)
        }
        if didSetActiveSite {
            ctx.restoreGState()
        }

        // Pass 4: selection / hover / highlight rings
        let ringKeys = [hoveredSpotKey, highlightedSpotKey, selectedSpotKey].compactMap { $0 }
        if !ringKeys.isEmpty {
            let keySet = Set(ringKeys)
            for s in spots where keySet.contains(s.key) {
                guard let p = screenPos(s) else { continue }
                let rawR = MapClustering.spotRadius(activeCount: s.activeIds.count)
                let r = (isMini ? min(8.0, rawR * 0.72) : rawR) + 4.0
                ctx.saveGState()
                ctx.setStrokeColor(palette.ring)
                ctx.setLineWidth(2.0)
                ctx.strokeEllipse(in: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2))
                ctx.restoreGState()
            }
        }

        // Pass 5: country names far out, place names with counts close in (skipped on tiny mini maps)
        if !isMini {
            let countryFont = Self.cachedCountryFont
            let placeFont = Self.cachedPlaceFont
            let labels = MapClustering.layoutMapLabels(
                spots: spots,
                camera: camera,
                width: width,
                height: height,
                excludedRects: excludedRects,
                measureWidth: { text, kind in
                    let font = kind == .country ? countryFont : placeFont
                    let attrs: [NSAttributedString.Key: Any] = [.font: font]
                    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attrs))
                    return CTLineGetTypographicBounds(line, nil, nil, nil)
                }
            )
            for item in labels {
                let font = item.kind == .country ? countryFont : placeFont
                let fill = item.kind == .country ? palette.labelCountry : palette.labelPlace
                drawHaloText(
                    item.text,
                    centeredAt: CGPoint(x: item.x, y: item.y),
                    font: font,
                    fill: fill,
                    halo: palette.labelHalo,
                    in: ctx
                )
            }
        }

        ctx.restoreGState()
    }

    nonisolated(unsafe) private static let cachedCountryFont: CTFont = {
        WurdaFonts.registerAll()
        return makeFont(postScriptName: WurdaFonts.sourceSerifItalic.postScriptName, size: 13.5, fallbackItalic: true)
    }()

    nonisolated(unsafe) private static let cachedPlaceFont: CTFont = {
        WurdaFonts.registerAll()
        return makeFont(postScriptName: WurdaFonts.interSemiBold.postScriptName, size: 12.0, fallbackItalic: false)
    }()

    private static func makeFont(postScriptName: String, size: CGFloat, fallbackItalic: Bool) -> CTFont {
        let primary = CTFontCreateWithName(postScriptName as CFString, size, nil)
        let resolvedName = CTFontCopyPostScriptName(primary) as String
        if resolvedName == postScriptName {
            return primary
        }
        let traits: CTFontSymbolicTraits = fallbackItalic ? .italicTrait : .boldTrait
        let sys = CTFontCreateUIFontForLanguage(.system, size, nil) ?? primary
        return CTFontCreateCopyWithSymbolicTraits(sys, size, nil, traits, traits) ?? sys
    }

    private static func drawHaloText(
        _ text: String,
        centeredAt center: CGPoint,
        font: CTFont,
        fill: CGColor,
        halo: CGColor,
        in ctx: CGContext
    ) {
        let strokeAttrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: halo,
            kCTStrokeColorAttributeName as NSAttributedString.Key: halo,
            kCTStrokeWidthAttributeName as NSAttributedString.Key: 4.5,
        ]
        let fillAttrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: fill,
        ]
        let strokeLine = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: strokeAttrs))
        let fillLine = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: fillAttrs))
        var ascent: CGFloat = 0
        var descent: CGFloat = 0
        let width = CTLineGetTypographicBounds(fillLine, &ascent, &descent, nil)

        ctx.saveGState()
        // CoreText draws Y-up; undo the top-left Y-down flip strictly for glyph rendering.
        let originX = center.x - width / 2.0
        let baselineY = center.y + (ascent - descent) / 2.0
        ctx.translateBy(x: originX, y: baselineY)
        ctx.scaleBy(x: 1, y: -1)
        ctx.textMatrix = .identity
        ctx.textPosition = .zero
        CTLineDraw(strokeLine, ctx)
        ctx.textPosition = .zero
        CTLineDraw(fillLine, ctx)
        ctx.restoreGState()
    }
}
