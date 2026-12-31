import Foundation

/// Nearby-find lookup matching `wurda-web/src/lib/mapNearby.ts`.
public enum MapNearby {
    private static let enLocale = Locale(identifier: "en_US")

    /// Return up to `limit` mapped inscriptions closest to `selfPoint` in projected space,
    /// excluding `selfId` and any record marked `unknownProvenance` or without a resolved point.
    /// Tie-breaks match JavaScript's `localeCompare` (non-numeric collation: U 10 < U 100 < U 11 < U 2).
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
            return a.find.inscription.signum.compare(b.find.inscription.signum, options: [], locale: enLocale) == .orderedAscending
        }
        return ranked.prefix(limit).map(\.find)
    }
}
