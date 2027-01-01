import CoreGraphics
import Foundation
import XCTest
@testable import WurdaDesign
@testable import WurdaMapUI

final class MapParityAndCoreTests: XCTestCase {
    private struct GoldenFixture: Decodable {
        struct ProjectionPoint: Decodable {
            let name: String
            let lon: Double
            let lat: Double
            let x: Double
            let y: Double
        }

        struct FindPlaceDTO: Decodable {
            let place: String?
            let parish: String?
            let district: String?
            let municipality: String?
            let country: String?
            let unknownProvenance: Bool
            let coordinates: MapCoordinate?
        }

        struct InscriptionDTO: Decodable {
            let id: String
            let signum: String
            let corpus: String
            let findPlace: FindPlaceDTO
            let objectTypeEn: String?
            let titleEn: String?
            let titleDe: String?
            let regionLabel: String?
            let transliteration: String?
            let runeVariant: [String]
            let attestsCount: Int
        }

        struct FilterCase: Decodable {
            let name: String
            let age: String
            let regions: [String]
            let objects: [String]
            let materials: [String]
            let runes: [String]
            let more: [String]
            let q: String
            let word: String?
            let expectedIds: [String]
            let expectedCount: Int
            let expectedAgeCounts: [String: Int]
            let expectedRegionCounts: [String: Int]
            let expectedObjectCounts: [String: Int]
            let expectedMaterialCounts: [String: Int]
            let expectedRunesCounts: [String: Int]
            let expectedMoreCounts: [String: Int]
        }

        let projectionPoints: [ProjectionPoint]
        let facets: InscriptionsFacetsFile
        let inscriptions: [InscriptionDTO]
        let photoIds: [String]
        let wordIds: [String]
        let filterCases: [FilterCase]
    }

