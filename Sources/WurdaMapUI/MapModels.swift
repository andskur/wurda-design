import CoreGraphics
import Foundation

/// Coordinate source classification matching `points.json` and `wurda-web/src/lib/mapData.ts`.
public enum MapPointOrigin: Int, Codable, Sendable, Hashable {
    /// Official find-place coordinates from Rundata or embedded RuneS coordinates.
    case official = 0
    /// Placed by hand at village or parish level.
    case villageOrParish = 2
    /// Placed by town or site (Wikidata CC0).
    case townOrSite = 3
}

/// Geographic coordinate in WGS 84 degrees.
public struct MapCoordinate: Codable, Sendable, Hashable {
    public let lat: Double
    public let lon: Double

    public init(lat: Double, lon: Double) {
        self.lat = lat
        self.lon = lon
    }
}

/// Projected point in map units (north is negative Y).
public struct MapPointXY: Sendable, Hashable {
    public let x: Double
    public let y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

/// Axis-aligned bounding box in projected map units.
public struct MapBounds: Sendable, Hashable {
    public let minX: Double
    public let minY: Double
    public let maxX: Double
    public let maxY: Double

    public init(minX: Double, minY: Double, maxX: Double, maxY: Double) {
        self.minX = minX
        self.minY = minY
        self.maxX = maxX
        self.maxY = maxY
    }

    public var width: Double { maxX - minX }
    public var height: Double { maxY - minY }
    public var centerX: Double { (minX + maxX) / 2 }
    public var centerY: Double { (minY + maxY) / 2 }
}

/// Camera viewport state in map units.
public struct MapCamera: Sendable, Equatable {
    /// Map-space center X.
    public var cx: Double
    /// Map-space center Y (north is negative).
    public var cy: Double
    /// Points per map unit.
    public var zoom: Double

    public init(cx: Double, cy: Double, zoom: Double) {
        self.cx = cx
        self.cy = cy
        self.zoom = zoom
    }
}

/// Projection parameters stored inside `outline.json`.
public struct MapProjectionParams: Codable, Sendable, Equatable {
    public let p1: Double
    public let p2: Double
    public let p0: Double
    public let l0: Double
    public let k: Double

    public init(p1: Double, p2: Double, p0: Double, l0: Double, k: Double) {
        self.p1 = p1
        self.p2 = p2
        self.p0 = p0
        self.l0 = l0
        self.k = k
    }
}

/// Decoded wire format of `outline.json` (Natural Earth 1:10m, delta-encoded rings).
public struct MapOutlineFile: Codable, Sendable {
    public let formatVersion: Int
    public let projection: MapProjectionParams
    public let scale: Double
    public let bounds: [Double]
    public let land: [[Double]]
    public let lakes: [[Double]]

    public init(
        formatVersion: Int,
        projection: MapProjectionParams,
        scale: Double,
        bounds: [Double],
        land: [[Double]],
        lakes: [[Double]]
    ) {
        self.formatVersion = formatVersion
        self.projection = projection
        self.scale = scale
        self.bounds = bounds
        self.land = land
        self.lakes = lakes
    }

    private enum CodingKeys: String, CodingKey {
        case formatVersion = "format_version"
        case projection
        case scale
        case bounds
        case land
        case lakes
    }
}

/// Pre-built immutable CoreGraphics paths for fast repeated rendering of the coastline and lakes.
public final class MapOutlineGeometry: @unchecked Sendable {
    public let landPath: CGPath
    public let lakesPath: CGPath
    public let bounds: MapBounds

    public init(landPath: CGPath, lakesPath: CGPath, bounds: MapBounds) {
        self.landPath = landPath
        self.lakesPath = lakesPath
        self.bounds = bounds
    }
}

/// Source attribution entry inside `points.json`.
public struct MapSourceMeta: Codable, Sendable, Equatable {
    public let origin: Int
    public let name: String
    public let url: String
    public let licence: String
    public let note: String?

    public init(origin: Int, name: String, url: String, licence: String, note: String? = nil) {
        self.origin = origin
        self.name = name
        self.url = url
        self.licence = licence
        self.note = note
    }
}

/// Decoded wire format of `points.json`.
public struct MapPointsFile: Sendable {
    public let formatVersion: Int
    public let version: String
    public let licence: String?
    public let sources: [MapSourceMeta]?
    public let points: [String: (lat: Double, lon: Double, origin: MapPointOrigin)]

    public init(
        formatVersion: Int,
        version: String,
        licence: String? = nil,
        sources: [MapSourceMeta]? = nil,
        points: [String: (lat: Double, lon: Double, origin: MapPointOrigin)]
    ) {
        self.formatVersion = formatVersion
        self.version = version
        self.licence = licence
        self.sources = sources
        self.points = points
    }
}

/// Decoded wire format of `facets.json` matching `wurda-web/src/lib/inscriptionsFacets.ts`.
public struct InscriptionsFacetsFile: Codable, Sendable {
    public static let flagTranslation = 1
    public static let flagLatin = 2
    public static let flagLost = 4

    public let format: Int
    public let regions: [String]
    public let subregions: [String]
    public let objects: [String]
    public let materials: [String]
    public let entries: [String: [Int]]

