import Foundation

/// Age grouping matching `wurda-web/src/lib/inscriptionsFilter.ts`.
public enum MapAgeFilter: String, CaseIterable, Sendable, Hashable {
    case all
    case early
    case angloSaxon = "anglo-saxon"
    case viking
    case medieval

    public static func forCorpus(_ corpus: String) -> MapAgeFilter? {
        switch corpus {
        case "scandinavia", "continental": return .early
        case "old-english": return .angloSaxon
        case "viking-age": return .viking
        case "medieval", "gotland-medieval": return .medieval
        default: return nil
        }
    }
}

/// Facet group keys matching the website filter sheet.
public enum MapFacetGroup: String, CaseIterable, Sendable, Hashable {
    case region
    case object
    case material
    case runes
    case more

    public var title: String {
        switch self {
        case .region: return "Region"
        case .object: return "Object"
        case .material: return "Material"
        case .runes: return "Runes"
        case .more: return "More"
        }
    }
}

/// Choice definition for a filter chip/pill.
public struct MapFacetChoice: Identifiable, Sendable, Equatable {
    public let id: String
    public let label: String
    public let indent: Bool
    public let hint: String?

    public init(id: String, label: String, indent: Bool = false, hint: String? = nil) {
        self.id = id
        self.label = label
        self.indent = indent
        self.hint = hint
    }
}

/// Multi-facet filter state shared between List and Map views.
public struct InscriptionsFilterState: Sendable, Equatable {
    public var age: MapAgeFilter
    public var regions: [String]
    public var objects: [String]
    public var materials: [String]
    public var runes: [String]
    public var more: [String]
    public var query: String
    public var word: String?

    public init(
        age: MapAgeFilter = .all,
        regions: [String] = [],
        objects: [String] = [],
        materials: [String] = [],
        runes: [String] = [],
        more: [String] = [],
        query: String = "",
        word: String? = nil
    ) {
        self.age = age
        self.regions = regions
        self.objects = objects
        self.materials = materials
        self.runes = runes
        self.more = more
        self.query = query
        self.word = word
    }

    /// Number of selected choices inside the Filters panel.
    public var selectedFacetCount: Int {
        regions.count + objects.count + materials.count + runes.count + more.count
    }

    public mutating func clearFacets(keepingPhoto: Bool = true) {
        regions.removeAll()
        objects.removeAll()
        materials.removeAll()
        runes.removeAll()
        if keepingPhoto {
            more = more.filter { $0 == "photo" }
        } else {
            more.removeAll()
        }
    }

    public mutating func toggle(_ group: MapFacetGroup, value: String) {
        switch group {
        case .region:
            regions = InscriptionsFilterEngine.toggleRegionSelection(regions, value: value)
        case .object:
            objects = InscriptionsFilterEngine.toggleSelection(objects, value: value)
        case .material:
            materials = InscriptionsFilterEngine.toggleSelection(materials, value: value)
        case .runes:
            runes = InscriptionsFilterEngine.toggleSelection(runes, value: value)
        case .more:
            more = InscriptionsFilterEngine.toggleSelection(more, value: value)
        }
    }

    public func selectedValues(for group: MapFacetGroup) -> [String] {
        switch group {
        case .region: return regions
        case .object: return objects
        case .material: return materials
        case .runes: return runes
        case .more: return more
        }
    }
}

/// Second-level region count entry (e.g. Swedish province, Norwegian county, Danish region, country).
public struct MapSubregionCount: Identifiable, Sendable, Equatable {
    public var id: String { key }
    public let key: String
    public let label: String
    public let count: Int

    public init(key: String, label: String, count: Int) {
        self.key = key
        self.label = label
        self.count = count
    }
}

/// Disjunctive counts for Region/Object/Material/Runes and conjunctive counts for More.
public struct InscriptionsFacetCounts: Sendable, Equatable {
    public var age: [MapAgeFilter: Int]
    public var region: [String: Int]
    public var subregionsByMain: [String: [MapSubregionCount]]
    public var object: [String: Int]
    public var material: [String: Int]
    public var runes: [String: Int]
    public var more: [String: Int]

