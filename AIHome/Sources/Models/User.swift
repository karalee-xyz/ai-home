import Foundation

struct User: Identifiable {
    let id: String
    let firstName: String
    let lastName: String
    let flyBalance: Int
    let flyToUsdRate: Double
    let membershipTier: MembershipTier

    var displayName: String { firstName }

    var usdEquivalent: Double {
        Double(flyBalance) * flyToUsdRate
    }

    var formattedFlyBalance: String {
        flyBalance.formatted(.number)
    }

    var formattedUsdEquivalent: String {
        String(format: "$%.2f", usdEquivalent)
    }
}

struct MembershipTier {
    let name: String
    let multiplier: String
    let label: String

    static let member = MembershipTier(
        name: "Member",
        multiplier: "4X",
        label: "Dining Points"
    )

    static let regular = MembershipTier(
        name: "Regular",
        multiplier: "5X",
        label: "Dining Points"
    )

    static let club = MembershipTier(
        name: "Club",
        multiplier: "7X",
        label: "Dining Points"
    )
}

extension User {
    static let mock = User(
        id: "usr_001",
        firstName: "Nicolet",
        lastName: "K",
        flyBalance: 74_203,
        flyToUsdRate: 0.01,
        membershipTier: .member
    )
}
