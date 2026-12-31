import CoreGraphics
import Foundation

/// Errors thrown while decoding bundled map data files.
public enum MapDataError: Error, LocalizedError, Sendable {
    case invalidFormat(String)

    public var errorDescription: String? {
        switch self {
        case .invalidFormat(let message): return message
        }
    }
}

/// Decoders and point-resolution helpers matching `wurda-web/src/lib/mapData.ts`.
public enum MapDataLoader {
    /// Decode `outline.json` bytes into its raw model.
    public static func decodeOutlineFile(from data: Data) throws -> MapOutlineFile {
        let file = try JSONDecoder().decode(MapOutlineFile.self, from: data)
        guard file.formatVersion == 1, file.scale > 0, file.bounds.count == 4 else {
            throw MapDataError.invalidFormat("Unsupported outline.json format.")
        }
        return file
    }

    /// Decode `outline.json` bytes directly into pre-built `CGPath` geometry.
    /// Uses a fast single-pass UTF-8 scanner for integer delta-encoded rings, falling back
    /// to `JSONDecoder` if any ring contains non-integer coordinates.
    public static func loadOutlineGeometry(from data: Data) throws -> MapOutlineGeometry {
        if let fast = fastLoadOutlineGeometry(from: data) {
            return fast
        }
        return buildOutlineGeometry(from: try decodeOutlineFile(from: data))
    }

    private static func fastLoadOutlineGeometry(from data: Data) -> MapOutlineGeometry? {
        guard let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              let formatVersion = root["format_version"] as? Int,
              formatVersion == 1,
              let scale = (root["scale"] as? NSNumber)?.doubleValue,
              scale > 0,
              let rawBounds = root["bounds"] as? [NSNumber],
              rawBounds.count == 4 else {
            return nil
        }
        let bounds = MapBounds(
            minX: rawBounds[0].doubleValue,
            minY: rawBounds[1].doubleValue,
            maxX: rawBounds[2].doubleValue,
            maxY: rawBounds[3].doubleValue
        )
        let bytes = Array(data)
        guard let landPath = scanRingArray(in: bytes, key: Array("\"land\"".utf8), scale: scale),
              let lakesPath = scanRingArray(in: bytes, key: Array("\"lakes\"".utf8), scale: scale) else {
            return nil
        }
        return MapOutlineGeometry(landPath: landPath, lakesPath: lakesPath, bounds: bounds)
    }

    /// Scans a JSON array of arrays of integer delta-encoded coordinates directly from UTF-8 bytes.
    private static func scanRingArray(in bytes: [UInt8], key: [UInt8], scale: Double) -> CGPath? {
        let count = bytes.count
        guard count >= key.count else { return nil }
        var idx = -1
        let limit = count - key.count
        var i = 0
        while i <= limit {
            if bytes[i] == key[0] {
                var match = true
                for j in 1..<key.count where bytes[i + j] != key[j] {
                    match = false
                    break
                }
                if match {
                    idx = i + key.count
                    break
                }
            }
            i += 1
        }
        guard idx >= 0 else { return nil }
        // Advance to '[' starting outer array
        while idx < count && bytes[idx] != 0x5B { idx += 1 }
        guard idx < count else { return nil }
        idx += 1

        let invScale = 1.0 / scale
        let path = CGMutablePath()

        while idx < count {
            // Skip whitespace and commas
            while idx < count && (bytes[idx] == 0x20 || bytes[idx] == 0x0A || bytes[idx] == 0x0D || bytes[idx] == 0x09 || bytes[idx] == 0x2C) {
                idx += 1
            }
            if idx >= count { return nil }
            if bytes[idx] == 0x5D { // ']' end of outer array
                return path
            }
            guard bytes[idx] == 0x5B else { return nil } // '[' start of ring
            idx += 1

            var xAcc = 0
            var yAcc = 0
            var isFirst = true
            var coordCount = 0

            while idx < count {
                while idx < count && (bytes[idx] == 0x20 || bytes[idx] == 0x0A || bytes[idx] == 0x0D || bytes[idx] == 0x09 || bytes[idx] == 0x2C) {
                    idx += 1
                }
                if idx >= count { return nil }
                if bytes[idx] == 0x5D { // ']' end of ring
                    idx += 1
                    break
                }
                guard let dx = parseSignedInt(in: bytes, index: &idx) else { return nil }
                while idx < count && (bytes[idx] == 0x20 || bytes[idx] == 0x0A || bytes[idx] == 0x0D || bytes[idx] == 0x09 || bytes[idx] == 0x2C) {
                    idx += 1
                }
                guard let dy = parseSignedInt(in: bytes, index: &idx) else { return nil }
                let (nx, xOverflow) = xAcc.addingReportingOverflow(dx)
                let (ny, yOverflow) = yAcc.addingReportingOverflow(dy)
                if xOverflow || yOverflow { return nil }
                xAcc = nx
                yAcc = ny
                let px = Double(xAcc) * invScale
                let py = Double(yAcc) * invScale
                if isFirst {
                    path.move(to: CGPoint(x: px, y: py))
                    isFirst = false
                } else {
                    path.addLine(to: CGPoint(x: px, y: py))
                }
                coordCount += 1
            }
            if coordCount >= 3 {
                path.closeSubpath()
            }
        }
        return nil
    }