    public init(
        format: Int,
        regions: [String],
        subregions: [String],
        objects: [String],
        materials: [String],
        entries: [String: [Int]]
    ) {
        self.format = format
        self.regions = regions
        self.subregions = subregions
        self.objects = objects
        self.materials = materials
        self.entries = entries
    }
}

/// Find-place metadata required for point resolution, clustering labels, and search.
public struct MapFindPlace: Sendable, Hashable {
    public let place: String?
    public let parish: String?
    public let district: String?
    public let municipality: String?
    public let country: String?
    public let unknownProvenance: Bool
    public let coordinates: MapCoordinate?

    public init(
        place: String? = nil,
        parish: String? = nil,
        district: String? = nil,
        municipality: String? = nil,
        country: String? = nil,
        unknownProvenance: Bool = false,
        coordinates: MapCoordinate? = nil
    ) {
        self.place = place
        self.parish = parish
        self.district = district
        self.municipality = municipality
        self.country = country
        self.unknownProvenance = unknownProvenance
        self.coordinates = coordinates
    }
}

/// Engine-agnostic inscription summary handed from an app into `WurdaMapUI`.
public struct MapInscriptionInput: Identifiable, Sendable, Hashable {
    public let id: String
    public let signum: String
    public let corpus: String
    public let findPlace: MapFindPlace
    public let objectTypeEn: String?
    public let titleEn: String?
    public let titleDe: String?
    public let regionLabel: String?
    public let transliteration: String?
    public let runeVariant: [String]
    public let attestsCount: Int

    public init(
        id: String,
        signum: String,
        corpus: String,
        findPlace: MapFindPlace,
        objectTypeEn: String? = nil,
        titleEn: String? = nil,
        titleDe: String? = nil,
        regionLabel: String? = nil,
        transliteration: String? = nil,
        runeVariant: [String] = [],
        attestsCount: Int = 0
    ) {
        self.id = id
        self.signum = signum
        self.corpus = corpus
        self.findPlace = findPlace
        self.objectTypeEn = objectTypeEn
        self.titleEn = titleEn
        self.titleDe = titleDe
        self.regionLabel = regionLabel
        self.transliteration = transliteration
        self.runeVariant = runeVariant
        self.attestsCount = attestsCount
    }
}

/// Resolved projected coordinate and provenance flag for a single inscription.
public struct ResolvedInscriptionPoint: Sendable, Hashable {
    public let lat: Double
    public let lon: Double
    public let x: Double
    public let y: Double
    public let origin: MapPointOrigin

    public init(lat: Double, lon: Double, x: Double, y: Double, origin: MapPointOrigin) {
        self.lat = lat
        self.lon = lon
        self.x = x
        self.y = y
        self.origin = origin
    }
}

/// Cluster of inscriptions sharing the same rounded geographic coordinate (`%.4f,%.4f`).
public struct MapSpot: Identifiable, Sendable, Equatable {
    public var id: String { key }
    public let key: String
    public let lat: Double
    public let lon: Double
    public let x: Double
    public let y: Double
    public let placeLabel: String
    public let activeIds: [String]
    public let earlierIds: [String]
    public let hasPlacedByHand: Bool
    public let allPlacedByHand: Bool
    public let hasPlacedBySite: Bool
    public let allPlacedBySite: Bool

    public init(
        key: String,
        lat: Double,
        lon: Double,
        x: Double,
        y: Double,
        placeLabel: String,
        activeIds: [String],
        earlierIds: [String] = [],
        hasPlacedByHand: Bool = false,
        allPlacedByHand: Bool = false,
        hasPlacedBySite: Bool = false,
        allPlacedBySite: Bool = false
    ) {
        self.key = key
        self.lat = lat
        self.lon = lon
        self.x = x
        self.y = y
        self.placeLabel = placeLabel
        self.activeIds = activeIds
        self.earlierIds = earlierIds
        self.hasPlacedByHand = hasPlacedByHand
        self.allPlacedByHand = allPlacedByHand
        self.hasPlacedBySite = hasPlacedBySite
        self.allPlacedBySite = allPlacedBySite
    }
}

/// Collision-free map label item ready for rendering.
public struct MapLabelItem: Sendable, Equatable {
    public enum Kind: Sendable, Equatable {
        case country
        case place
    }

    public let text: String
    public let x: Double
    public let y: Double
    public let kind: Kind
    public let priority: Int
    public let width: Double
    public let height: Double

    public init(text: String, x: Double, y: Double, kind: Kind, priority: Int, width: Double, height: Double) {
        self.text = text
        self.x = x
        self.y = y
        self.kind = kind
        self.priority = priority
        self.width = width
        self.height = height
    }
}

/// Nearby inscription returned by `MapNearby.findNearby`.
public struct NearbyMapFind: Identifiable, Sendable, Equatable {
    public var id: String { inscription.id }
    public let inscription: MapInscriptionInput
    public let point: ResolvedInscriptionPoint

    public init(inscription: MapInscriptionInput, point: ResolvedInscriptionPoint) {
        self.inscription = inscription
        self.point = point
    }
}