    public init(
        age: [MapAgeFilter: Int] = [:],
        region: [String: Int] = [:],
        subregionsByMain: [String: [MapSubregionCount]] = [:],
        object: [String: Int] = [:],
        material: [String: Int] = [:],
        runes: [String: Int] = [:],
        more: [String: Int] = [:]
    ) {
        self.age = age
        self.region = region
        self.subregionsByMain = subregionsByMain
        self.object = object
        self.material = material
        self.runes = runes
        self.more = more
    }
}

/// Pre-indexed inscription entry for fast (< 100 ms on 6,690+ finds) filter evaluation.
public struct PreparedMapInscription: Sendable {
    public let input: MapInscriptionInput
    public let age: MapAgeFilter?
    public let region: String
    public let subregionKey: String
    public let subregionName: String
    public let object: String
    public let material: String
    public let runeMask: Int
    public let moreMask: Int
    public let haystack: String
}

/// Result of evaluating filters against a prepared corpus.
public struct InscriptionsFilterResult: Sendable {
    public let nonAgeMatches: [MapInscriptionInput]
    public let filtered: [MapInscriptionInput]
    public let counts: InscriptionsFacetCounts
}

/// Filter rules and choice tables matching `wurda-web/src/lib/inscriptionsFacets.ts`
/// and `wurda-web/src/lib/inscriptionsFilter.ts`.
public enum InscriptionsFilterEngine {
    public static let runeBitElder = 1
    public static let runeBitAnglo = 2
    public static let runeBitYounger = 4
    public static let runeBitShortTwig = 8
    public static let runeBitStaveless = 16
    public static let runeBitMedieval = 32

    public static let moreBitPhoto = 1
    public static let moreBitWord = 2
    public static let moreBitTranslation = 4
    public static let moreBitLatin = 8
    public static let moreBitLost = 16

    public static let mainRegionChoices: [MapFacetChoice] = [
        MapFacetChoice(id: "sweden", label: "Sweden"),
        MapFacetChoice(id: "norway", label: "Norway"),
        MapFacetChoice(id: "denmark", label: "Denmark"),
        MapFacetChoice(id: "britain-and-ireland", label: "Britain and Ireland"),
        MapFacetChoice(id: "germany", label: "Germany and neighbours"),
        MapFacetChoice(id: "north-atlantic", label: "North Atlantic"),
        MapFacetChoice(id: "eastern-europe", label: "Eastern Europe"),
        MapFacetChoice(id: "elsewhere", label: "Elsewhere"),
        MapFacetChoice(id: "not-known", label: "Not known"),
    ]

    public static let objectGroupChoices: [MapFacetChoice] = [
        MapFacetChoice(id: "runestones", label: "Runestones"),
        MapFacetChoice(id: "sticks", label: "Sticks and tags"),
        MapFacetChoice(id: "churches", label: "Churches"),
        MapFacetChoice(id: "graves", label: "Graves"),
        MapFacetChoice(id: "tools", label: "Tools and household"),
        MapFacetChoice(id: "jewellery", label: "Jewellery and dress"),
        MapFacetChoice(id: "amulets", label: "Amulets and plates"),
        MapFacetChoice(id: "bracteates", label: "Bracteates and medallions"),
        MapFacetChoice(id: "coins", label: "Coins"),
        MapFacetChoice(id: "weapons", label: "Weapons"),
        MapFacetChoice(id: "crosses", label: "Crosses"),
        MapFacetChoice(id: "other", label: "Other"),
    ]

    public static let materialGroupChoices: [MapFacetChoice] = [
        MapFacetChoice(id: "stone", label: "Stone"),
        MapFacetChoice(id: "wood", label: "Wood"),
        MapFacetChoice(id: "bone", label: "Bone, antler and horn"),
        MapFacetChoice(id: "silver", label: "Silver"),
        MapFacetChoice(id: "other-metal", label: "Other metal"),
        MapFacetChoice(id: "plaster", label: "Plaster"),
        MapFacetChoice(id: "gold", label: "Gold"),
        MapFacetChoice(id: "lead", label: "Lead"),
        MapFacetChoice(id: "other", label: "Other or not known"),
    ]

