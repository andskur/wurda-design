import SwiftUI

extension View {
    /// Enables text selection on platforms that support it (iOS and macOS).
    @ViewBuilder
    func wurdaSelectableText() -> some View {
        #if !os(watchOS)
        textSelection(.enabled)
        #else
        self
        #endif
    }
}
