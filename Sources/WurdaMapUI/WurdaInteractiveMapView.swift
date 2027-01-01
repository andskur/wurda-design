#if os(iOS) || os(macOS)
import SwiftUI
import WurdaDesign

#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

/// Interactive offline map view with cached land/coast/lakes rendering, pan, pinch-around-fingers,
/// double-tap zoom, + / − buttons (44 pt targets), Mac scroll/trackpad zoom + hover tooltip,
/// VoiceOver summary, and Reduce Motion support.
public struct WurdaInteractiveMapView: View {
    public let geometry: MapOutlineGeometry
    public let spots: [MapSpot]
    public let inscriptionsById: [String: MapInscriptionInput]
    public let fitBounds: MapBounds
    public let fitTrigger: Int
    @Binding public var camera: MapCamera?
    public let selectedSpotKey: String?
    public let highlightedSpotKey: String?
    public let focusSpotKey: String?
    public let focusBottomOffset: CGFloat
    public let fitBottomInset: CGFloat
    public let findsInViewCount: Int
    public let onCameraChange: ((MapCamera, CGSize) -> Void)?
    public let onSelectSpot: ((MapSpot?) -> Void)?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.wurdaAccent) private var wurdaAccent
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var zoomCommand: ZoomCommand?

    struct ZoomCommand: Equatable {
        let id = UUID()
        let factor: Double
    }

    public init(
        geometry: MapOutlineGeometry,
        spots: [MapSpot],
        inscriptionsById: [String: MapInscriptionInput] = [:],
        fitBounds: MapBounds = MapProjection.defaultNordicBounds,
        fitTrigger: Int = 0,
        camera: Binding<MapCamera?> = .constant(nil),
        selectedSpotKey: String? = nil,
        highlightedSpotKey: String? = nil,
        focusSpotKey: String? = nil,
        focusBottomOffset: CGFloat = 0,
        fitBottomInset: CGFloat = 0,
        findsInViewCount: Int = 0,
        onCameraChange: ((MapCamera, CGSize) -> Void)? = nil,
        onSelectSpot: ((MapSpot?) -> Void)? = nil
    ) {
        self.geometry = geometry
        self.spots = spots
        self.inscriptionsById = inscriptionsById
        self.fitBounds = fitBounds
        self.fitTrigger = fitTrigger
        self._camera = camera
        self.selectedSpotKey = selectedSpotKey
        self.highlightedSpotKey = highlightedSpotKey
        self.focusSpotKey = focusSpotKey
        self.focusBottomOffset = focusBottomOffset
        self.fitBottomInset = fitBottomInset
        self.findsInViewCount = findsInViewCount
        self.onCameraChange = onCameraChange
        self.onSelectSpot = onSelectSpot
    }

    private var palette: WurdaMapPalette {
        WurdaMapPalette.resolve(isDark: colorScheme == .dark, accent: wurdaAccent)
    }

    public var body: some View {
        ZStack(alignment: .topTrailing) {
            PlatformInteractiveMapRepresentable(
                geometry: geometry,
                spots: spots,
                inscriptionsById: inscriptionsById,
                fitBounds: fitBounds,
                fitTrigger: fitTrigger,
                camera: $camera,
                selectedSpotKey: selectedSpotKey,
                highlightedSpotKey: highlightedSpotKey,
                focusSpotKey: focusSpotKey,
                focusBottomOffset: focusBottomOffset,
                fitBottomInset: fitBottomInset,
                palette: palette,
                reduceMotion: reduceMotion,
                zoomCommand: zoomCommand,
                onCameraChange: onCameraChange,
                onSelectSpot: onSelectSpot
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Map of inscriptions, \(WurdaMapCopy.findsInView(findsInViewCount))")
            .accessibilityHint("Use the list to browse every find.")

            // Zoom controls (+ / −), 44×44 pt touch targets, excluded from label placement.
            VStack(spacing: 0) {
                Button {
                    zoomCommand = ZoomCommand(factor: 1.6)
                } label: {
                    Text("+")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(WurdaColor.textPrimary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Zoom in")

                Divider()
                    .frame(width: 44)
                    .background(WurdaColor.border)

                Button {
                    zoomCommand = ZoomCommand(factor: 1.0 / 1.6)
                } label: {
                    Text("−")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(WurdaColor.textPrimary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Zoom out")
            }
            .background(WurdaColor.bgCard)
            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .stroke(WurdaColor.border, lineWidth: 1)
            )
            .padding(.top, 10)
            .padding(.trailing, 10)
        }
        .background(Color(cgColor: palette.sea))
        .clipped()
    }
}

// MARK: - Shared Controller Logic

@MainActor
final class InteractiveMapEngine {
    static let minZoom = 0.08
    static let maxZoom = 24.0
    static let controlsExcludedRectMargin: CGFloat = 10
    static let controlsWidth: CGFloat = 48
    static let controlsHeight: CGFloat = 92

    let baseCache = MapBaseLayerCache()
    var geometry: MapOutlineGeometry
    var spots: [MapSpot] = []
    var inscriptionsById: [String: MapInscriptionInput] = [:]
    var palette: WurdaMapPalette
    var selectedSpotKey: String?
    var highlightedSpotKey: String?
    var hoveredSpotKey: String?
    var reduceMotion = false
    var isZoomGestureActive = false
    var fitBottomInset: CGFloat = 0

    var currentCamera = MapCamera(cx: 0, cy: 0, zoom: 0.4)
    var initialized = false
    var lastFitTrigger = -1
    var lastFocusToken: String?
    var lastZoomCommandId: UUID?

    private var animStart: CFTimeInterval = 0
    private var animDuration: CFTimeInterval = 0.26
    private var animFrom = MapCamera(cx: 0, cy: 0, zoom: 0.4)
    private var animTarget: MapCamera?
    private var size: CGSize = .zero

    var onNeedsDisplay: (() -> Void)?
    var onCameraEmitted: ((MapCamera, CGSize) -> Void)?
    var onSelectSpot: ((MapSpot?) -> Void)?

    init(geometry: MapOutlineGeometry, palette: WurdaMapPalette) {
        self.geometry = geometry
        self.palette = palette
    }

    func updateSize(_ newSize: CGSize, fitBounds: MapBounds, fitTrigger: Int, restoredCamera: MapCamera?) {
        guard newSize.width > 0, newSize.height > 0 else { return }
        let sizeChanged = abs(size.width - newSize.width) > 0.5 || abs(size.height - newSize.height) > 0.5
        size = newSize
        if !initialized {
            initialized = true
            lastFitTrigger = fitTrigger
            if let restoredCamera {
                currentCamera = clamp(restoredCamera)
            } else {
                currentCamera = clamp(
                    MapProjection.fitBoundsToCamera(
                        bounds: fitBounds,
                        width: Double(newSize.width),
                        height: Double(newSize.height),
                        paddingPx: 28,
                        minSpan: 260,
                        maxZoom: Self.maxZoom,
                        minZoom: Self.minZoom,
                        bottomInset: Double(fitBottomInset)
                    )
                )
            }
            emitCamera()
            onNeedsDisplay?()
        } else if sizeChanged {
            currentCamera = clamp(currentCamera)
            emitCamera()
            onNeedsDisplay?()
        }
    }

    func handleFitTrigger(fitBounds: MapBounds, fitTrigger: Int) {
        guard initialized, size.width > 0, size.height > 0 else { return }
        guard fitTrigger != lastFitTrigger else { return }
        lastFitTrigger = fitTrigger
        let next = clamp(
            MapProjection.fitBoundsToCamera(
                bounds: fitBounds,
                width: Double(size.width),
                height: Double(size.height),
                paddingPx: 28,
                minSpan: 260,
                maxZoom: Self.maxZoom,
                minZoom: Self.minZoom,
                bottomInset: Double(fitBottomInset)
            )
        )
        flyTo(next)
    }

    func handleFocusSpot(key: String?, bottomOffset: CGFloat) {
        guard let key, bottomOffset > 0, initialized, size.width > 0, size.height > 0 else {
            lastFocusToken = nil
            return
        }
        let token = "\(key)|\(Int(bottomOffset))"
        guard lastFocusToken != token else { return }
        guard let spot = spots.first(where: { $0.key == key }) else { return }
        lastFocusToken = token
        let visibleH = Double(size.height - bottomOffset)
        let pt = MapProjection.mapToScreen(
            x: spot.x,
            y: spot.y,
            camera: currentCamera,
            width: Double(size.width),
            height: Double(size.height)
        )
        let maxVisibleY = max(60.0, visibleH - 28.0)
        if pt.y > maxVisibleY || pt.y < 36.0 {
            let targetY = max(48.0, visibleH * 0.48)
            let shiftMapY = (pt.y - targetY) / currentCamera.zoom
            flyTo(MapCamera(cx: currentCamera.cx, cy: currentCamera.cy + shiftMapY, zoom: currentCamera.zoom))
        }
    }

    func clamp(_ cam: MapCamera) -> MapCamera {
        MapProjection.clampCameraToBounds(
            camera: cam,
            bounds: geometry.bounds,
            width: Double(size.width),
            height: Double(size.height),
            minZoom: Self.minZoom,
            maxZoom: Self.maxZoom
        )
    }

    func cancelAnimation() {
        animTarget = nil
    }

    func flyTo(_ target: MapCamera) {
        let clamped = clamp(target)
        if reduceMotion || size.width <= 0 {
            animTarget = nil
            currentCamera = clamped
            emitCamera()
            onNeedsDisplay?()
            return
        }
        animFrom = currentCamera
        animTarget = clamped
        animStart = CACurrentMediaTime()
        onNeedsDisplay?()
    }

    /// Advance animation if active; returns true while animation is still running.
    func stepAnimation(now: CFTimeInterval = CACurrentMediaTime()) -> Bool {
        guard let target = animTarget else { return false }
        let t = min(1.0, max(0.0, (now - animStart) / animDuration))
        let ease = 1.0 - pow(1.0 - t, 3.0)
        currentCamera = MapCamera(
            cx: animFrom.cx + (target.cx - animFrom.cx) * ease,
            cy: animFrom.cy + (target.cy - animFrom.cy) * ease,
            zoom: animFrom.zoom * pow(target.zoom / animFrom.zoom, ease)
        )
        if t >= 1.0 {
            currentCamera = target
            animTarget = nil
            emitCamera()
            return false
        }
        return true
    }

    func zoom(by factor: Double, around screenPt: CGPoint? = nil, animated: Bool = true) {
        guard size.width > 0, size.height > 0 else { return }
        let anchor = screenPt ?? CGPoint(
            x: size.width / 2.0,
            y: max(20.0, (size.height - fitBottomInset) / 2.0)
        )
        let before = MapProjection.screenToMap(
            sx: Double(anchor.x),
            sy: Double(anchor.y),
            camera: currentCamera,
            width: Double(size.width),
            height: Double(size.height)
        )
        let nextZoom = max(Self.minZoom, min(Self.maxZoom, currentCamera.zoom * factor))
        let next = clamp(
            MapCamera(
                cx: before.x - (Double(anchor.x) - Double(size.width) / 2.0) / nextZoom,
                cy: before.y - (Double(anchor.y) - Double(size.height) / 2.0) / nextZoom,
                zoom: nextZoom
            )
        )
        if animated {
            flyTo(next)
        } else {
            cancelAnimation()
            currentCamera = next
            emitCamera()
            onNeedsDisplay?()
        }
    }

    func pan(by translation: CGSize) {
        cancelAnimation()
        currentCamera = clamp(
            MapCamera(
                cx: currentCamera.cx - Double(translation.width) / currentCamera.zoom,
                cy: currentCamera.cy - Double(translation.height) / currentCamera.zoom,
                zoom: currentCamera.zoom
            )
        )
        onNeedsDisplay?()
    }

    func emitCamera() {
        guard size.width > 0, size.height > 0 else { return }
        onCameraEmitted?(currentCamera, size)
    }

    func excludedRects(bottomInset: CGFloat) -> [CGRect] {
        var rects = [
            CGRect(
                x: size.width - Self.controlsExcludedRectMargin - Self.controlsWidth,
                y: Self.controlsExcludedRectMargin,
                width: Self.controlsWidth + 4,
                height: Self.controlsHeight + 4
            ),
        ]
        if bottomInset > 0 {
            rects.append(CGRect(x: 0, y: size.height - bottomInset, width: size.width, height: bottomInset))
        }
        return rects
    }

    func tooltipText(for spot: MapSpot) -> String {
        let name = MapClustering.spotDisplayName(spot: spot, inscriptionsById: inscriptionsById)
        let count = spot.activeIds.count
        if count == 1 {
            if let ins = inscriptionsById[spot.activeIds[0]] {
                return "\(name), \(ins.signum)"
            }
            return "\(name), 1 find"
        }
        return "\(name), \(WurdaMapCopy.number(count)) finds"
    }
}

// MARK: - iOS UIViewRepresentable

#if os(iOS)
private struct PlatformInteractiveMapRepresentable: UIViewRepresentable {
    let geometry: MapOutlineGeometry
    let spots: [MapSpot]
    let inscriptionsById: [String: MapInscriptionInput]
    let fitBounds: MapBounds
    let fitTrigger: Int
    @Binding var camera: MapCamera?
    let selectedSpotKey: String?
    let highlightedSpotKey: String?
    let focusSpotKey: String?
    let focusBottomOffset: CGFloat
    let fitBottomInset: CGFloat
    let palette: WurdaMapPalette
    let reduceMotion: Bool
    let zoomCommand: WurdaInteractiveMapView.ZoomCommand?
    let onCameraChange: ((MapCamera, CGSize) -> Void)?
    let onSelectSpot: ((MapSpot?) -> Void)?

    func makeUIView(context: Context) -> WurdaMapUIView {
        let view = WurdaMapUIView(geometry: geometry, palette: palette)
        view.engine.onCameraEmitted = { cam, size in
            Task { @MainActor in
                camera = cam
                onCameraChange?(cam, size)
            }
        }
        view.engine.onSelectSpot = onSelectSpot
        return view
    }

    func updateUIView(_ uiView: WurdaMapUIView, context: Context) {
        let e = uiView.engine
        let needsInvalidate = e.palette != palette || e.geometry !== geometry
        e.geometry = geometry
        e.spots = spots
        e.inscriptionsById = inscriptionsById
        e.palette = palette
        e.selectedSpotKey = selectedSpotKey
        e.highlightedSpotKey = highlightedSpotKey
        e.reduceMotion = reduceMotion
        e.onCameraEmitted = { cam, size in
            Task { @MainActor in
                camera = cam
                onCameraChange?(cam, size)
            }
        }
        e.onSelectSpot = onSelectSpot
        e.fitBottomInset = fitBottomInset
        uiView.focusBottomOffset = focusBottomOffset
        uiView.fitBottomInset = fitBottomInset
        if needsInvalidate { e.baseCache.invalidate() }
        uiView.fitBounds = fitBounds
        uiView.fitTrigger = fitTrigger
        uiView.restoredCamera = camera
        e.updateSize(uiView.bounds.size, fitBounds: fitBounds, fitTrigger: fitTrigger, restoredCamera: camera)
        e.handleFitTrigger(fitBounds: fitBounds, fitTrigger: fitTrigger)
        e.handleFocusSpot(key: focusSpotKey, bottomOffset: focusBottomOffset)
        if let cmd = zoomCommand, cmd.id != e.lastZoomCommandId {
            e.lastZoomCommandId = cmd.id
            e.zoom(by: cmd.factor, animated: true)
        }
        uiView.setNeedsDisplay()
    }
}

final class WurdaMapUIView: UIView, UIGestureRecognizerDelegate {
    let engine: InteractiveMapEngine
    var fitBounds: MapBounds = MapProjection.defaultNordicBounds
    var fitTrigger = 0
    var restoredCamera: MapCamera?
    var focusBottomOffset: CGFloat = 0
    var fitBottomInset: CGFloat = 0

    private var lastPanTranslation: CGPoint = .zero
    private var pinchStartZoom: Double = 1
    private var pinchAnchorMap = MapPointXY(x: 0, y: 0)
    private nonisolated(unsafe) var displayLink: CADisplayLink?

    init(geometry: MapOutlineGeometry, palette: WurdaMapPalette) {
        self.engine = InteractiveMapEngine(geometry: geometry, palette: palette)
        super.init(frame: .zero)
        isOpaque = true
        contentMode = .redraw

        engine.onNeedsDisplay = { [weak self] in
            self?.scheduleDisplay()
        }

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        pan.maximumNumberOfTouches = 1
        pan.delegate = self
        addGestureRecognizer(pan)

        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        pinch.delegate = self
        addGestureRecognizer(pinch)

        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        addGestureRecognizer(doubleTap)

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        tap.numberOfTapsRequired = 1
        tap.require(toFail: doubleTap)
        addGestureRecognizer(tap)

        let hover = UIHoverGestureRecognizer(target: self, action: #selector(handleHover(_:)))
        addGestureRecognizer(hover)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    deinit {
        displayLink?.invalidate()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        engine.fitBottomInset = fitBottomInset
        engine.updateSize(bounds.size, fitBounds: fitBounds, fitTrigger: fitTrigger, restoredCamera: restoredCamera)
    }

    private func scheduleDisplay() {
        setNeedsDisplay()
        if displayLink == nil {
            let link = CADisplayLink(target: self, selector: #selector(onTick))
            link.add(to: .main, forMode: .common)
            displayLink = link
        }
    }

    @objc private func onTick() {
        let active = engine.stepAnimation()
        setNeedsDisplay()
        if !active {
            displayLink?.invalidate()
            displayLink = nil
        }
    }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let scale = window?.screen.scale ?? traitCollection.displayScale
        MapCanvasRenderer.render(
            in: ctx,
            width: Double(bounds.width),
            height: Double(bounds.height),
            scale: max(1, scale),
            geometry: engine.geometry,
            spots: engine.spots,
            camera: engine.currentCamera,
            palette: engine.palette,
            selectedSpotKey: engine.selectedSpotKey,
            highlightedSpotKey: engine.highlightedSpotKey,
            hoveredSpotKey: engine.hoveredSpotKey,
            excludedRects: engine.excludedRects(bottomInset: max(focusBottomOffset, fitBottomInset)),
            isMini: false,
            baseCache: engine.baseCache,
            allowStaleZoom: engine.isZoomGestureActive,
            preferAsyncCacheRebuild: true,
            onCacheReady: { [weak self] in
                Task { @MainActor [weak self] in
                    self?.setNeedsDisplay()
                }
            }
        )
    }

    func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
        (g is UIPinchGestureRecognizer && other is UIPanGestureRecognizer)
            || (g is UIPanGestureRecognizer && other is UIPinchGestureRecognizer)
    }

    @objc private func handlePan(_ g: UIPanGestureRecognizer) {
        let t = g.translation(in: self)
        switch g.state {
        case .began:
            lastPanTranslation = .zero
            engine.hoveredSpotKey = nil
        case .changed:
            let dx = t.x - lastPanTranslation.x
            let dy = t.y - lastPanTranslation.y
            lastPanTranslation = t
            engine.pan(by: CGSize(width: dx, height: dy))
        case .ended, .cancelled:
            engine.emitCamera()
        default:
            break
        }
    }

    @objc private func handlePinch(_ g: UIPinchGestureRecognizer) {
        let center = g.location(in: self)
        switch g.state {
        case .began:
            engine.cancelAnimation()
            engine.isZoomGestureActive = true
            pinchStartZoom = engine.currentCamera.zoom
            pinchAnchorMap = MapProjection.screenToMap(
                sx: Double(center.x),
                sy: Double(center.y),
                camera: engine.currentCamera,
                width: Double(bounds.width),
                height: Double(bounds.height)
            )
        case .changed:
            let nextZoom = max(
                InteractiveMapEngine.minZoom,
                min(InteractiveMapEngine.maxZoom, pinchStartZoom * Double(g.scale))
            )
            engine.currentCamera = engine.clamp(
                MapCamera(
                    cx: pinchAnchorMap.x - (Double(center.x) - Double(bounds.width) / 2.0) / nextZoom,
                    cy: pinchAnchorMap.y - (Double(center.y) - Double(bounds.height) / 2.0) / nextZoom,
                    zoom: nextZoom
                )
            )
            setNeedsDisplay()
        case .ended, .cancelled:
            engine.isZoomGestureActive = false
            engine.emitCamera()
            setNeedsDisplay()
        default:
            break
        }
    }

    @objc private func handleDoubleTap(_ g: UITapGestureRecognizer) {
        let pt = g.location(in: self)
        engine.zoom(by: 1.9, around: pt, animated: true)
    }

    @objc private func handleTap(_ g: UITapGestureRecognizer) {
        let pt = g.location(in: self)
        let hit = MapClustering.hitTestSpot(
            at: pt,
            spots: engine.spots,
            camera: engine.currentCamera,
            width: Double(bounds.width),
            height: Double(bounds.height),
            maxDistancePt: 22.0
        )
        engine.onSelectSpot?(hit)
    }

    @objc private func handleHover(_ g: UIHoverGestureRecognizer) {
        switch g.state {
        case .began, .changed:
            let pt = g.location(in: self)
            let hit = MapClustering.hitTestSpot(
                at: pt,
                spots: engine.spots,
                camera: engine.currentCamera,
                width: Double(bounds.width),
                height: Double(bounds.height),
                maxDistancePt: 14.0
            )
            if engine.hoveredSpotKey != hit?.key {
                engine.hoveredSpotKey = hit?.key
                setNeedsDisplay()
            }
        default:
            if engine.hoveredSpotKey != nil {
                engine.hoveredSpotKey = nil
                setNeedsDisplay()
            }
        }
    }
}
#endif

// MARK: - macOS NSViewRepresentable

#if os(macOS)
private struct PlatformInteractiveMapRepresentable: NSViewRepresentable {
    let geometry: MapOutlineGeometry
    let spots: [MapSpot]
    let inscriptionsById: [String: MapInscriptionInput]
    let fitBounds: MapBounds
    let fitTrigger: Int
    @Binding var camera: MapCamera?
    let selectedSpotKey: String?
    let highlightedSpotKey: String?
    let focusSpotKey: String?
    let focusBottomOffset: CGFloat
    let fitBottomInset: CGFloat
    let palette: WurdaMapPalette
    let reduceMotion: Bool
    let zoomCommand: WurdaInteractiveMapView.ZoomCommand?
    let onCameraChange: ((MapCamera, CGSize) -> Void)?
    let onSelectSpot: ((MapSpot?) -> Void)?

    func makeNSView(context: Context) -> WurdaMapNSView {
        let view = WurdaMapNSView(geometry: geometry, palette: palette)
        view.engine.onCameraEmitted = { cam, size in
            Task { @MainActor in
                camera = cam
                onCameraChange?(cam, size)
            }
        }
        view.engine.onSelectSpot = onSelectSpot
        return view
    }

    func updateNSView(_ nsView: WurdaMapNSView, context: Context) {
        let e = nsView.engine
        let needsInvalidate = e.palette != palette || e.geometry !== geometry
        e.geometry = geometry
        e.spots = spots
        e.inscriptionsById = inscriptionsById
        e.palette = palette
        e.selectedSpotKey = selectedSpotKey
        e.highlightedSpotKey = highlightedSpotKey
        e.reduceMotion = reduceMotion
        e.onCameraEmitted = { cam, size in
            Task { @MainActor in
                camera = cam
                onCameraChange?(cam, size)
            }
        }
        e.onSelectSpot = onSelectSpot
        e.fitBottomInset = fitBottomInset
        nsView.focusBottomOffset = focusBottomOffset
        nsView.fitBottomInset = fitBottomInset
        if needsInvalidate { e.baseCache.invalidate() }
        nsView.fitBounds = fitBounds
        nsView.fitTrigger = fitTrigger
        nsView.restoredCamera = camera
        e.updateSize(nsView.bounds.size, fitBounds: fitBounds, fitTrigger: fitTrigger, restoredCamera: camera)
        e.handleFitTrigger(fitBounds: fitBounds, fitTrigger: fitTrigger)
        e.handleFocusSpot(key: focusSpotKey, bottomOffset: focusBottomOffset)
        if let cmd = zoomCommand, cmd.id != e.lastZoomCommandId {
            e.lastZoomCommandId = cmd.id
            e.zoom(by: cmd.factor, animated: true)
        }
        nsView.needsDisplay = true
    }
}

final class WurdaMapNSView: NSView {
    let engine: InteractiveMapEngine
    var fitBounds: MapBounds = MapProjection.defaultNordicBounds
    var fitTrigger = 0
    var restoredCamera: MapCamera?
    var focusBottomOffset: CGFloat = 0
    var fitBottomInset: CGFloat = 0

    private var dragLast: CGPoint?
    private var dragMoved = false
    private var trackingArea: NSTrackingArea?
    private var hoveredPoint: CGPoint?
    private nonisolated(unsafe) var animTimer: Timer?
    private nonisolated(unsafe) var zoomSettleTimer: Timer?

    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }

    init(geometry: MapOutlineGeometry, palette: WurdaMapPalette) {
        self.engine = InteractiveMapEngine(geometry: geometry, palette: palette)
        super.init(frame: .zero)
        engine.onNeedsDisplay = { [weak self] in
            self?.scheduleDisplay()
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    deinit {
        animTimer?.invalidate()
        zoomSettleTimer?.invalidate()
    }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        engine.fitBottomInset = fitBottomInset
        engine.updateSize(newSize, fitBounds: fitBounds, fitTrigger: fitTrigger, restoredCamera: restoredCamera)
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea { removeTrackingArea(trackingArea) }
        let area = NSTrackingArea(
            rect: bounds,
            options: [.activeInKeyWindow, .mouseMoved, .mouseEnteredAndExited, .inVisibleRect],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(area)
        trackingArea = area
    }

    private func scheduleDisplay() {
        needsDisplay = true
        if animTimer == nil {
            animTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] timer in
                guard let self else {
                    timer.invalidate()
                    return
                }
                Task { @MainActor in
                    let active = self.engine.stepAnimation()
                    self.needsDisplay = true
                    if !active {
                        self.animTimer?.invalidate()
                        self.animTimer = nil
                    }
                }
            }
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        let scale = window?.backingScaleFactor ?? 2.0
        MapCanvasRenderer.render(
            in: ctx,
            width: Double(bounds.width),
            height: Double(bounds.height),
            scale: max(1, scale),
            geometry: engine.geometry,
            spots: engine.spots,
            camera: engine.currentCamera,
            palette: engine.palette,
            selectedSpotKey: engine.selectedSpotKey,
            highlightedSpotKey: engine.highlightedSpotKey,
            hoveredSpotKey: engine.hoveredSpotKey,
            excludedRects: engine.excludedRects(bottomInset: max(focusBottomOffset, fitBottomInset)),
            isMini: false,
            baseCache: engine.baseCache,
            allowStaleZoom: engine.isZoomGestureActive,
            preferAsyncCacheRebuild: true,
            onCacheReady: { [weak self] in
                Task { @MainActor [weak self] in
                    self?.needsDisplay = true
                }
            }
        )

        // Draw hover tooltip on Mac anchored to the hovered spot's screen position.
        if let key = engine.hoveredSpotKey,
           let spot = engine.spots.first(where: { $0.key == key }) {
            let pt = MapProjection.mapToScreen(
                x: spot.x,
                y: spot.y,
                camera: engine.currentCamera,
                width: Double(bounds.width),
                height: Double(bounds.height)
            )
            let spotR = MapClustering.spotRadius(activeCount: spot.activeIds.count)
            let text = engine.tooltipText(for: spot)
            let fgColor = NSColor(cgColor: engine.palette.tooltipFg) ?? .labelColor
            let bgColor = NSColor(cgColor: engine.palette.tooltipBg) ?? .windowBackgroundColor
            let borderColor = NSColor(cgColor: engine.palette.tooltipBorder) ?? .separatorColor
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 12, weight: .medium),
                .foregroundColor: fgColor,
            ]
            let attr = NSAttributedString(string: text, attributes: attrs)
            let textSize = attr.size()
            let boxW = textSize.width + 16
            let boxH = textSize.height + 10
            let boxX = max(8, min(bounds.width - boxW - 8, pt.x - boxW / 2))
            let boxY = max(8, pt.y - spotR - boxH - 10)
            let boxRect = CGRect(x: boxX, y: boxY, width: boxW, height: boxH)
            let path = NSBezierPath(roundedRect: boxRect, xRadius: 6, yRadius: 6)
            bgColor.setFill()
            path.fill()
            borderColor.setStroke()
            path.lineWidth = 1
            path.stroke()
            attr.draw(at: CGPoint(x: boxX + 8, y: boxY + 5))
        }
    }

    override func mouseDown(with event: NSEvent) {
        window?.makeFirstResponder(self)
        dragLast = convert(event.locationInWindow, from: nil)
        dragMoved = false
    }

    override func mouseDragged(with event: NSEvent) {
        let pt = convert(event.locationInWindow, from: nil)
        if let last = dragLast {
            let dx = pt.x - last.x
            let dy = pt.y - last.y
            if hypot(dx, dy) > 1.5 { dragMoved = true }
            engine.hoveredSpotKey = nil
            engine.pan(by: CGSize(width: dx, height: dy))
        }
        dragLast = pt
    }

    override func mouseUp(with event: NSEvent) {
        let pt = convert(event.locationInWindow, from: nil)
        let moved = dragMoved
        dragLast = nil
        dragMoved = false
        if moved {
            engine.emitCamera()
            return
        }
        if event.clickCount == 2 {
            engine.zoom(by: 1.9, around: pt, animated: true)
            return
        }
        let hit = MapClustering.hitTestSpot(
            at: pt,
            spots: engine.spots,
            camera: engine.currentCamera,
            width: Double(bounds.width),
            height: Double(bounds.height),
            maxDistancePt: 14.0
        )
        engine.onSelectSpot?(hit)
    }

    override func mouseMoved(with event: NSEvent) {
        let pt = convert(event.locationInWindow, from: nil)
        let hit = MapClustering.hitTestSpot(
            at: pt,
            spots: engine.spots,
            camera: engine.currentCamera,
            width: Double(bounds.width),
            height: Double(bounds.height),
            maxDistancePt: 12.0
        )
        hoveredPoint = pt
        if engine.hoveredSpotKey != hit?.key {
            engine.hoveredSpotKey = hit?.key
            needsDisplay = true
        } else if hit != nil {
            needsDisplay = true
        }
    }

    override func mouseExited(with event: NSEvent) {
        if engine.hoveredSpotKey != nil {
            engine.hoveredSpotKey = nil
            hoveredPoint = nil
            needsDisplay = true
        }
    }

    override func scrollWheel(with event: NSEvent) {
        let pt = convert(event.locationInWindow, from: nil)
        let mods = event.modifierFlags.intersection([.command, .control, .option])
        // Hold Command/Control/Option to zoom around cursor, or use a non-precise mouse wheel.
        if !mods.isEmpty || !event.hasPreciseScrollingDeltas {
            let delta = event.scrollingDeltaY
            guard abs(delta) > 0.01 else { return }
            let factor = exp(Double(delta) * (event.hasPreciseScrollingDeltas ? 0.008 : 0.06))
            engine.isZoomGestureActive = true
            engine.zoom(by: factor, around: pt, animated: false)
            scheduleZoomSettle()
        } else {
            // Plain two-finger trackpad scroll pans the map.
            let dx = event.scrollingDeltaX
            let dy = event.scrollingDeltaY
            guard abs(dx) > 0.01 || abs(dy) > 0.01 else { return }
            engine.hoveredSpotKey = nil
            engine.pan(by: CGSize(width: dx, height: dy))
            if event.phase == .ended || event.momentumPhase == .ended {
                engine.emitCamera()
            }
        }
    }

    override func magnify(with event: NSEvent) {
        let pt = convert(event.locationInWindow, from: nil)
        if event.phase == .began { engine.isZoomGestureActive = true }
        let factor = max(0.5, min(2.0, 1.0 + Double(event.magnification)))
        engine.zoom(by: factor, around: pt, animated: false)
        if event.phase == .ended || event.phase == .cancelled {
            engine.isZoomGestureActive = false
            needsDisplay = true
        } else {
            scheduleZoomSettle()
        }
    }

    private func scheduleZoomSettle() {
        zoomSettleTimer?.invalidate()
        zoomSettleTimer = Timer.scheduledTimer(withTimeInterval: 0.14, repeats: false) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.engine.isZoomGestureActive = false
                self.engine.emitCamera()
                self.needsDisplay = true
            }
        }
    }

    override func keyDown(with event: NSEvent) {
        let panStep: CGFloat = 64
        switch event.keyCode {
        case 123: // Left arrow
            engine.pan(by: CGSize(width: panStep, height: 0))
            engine.emitCamera()
            return
        case 124: // Right arrow
            engine.pan(by: CGSize(width: -panStep, height: 0))
            engine.emitCamera()
            return
        case 125: // Down arrow
            engine.pan(by: CGSize(width: 0, height: -panStep))
            engine.emitCamera()
            return
        case 126: // Up arrow
            engine.pan(by: CGSize(width: 0, height: panStep))
            engine.emitCamera()
            return
        default:
            break
        }
        guard let chars = event.charactersIgnoringModifiers else {
            super.keyDown(with: event)
            return
        }
        switch chars {
        case "+", "=":
            engine.zoom(by: 1.5, animated: true)
        case "-", "_":
            engine.zoom(by: 1.0 / 1.5, animated: true)
        case "0":
            let next = MapProjection.fitBoundsToCamera(
                bounds: MapProjection.wholeMapBounds,
                width: Double(bounds.width),
                height: Double(bounds.height),
                paddingPx: 24,
                minZoom: InteractiveMapEngine.minZoom
            )
            engine.flyTo(next)
        case "\u{1B}":
            if engine.selectedSpotKey != nil {
                engine.onSelectSpot?(nil)
            }
        default:
            super.keyDown(with: event)
        }
    }
}
#endif
#endif