    public static let runeFilterChoices: [MapFacetChoice] = [
        MapFacetChoice(id: "elder-futhark", label: "Elder Futhark"),
        MapFacetChoice(id: "anglo-saxon", label: "Anglo-Saxon runes"),
        MapFacetChoice(id: "younger-futhark", label: "Younger Futhark"),
        MapFacetChoice(id: "short-twig", label: "Short-twig", indent: true, hint: "Named by the source"),
        MapFacetChoice(id: "staveless", label: "Staveless", indent: true, hint: "Named by the source"),
        MapFacetChoice(id: "medieval-runes", label: "Medieval runes"),
    ]

    public static let moreFilterChoices: [MapFacetChoice] = [
        MapFacetChoice(id: "photo", label: "With photo"),
        MapFacetChoice(id: "word", label: "Attests a word"),
        MapFacetChoice(id: "translation", label: "With English translation"),
        MapFacetChoice(id: "latin", label: "Text in Latin"),
        MapFacetChoice(id: "lost", label: "Now lost"),
    ]

    private static let runeSlugToBit: [String: Int] = [
        "elder-futhark": runeBitElder,
        "anglo-saxon": runeBitAnglo,
        "younger-futhark": runeBitYounger,
        "short-twig": runeBitShortTwig,
        "staveless": runeBitStaveless,
        "medieval-runes": runeBitMedieval,
    ]

    private static let moreSlugToBit: [String: Int] = [
        "photo": moreBitPhoto,
        "word": moreBitWord,
        "translation": moreBitTranslation,
        "latin": moreBitLatin,
        "lost": moreBitLost,
    ]

    private static let fallbackCountryRegion: [String: String] = [
        "SE": "sweden", "NO": "norway", "DK": "denmark",
        "GB": "britain-and-ireland", "IE": "britain-and-ireland", "IM": "britain-and-ireland",
        "DE": "germany", "NL": "germany", "FR": "germany",
        "GL": "north-atlantic", "IS": "north-atlantic", "FO": "north-atlantic",
        "RU": "eastern-europe", "UA": "eastern-europe", "LV": "eastern-europe", "PL": "eastern-europe", "FI": "eastern-europe",
        "TR": "elsewhere", "IT": "elsewhere",
    ]

    private static let enLocale = Locale(identifier: "en_US")

    private static let countryNames: [String: String] = [
        "BY": "Belarus", "DE": "Germany", "DK": "Denmark", "EE": "Estonia",
        "FI": "Finland", "FO": "Faroe Islands", "FR": "France", "GB": "United Kingdom",
        "GL": "Greenland", "IE": "Ireland", "IM": "Isle of Man", "IS": "Iceland",
        "IT": "Italy", "LV": "Latvia", "NL": "Netherlands", "NO": "Norway",
        "PL": "Poland", "RU": "Russia", "SE": "Sweden", "TR": "Turkey", "UA": "Ukraine",
    ]

