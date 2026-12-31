import CoreGraphics
import Foundation

/// Spot grouping, label layout, and hit testing matching `wurda-web/src/lib/mapCluster.ts`.
public enum MapClustering {
    public struct CountryAnchor: Sendable {
        public let name: String
        public let lon: Double
        public let lat: Double
        public let minZoom: Double
        public let maxZoom: Double
        public let xy: MapPointXY

        public init(name: String, lon: Double, lat: Double, minZoom: Double, maxZoom: Double) {
            self.name = name
            self.lon = lon
            self.lat = lat
            self.minZoom = minZoom
            self.maxZoom = maxZoom
            self.xy = MapProjection.projectLonLat(lon: lon, lat: lat)
        }
    }

    public static let countryLabels: [CountryAnchor] = [
        CountryAnchor(name: "Norway", lon: 8.6, lat: 62.6, minZoom: 0.08, maxZoom: 1.5),
        CountryAnchor(name: "Sweden", lon: 15.8, lat: 62.1, minZoom: 0.08, maxZoom: 1.5),
        CountryAnchor(name: "Denmark", lon: 9.6, lat: 56.1, minZoom: 0.08, maxZoom: 1.8),
        CountryAnchor(name: "Iceland", lon: -19.0, lat: 64.9, minZoom: 0.08, maxZoom: 1.6),
        CountryAnchor(name: "Greenland", lon: -42.5, lat: 66.5, minZoom: 0.08, maxZoom: 0.9),
        CountryAnchor(name: "Britain", lon: -2.2, lat: 54.4, minZoom: 0.08, maxZoom: 1.5),
        CountryAnchor(name: "Ireland", lon: -8.0, lat: 53.3, minZoom: 0.08, maxZoom: 1.5),
        CountryAnchor(name: "Germany", lon: 10.6, lat: 51.3, minZoom: 0.08, maxZoom: 1.5),
        CountryAnchor(name: "Finland", lon: 25.5, lat: 62.6, minZoom: 0.08, maxZoom: 1.2),
        CountryAnchor(name: "Gotland", lon: 18.5, lat: 57.5, minZoom: 0.55, maxZoom: 2.8),
        CountryAnchor(name: "Faroes", lon: -6.9, lat: 62.0, minZoom: 0.5, maxZoom: 2.0),
    ]

    private struct CoordsBucket: Hashable {
        let latQ: Int
        let lonQ: Int
    }

    public static func spotKeyForCoords(lat: Double, lon: Double) -> String {
        let latQ = Int((lat * 10_000.0).rounded())
        let lonQ = Int((lon * 10_000.0).rounded())
        return formatCoordsBucket(latQ: latQ, lonQ: lonQ)
    }

    private static func formatCoordsBucket(latQ: Int, lonQ: Int) -> String {
        func fmt(_ v: Int) -> String {
            let neg = v < 0
            let a = abs(v)
            let whole = a / 10_000
            let frac = a % 10_000
            let fStr: String
            if frac < 10 { fStr = "000\(frac)" }
            else if frac < 100 { fStr = "00\(frac)" }
            else if frac < 1000 { fStr = "0\(frac)" }
            else { fStr = "\(frac)" }
            return neg ? "-\(whole).\(fStr)" : "\(whole).\(fStr)"
        }
        return "\(fmt(latQ)),\(fmt(lonQ))"
    }

