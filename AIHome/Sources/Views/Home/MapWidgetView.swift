import SwiftUI
import MapKit

struct MapWidgetView: View {
    let restaurants: [Restaurant]
    let onTap: () -> Void
    let onRestaurantTap: (Restaurant) -> Void

    @EnvironmentObject private var locationService: LocationService

    @State private var camera: MapCameraPosition = .automatic

    var body: some View {
        ZStack(alignment: .bottom) {
            mapContent

            // Bottom carousel of nearby saved restaurants
            if !restaurants.isEmpty {
                restaurantCarousel
            }

            // Tap-to-expand overlay
            expandOverlay
        }
        .onAppear {
            centerOnUser()
        }
        .onChange(of: locationService.currentLocation) { _, _ in
            centerOnUser()
        }
    }

    // MARK: - Map

    private var mapContent: some View {
        Map(position: $camera, interactionModes: []) {
            // User location
            UserAnnotation()

            // Restaurant pins
            ForEach(restaurants) { restaurant in
                Annotation(
                    restaurant.name,
                    coordinate: restaurant.coordinate
                ) {
                    RestaurantPinView(
                        restaurant: restaurant,
                        onTap: { onRestaurantTap(restaurant) }
                    )
                }
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .allowsHitTesting(false)
    }

    // MARK: - Restaurant Carousel

    private var restaurantCarousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(restaurants) { restaurant in
                    RestaurantPinCard(restaurant: restaurant)
                        .onTapGesture {
                            onRestaurantTap(restaurant)
                        }
                }
            }
            .padding(.horizontal, 12)
        }
        .padding(.bottom, 12)
    }

    // MARK: - Expand Overlay

    private var expandOverlay: some View {
        Color.clear
            .contentShape(Rectangle())
            .onTapGesture {
                onTap()
            }
    }

    // MARK: - Helpers

    private func centerOnUser() {
        let coordinate = locationService.currentCoordinate
        camera = .region(
            MKCoordinateRegion(
                center: coordinate,
                latitudinalMeters: 1200,
                longitudinalMeters: 1200
            )
        )
    }
}

// MARK: - Restaurant Pin

struct RestaurantPinView: View {
    let restaurant: Restaurant
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(restaurant.hasActiveSpecial ? BlackbirdTheme.Colors.specialsBadge : Color.black)
                    .frame(width: 32, height: 32)

                if restaurant.hasActiveSpecial {
                    Image(systemName: "sparkles")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                } else {
                    Image(systemName: "mappin")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .shadow(color: .black.opacity(0.2), radius: 4, y: 2)

            // Pin stem
            Triangle()
                .fill(restaurant.hasActiveSpecial ? BlackbirdTheme.Colors.specialsBadge : Color.black)
                .frame(width: 10, height: 6)
                .offset(y: -1)
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Restaurant Pin Card

struct RestaurantPinCard: View {
    let restaurant: Restaurant

    var body: some View {
        HStack(spacing: 10) {
            // Restaurant image placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(hex: "E8E8E8"))
                    .frame(width: 44, height: 44)

                Text(String(restaurant.name.prefix(1)))
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color(hex: "666666"))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(restaurant.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.black)
                    .lineLimit(1)

                Text(restaurant.cuisine)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }

            if restaurant.hasActiveSpecial {
                Spacer()
                Image(systemName: "sparkles")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(BlackbirdTheme.Colors.specialsBadge)
                    .padding(6)
                    .background(BlackbirdTheme.Colors.specialsAccent.opacity(0.15))
                    .clipShape(Circle())
            }
        }
        .padding(10)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
        .frame(width: 200)
    }
}

#Preview {
    MapWidgetView(
        restaurants: Restaurant.mocks,
        onTap: {},
        onRestaurantTap: { _ in }
    )
    .frame(height: 340)
    .padding()
    .environmentObject(LocationService())
}
