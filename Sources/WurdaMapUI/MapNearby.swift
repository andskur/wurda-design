import Foundation

/// Nearby-find lookup matching `wurda-web/src/lib/mapNearby.ts`.
public enum MapNearby {
    /// Return up to `limit` mapped inscriptions closest to `selfPoint` in projected space,
    /// excluding `selfId` and any record marked `unknownProvenance` or without a resolved point.
    public static func findNearby(
        selfId: String,
        selfPoint: ResolvedInscriptionPoint?,
        candidates: [MapInscriptionInput],
        pointsById: [String: ResolvedInscriptionPoint],
        limit: Int = 4
    ) -> [NearbyMapFind] {
        guard let selfPoint, limit > 0 else { return [] }
        var ranked: [(distSq: Double, find: NearbyMapFind)] = []
        for ins in candidates {
            if ins.id == selfId { continue }
            if ins.findPlace.unknownProvenance { continue }
            guard let pt = pointsById[ins.id] else { continue }
            let dx = pt.x - selfPoint.x
            let dy = pt.y - selfPoint.y
            ranked.append((distSq: dx * dx + dy * dy, find: NearbyMapFind(inscription: ins, point: pt)))
        }
        ranked.sort { a, b in
            if a.distSq != b.distSq { return a.distSq < b.distSq }
            return a.find.inscription.signum.localizedStandardCompare(b.find.inscription.signum) == .orderedAscending
        }
        return ranked.prefix(limit).map(\.find)
    }
}
