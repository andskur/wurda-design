#if os(iOS) || os(macOS)
import SwiftUI
import WurdaDesign

#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

/// Static non-interactive small map for Find pages ("Where it was found")
/// and Word pages ("Carved on"). Never intercepts scrolling or zooming.
public struct WurdaMiniMapView: View {
    public let geometry: MapOutlineGeometry
    public let spots: [MapSpot]
    public let fitBounds: MapBounds
    public let selectedSpotKey: String?
    public let minSpan: Double
    public let paddingPx: Double
    public let accessibilityText: String
    public let onTap: (() -> Void)?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.wurdaAccent) private var wurdaAccent

    public init(
        geometry: MapOutlineGeometry,
        spots: [MapSpot],
        fitBounds: MapBounds,
        selectedSpotKey: String? = nil,
        minSpan: Double = 260,
        paddingPx: Double = 20,
        accessibilityText: String,
        onTap: (() -> Void)? = nil
    ) {
        self.geometry = geometry
        self.spots = spots
        self.fitBounds = fitBounds
        self.selectedSpotKey = selectedSpotKey
        self.minSpan = minSpan
        self.paddingPx = paddingPx
        self.accessibilityText = accessibilityText
        self.onTap = onTap
    }

    private var palette: WurdaMapPalette {
        WurdaMapPalette.resolve(isDark: colorScheme == .dark, accent: wurdaAccent)
    }

    public var body: some View {
        let canvas = MiniMapPlatformView(
            geometry: geometry,
            spots: spots,
            fitBounds: fitBounds,
            selectedSpotKey: selectedSpotKey,
            minSpan: minSpan,
            paddingPx: paddingPx,
            palette: palette
        )
        .allowsHitTesting(false)

        if let onTap {
            Button(action: onTap) {
                canvas
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(accessibilityText)
            .accessibilityHint("Opens the full map.")
        } else {
            canvas
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(accessibilityText)
        }
    }
}

#if os(iOS)
private struct MiniMapPlatformView: UIViewRepresentable {
    let geometry: MapOutlineGeometry
    let spots: [MapSpot]
    let fitBounds: MapBounds
    let selectedSpotKey: String?
    let minSpan: Double
    let paddingPx: Double
    let palette: WurdaMapPalette

    func makeUIView(context: Context) -> MiniMapUIView {
        MiniMapUIView()
    }

    func updateUIView(_ uiView: MiniMapUIView, context: Context) {
        uiView.configure(
            geometry: geometry,
            spots: spots,
            fitBounds: fitBounds,
            selectedSpotKey: selectedSpotKey,
            minSpan: minSpan,
            paddingPx: paddingPx,
            palette: palette
        )
    }
}

private final class MiniMapUIView: UIView {
    private var geometry: MapOutlineGeometry?
    private var spots: [MapSpot] = []
    private var fitBounds: MapBounds = MapProjection.defaultNordicBounds
    private var selectedSpotKey: String?
    private var minSpan: Double = 260
    private var paddingPx: Double = 20
    private var palette: WurdaMapPalette?
    private let baseCache = MapBaseLayerCache()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = true
        contentMode = .redraw
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    func configure(
        geometry: MapOutlineGeometry,
        spots: [MapSpot],
        fitBounds: MapBounds,
        selectedSpotKey: String?,
        minSpan: Double,
        paddingPx: Double,
        palette: WurdaMapPalette
    ) {
        let changed = self.geometry !== geometry || self.palette != palette
        self.geometry = geometry
        self.spots = spots
        self.fitBounds = fitBounds
        self.selectedSpotKey = selectedSpotKey
        self.minSpan = minSpan
        self.paddingPx = paddingPx
        self.palette = palette
        if changed { baseCache.invalidate() }
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext(),
              let geometry,
              let palette,
              bounds.width > 0,
              bounds.height > 0 else { return }
        let cam = MapProjection.clampCameraToBounds(
            camera: MapProjection.fitBoundsToCamera(
                bounds: fitBounds,
                width: Double(bounds.width),
                height: Double(bounds.height),
                paddingPx: paddingPx,
                minSpan: minSpan,
                maxZoom: 24,
                minZoom: 0.08
            ),
            bounds: geometry.bounds,
            width: Double(bounds.width),
            height: Double(bounds.height),
            minZoom: 0.08,
            maxZoom: 24
        )
        let scale = window?.screen.scale ?? traitCollection.displayScale
        MapCanvasRenderer.render(
            in: ctx,
            width: Double(bounds.width),
            height: Double(bounds.height),
            scale: max(1, scale),
            geometry: geometry,
            spots: spots,
            camera: cam,
            palette: palette,
            selectedSpotKey: selectedSpotKey,
            highlightedSpotKey: nil,
            hoveredSpotKey: nil,
            excludedRects: [],
            isMini: true,
            baseCache: baseCache
        )
    }
}
#endif