    public static func slugifySubregion(_ name: String) -> String {
        let decomposed = name.decomposedStringWithCanonicalMapping
        let stripped = decomposed.unicodeScalars.filter { scalar in
            !(0x0300...0x036F).contains(scalar.value)
        }
        let lower = String(String.UnicodeScalarView(stripped)).lowercased()
        let replaced = lower.replacingOccurrences(of: #"[^a-z0-9]+"#, with: "-", options: .regularExpression)
        return replaced.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }

    public static func toggleSelection(_ current: [String], value: String) -> [String] {
        if let idx = current.firstIndex(of: value) {
            var next = current
            next.remove(at: idx)
            return next
        }
        return current + [value]
    }

    /// Toggle a region or subregion selection with parent/child narrowing:
    /// choosing `sweden/uppland` removes `sweden`; choosing `sweden` removes all `sweden/*`.
    public static func toggleRegionSelection(_ current: [String], value: String) -> [String] {
        let norm = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if current.contains(norm) {
            return current.filter { $0 != norm }
        }
        var next = current
        if let slash = norm.firstIndex(of: "/") {
            let parent = String(norm[..<slash])
            next.removeAll { $0 == parent }
        } else {
            let prefix = "\(norm)/"
            next.removeAll { $0.hasPrefix(prefix) }
        }
        next.append(norm)
        return next
    }

    public static func prepareInscriptions(
        _ inscriptions: [MapInscriptionInput],
        facets: InscriptionsFacetsFile?,
        photoIds: Set<String>? = nil
    ) -> [PreparedMapInscription] {
        let subSlugs: [String] = facets?.subregions.map { $0.isEmpty ? "" : slugifySubregion($0) } ?? []
        var out: [PreparedMapInscription] = []
        out.reserveCapacity(inscriptions.count)

        for ins in inscriptions {
            let age = MapAgeFilter.forCorpus(ins.corpus)
            let region: String
            var subregionName = ""
            var subregionKey = ""
            var object = "other"
            var material = "other"
            var moreMask = 0

            if let facets, let entry = facets.entries[ins.id], entry.count >= 5 {
                let rIdx = entry[0]
                let sIdx = entry[1]
                let oIdx = entry[2]
                let mIdx = entry[3]
                region = (rIdx >= 0 && rIdx < facets.regions.count) ? facets.regions[rIdx] : "not-known"
                if sIdx >= 0 && sIdx < facets.subregions.count {
                    subregionName = facets.subregions[sIdx]
                    let slug = subSlugs[sIdx]
                    subregionKey = slug.isEmpty ? "" : "\(region)/\(slug)"
                }
                object = (oIdx >= 0 && oIdx < facets.objects.count) ? facets.objects[oIdx] : "other"
                material = (mIdx >= 0 && mIdx < facets.materials.count) ? facets.materials[mIdx] : "other"
                let flags = entry[4]
                if (flags & InscriptionsFacetsFile.flagTranslation) != 0 { moreMask |= moreBitTranslation }
                if (flags & InscriptionsFacetsFile.flagLatin) != 0 { moreMask |= moreBitLatin }
                if (flags & InscriptionsFacetsFile.flagLost) != 0 { moreMask |= moreBitLost }
            } else {
                region = fallbackMainRegion(for: ins)
            }

            if let photoIds, photoIds.contains(ins.id) { moreMask |= moreBitPhoto }
            if ins.attestsCount > 0 { moreMask |= moreBitWord }

            var runeMask = 0
            switch age {
            case .early: runeMask |= runeBitElder
            case .angloSaxon: runeMask |= runeBitAnglo
            case .viking: runeMask |= runeBitYounger
            case .medieval: runeMask |= runeBitMedieval
            case .all, nil: break
            }
            for variant in ins.runeVariant {
                let low = variant.lowercased()
                if low == "short-twig" { runeMask |= runeBitShortTwig }
                else if low == "staveless" { runeMask |= runeBitStaveless }
            }

            let fp = ins.findPlace
            let countryLabel: String = {
                guard let code = fp.country?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(), !code.isEmpty else {
                    return ""
                }
                return countryNames[code] ?? code
            }()

            let parts: [String?] = [
                ins.signum,
                fp.place,
                fp.parish,
                fp.district,
                fp.municipality,
                countryLabel,
                subregionName,
                ins.objectTypeEn,
                ins.titleEn,
                ins.titleDe,
                ins.regionLabel,
                ins.transliteration,
            ]
            let haystack = parts
                .compactMap { s -> String? in
                    guard let s, !s.isEmpty else { return nil }
                    return s
                }
                .joined(separator: " ")
                .lowercased()

            out.append(
                PreparedMapInscription(
                    input: ins,
                    age: age,
                    region: region,
                    subregionKey: subregionKey,
                    subregionName: subregionName,
                    object: object,
                    material: material,
                    runeMask: runeMask,
                    moreMask: moreMask,
                    haystack: haystack
                )
            )
        }
        return out
    }

    private static func fallbackMainRegion(for ins: MapInscriptionInput) -> String {
        if ins.corpus == "continental" { return "germany" }
        if ins.corpus == "old-english" { return "britain-and-ireland" }
        if let code = ins.findPlace.country?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(), !code.isEmpty {
            return fallbackCountryRegion[code] ?? "elsewhere"
        }
        return "not-known"
    }

    /// Evaluate all filters and compute disjunctive counts for Region/Object/Material/Runes
    /// and conjunctive counts for More. Matches `wurda-web/src/lib/inscriptionsFilter.ts`.
    public static func evaluate(
        prepared: [PreparedMapInscription],
        state: InscriptionsFilterState,
        wordIds: Set<String>? = nil,
        agePredicate: ((MapInscriptionInput) -> Bool)? = nil
    ) -> InscriptionsFilterResult {
        let qNorm = state.query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let hasWord = !(state.word ?? "").isEmpty
        let regionSet = state.regions.isEmpty ? nil : Set(state.regions)
        let objectSet = state.objects.isEmpty ? nil : Set(state.objects)
        let materialSet = state.materials.isEmpty ? nil : Set(state.materials)

        var requiredRuneAny = 0
        for r in state.runes { requiredRuneAny |= runeSlugToBit[r] ?? 0 }

        var requiredMoreAll = 0
        for m in state.more { requiredMoreAll |= moreSlugToBit[m] ?? 0 }

        var nonAgeMatches: [MapInscriptionInput] = []
        var filtered: [MapInscriptionInput] = []
        var ageCounts: [MapAgeFilter: Int] = [.all: 0, .early: 0, .angloSaxon: 0, .viking: 0, .medieval: 0]
        var regionCounts: [String: Int] = [:]
        var objectCounts: [String: Int] = [:]
        var materialCounts: [String: Int] = [:]
        var runesCounts: [String: Int] = [:]
        var moreCounts: [String: Int] = [:]
        var subLabels: [String: String] = [:]
        var subCounts: [String: Int] = [:]

        for p in prepared {
            if hasWord && (wordIds == nil || !wordIds!.contains(p.input.id)) { continue }
            if !qNorm.isEmpty && !p.haystack.contains(qNorm) { continue }

            let okReg = regionSet == nil
                || regionSet!.contains(p.region)
                || (!p.subregionKey.isEmpty && regionSet!.contains(p.subregionKey))
            let okObj = objectSet == nil || objectSet!.contains(p.object)
            let okMat = materialSet == nil || materialSet!.contains(p.material)
            let okRun = requiredRuneAny == 0 || (p.runeMask & requiredRuneAny) != 0
            let okMore = requiredMoreAll == 0 || (p.moreMask & requiredMoreAll) == requiredMoreAll

            if okReg && okObj && okMat && okRun && okMore {
                nonAgeMatches.append(p.input)
                ageCounts[.all, default: 0] += 1
                if let age = p.age {
                    ageCounts[age, default: 0] += 1
                }
            }

            let okAge: Bool
            if let agePredicate {
                okAge = agePredicate(p.input)
            } else {
                okAge = state.age == .all || p.age == state.age
            }
            if !okAge { continue }

            if okObj && okMat && okRun && okMore {
                regionCounts[p.region, default: 0] += 1
                if !p.subregionKey.isEmpty {
                    subLabels[p.subregionKey] = p.subregionName
                    subCounts[p.subregionKey, default: 0] += 1
                }
            }
            if okReg && okMat && okRun && okMore {
                objectCounts[p.object, default: 0] += 1
            }
            if okReg && okObj && okRun && okMore {
                materialCounts[p.material, default: 0] += 1
            }
            if okReg && okObj && okMat && okMore {
                if (p.runeMask & runeBitElder) != 0 { runesCounts["elder-futhark", default: 0] += 1 }
                if (p.runeMask & runeBitAnglo) != 0 { runesCounts["anglo-saxon", default: 0] += 1 }
                if (p.runeMask & runeBitYounger) != 0 { runesCounts["younger-futhark", default: 0] += 1 }
                if (p.runeMask & runeBitShortTwig) != 0 { runesCounts["short-twig", default: 0] += 1 }
                if (p.runeMask & runeBitStaveless) != 0 { runesCounts["staveless", default: 0] += 1 }
                if (p.runeMask & runeBitMedieval) != 0 { runesCounts["medieval-runes", default: 0] += 1 }
            }

            if okReg && okObj && okMat && okRun && okMore {
                filtered.append(p.input)
                if (p.moreMask & moreBitPhoto) != 0 { moreCounts["photo", default: 0] += 1 }
                if (p.moreMask & moreBitWord) != 0 { moreCounts["word", default: 0] += 1 }
                if (p.moreMask & moreBitTranslation) != 0 { moreCounts["translation", default: 0] += 1 }
                if (p.moreMask & moreBitLatin) != 0 { moreCounts["latin", default: 0] += 1 }
                if (p.moreMask & moreBitLost) != 0 { moreCounts["lost", default: 0] += 1 }
            }
        }

        var allSubKeys = Set(subCounts.keys)
        for r in state.regions where r.contains("/") {
            allSubKeys.insert(r)
            if subLabels[r] == nil, let slash = r.firstIndex(of: "/") {
                let tail = String(r[r.index(after: slash)...]).replacingOccurrences(of: "-", with: " ")
                subLabels[r] = tail.prefix(1).uppercased() + tail.dropFirst()
            }
        }

        var subregionsByMain: [String: [MapSubregionCount]] = [:]
        for key in allSubKeys {
            guard let slash = key.firstIndex(of: "/") else { continue }
            let main = String(key[..<slash])
            subregionsByMain[main, default: []].append(
                MapSubregionCount(key: key, label: subLabels[key] ?? key, count: subCounts[key] ?? 0)
            )
        }
        for (main, list) in subregionsByMain {
            subregionsByMain[main] = list.sorted { a, b in
                if a.count != b.count { return a.count > b.count }
                return a.label.compare(b.label, options: [], locale: enLocale) == .orderedAscending
            }
        }

        return InscriptionsFilterResult(
            nonAgeMatches: nonAgeMatches,
            filtered: filtered,
            counts: InscriptionsFacetCounts(
                age: ageCounts,
                region: regionCounts,
                subregionsByMain: subregionsByMain,
                object: objectCounts,
                material: materialCounts,
                runes: runesCounts,
                more: moreCounts
            )
        )
    }

    /// Return the distinct facet choices actually present across an app's corpus,
    /// used to hide filter groups with only one possible choice (e.g. Runes in Proto-Germanic).
    public static func availableChoices(
        in prepared: [PreparedMapInscription],
        group: MapFacetGroup,
        hidePhotoInMore: Bool = true
    ) -> [MapFacetChoice] {
        switch group {
        case .region:
            let present = Set(prepared.map(\.region))
            return mainRegionChoices.filter { present.contains($0.id) }
        case .object:
            let present = Set(prepared.map(\.object))
            return objectGroupChoices.filter { present.contains($0.id) }
        case .material:
            let present = Set(prepared.map(\.material))
            return materialGroupChoices.filter { present.contains($0.id) }
        case .runes:
            var union = 0
            for p in prepared { union |= p.runeMask }
            return runeFilterChoices.filter { choice in
                guard let bit = runeSlugToBit[choice.id] else { return false }
                return (union & bit) != 0
            }
        case .more:
            var union = 0
            for p in prepared { union |= p.moreMask }
            return moreFilterChoices.filter { choice in
                if hidePhotoInMore && choice.id == "photo" { return false }
                guard let bit = moreSlugToBit[choice.id] else { return false }
                return (union & bit) != 0
            }
        }
    }

    /// Sort choices matching `wurda-web/src/components/InscriptionsFilterRow.tsx`:
    /// Object and Material place `"other"` last, then sort by count descending, then label ascending.
    public static func sortedChoices(
        for group: MapFacetGroup,
        choices: [MapFacetChoice],
        counts: InscriptionsFacetCounts
    ) -> [MapFacetChoice] {
        guard group == .object || group == .material else { return choices }
        let table = group == .object ? counts.object : counts.material
        return choices.sorted { a, b in
            let aOther = a.id == "other" ? 1 : 0
            let bOther = b.id == "other" ? 1 : 0
            if aOther != bOther { return aOther < bOther }
            let aCount = table[a.id] ?? 0
            let bCount = table[b.id] ?? 0
            if aCount != bCount { return aCount > bCount }
            return a.label.compare(b.label, options: [], locale: enLocale) == .orderedAscending
        }
    }

    /// Return only facet groups with more than one possible choice in this corpus.
    public static func visibleFacetGroups(
        in prepared: [PreparedMapInscription],
        hidePhotoInMore: Bool = true
    ) -> [MapFacetGroup] {
        MapFacetGroup.allCases.filter {
            availableChoices(in: prepared, group: $0, hidePhotoInMore: hidePhotoInMore).count > 1
        }
    }

    public static func label(for group: MapFacetGroup, id: String, counts: InscriptionsFacetCounts? = nil) -> String {
        switch group {
        case .region:
            if let slash = id.firstIndex(of: "/") {
                let main = String(id[..<slash])
                if let match = counts?.subregionsByMain[main]?.first(where: { $0.key == id }) {
                    return match.label
                }
                let tail = String(id[id.index(after: slash)...]).replacingOccurrences(of: "-", with: " ")
                return tail.prefix(1).uppercased() + tail.dropFirst()
            }
            return mainRegionChoices.first(where: { $0.id == id })?.label ?? id
        case .object:
            return objectGroupChoices.first(where: { $0.id == id })?.label ?? id
        case .material:
            return materialGroupChoices.first(where: { $0.id == id })?.label ?? id
        case .runes:
            return runeFilterChoices.first(where: { $0.id == id })?.label ?? id
        case .more:
            return moreFilterChoices.first(where: { $0.id == id })?.label ?? id
        }
    }
}

/// Plain, short English interface strings without em dashes.
public enum WurdaMapCopy {
    private static let formatter: NumberFormatter = {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US")
        f.numberStyle = .decimal
        return f
    }()

