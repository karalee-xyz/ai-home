import SwiftUI
import MapKit

struct FullMapView: View {
    let restaurants: [Restaurant]
    let onCollapse: () -> Void

    @EnvironmentObject private var locationService: LocationService

    @State private var camera: MapCameraPosition = .automatic
    @State private var selectedRestaurant: Restaurant?
    @State private var activeFilters: Set<MealPeriod> = []
    @State private var isSpecialsFilterActive = false

    private var filteredRestaurants: [Restaurant] {
        var results = restaurants
        if isSpecialsFilterActive {
            results = results.filter { $0.hasActiveSpecial }
        }
        return results
    }

    var body: some View {
        ZStack(alignment: .top) {
            // Full-screen map
            Map(position: $camera, selection: $selectedRestaurant) {
                UserAnnotation()

                ForEach(filteredRestaurants) { restaurant in
                    Annotation(
                        restaurant.name,
                        coordinate: restaurant.coordinate
                    ) {
                        RestaurantPinView(
                            restaurant: restaurant,
                            onTap: { selectedRestaurant = restaurant }
                        )
                    }
                    .tag(restaurant)
                }
            }
            .mapStyle(.standard(pointsOfInterest: .excludingAll))
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }
            .ignoresSafeArea()

            // Top controls
            VStack(spacing: 12) {
                topBar
                filterBar
            }
            .padding(.top, 60)

            // Bottom restaurant detail
            if let selected = selectedRestaurant {
                VStack {
                    Spacer()
                    selectedRestaurantCard(selected)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .onAppear {
            centerOnUser()
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            Button(action: onCollapse) {
                Image(systemName: "chevron.down")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(width: 40, height: 40)
                    .background(.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.1), radius: 8, y: 2)
            }

            Spacer()

            // Location label
            HStack(spacing: 6) {
                Image(systemName: "location.fill")
                    .font(.system(size: 12))
                Text("My Location")
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundStyle(.black)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.white)
            .clipShape(Capsule())
            .shadow(color: .black.opacity(0.1), radius: 8, y: 2)

            Spacer()

            // List toggle
            Button(action: {}) {
                Image(systemName: "list.bullet")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(width: 40, height: 40)
                    .background(.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.1), radius: 8, y: 2)
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Filters

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Specials
                Button {
                    withAnimation { isSpecialsFilterActive.toggle() }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 12, weight: .semibold))
                        Text("Specials")
                            .font(BlackbirdTheme.Fonts.filterPill())
                    }
                    .padding(.horizontal, 16)
                    .frame(height: BlackbirdTheme.Layout.filterPillHeight)
                    .background(
                        isSpecialsFilterActive
                            ? BlackbirdTheme.Colors.specialsBadge
                            : .white
                    )
                    .foregroundStyle(
                        isSpecialsFilterActive ? .white : .black
                    )
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.08), radius: 4, y: 1)
                }

                // Time-of-day filters
                ForEach(TimeOfDayFilter.filtersForCurrentTime()) { period in
                    let isActive = activeFilters.contains(period)
                    Button {
                        withAnimation {
                            if isActive {
                                activeFilters.remove(period)
                            } else {
                                activeFilters.insert(period)
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: period.icon)
                                .font(.system(size: 12))
                            Text(period.rawValue)
                                .font(BlackbirdTheme.Fonts.filterPill())
                        }
                        .padding(.horizontal, 16)
                        .frame(height: BlackbirdTheme.Layout.filterPillHeight)
                        .background(isActive ? Color.black : .white)
                        .foregroundStyle(isActive ? .white : .black)
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.08), radius: 4, y: 1)
                    }
                }

                // List type filters
                ForEach(RestaurantListType.allCases, id: \.rawValue) { listType in
                    Button(action: {}) {
                        HStack(spacing: 6) {
                            Image(systemName: listType == .favorites ? "heart.fill" : "bookmark.fill")
                                .font(.system(size: 12))
                            Text(listType.rawValue)
                                .font(BlackbirdTheme.Fonts.filterPill())
                        }
                        .padding(.horizontal, 16)
                        .frame(height: BlackbirdTheme.Layout.filterPillHeight)
                        .background(.white)
                        .foregroundStyle(.black)
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.08), radius: 4, y: 1)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Selected Restaurant Card

    private func selectedRestaurantCard(_ restaurant: Restaurant) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: "E8E8E8"))
                    .frame(width: 56, height: 56)

                Text(String(restaurant.name.prefix(1)))
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color(hex: "666666"))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(restaurant.name)
                    .font(.system(size: 17, weight: .semibold))

                HStack(spacing: 8) {
                    Text(restaurant.cuisine)
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)

                    Text(restaurant.price)
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                }

                if restaurant.hasActiveSpecial, let desc = restaurant.specialDescription {
                    HStack(spacing: 4) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(BlackbirdTheme.Colors.specialsBadge)
                        Text(desc)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(BlackbirdTheme.Colors.specialsBadge)
                    }
                }
            }

            Spacer()

            // Actions
            VStack(spacing: 8) {
                Button(action: {}) {
                    Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.blue)
                }

                Button(action: {}) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.red.opacity(0.8))
                }
            }
        }
        .padding(16)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.12), radius: 16, y: 4)
    }

    // MARK: - Helpers

    private func centerOnUser() {
        let coordinate = locationService.currentCoordinate
        camera = .region(
            MKCoordinateRegion(
                center: coordinate,
                latitudinalMeters: 2000,
                longitudinalMeters: 2000
            )
        )
    }
}

#Preview {
    FullMapView(
        restaurants: Restaurant.mocks,
        onCollapse: {}
    )
    .environmentObject(LocationService())
}
