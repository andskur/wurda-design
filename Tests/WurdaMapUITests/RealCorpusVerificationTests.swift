import CoreGraphics
import Foundation
import XCTest
@testable import WurdaDesign
@testable import WurdaMapUI

/// Opt-in verification against the real 6,690-find corpus, `points.json`, `facets.json`,
/// and `outline.json` generated in scratch space (never committed to MIT `wurda-design`).
/// Run with: `WURDA_REAL_DATA_DIR=/path/to/scratch/part1 swift test --filter RealCorpusVerificationTests`
final class RealCorpusVerificationTests: XCTestCase {
    private struct RealSummaryDTO: Decodable {
        struct FindPlaceDTO: Decodable {
            let place: String?
            let parish: String?
            let district: String?
            let municipality: String?
            let country: String?
            let unknownProvenance: Bool
            let coordinates: MapCoordinate?
        }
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

    private struct RealParityFile: Decodable {
        struct Case: Decodable {
            let name: String
            let age: String
            let regions: [String]
            let objects: [String]
            let materials: [String]
            let runes: [String]
            let more: [String]
            let q: String
            let expectedCount: Int
            let expectedRegionCounts: [String: Int]
            let expectedObjectCounts: [String: Int]
            let expectedMaterialCounts: [String: Int]
            let expectedRunesCounts: [String: Int]
            let expectedMoreCounts: [String: Int]
        }
        let cases: [Case]
    }

