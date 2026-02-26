import Foundation
import CoreLocation

struct Restaurant: Identifiable, Hashable {
    let id: String
    let name: String
    let cuisine: String
    let price: String
    let coordinate: CLLocationCoordinate2D
    let imageURL: URL?
    let hasActiveSpecial: Bool
    let specialDescription: String?
    let listTypes: Set<RestaurantListType>

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: Restaurant, rhs: Restaurant) -> Bool {
        lhs.id == rhs.id
    }
}

enum RestaurantListType: String, CaseIterable {
    case favorites = "Favorites"
    case wantToGo = "Want to Go"
}

extension Restaurant {
    static let mocks: [Restaurant] = [
        Restaurant(
            id: "r1",
            name: "Honey Hi",
            cuisine: "Coffee",
            price: "$$",
            coordinate: CLLocationCoordinate2D(latitude: 40.7128, longitude: -74.0060),
            imageURL: nil,
            hasActiveSpecial: true,
            specialDescription: "Earn 10X this week",
            listTypes: [.favorites]
        ),
        Restaurant(
            id: "r2",
            name: "Frankie's 457",
            cuisine: "Italian",
            price: "$$$",
            coordinate: CLLocationCoordinate2D(latitude: 40.7148, longitude: -74.0020),
            imageURL: nil,
            hasActiveSpecial: false,
            specialDescription: nil,
            listTypes: [.favorites]
        ),
        Restaurant(
            id: "r3",
            name: "Duckies",
            cuisine: "New American",
            price: "$$",
            coordinate: CLLocationCoordinate2D(latitude: 40.7108, longitude: -74.0080),
            imageURL: nil,
            hasActiveSpecial: true,
            specialDescription: "+500 $FLY bonus",
            listTypes: [.wantToGo]
        ),
        Restaurant(
            id: "r4",
            name: "Dada Market",
            cuisine: "Sandwiches",
            price: "$",
            coordinate: CLLocationCoordinate2D(latitude: 40.7168, longitude: -74.0040),
            imageURL: nil,
            hasActiveSpecial: false,
            specialDescription: nil,
            listTypes: [.wantToGo]
        ),
        Restaurant(
            id: "r5",
            name: "Ivan Ramen",
            cuisine: "Japanese",
            price: "$$",
            coordinate: CLLocationCoordinate2D(latitude: 40.7138, longitude: -74.0050),
            imageURL: nil,
            hasActiveSpecial: true,
            specialDescription: "Earn 10X through Friday",
            listTypes: [.favorites]
        ),
        Restaurant(
            id: "r6",
            name: "Raf's",
            cuisine: "Mediterranean",
            price: "$$$",
            coordinate: CLLocationCoordinate2D(latitude: 40.7158, longitude: -74.0030),
            imageURL: nil,
            hasActiveSpecial: true,
            specialDescription: "Special @ Raf's — Earn 10X",
            listTypes: [.favorites, .wantToGo]
        ),
    ]
}
