import SwiftUI
import WurdaDesign

public struct WurdaPrimaryButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        WurdaPrimaryButtonBody(configuration: configuration)
    }
}

private struct WurdaPrimaryButtonBody: View {
    @Environment(\.wurdaAccent) private var accent
    let configuration: ButtonStyle.Configuration

    var body: some View {
        configuration.label
            .font(WurdaTypography.bodySemibold)
            .foregroundStyle(accent.onAccent)
            .padding(.horizontal, WurdaSpace.s5)
            .frame(minHeight: WurdaLayout.minTouchTarget)
            .background(
                RoundedRectangle(cornerRadius: WurdaRadius.control, style: .continuous)
                    .fill(configuration.isPressed ? accent.accentHover : accent.accent)
            )
    }
}

public struct WurdaSecondaryButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(WurdaTypography.bodyMedium)
            .foregroundStyle(WurdaColor.textPrimary)
            .padding(.horizontal, WurdaSpace.s4)
            .frame(minHeight: WurdaLayout.minTouchTarget)
            .background(
                RoundedRectangle(cornerRadius: WurdaRadius.control, style: .continuous)
                    .fill(configuration.isPressed ? WurdaColor.bgHover : WurdaColor.bgSurface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: WurdaRadius.control, style: .continuous)
                    .stroke(WurdaColor.border, lineWidth: 1)
            )
    }
}

public struct WurdaPlainButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        WurdaPlainButtonBody(configuration: configuration)
    }
}

private struct WurdaPlainButtonBody: View {
    @Environment(\.wurdaAccent) private var accent
    let configuration: ButtonStyle.Configuration

    var body: some View {
        configuration.label
            .font(WurdaTypography.bodyMedium)
            .foregroundStyle(configuration.isPressed ? accent.accentHover : accent.accent)
            .frame(minHeight: WurdaLayout.minTouchTarget)
    }
}

#Preview("Light default") {
    VStack(spacing: WurdaSpace.s3) {
        Button("Search") {}.buttonStyle(WurdaPrimaryButtonStyle())
        Button("Copy table") {}.buttonStyle(WurdaSecondaryButtonStyle())
        Button("Open in Runes") {}.buttonStyle(WurdaPlainButtonStyle())
    }
    .padding()
    .background(WurdaColor.bgPage)
}

#Preview("Dark AX5") {
    VStack(spacing: WurdaSpace.s3) {
        Button("Search") {}.buttonStyle(WurdaPrimaryButtonStyle())
        Button("Copy table") {}.buttonStyle(WurdaSecondaryButtonStyle())
        Button("Open in Runes") {}.buttonStyle(WurdaPlainButtonStyle())
    }
    .padding()
    .background(WurdaColor.bgPage)
    .environment(\.colorScheme, .dark)
    .environment(\.dynamicTypeSize, .accessibility5)
}