    func testRealCorpusCountsParityAndPerformance() throws {
        guard let dir = ProcessInfo.processInfo.environment["WURDA_REAL_DATA_DIR"], !dir.isEmpty else {
            throw XCTSkip("Set WURDA_REAL_DATA_DIR to run full-corpus verification.")
        }
        let root = URL(fileURLWithPath: dir)
        let summariesData = try Data(contentsOf: root.appendingPathComponent("real-summaries.json"))
        let pointsData = try Data(contentsOf: root.appendingPathComponent("points.json"))
        let facetsData = try Data(contentsOf: root.appendingPathComponent("out/facets.json"))
        let outlineData = try Data(contentsOf: root.appendingPathComponent("outline.json"))
        let goldenData = try Data(contentsOf: root.appendingPathComponent("real-parity-golden.json"))

        let dtos = try JSONDecoder().decode([RealSummaryDTO].self, from: summariesData)
        let inputs = dtos.map { dto in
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
        let facets = try MapDataLoader.loadFacets(from: facetsData)

        // 1) Measure first map open with sub-step breakdown (< 500 ms budget)
        let tOpenStart = CFAbsoluteTimeGetCurrent()
        let geometry = try MapDataLoader.loadOutlineGeometry(from: outlineData)
        let tOutline = CFAbsoluteTimeGetCurrent()
        // Verify fast outline loader matches JSONDecoder path bounds exactly.
        let slowOutline = MapDataLoader.buildOutlineGeometry(from: try MapDataLoader.decodeOutlineFile(from: outlineData))
        XCTAssertEqual(geometry.landPath.boundingBoxOfPath, slowOutline.landPath.boundingBoxOfPath)
        XCTAssertEqual(geometry.lakesPath.boundingBoxOfPath, slowOutline.lakesPath.boundingBoxOfPath)

        let tPointsStart = CFAbsoluteTimeGetCurrent()
        let points = try MapDataLoader.loadPoints(from: pointsData)
        let tPoints = CFAbsoluteTimeGetCurrent()
        var pointsById: [String: ResolvedInscriptionPoint] = [:]
        pointsById.reserveCapacity(inputs.count)
        for ins in inputs {
            if let pt = MapDataLoader.resolveInscriptionPoint(id: ins.id, findPlace: ins.findPlace, pointsData: points) {
                pointsById[ins.id] = pt
            }
        }
        let spots = MapClustering.groupIntoSpots(activeInscriptions: inputs, pointsById: pointsById)
        let tGroup = CFAbsoluteTimeGetCurrent()
        let cam = MapProjection.fitBoundsToCamera(bounds: MapProjection.defaultNordicBounds, width: 390, height: 600)
        let cache = MapBaseLayerCache()
        let palette = WurdaMapPalette.resolve(isDark: false, accent: .red)
        let ctx = CGContext(
            data: nil, width: 780, height: 1200, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        )!
        ctx.translateBy(x: 0, y: 1200)
        ctx.scaleBy(x: 2, y: -2)
        MapCanvasRenderer.render(
            in: ctx, width: 390, height: 600, scale: 2,
            geometry: geometry, spots: spots, camera: cam, palette: palette,
            selectedSpotKey: nil, highlightedSpotKey: nil, hoveredSpotKey: nil,
            excludedRects: [], isMini: false, baseCache: cache
        )
        let tFirst = CFAbsoluteTimeGetCurrent()
        let outlineMs = (tOutline - tOpenStart) * 1000.0
        let pointsMs = (tPoints - tPointsStart) * 1000.0
        let groupMs = (tGroup - tPoints) * 1000.0
        let firstRenderMs = (tFirst - tGroup) * 1000.0
        let openMs = outlineMs + pointsMs + groupMs + firstRenderMs
        print(String(format: "PERF first-map-open: %.1f ms (outline=%.1f, points=%.1f, group=%.1f, firstFrame=%.1f)", openMs, outlineMs, pointsMs, groupMs, firstRenderMs))

        // Measure average cached pan frame across 20 frames (blitting cached CGImage + dot sprites)
        let tPanStart = CFAbsoluteTimeGetCurrent()
        for i in 1...20 {
            let panCam = MapCamera(cx: cam.cx + Double(i) * 2.0, cy: cam.cy + Double(i) * 1.5, zoom: cam.zoom)
            MapCanvasRenderer.render(
                in: ctx, width: 390, height: 600, scale: 2,
                geometry: geometry, spots: spots, camera: panCam, palette: palette,
                selectedSpotKey: nil, highlightedSpotKey: nil, hoveredSpotKey: nil,
                excludedRects: [], isMini: false, baseCache: cache
            )
        }
        let panMs = (CFAbsoluteTimeGetCurrent() - tPanStart) * 1000.0 / 20.0
        print(String(format: "PERF cached-pan-frame avg of 20 (6,422 mapped finds): %.2f ms", panMs))

        // Measure iPad 1024x1366 canvas with async base-layer rebuild enabled (no main-thread stall past margin)
        let ipadCtx = CGContext(
            data: nil, width: 2048, height: 2732, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        )!
        ipadCtx.translateBy(x: 0, y: 2732)
        ipadCtx.scaleBy(x: 2, y: -2)
        let ipadCache = MapBaseLayerCache()
        let ipadCam = MapProjection.fitBoundsToCamera(bounds: MapProjection.defaultNordicBounds, width: 1024, height: 1366)
        MapCanvasRenderer.render(
            in: ipadCtx, width: 1024, height: 1366, scale: 2,
            geometry: geometry, spots: spots, camera: ipadCam, palette: palette,
            selectedSpotKey: nil, highlightedSpotKey: nil, hoveredSpotKey: nil,
            excludedRects: [], isMini: false, baseCache: ipadCache, preferAsyncCacheRebuild: true
        )
        let tIpadPan = CFAbsoluteTimeGetCurrent()
        // Pan 500 pt past the adaptive margin in 10 steps; async cache rebuild must keep main thread fast.
        for i in 1...10 {
            let stepCam = MapCamera(cx: ipadCam.cx + Double(i) * 120.0 / ipadCam.zoom, cy: ipadCam.cy, zoom: ipadCam.zoom)
            MapCanvasRenderer.render(
                in: ipadCtx, width: 1024, height: 1366, scale: 2,
                geometry: geometry, spots: spots, camera: stepCam, palette: palette,
                selectedSpotKey: nil, highlightedSpotKey: nil, hoveredSpotKey: nil,
                excludedRects: [], isMini: false, baseCache: ipadCache, preferAsyncCacheRebuild: true
            )
        }
        let ipadPanMs = (CFAbsoluteTimeGetCurrent() - tIpadPan) * 1000.0 / 10.0
        print(String(format: "PERF ipad-1024x1366 async-pan-frame avg of 10 (past margin): %.2f ms", ipadPanMs))

        // 2) Verify exact per-app counts from prompt table
        func verifyCount(_ label: String, corpusFilter: (MapInscriptionInput) -> Bool, expectedTotal: Int, expectedMapped: Int) {
            let subset = inputs.filter(corpusFilter)
            let mapped = subset.filter { pointsById[$0.id] != nil }.count
            XCTAssertEqual(subset.count, expectedTotal, "\(label) total")
            XCTAssertEqual(mapped, expectedMapped, "\(label) mapped")
        }
        verifyCount("Old Norse Viking Age", corpusFilter: { $0.corpus == "viking-age" }, expectedTotal: 3400, expectedMapped: 3247)
        verifyCount("Old Norse Medieval", corpusFilter: { $0.corpus == "medieval" }, expectedTotal: 2462, expectedMapped: 2387)
        verifyCount("Old Norse Gotland", corpusFilter: { $0.corpus == "gotland-medieval" }, expectedTotal: 302, expectedMapped: 300)
        verifyCount("Proto-Germanic", corpusFilter: { $0.corpus == "scandinavia" }, expectedTotal: 278, expectedMapped: 249)
        verifyCount("Runatal", corpusFilter: { _ in true }, expectedTotal: 6690, expectedMapped: 6422)

        // 3) Verify all 16 real-corpus filter combinations against wurda-web & filter latency < 100 ms
        let prepared = InscriptionsFilterEngine.prepareInscriptions(inputs, facets: facets, photoIds: nil)
        let golden = try JSONDecoder().decode(RealParityFile.self, from: goldenData)
        var maxFilterMs = 0.0
        for tc in golden.cases {
            let state = InscriptionsFilterState(
                age: MapAgeFilter(rawValue: tc.age) ?? .all,
                regions: tc.regions,
                objects: tc.objects,
                materials: tc.materials,
                runes: tc.runes,
                more: tc.more,
                query: tc.q
            )
            let t0 = CFAbsoluteTimeGetCurrent()
            let res = InscriptionsFilterEngine.evaluate(prepared: prepared, state: state)
            let dt = (CFAbsoluteTimeGetCurrent() - t0) * 1000.0
            maxFilterMs = max(maxFilterMs, dt)
            XCTAssertEqual(res.filtered.count, tc.expectedCount, "\(tc.name) count")
            XCTAssertEqual(res.counts.region, tc.expectedRegionCounts, "\(tc.name) region counts")
            XCTAssertEqual(res.counts.object, tc.expectedObjectCounts, "\(tc.name) object counts")
            XCTAssertEqual(res.counts.material, tc.expectedMaterialCounts, "\(tc.name) material counts")
            XCTAssertEqual(res.counts.runes, tc.expectedRunesCounts, "\(tc.name) runes counts")
            XCTAssertEqual(res.counts.more, tc.expectedMoreCounts, "\(tc.name) more counts")
            if tc.name == "eastern_europe" {
                let places = res.filtered.compactMap { $0.findPlace.place }
                XCTAssertTrue(places.contains(where: { $0.contains("Staraja Ladoga") }))
                XCTAssertTrue(places.contains(where: { $0.contains("Novgorod") }))
            }
        }
        print(String(format: "PERF max filter evaluate (6,690 finds): %.2f ms", maxFilterMs))
        XCTAssertLessThan(maxFilterMs, 100.0, "Filter evaluation must stay under 100 ms")
    }
}
