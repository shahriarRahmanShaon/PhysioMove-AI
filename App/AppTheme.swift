import SwiftUI
import TemplateDomain

enum AppTheme {
    static let accent = Color.accentColor
    static let subtitle = Color.secondary

#if canImport(UIKit)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)
    static let background = Color(uiColor: .systemGroupedBackground)
    static let hairline = Color(uiColor: .separator)
#else
    static let card = Color(nsColor: .controlBackgroundColor)
    static let background = Color(nsColor: .windowBackgroundColor)
    static let hairline = Color(nsColor: .separatorColor)
#endif
}

extension BodyRegion {
    var tint: Color {
        switch self {
        case .neck: return .indigo
        case .shoulder: return .teal
        case .posture: return .purple
        case .lowerBack: return .pink
        case .hipKnee: return .orange
        case .ankle: return .mint
        case .balance: return .blue
        case .breathing: return .green
        }
    }
}