    private static func parseSignedInt(in bytes: [UInt8], index idx: inout Int) -> Int? {
        let count = bytes.count
        guard idx < count else { return nil }
        var neg = false
        if bytes[idx] == 0x2D { // '-'
            neg = true
            idx += 1
        }
        var hasDigit = false
        var value = 0
        while idx < count {
            let b = bytes[idx]
            if b >= 0x30 && b <= 0x39 {
                let digit = Int(b - 0x30)
                let (mul, mOverflow) = value.multipliedReportingOverflow(by: 10)
                if mOverflow { return nil }
                let (sum, sOverflow) = mul.addingReportingOverflow(digit)
                if sOverflow { return nil }
                value = sum
                hasDigit = true
                idx += 1
            } else if b == 0x2E || b == 0x65 || b == 0x45 { // '.' or 'e'/'E' -> float, fall back
                return nil
            } else {
                break
            }
        }
        guard hasDigit else { return nil }
        if neg {
            let (negated, overflow) = 0.subtractingReportingOverflow(value)
            return overflow ? nil : negated
        }
        return value
    }

    /// Build immutable land and lake `CGPath`s once per outline load for fast rendering.
    public static func buildOutlineGeometry(from outline: MapOutlineFile) -> MapOutlineGeometry {
        let bounds = outline.bounds.count == 4
            ? MapBounds(minX: outline.bounds[0], minY: outline.bounds[1], maxX: outline.bounds[2], maxY: outline.bounds[3])
            : MapProjection.wholeMapBounds
        return MapOutlineGeometry(
            landPath: buildPath(rings: outline.land, scale: outline.scale),
            lakesPath: buildPath(rings: outline.lakes, scale: outline.scale),
            bounds: bounds
        )
    }

    /// Decode a delta-encoded ring into flat `[x0, y0, x1, y1, ...]` coordinates.
    public static func decodeRing(_ encoded: [Double], scale: Double) -> [Double] {
        guard encoded.count >= 2, scale > 0 else { return [] }
        var out = [Double](repeating: 0, count: encoded.count)
        var x = encoded[0]
        var y = encoded[1]
        out[0] = x / scale
        out[1] = y / scale
        var i = 2
        while i + 1 < encoded.count {
            x += encoded[i]
            y += encoded[i + 1]
            out[i] = x / scale
            out[i + 1] = y / scale
            i += 2
        }
        return out
    }

    private static func buildPath(rings: [[Double]], scale: Double) -> CGPath {
        let path = CGMutablePath()
        for enc in rings {
            let pts = decodeRing(enc, scale: scale)
            guard pts.count >= 6 else { continue }
            path.move(to: CGPoint(x: pts[0], y: pts[1]))
            var i = 2
            while i + 1 < pts.count {
                path.addLine(to: CGPoint(x: pts[i], y: pts[i + 1]))
                i += 2
            }
            path.closeSubpath()
        }
        return path
    }

