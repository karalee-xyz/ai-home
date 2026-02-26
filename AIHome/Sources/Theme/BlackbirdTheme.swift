import SwiftUI

enum BlackbirdTheme {
    // MARK: - Colors

    enum Colors {
        static let background = Color.white
        static let surface = Color(hex: "F5F5F5")
        static let onBackground = Color.black
        static let onBackgroundSecondary = Color(hex: "6B6B6B")

        static let memberCardBackground = Color(hex: "1A2A2A")
        static let memberCardForeground = Color.white
        static let memberCardAccent = Color(hex: "8FBFB0")

        static let searchBarBackground = Color(hex: "F0F0F0")
        static let searchBarForeground = Color(hex: "999999")

        static let filterPillBackground = Color(hex: "F0F0F0")
        static let filterPillSelected = Color.black
        static let filterPillText = Color(hex: "333333")
        static let filterPillSelectedText = Color.white

        static let specialsAccent = Color(hex: "E8C547")
        static let specialsBadge = Color(hex: "D4AF37")

        static let mapOverlay = Color.black.opacity(0.03)

        static let flyGreen = Color(hex: "4CAF50")
    }

    // MARK: - Fonts

    enum Fonts {
        static func greeting(_ size: CGFloat = 24) -> Font {
            .system(size: size, weight: .medium)
        }

        static func balanceDisplay(_ size: CGFloat = 24) -> Font {
            .system(size: size, weight: .medium)
        }

        static func usdEquivalent(_ size: CGFloat = 13) -> Font {
            .system(size: size, weight: .medium, design: .monospaced)
        }

        static func memberTierLabel(_ size: CGFloat = 12) -> Font {
            .system(size: size, weight: .regular)
        }

        static func memberTierValue(_ size: CGFloat = 14) -> Font {
            .system(size: size, weight: .semibold)
        }

        static func filterPill(_ size: CGFloat = 14) -> Font {
            .system(size: size, weight: .medium)
        }

        static func searchPlaceholder(_ size: CGFloat = 16) -> Font {
            .system(size: size, weight: .regular)
        }

        static func mapPinLabel(_ size: CGFloat = 12) -> Font {
            .system(size: size, weight: .semibold)
        }

        static func specialBadge(_ size: CGFloat = 11) -> Font {
            .system(size: size, weight: .bold)
        }
    }

    // MARK: - Layout

    enum Layout {
        static let horizontalPadding: CGFloat = 20
        static let sectionSpacing: CGFloat = 16
        static let cornerRadius: CGFloat = 16
        static let mapWidgetHeight: CGFloat = 340
        static let filterPillHeight: CGFloat = 36
        static let memberCardCornerRadius: CGFloat = 16
        static let searchBarHeight: CGFloat = 48
    }
}

// MARK: - Color Hex Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24 & 0xFF, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