    /// Group inscriptions sharing the same rounded coordinate into one spot.
    /// Background (`earlier`) spots are sorted first so active spots draw on top,
    /// and larger spots draw before smaller spots so single finds remain tappable.
    public static func groupIntoSpots(
        activeInscriptions: [MapInscriptionInput],
        earlierInscriptions: [MapInscriptionInput] = [],
        pointsById: [String: ResolvedInscriptionPoint]
    ) -> [MapSpot] {
        struct Accumulator {
            let key: String
            let lat: Double
            let lon: Double
            let x: Double
            let y: Double
            let initialLabel: String
            var activeIds: [String] = []
            var earlierIds: [String] = []
            var labelCounts: [String: Int] = [:]
            var handCount = 0
            var siteCount = 0
            var earlierHandCount = 0
            var earlierSiteCount = 0
        }

        var map: [CoordsBucket: Accumulator] = [:]
        map.reserveCapacity(activeInscriptions.count)

        for ins in earlierInscriptions {
            guard let pt = pointsById[ins.id] else { continue }
            let bucket = CoordsBucket(
                latQ: Int((pt.lat * 10_000.0).rounded()),
                lonQ: Int((pt.lon * 10_000.0).rounded())
            )
            if map[bucket] == nil {
                map[bucket] = Accumulator(
                    key: formatCoordsBucket(latQ: bucket.latQ, lonQ: bucket.lonQ),
                    lat: pt.lat,
                    lon: pt.lon,
                    x: pt.x,
                    y: pt.y,
                    initialLabel: MapDataLoader.formatPlaceLabel(findPlace: ins.findPlace)
                )
            }
            map[bucket]!.earlierIds.append(ins.id)
            if pt.origin == .villageOrParish {
                map[bucket]!.earlierHandCount += 1
            } else if pt.origin == .townOrSite {
                map[bucket]!.earlierSiteCount += 1
            }
        }

        for ins in activeInscriptions {
            guard let pt = pointsById[ins.id] else { continue }
            let bucket = CoordsBucket(
                latQ: Int((pt.lat * 10_000.0).rounded()),
                lonQ: Int((pt.lon * 10_000.0).rounded())
            )
            let label = MapDataLoader.formatPlaceLabel(findPlace: ins.findPlace)
            if map[bucket] == nil {
                map[bucket] = Accumulator(
                    key: formatCoordsBucket(latQ: bucket.latQ, lonQ: bucket.lonQ),
                    lat: pt.lat,
                    lon: pt.lon,
                    x: pt.x,
                    y: pt.y,
                    initialLabel: label
                )
            }
            map[bucket]!.activeIds.append(ins.id)
            if pt.origin == .villageOrParish {
                map[bucket]!.handCount += 1
            } else if pt.origin == .townOrSite {
                map[bucket]!.siteCount += 1
            }
            if !label.isEmpty && label != "Unnamed place" {
                map[bucket]!.labelCounts[label, default: 0] += 1
            }
        }

        var result: [MapSpot] = []
        result.reserveCapacity(map.count)
        for acc in map.values {
            var bestLabel = acc.initialLabel
            var bestCount = -1
            for (label, count) in acc.labelCounts where count > bestCount {
                bestCount = count
                bestLabel = label
            }
            let hasActive = !acc.activeIds.isEmpty
            let handCount = hasActive ? acc.handCount : acc.earlierHandCount
            let siteCount = hasActive ? acc.siteCount : acc.earlierSiteCount
            let denom = hasActive ? acc.activeIds.count : acc.earlierIds.count
            result.append(
                MapSpot(
                    key: acc.key,
                    lat: acc.lat,
                    lon: acc.lon,
                    x: acc.x,
                    y: acc.y,
                    placeLabel: bestLabel,
                    activeIds: acc.activeIds,
                    earlierIds: acc.earlierIds,
                    hasPlacedByHand: handCount > 0,
                    allPlacedByHand: denom > 0 && handCount == denom,
                    hasPlacedBySite: siteCount > 0,
                    allPlacedBySite: denom > 0 && siteCount == denom
                )
            )
        }

        result.sort { a, b in
            let aa = a.activeIds.isEmpty ? 0 : 1
            let ba = b.activeIds.isEmpty ? 0 : 1
            if aa != ba { return aa < ba }
            if a.activeIds.count != b.activeIds.count {
                return a.activeIds.count > b.activeIds.count
            }
            return a.key < b.key
        }
        return result
    }

    /// Spot radius in points growing gently with find count.
    public static func spotRadius(activeCount: Int) -> Double {
        if activeCount <= 0 { return 2.2 }
        if activeCount == 1 { return 3.8 }
        return min(18.0, 3.4 + sqrt(Double(activeCount)) * 1.15)
    }

    /// Find the nearest active spot within `maxDistancePt` (22 pt for touch, smaller for pointer).
    public static func hitTestSpot(
        at point: CGPoint,
        spots: [MapSpot],
        camera: MapCamera,
        width: Double,
        height: Double,
        maxDistancePt: Double = 22.0
    ) -> MapSpot? {
        guard width > 0, height > 0 else { return nil }
        var best: MapSpot?
        var bestDist = Double.infinity
        let sx = Double(point.x)
        let sy = Double(point.y)
        for spot in spots.reversed() where !spot.activeIds.isEmpty {
            let p = MapProjection.mapToScreen(x: spot.x, y: spot.y, camera: camera, width: width, height: height)
            let hitR = max(maxDistancePt, spotRadius(activeCount: spot.activeIds.count) + 5.0)
            let d = hypot(sx - p.x, sy - p.y)
            if d <= hitR && d < bestDist {
                best = spot
                bestDist = d
            }
        }
        return best
    }

