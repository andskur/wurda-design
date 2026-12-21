import SwiftUI
import WurdaDesign

#if canImport(UIKit) && !os(watchOS)
import UIKit
#endif

public enum WurdaTab: String, CaseIterable, Identifiable, Sendable {
    case search = "Search"
    case runes = "Runes"
    case verse = "Verse"
    case saved = "Saved"
    case more = "More"

    public var id: String { rawValue }

    public var systemImage: String {
        switch self {
        case .search: return "magnifyingglass"
        case .runes: return "character.textbox"
        case .verse: return "text.alignleft"
        case .saved: return "bookmark"
        case .more: return "ellipsis.circle"
        }
    }
}

public enum WurdaNavigationAppearance {
    /// Applies Wurda surface, border, and accent tokens to native navigation and tab bars.
    @MainActor
    public static func apply() {
        #if canImport(UIKit) && !os(watchOS)
        let surface = UIColor(named: WurdaColorTokens.bgSurface.assetName, in: WurdaColor.bundle, compatibleWith: nil)
        let border = UIColor(named: WurdaColorTokens.border.assetName, in: WurdaColor.bundle, compatibleWith: nil)
        let accent = UIColor(named: WurdaColorTokens.accent.assetName, in: WurdaColor.bundle, compatibleWith: nil)
        let muted = UIColor(named: WurdaColorTokens.textMuted.assetName, in: WurdaColor.bundle, compatibleWith: nil)
        let primary = UIColor(named: WurdaColorTokens.textPrimary.assetName, in: WurdaColor.bundle, compatibleWith: nil)

        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = surface
        nav.shadowColor = border
        if let primary {
            nav.titleTextAttributes = [.foregroundColor: primary]
            nav.largeTitleTextAttributes = [.foregroundColor: primary]
        }
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().tintColor = accent

        let tab = UITabBarAppearance()
        tab.configureWithOpaqueBackground()
        tab.backgroundColor = surface
        tab.shadowColor = border
        tab.stackedLayoutAppearance.selected.iconColor = accent
        tab.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: accent as Any]
        tab.stackedLayoutAppearance.normal.iconColor = muted
        tab.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: muted as Any]
        UITabBar.appearance().standardAppearance = tab
        UITabBar.appearance().scrollEdgeAppearance = tab
        #endif
    }
}