    private func loadGolden() throws -> GoldenFixture {
        guard let url = Bundle.module.url(forResource: "web-parity-golden", withExtension: "json") else {
            throw NSError(domain: "WurdaMapUITests", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing web-parity-golden.json"])
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(GoldenFixture.self, from: data)
    }

    private func toInputs(_ fixture: GoldenFixture) -> [MapInscriptionInput] {
        fixture.inscriptions.map { dto in
            MapInscriptionInput(
                id: dto.id,
                signum: dto.signum,
                corpus: dto.corpus,
                findPlace: MapFindPlace(
                    place: dto.findPlace.place,
                    parish: dto.findPlace.parish,
                    district: dto.findPlace.district,
                    municipality: dto.findPlace.municipality,
                    country: dto.findPlace.country,
                    unknownProvenance: dto.findPlace.unknownProvenance,
                    coordinates: dto.findPlace.coordinates
                ),
                objectTypeEn: dto.objectTypeEn,
                titleEn: dto.titleEn,
                titleDe: dto.titleDe,
                regionLabel: dto.regionLabel,
                transliteration: dto.transliteration,
                runeVariant: dto.runeVariant,
                attestsCount: dto.attestsCount
            )
        }
    }

    func testProjectionMatchesTenWebsiteGoldenPoints() throws {
        let fixture = try loadGolden()
        XCTAssertEqual(fixture.projectionPoints.count, 10)
        for p in fixture.projectionPoints {
            let xy = MapProjection.projectLonLat(lon: p.lon, lat: p.lat)
            XCTAssertEqual(xy.x, p.x, accuracy: 1e-4, "\(p.name) x")
            XCTAssertEqual(xy.y, p.y, accuracy: 1e-4, "\(p.name) y")
            let back = MapProjection.unprojectXY(x: xy.x, y: xy.y)
            XCTAssertEqual(back.lon, p.lon, accuracy: 1e-4, "\(p.name) lon round-trip")
            XCTAssertEqual(back.lat, p.lat, accuracy: 1e-4, "\(p.name) lat round-trip")
        }
    }

    func testScreenMapRoundTripAndWholeMapBounds() {
        let cam = MapCamera(cx: 120, cy: -340, zoom: 1.75)
        let pt = MapPointXY(x: 45, y: -120)
        let s = MapProjection.mapToScreen(x: pt.x, y: pt.y, camera: cam, width: 800, height: 600)
        let back = MapProjection.screenToMap(sx: s.x, sy: s.y, camera: cam, width: 800, height: 600)
        XCTAssertEqual(back.x, pt.x, accuracy: 1e-5)
        XCTAssertEqual(back.y, pt.y, accuracy: 1e-5)

        let gr90 = MapProjection.projectLonLat(lon: -56.6833, lat: 74.3333)
        let piraeus = MapProjection.projectLonLat(lon: 23.6433, lat: 37.9446)
        XCTAssertGreaterThanOrEqual(gr90.x, MapProjection.wholeMapBounds.minX)
        XCTAssertGreaterThanOrEqual(gr90.y, MapProjection.wholeMapBounds.minY)
        XCTAssertLessThanOrEqual(piraeus.x, MapProjection.wholeMapBounds.maxX)
        XCTAssertLessThanOrEqual(piraeus.y, MapProjection.wholeMapBounds.maxY)
    }

    func testDecodeRingAndPointResolutionRespectsUnknownProvenance() {
        let decoded = MapDataLoader.decodeRing([100, 200, 10, -20, 5, 5], scale: 2)
        XCTAssertEqual(decoded, [50, 100, 55, 90, 57.5, 92.5])

        let points = MapPointsFile(
            formatVersion: 1,
            version: "2026.12.30-1",
            points: [
                "u-1": (lat: 59.33, lon: 18.06, origin: .official),
                "u-unk": (lat: 59.33, lon: 18.06, origin: .official),
                "u-site": (lat: 60.39, lon: 5.32, origin: .townOrSite),
            ]
        )

        let unk = MapDataLoader.resolveInscriptionPoint(
            id: "u-unk",
            findPlace: MapFindPlace(unknownProvenance: true, coordinates: MapCoordinate(lat: 55.0, lon: 10.0)),
            pointsData: points
        )
        XCTAssertNil(unk, "unknownProvenance must never receive a point")

        let embedded = MapDataLoader.resolveInscriptionPoint(
            id: "u-1",
            findPlace: MapFindPlace(coordinates: MapCoordinate(lat: 54.99, lon: -3.41)),
            pointsData: points
        )
        XCTAssertEqual(embedded?.lat, 54.99)
        XCTAssertEqual(embedded?.lon, -3.41)
        XCTAssertEqual(embedded?.origin, .official)

        let site = MapDataLoader.resolveInscriptionPoint(
            id: "u-site",
            findPlace: MapFindPlace(place: "Bergen"),
            pointsData: points
        )
        XCTAssertEqual(site?.origin, .townOrSite)
    }

    func testAllWebsiteParityFilterCases() throws {
        let fixture = try loadGolden()
        let inputs = toInputs(fixture)
        let prepared = InscriptionsFilterEngine.prepareInscriptions(
            inputs,
            facets: fixture.facets,
            photoIds: Set(fixture.photoIds)
        )
        let wordSet = Set(fixture.wordIds)
        XCTAssertGreaterThanOrEqual(fixture.filterCases.count, 12)

        for tc in fixture.filterCases {
            let age = MapAgeFilter(rawValue: tc.age) ?? .all
            let state = InscriptionsFilterState(
                age: age,
                regions: tc.regions,
                objects: tc.objects,
                materials: tc.materials,
                runes: tc.runes,
                more: tc.more,
                query: tc.q,
                word: tc.word
            )
            let result = InscriptionsFilterEngine.evaluate(
                prepared: prepared,
                state: state,
                wordIds: tc.word != nil ? wordSet : nil
            )
            XCTAssertEqual(result.filtered.count, tc.expectedCount, "\(tc.name) count")
            XCTAssertEqual(result.filtered.map(\.id), tc.expectedIds, "\(tc.name) ids")
            var actualAgeCounts: [String: Int] = [:]
            for (k, v) in result.counts.age { actualAgeCounts[k.rawValue] = v }
            XCTAssertEqual(actualAgeCounts, tc.expectedAgeCounts, "\(tc.name) age counts")
            XCTAssertEqual(result.counts.region, tc.expectedRegionCounts, "\(tc.name) region counts")
            XCTAssertEqual(result.counts.object, tc.expectedObjectCounts, "\(tc.name) object counts")
            XCTAssertEqual(result.counts.material, tc.expectedMaterialCounts, "\(tc.name) material counts")
            XCTAssertEqual(result.counts.runes, tc.expectedRunesCounts, "\(tc.name) runes counts")
            XCTAssertEqual(result.counts.more, tc.expectedMoreCounts, "\(tc.name) more counts")
        }
    }

    func testReviewEdgeCasesRoundingTieBreaksFallbackAndSafety() {
        // 1) JS toFixed(4) boundary rounding
        XCTAssertEqual(MapClustering.spotKeyForCoords(lat: 59.12345, lon: 63.42785), "59.1234,63.4278")

        // 2) Deterministic first-inserted label tie-break
        let pt = MapProjection.projectLonLat(lon: 18.06, lat: 59.33)
        let tied = [
            MapInscriptionInput(id: "t1", signum: "U 1", corpus: "viking-age", findPlace: MapFindPlace(place: "Alpha")),
            MapInscriptionInput(id: "t2", signum: "U 2", corpus: "viking-age", findPlace: MapFindPlace(place: "Delta")),
            MapInscriptionInput(id: "t3", signum: "U 3", corpus: "viking-age", findPlace: MapFindPlace(place: "Gamma")),
        ]
        let tiedPts = Dictionary(uniqueKeysWithValues: tied.map { ($0.id, ResolvedInscriptionPoint(lat: 59.33, lon: 18.06, x: pt.x, y: pt.y, origin: .official)) })
        for _ in 0..<10 {
            let spots = MapClustering.groupIntoSpots(activeInscriptions: tied, pointsById: tiedPts)
            XCTAssertEqual(spots.first?.placeLabel, "Alpha")
        }

        // 3) Nearby tie-break matches JS localeCompare (U 10 < U 100 < U 11 < U 2)
        let selfPt = ResolvedInscriptionPoint(lat: 59.33, lon: 18.06, x: pt.x, y: pt.y, origin: .official)
        let sameSpot = [
            MapInscriptionInput(id: "self", signum: "U 1", corpus: "viking-age", findPlace: MapFindPlace(place: "Site")),
            MapInscriptionInput(id: "a", signum: "U 2", corpus: "viking-age", findPlace: MapFindPlace(place: "Site")),
            MapInscriptionInput(id: "b", signum: "U 10", corpus: "viking-age", findPlace: MapFindPlace(place: "Site")),
            MapInscriptionInput(id: "c", signum: "U 100", corpus: "viking-age", findPlace: MapFindPlace(place: "Site")),
            MapInscriptionInput(id: "d", signum: "U 11", corpus: "viking-age", findPlace: MapFindPlace(place: "Site")),
        ]
        let samePts = Dictionary(uniqueKeysWithValues: sameSpot.map { ($0.id, selfPt) })
        let near = MapNearby.findNearby(selfId: "self", selfPoint: selfPt, candidates: sameSpot, pointsById: samePts, limit: 4)
        XCTAssertEqual(near.map(\.inscription.signum), ["U 10", "U 100", "U 11", "U 2"])

        // 4) Negative facet indices never crash and fall back safely; missing facet uses fallback country map
        let badFacets = InscriptionsFacetsFile(
            format: 1,
            regions: ["sweden"],
            subregions: [""],
            objects: ["runestones"],
            materials: ["stone"],
            entries: ["neg": [-1, -1, -1, -1, 0]]
        )
        let edgeInputs = [
            MapInscriptionInput(id: "neg", signum: "X 1", corpus: "viking-age", findPlace: MapFindPlace(country: "EE")),
            MapInscriptionInput(id: "ee", signum: "X 2", corpus: "viking-age", findPlace: MapFindPlace(country: "EE")),
            MapInscriptionInput(id: "by", signum: "X 3", corpus: "viking-age", findPlace: MapFindPlace(country: "BY")),
        ]
        let prepared = InscriptionsFilterEngine.prepareInscriptions(edgeInputs, facets: badFacets)
        XCTAssertEqual(prepared[0].region, "not-known")
        XCTAssertEqual(prepared[0].object, "other")
        XCTAssertEqual(prepared[0].material, "other")
        XCTAssertEqual(prepared[1].region, "elsewhere")
        XCTAssertTrue(prepared[1].haystack.contains("estonia"))
        XCTAssertTrue(prepared[2].haystack.contains("belarus"))

        // 5) Empty word: "" is treated as no filter
        let emptyWord = InscriptionsFilterEngine.evaluate(
            prepared: prepared,
            state: InscriptionsFilterState(word: "")
        )
        XCTAssertEqual(emptyWord.filtered.count, 3)

        // 6) subregionsByMain and parent-plus-child region evaluation
        let subFacets = InscriptionsFacetsFile(
            format: 1,
            regions: ["sweden", "norway"],
            subregions: ["", "Uppland", "Gotland"],
            objects: ["runestones", "other"],
            materials: ["stone", "other"],
            entries: [
                "u1": [0, 1, 0, 0, 0],
                "g1": [0, 2, 1, 1, 0],
            ]
        )
        let subPrep = InscriptionsFilterEngine.prepareInscriptions([
            MapInscriptionInput(id: "u1", signum: "U 1", corpus: "viking-age", findPlace: MapFindPlace(country: "SE")),
            MapInscriptionInput(id: "g1", signum: "G 1", corpus: "viking-age", findPlace: MapFindPlace(country: "SE")),
        ], facets: subFacets)
        let subRes = InscriptionsFilterEngine.evaluate(prepared: subPrep, state: InscriptionsFilterState(regions: ["sweden", "sweden/uppland"]))
        XCTAssertEqual(subRes.counts.subregionsByMain["sweden"]?.count, 2)
        XCTAssertEqual(subRes.filtered.count, 2)

        // 7) Object/Material sortedChoices puts "other" last, then count desc, then label asc
        let sortedObj = InscriptionsFilterEngine.sortedChoices(
            for: .object,
            choices: [
                MapFacetChoice(id: "other", label: "Other"),
                MapFacetChoice(id: "sticks", label: "Sticks and tags"),
                MapFacetChoice(id: "runestones", label: "Runestones"),
            ],
            counts: InscriptionsFacetCounts(object: ["other": 99, "sticks": 10, "runestones": 10])
        )
        XCTAssertEqual(sortedObj.map(\.id), ["runestones", "sticks", "other"])

        // 8) Fast outline decoder handles huge integer overflow gracefully by falling back to JSONDecoder
        let huge = Data(#"{"format_version":1,"projection":{"p1":50,"p2":62,"p0":56,"l0":11,"k":6000},"scale":2,"bounds":[0,0,10,10],"land":[[999999999999999999999999999999,0,1,1,2,0]],"lakes":[]}"#.utf8)
        XCTAssertNoThrow(try MapDataLoader.loadOutlineGeometry(from: huge))
    }

    func testRegionParentChildNarrowingAndHidingSingleChoiceGroups() {
        var state = InscriptionsFilterState(regions: ["sweden"])
        state.toggle(.region, value: "sweden/uppland")
        XCTAssertEqual(state.regions, ["sweden/uppland"], "Selecting child should drop parent")
        state.toggle(.region, value: "sweden")
        XCTAssertEqual(state.regions, ["sweden"], "Selecting parent should drop children")

        // Proto-Germanic-like subset with only Elder Futhark should hide Runes group.
        let pgOnly = [
            MapInscriptionInput(id: "p-1", signum: "DR 12", corpus: "scandinavia", findPlace: MapFindPlace(country: "DK")),
            MapInscriptionInput(id: "p-2", signum: "N KJ72", corpus: "scandinavia", findPlace: MapFindPlace(country: "NO")),
        ]
        let facets = InscriptionsFacetsFile(
            format: 1,
            regions: ["denmark", "norway"],
            subregions: [""],
            objects: ["runestones", "weapons"],
            materials: ["stone", "gold"],
            entries: [
                "p-1": [0, 0, 1, 1, 0],
                "p-2": [1, 0, 0, 0, 0],
            ]
        )
        let prepared = InscriptionsFilterEngine.prepareInscriptions(pgOnly, facets: facets, photoIds: ["p-1"])
        let groups = InscriptionsFilterEngine.visibleFacetGroups(in: prepared, hidePhotoInMore: true)
        XCTAssertFalse(groups.contains(.runes), "Runes group with only Elder Futhark must be hidden")
        XCTAssertTrue(groups.contains(.region))
        XCTAssertTrue(groups.contains(.object))
        XCTAssertTrue(groups.contains(.material))
        let moreChoices = InscriptionsFilterEngine.availableChoices(in: prepared, group: .more, hidePhotoInMore: true)
        XCTAssertFalse(moreChoices.contains { $0.id == "photo" })
    }

    func testClusteringHitTestAndLabelExclusionRects() {
        let ptA = MapProjection.projectLonLat(lon: 18.06, lat: 59.33)
        let insA = MapInscriptionInput(id: "a", signum: "U 1", corpus: "viking-age", findPlace: MapFindPlace(place: "Stockholm"))
        let insB = MapInscriptionInput(id: "b", signum: "U 2", corpus: "viking-age", findPlace: MapFindPlace(place: "Stockholm"))
        let spots = MapClustering.groupIntoSpots(
            activeInscriptions: [insA, insB],
            pointsById: [
                "a": ResolvedInscriptionPoint(lat: 59.33, lon: 18.06, x: ptA.x, y: ptA.y, origin: .townOrSite),
                "b": ResolvedInscriptionPoint(lat: 59.33, lon: 18.06, x: ptA.x, y: ptA.y, origin: .townOrSite),
            ]
        )
        XCTAssertEqual(spots.count, 1)
        XCTAssertTrue(spots[0].allPlacedBySite)
        XCTAssertEqual(spots[0].activeIds.count, 2)

        let cam = MapCamera(cx: ptA.x, cy: ptA.y, zoom: 1.5)
        let screen = MapProjection.mapToScreen(x: ptA.x, y: ptA.y, camera: cam, width: 400, height: 400)
        // Touch within 22 pt hits the spot; outside 22 pt misses.
        XCTAssertNotNil(
            MapClustering.hitTestSpot(at: CGPoint(x: screen.x + 18, y: screen.y), spots: spots, camera: cam, width: 400, height: 400, maxDistancePt: 22)
        )
        XCTAssertNil(
            MapClustering.hitTestSpot(at: CGPoint(x: screen.x + 30, y: screen.y), spots: spots, camera: cam, width: 400, height: 400, maxDistancePt: 22)
        )

        // Excluded rect covering the whole top-right corner suppresses labels there.
        let labels = MapClustering.layoutMapLabels(
            spots: spots,
            camera: cam,
            width: 400,
            height: 400,
            excludedRects: [CGRect(x: 0, y: 0, width: 400, height: 400)]
        )
        XCTAssertTrue(labels.isEmpty)
    }

    func testNearbyFindsExcludesSelfAndUnknownProvenance() {
        func mk(_ id: String, _ signum: String, _ unk: Bool = false) -> MapInscriptionInput {
            MapInscriptionInput(id: id, signum: signum, corpus: "viking-age", findPlace: MapFindPlace(place: signum, unknownProvenance: unk))
        }
        func pt(_ lon: Double, _ lat: Double) -> ResolvedInscriptionPoint {
            let xy = MapProjection.projectLonLat(lon: lon, lat: lat)
            return ResolvedInscriptionPoint(lat: lat, lon: lon, x: xy.x, y: xy.y, origin: .official)
        }
        let selfPt = pt(18.1, 59.6)
        let items = [mk("self", "U 344"), mk("n1", "U 1"), mk("n2", "U 2"), mk("n3", "U 3"), mk("n4", "U 4"), mk("far", "U 5"), mk("unk", "U 6", true), mk("none", "U 7")]
        let pts: [String: ResolvedInscriptionPoint] = [
            "self": selfPt, "n1": pt(18.11, 59.6), "n2": pt(18.12, 59.61), "n3": pt(18.15, 59.62), "n4": pt(18.2, 59.65), "far": pt(13.19, 55.7), "unk": pt(18.101, 59.6),
        ]
        let nearby = MapNearby.findNearby(selfId: "self", selfPoint: selfPt, candidates: items, pointsById: pts, limit: 4)
        XCTAssertEqual(nearby.map(\.inscription.id), ["n1", "n2", "n3", "n4"])
    }

    func testCopyStringsForZeroOneAndManyWithoutEmDashes() {
        let strings = [
            WurdaMapCopy.findsInView(0),
            WurdaMapCopy.findsInView(1),
            WurdaMapCopy.findsInView(3057),
            WurdaMapCopy.findsHere(1),
            WurdaMapCopy.findsHere(62),
            WurdaMapCopy.showFindsButton(1),
            WurdaMapCopy.showFindsButton(129),
            WurdaMapCopy.missingFromMap(1),
            WurdaMapCopy.missingFromMap(153),
            WurdaMapCopy.wordMapCaption(mapped: 978, total: 980),
            WurdaMapCopy.townOrSiteNote,
            WurdaMapCopy.unknownSpotNote,
            WurdaMapCopy.noInscriptionsMatch,
        ]
        XCTAssertEqual(WurdaMapCopy.findsInView(3057), "3,057 finds in view")
        XCTAssertEqual(WurdaMapCopy.missingFromMap(1), "1 find is not on the map, because we don't know exactly where it was found.")
        XCTAssertEqual(WurdaMapCopy.missingFromMap(153), "153 finds are not on the map, because we don't know exactly where they were found.")
        for s in strings {
            XCTAssertFalse(s.contains("—"), "Copy must not contain em dashes: \(s)")
        }
    }

    func testFitBoundsAndVisibleBoundsRespectBottomInset() {
        let width = 390.0
        let height = 600.0
        let padding = 28.0
        let inset = 104.0
        let bounds = MapBounds(minX: -200, minY: -500, maxX: 400, maxY: 600)

        let camNoInset = MapProjection.fitBoundsToCamera(
            bounds: bounds,
            width: width,
            height: height,
            paddingPx: padding
        )
        let visNoInsetDefault = MapProjection.visibleMapBounds(camera: camNoInset, width: width, height: height)
        let visNoInsetZero = MapProjection.visibleMapBounds(camera: camNoInset, width: width, height: height, bottomInset: 0)
        XCTAssertEqual(visNoInsetDefault, visNoInsetZero)

        let cam = MapProjection.fitBoundsToCamera(
            bounds: bounds,
            width: width,
            height: height,
            paddingPx: padding,
            bottomInset: inset
        )
        let topPt = MapProjection.mapToScreen(x: bounds.minX, y: bounds.minY, camera: cam, width: width, height: height)
        let bottomPt = MapProjection.mapToScreen(x: bounds.maxX, y: bounds.maxY, camera: cam, width: width, height: height)
        let midPt = MapProjection.mapToScreen(
            x: (bounds.minX + bounds.maxX) / 2.0,
            y: (bounds.minY + bounds.maxY) / 2.0,
            camera: cam,
            width: width,
            height: height
        )

        XCTAssertGreaterThanOrEqual(topPt.y, padding - 0.01)
        XCTAssertLessThanOrEqual(bottomPt.y, height - inset - padding + 0.01)
        XCTAssertEqual(midPt.y, (height - inset) / 2.0, accuracy: 0.01)

        let vis = MapProjection.visibleMapBounds(camera: cam, width: width, height: height, bottomInset: inset)
        XCTAssertGreaterThanOrEqual(bounds.minY, vis.minY - 0.01)
        XCTAssertLessThanOrEqual(bounds.maxY, vis.maxY + 0.01)

        // Points just above the closed sheet are included; points behind it are excluded.
        let justAbove = MapProjection.screenToMap(sx: width / 2.0, sy: height - inset - 1.0, camera: cam, width: width, height: height)
        let behindSheet = MapProjection.screenToMap(sx: width / 2.0, sy: height - inset + 1.0, camera: cam, width: width, height: height)
        XCTAssertLessThanOrEqual(justAbove.y, vis.maxY)
        XCTAssertGreaterThan(behindSheet.y, vis.maxY)

        // Also handle bottomInset larger than half the viewport height cleanly.
        let largeInset = 360.0
        let visLarge = MapProjection.visibleMapBounds(camera: cam, width: width, height: height, bottomInset: largeInset)
        let aboveLarge = MapProjection.screenToMap(sx: width / 2.0, sy: height - largeInset - 1.0, camera: cam, width: width, height: height)
        let behindLarge = MapProjection.screenToMap(sx: width / 2.0, sy: height - largeInset + 1.0, camera: cam, width: width, height: height)
        XCTAssertLessThan(visLarge.maxY, cam.cy)
        XCTAssertLessThanOrEqual(aboveLarge.y, visLarge.maxY)
        XCTAssertGreaterThan(behindLarge.y, visLarge.maxY)
    }
}