    public static func number(_ value: Int) -> String {
        formatter.string(from: NSNumber(value: value)) ?? String(value)
    }

    public static func findsInView(_ count: Int) -> String {
        if count == 0 { return "No finds in view" }
        if count == 1 { return "1 find in view" }
        return "\(number(count)) finds in view"
    }

    public static func findsHere(_ count: Int) -> String {
        if count == 1 { return "1 find here" }
        return "\(number(count)) finds here"
    }

    public static func showFindsButton(_ count: Int) -> String {
        if count == 1 { return "Show 1 find" }
        return "Show \(number(count)) finds"
    }

    public static func missingFromMap(_ count: Int) -> String {
        if count == 1 {
            return "1 find is not on the map, because we don't know exactly where it was found."
        }
        return "\(number(count)) finds are not on the map, because we don't know exactly where they were found."
    }

    public static func wordMapCaption(mapped: Int, total: Int) -> String {
        if total <= 1 {
            return "\(number(mapped)) of \(number(total)) is on the map"
        }
        return "\(number(mapped)) of \(number(total)) are on the map"
    }

    public static let townOrSiteNote = "We know the town or site, not the exact spot."
    public static let unknownSpotNote = "We don't know exactly where it was found."
    public static let noInscriptionsMatch = "No inscriptions match"
    public static let tapToSeeList = "Tap to see the list"
    public static let listFollowsMap = "The list follows the map"
    public static let backToMap = "Back to the map"
    public static let openTheMap = "Open the map"
    public static let seeTheList = "See the list"
    public static let showAllFinds = "Show all finds"
    public static let clearAll = "Clear all"
}