    /// Decode `points.json` bytes into a lookup table keyed by inscription ID.
    public static func loadPoints(from data: Data) throws -> MapPointsFile {
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let formatVersion = root["format_version"] as? Int,
              formatVersion == 1,
              let version = root["version"] as? String,
              let rawPoints = root["points"] as? [String: [Any]] else {
            throw MapDataError.invalidFormat("Unsupported points.json format.")
        }
        var parsed: [String: (lat: Double, lon: Double, origin: MapPointOrigin)] = [:]
        parsed.reserveCapacity(rawPoints.count)
        for (id, arr) in rawPoints where arr.count == 3 {
            guard let lat = (arr[0] as? NSNumber)?.doubleValue,
                  let lon = (arr[1] as? NSNumber)?.doubleValue,
                  let originRaw = (arr[2] as? NSNumber)?.intValue,
                  let origin = MapPointOrigin(rawValue: originRaw),
                  lat.isFinite, lon.isFinite,
                  (-90.0...90.0).contains(lat),
                  (-180.0...180.0).contains(lon) else {
                continue
            }
            parsed[id] = (lat: lat, lon: lon, origin: origin)
        }
        return MapPointsFile(
            formatVersion: formatVersion,
            version: version,
            licence: root["licence"] as? String,
            sources: nil,
            points: parsed
        )
    }

    /// Decode `facets.json` bytes matching `InscriptionsFacetsFile`.
    public static func loadFacets(from data: Data) throws -> InscriptionsFacetsFile {
        let file = try JSONDecoder().decode(InscriptionsFacetsFile.self, from: data)
        guard file.format == 1 else {
            throw MapDataError.invalidFormat("Unsupported facets.json format.")
        }
        return file
    }

    /// Resolve a find-place point for an inscription.
    /// Never returns a point for records marked `unknownProvenance`.
    /// Prefers embedded RuneS coordinates (`origin: .official`), then `points.json`.
    public static func resolveInscriptionPoint(
        id: String,
        findPlace: MapFindPlace,
        pointsData: MapPointsFile?
    ) -> ResolvedInscriptionPoint? {
        if findPlace.unknownProvenance { return nil }
        if let embedded = findPlace.coordinates,
           embedded.lat.isFinite, embedded.lon.isFinite,
           embedded.lat != 0 || embedded.lon != 0 {
            let xy = MapProjection.projectLonLat(lon: embedded.lon, lat: embedded.lat)
            return ResolvedInscriptionPoint(
                lat: embedded.lat,
                lon: embedded.lon,
                x: xy.x,
                y: xy.y,
                origin: .official
            )
        }
        guard let entry = pointsData?.points[id] else { return nil }
        let xy = MapProjection.projectLonLat(lon: entry.lon, lat: entry.lat)
        return ResolvedInscriptionPoint(
            lat: entry.lat,
            lon: entry.lon,
            x: xy.x,
            y: xy.y,
            origin: entry.origin
        )
    }

    /// Format a short place label matching `wurda-web/src/lib/mapData.ts`.
    public static func formatPlaceLabel(findPlace: MapFindPlace) -> String {
        let raw = nonEmpty(findPlace.place)
            ?? nonEmpty(findPlace.parish)
            ?? nonEmpty(findPlace.municipality)
            ?? ""
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || trimmed == "?" {
            return "Unnamed place"
        }
        let firstPart = trimmed.split(separator: ",", maxSplits: 1).first.map(String.init) ?? trimmed
        let noParen = firstPart.components(separatedBy: " (").first ?? firstPart
        // Fast equivalent of replacing /\s+\d+$/ without compiling a regex per inscription.
        var s = noParen.trimmingCharacters(in: .whitespacesAndNewlines)
        var end = s.endIndex
        var digitCount = 0
        while end > s.startIndex {
            let prev = s.index(before: end)
            if s[prev].isASCII && s[prev].isNumber {
                end = prev
                digitCount += 1
            } else {
                break
            }
        }
        if digitCount > 0 && end > s.startIndex {
            var wsEnd = end
            var sawSpace = false
            while wsEnd > s.startIndex {
                let prev = s.index(before: wsEnd)
                if s[prev].isWhitespace {
                    wsEnd = prev
                    sawSpace = true
                } else {
                    break
                }
            }
            if sawSpace {
                s = String(s[..<wsEnd])
            }
        }
        let result = s.trimmingCharacters(in: .whitespacesAndNewlines)
        return result.isEmpty ? "Unnamed place" : result
    }

    private static func nonEmpty(_ value: String?) -> String? {
        guard let value, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        return value
    }
}