    /// Place country and top-find place labels without overlaps or covering excluded UI rects.
    public static func layoutMapLabels(
        spots: [MapSpot],
        camera: MapCamera,
        width: Double,
        height: Double,
        excludedRects: [CGRect] = [],
        maxPlaces: Int? = nil,
        measureWidth: (String, MapLabelItem.Kind) -> Double = { text, kind in
            Double(text.count) * (kind == .country ? 7.2 : 6.4)
        }
    ) -> [MapLabelItem] {
        var candidates: [MapLabelItem] = []

        for c in countryLabels {
            guard camera.zoom >= c.minZoom && camera.zoom <= c.maxZoom else { continue }
            let p = MapProjection.mapToScreen(x: c.xy.x, y: c.xy.y, camera: camera, width: width, height: height)
            guard p.x >= 10 && p.x <= width - 10 && p.y >= 10 && p.y <= height - 10 else { continue }
            let w = measureWidth(c.name, .country) + 8.0
            candidates.append(
                MapLabelItem(text: c.name, x: p.x, y: p.y, kind: .country, priority: 10_000, width: w, height: 16.0)
            )
        }

        if camera.zoom >= 0.9 {
            let placeBudget = maxPlaces ?? (width < 500 ? 16 : 40)
            let visiblePlaces = spots
                .filter { !$0.activeIds.isEmpty && $0.placeLabel != "Unnamed place" }
                .compactMap { spot -> (MapSpot, MapPointXY)? in
                    let pt = MapProjection.mapToScreen(x: spot.x, y: spot.y, camera: camera, width: width, height: height)
                    guard pt.x >= -20 && pt.x <= width + 20 && pt.y >= -20 && pt.y <= height + 20 else {
                        return nil
                    }
                    return (spot, pt)
                }
                .sorted { $0.0.activeIds.count > $1.0.activeIds.count }
                .prefix(placeBudget)

            for (spot, pt) in visiblePlaces {
                let count = spot.activeIds.count
                if camera.zoom < 1.8 && count < 3 { continue }
                let text = count > 1 ? "\(spot.placeLabel) (\(count))" : spot.placeLabel
                let r = spotRadius(activeCount: count)
                let w = measureWidth(text, .place) + 6.0
                candidates.append(
                    MapLabelItem(
                        text: text,
                        x: pt.x + r + 5.0 + w / 2.0 - 3.0,
                        y: pt.y,
                        kind: .place,
                        priority: count,
                        width: w,
                        height: 15.0
                    )
                )
            }
        }

        candidates.sort { a, b in
            if a.priority != b.priority { return a.priority > b.priority }
            return a.text < b.text
        }

        var placed: [MapLabelItem] = []
        for item in candidates {
            let rect = CGRect(
                x: item.x - item.width / 2.0 - 3.0,
                y: item.y - item.height / 2.0 - 2.0,
                width: item.width + 6.0,
                height: item.height + 4.0
            )
            // Keep labels cleanly inside the visible viewport.
            if rect.minX < 4 || rect.maxX > width - 4 || rect.minY < 4 || rect.maxY > height - 4 {
                continue
            }
            if excludedRects.contains(where: { $0.intersects(rect) }) {
                continue
            }
            let overlaps = placed.contains { other in
                let otherRect = CGRect(
                    x: other.x - other.width / 2.0 - 3.0,
                    y: other.y - other.height / 2.0 - 2.0,
                    width: other.width + 6.0,
                    height: other.height + 4.0
                )
                return rect.intersects(otherRect)
            }
            if !overlaps {
                placed.append(item)
            }
        }
        return placed
    }

    /// Format display name for a spot with optional secondary count when multiple names share a coordinate.
    public static func spotDisplayName(
        spot: MapSpot,
        inscriptionsById: [String: MapInscriptionInput]
    ) -> String {
        var seen = Set<String>()
        var names: [String] = []
        for id in spot.activeIds {
            guard let ins = inscriptionsById[id] else { continue }
            let label = MapDataLoader.formatPlaceLabel(findPlace: ins.findPlace)
            if label != "Unnamed place" && seen.insert(label).inserted {
                names.append(label)
            }
        }
        if names.count > 1 {
            return "\(names[0]) and \(names.count - 1) more"
        }
        if let first = names.first {
            return first
        }
        return spot.placeLabel
    }
}