#if os(macOS)
private struct MiniMapPlatformView: NSViewRepresentable {
    let geometry: MapOutlineGeometry
    let spots: [MapSpot]
    let fitBounds: MapBounds
    let selectedSpotKey: String?
    let minSpan: Double
    let paddingPx: Double
    let palette: WurdaMapPalette

    func makeNSView(context: Context) -> MiniMapNSView {
        MiniMapNSView()
    }

    func updateNSView(_ nsView: MiniMapNSView, context: Context) {
        nsView.configure(
            geometry: geometry,
            spots: spots,
            fitBounds: fitBounds,
            selectedSpotKey: selectedSpotKey,
            minSpan: minSpan,
            paddingPx: paddingPx,
            palette: palette
        )
    }
}

private final class MiniMapNSView: NSView {
    private var geometry: MapOutlineGeometry?
    private var spots: [MapSpot] = []
    private var fitBounds: MapBounds = MapProjection.defaultNordicBounds
    private var selectedSpotKey: String?
    private var minSpan: Double = 260
    private var paddingPx: Double = 20
    private var palette: WurdaMapPalette?
    private let baseCache = MapBaseLayerCache()

    override var isFlipped: Bool { true }

    func configure(
        geometry: MapOutlineGeometry,
        spots: [MapSpot],
        fitBounds: MapBounds,
        selectedSpotKey: String?,
        minSpan: Double,
        paddingPx: Double,
        palette: WurdaMapPalette
    ) {
        let changed = self.geometry !== geometry || self.palette != palette
        self.geometry = geometry
        self.spots = spots
        self.fitBounds = fitBounds
        self.selectedSpotKey = selectedSpotKey
        self.minSpan = minSpan
        self.paddingPx = paddingPx
        self.palette = palette
        if changed { baseCache.invalidate() }
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext,
              let geometry,
              let palette,
              bounds.width > 0,
              bounds.height > 0 else { return }
        let cam = MapProjection.clampCameraToBounds(
            camera: MapProjection.fitBoundsToCamera(
                bounds: fitBounds,
                width: Double(bounds.width),
                height: Double(bounds.height),
                paddingPx: paddingPx,
                minSpan: minSpan,
                maxZoom: 24,
                minZoom: 0.08
            ),
            bounds: geometry.bounds,
            width: Double(bounds.width),
            height: Double(bounds.height),
            minZoom: 0.08,
            maxZoom: 24
        )
        let scale = window?.backingScaleFactor ?? 2.0
        MapCanvasRenderer.render(
            in: ctx,
            width: Double(bounds.width),
            height: Double(bounds.height),
            scale: max(1, scale),
            geometry: geometry,
            spots: spots,
            camera: cam,
            palette: palette,
            selectedSpotKey: selectedSpotKey,
            highlightedSpotKey: nil,
            hoveredSpotKey: nil,
            excludedRects: [],
            isMini: true,
            baseCache: baseCache
        )
    }
}
#endif
#endif
