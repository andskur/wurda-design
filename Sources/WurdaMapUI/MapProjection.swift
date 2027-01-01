import Foundation

/// Lambert conformal conic projection matching `wurda-web/src/lib/mapProjection.ts`
/// (standard parallels 50 and 62 degrees north, origin 56 N, 11 E, scale 6000).
public enum MapProjection {
    public static let defaultParams = MapProjectionParams(p1: 50, p2: 62, p0: 56, l0: 11, k: 6000)

    private static let deg = Double.pi / 180.0
    private static let p1 = defaultParams.p1 * deg
    private static let p2 = defaultParams.p2 * deg
    private static let p0 = defaultParams.p0 * deg
    private static let l0 = defaultParams.l0 * deg
    private static let k = defaultParams.k
    private static let n = log(cos(p1) / cos(p2)) / log(t(p2) / t(p1))
    private static let f = (cos(p1) * pow(t(p1), n)) / n
    private static let rho0 = f / pow(t(p0), n)

    private static func t(_ latRad: Double) -> Double {
        tan(Double.pi / 4.0 + latRad / 2.0)
    }

    public static func projectLonLat(lon: Double, lat: Double) -> MapPointXY {
        let clampedLat = max(-85.0, min(85.0, lat))
        let r = f / pow(t(clampedLat * deg), n)
        let a = n * (lon * deg - l0)
        return MapPointXY(
            x: r * sin(a) * k,
            y: (r * cos(a) - rho0) * k
        )
    }

    public static func unprojectXY(x: Double, y: Double) -> (lon: Double, lat: Double) {
        let sx = x / k
        let sy = rho0 + y / k
        let r = hypot(sx, sy)
        let theta = atan2(sx, sy)
        let latRad = 2.0 * atan(pow(f / max(r, 1e-12), 1.0 / n)) - Double.pi / 2.0
        let lonRad = l0 + theta / n
        return (lon: lonRad / deg, lat: latRad / deg)
    }

    public static func mapToScreen(
        x: Double,
        y: Double,
        camera: MapCamera,
        width: Double,
        height: Double
    ) -> MapPointXY {
        MapPointXY(
            x: width / 2.0 + (x - camera.cx) * camera.zoom,
            y: height / 2.0 + (y - camera.cy) * camera.zoom
        )
    }

    public static func screenToMap(
        sx: Double,
        sy: Double,
        camera: MapCamera,
        width: Double,
        height: Double
    ) -> MapPointXY {
        MapPointXY(
            x: camera.cx + (sx - width / 2.0) / camera.zoom,
            y: camera.cy + (sy - height / 2.0) / camera.zoom
        )
    }

    public static func computeBounds(_ points: [MapPointXY]) -> MapBounds? {
        guard let first = points.first else { return nil }
        var minX = first.x
        var maxX = first.x
        var minY = first.y
        var maxY = first.y
        for p in points.dropFirst() {
            if p.x < minX { minX = p.x }
            if p.x > maxX { maxX = p.x }
            if p.y < minY { minY = p.y }
            if p.y > maxY { maxY = p.y }
        }
        return MapBounds(minX: minX, minY: minY, maxX: maxX, maxY: maxY)
    }

    /// Fit bounds into a viewport, with minimum span so 1 to 3 finds show their region.
    /// When `bottomInset` is non-zero (for example, a closed bottom sheet on iPhone),
    /// fitted bounds stay centered and fully inside the region above that inset.
    public static func fitBoundsToCamera(
        bounds: MapBounds,
        width: Double,
        height: Double,
        paddingPx: Double = 36,
        minSpan: Double = 260,
        maxZoom: Double = 24,
        minZoom: Double = 0.08,
        bottomInset: Double = 0
    ) -> MapCamera {
        let clampedInset = max(0.0, min(max(0.0, height - 40.0), bottomInset))
        let visibleH = max(40.0, height - clampedInset)
        let availW = max(40.0, width - paddingPx * 2.0)
        let availH = max(40.0, visibleH - paddingPx * 2.0)
        let spanX = max(minSpan, bounds.maxX - bounds.minX)
        let spanY = max(minSpan, bounds.maxY - bounds.minY)
        let zoom = max(minZoom, min(maxZoom, min(availW / spanX, availH / spanY)))
        return MapCamera(
            cx: (bounds.minX + bounds.maxX) / 2.0,
            cy: (bounds.minY + bounds.maxY) / 2.0 + clampedInset / (2.0 * zoom),
            zoom: zoom
        )
    }

    public static func visibleMapBounds(
        camera: MapCamera,
        width: Double,
        height: Double,
        marginPx: Double = 0,
        bottomInset: Double = 0
    ) -> MapBounds {
        let clampedInset = max(0.0, min(height, bottomInset))
        let halfW = (width / 2.0 + marginPx) / camera.zoom
        let topHalfH = (height / 2.0 + marginPx) / camera.zoom
        let bottomHalfH = (height / 2.0 - clampedInset + marginPx) / camera.zoom
        return MapBounds(
            minX: camera.cx - halfW,
            minY: camera.cy - topHalfH,
            maxX: camera.cx + halfW,
            maxY: camera.cy + bottomHalfH
        )
    }

    /// Clamp camera zoom and center so the viewport stays inside the outline bounds.
    public static func clampCameraToBounds(
        camera: MapCamera,
        bounds: MapBounds,
        width: Double,
        height: Double,
        minZoom: Double = 0.08,
        maxZoom: Double = 24
    ) -> MapCamera {
        guard width > 0, height > 0 else { return camera }
        let boundsW = bounds.maxX - bounds.minX
        let boundsH = bounds.maxY - bounds.minY
        guard boundsW > 0, boundsH > 0 else { return camera }

        let fitMinZoom = max(width / boundsW, height / boundsH)
        let effectiveMinZoom = min(maxZoom, max(minZoom, fitMinZoom))
        let zoom = max(effectiveMinZoom, min(maxZoom, camera.zoom))

        let halfW = width / (2.0 * zoom)
        let halfH = height / (2.0 * zoom)
        let minCx = bounds.minX + halfW
        let maxCx = bounds.maxX - halfW
        let minCy = bounds.minY + halfH
        let maxCy = bounds.maxY - halfH

        let cx = minCx > maxCx ? (bounds.minX + bounds.maxX) / 2.0 : max(minCx, min(maxCx, camera.cx))
        let cy = minCy > maxCy ? (bounds.minY + bounds.maxY) / 2.0 : max(minCy, min(maxCy, camera.cy))
        return MapCamera(cx: cx, cy: cy, zoom: zoom)
    }

    /// Default starting bounds covering Scandinavia, British Isles, and Northern Europe.
    public static let defaultNordicBounds: MapBounds = {
        let nw = projectLonLat(lon: -12, lat: 69)
        let se = projectLonLat(lon: 28, lat: 49)
        return MapBounds(
            minX: min(nw.x, se.x),
            minY: min(nw.y, se.y),
            maxX: max(nw.x, se.x),
            maxY: max(nw.y, se.y)
        )
    }()

    /// Whole map bounds from Greenland through the Black Sea and Greece (including Piraeus).
    public static let wholeMapBounds: MapBounds = {
        let pts = [
            projectLonLat(lon: -57, lat: 74.5),
            projectLonLat(lon: -52, lat: 59.5),
            projectLonLat(lon: 11, lat: 36.8),
            projectLonLat(lon: 23.6433, lat: 37.9446),
            projectLonLat(lon: 34, lat: 37.5),
            projectLonLat(lon: 35, lat: 65),
        ]
        return computeBounds(pts)!
    }()
}
