import SwiftUI

struct HomeView: View {
    @StateObject private var vm = HomeViewModel()
    @EnvironmentObject private var locationService: LocationService

    var body: some View {
        ZStack {
            if vm.isMapExpanded {
                FullMapView(
                    restaurants: vm.savedRestaurants,
                    onCollapse: { vm.send(.collapseMap) }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                mainContent
                    .transition(.opacity)
            }
        }
        .onAppear {
            locationService.requestAuthorization()
            vm.send(.onAppear)
        }
    }

    private var mainContent: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 0) {
                headerSection
                searchBar
                memberModule
                mapWidget
            }
        }
        .background(BlackbirdTheme.Colors.background)
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            // Blackbird logo
            Image(systemName: "bird.fill")
                .font(.system(size: 20))
                .foregroundStyle(BlackbirdTheme.Colors.onBackground)
                .scaleEffect(x: -1, y: 1)

            Spacer()
        }
        .padding(.horizontal, BlackbirdTheme.Layout.horizontalPadding)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(BlackbirdTheme.Colors.searchBarForeground)

            TextField("What are you craving?", text: $vm.searchText)
                .font(BlackbirdTheme.Fonts.searchPlaceholder())
                .foregroundStyle(BlackbirdTheme.Colors.onBackground)
        }
        .padding(.horizontal, 16)
        .frame(height: BlackbirdTheme.Layout.searchBarHeight)
        .background(BlackbirdTheme.Colors.searchBarBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, BlackbirdTheme.Layout.horizontalPadding)
        .padding(.bottom, BlackbirdTheme.Layout.sectionSpacing)
    }

    // MARK: - Member Module

    private var memberModule: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Greeting + Balance
            VStack(alignment: .leading, spacing: 2) {
                Text("\(vm.greeting), \(vm.user.displayName).")
                    .font(BlackbirdTheme.Fonts.greeting())
                    .foregroundStyle(BlackbirdTheme.Colors.onBackground)

                Text("You have \(vm.user.formattedFlyBalance) $FLY")
                    .font(BlackbirdTheme.Fonts.balanceDisplay())
                    .foregroundStyle(BlackbirdTheme.Colors.onBackground)
            }

            // USD equivalent
            HStack(spacing: 4) {
                Text("THAT'S")
                    .font(BlackbirdTheme.Fonts.usdEquivalent(11))
                    .foregroundStyle(BlackbirdTheme.Colors.onBackgroundSecondary)
                    .tracking(1)

                Text(vm.user.formattedUsdEquivalent)
                    .font(BlackbirdTheme.Fonts.usdEquivalent(13))
                    .foregroundStyle(BlackbirdTheme.Colors.flyGreen)

                Text("TO SPEND")
                    .font(BlackbirdTheme.Fonts.usdEquivalent(11))
                    .foregroundStyle(BlackbirdTheme.Colors.onBackgroundSecondary)
                    .tracking(1)
            }
            .padding(.top, 2)

            // Membership tier card
            memberTierCard
                .padding(.top, 8)
        }
        .padding(.horizontal, BlackbirdTheme.Layout.horizontalPadding)
        .padding(.bottom, BlackbirdTheme.Layout.sectionSpacing)
    }

    private var memberTierCard: some View {
        HStack(spacing: 14) {
            // Blackbird emblem
            ZStack {
                Circle()
                    .fill(BlackbirdTheme.Colors.memberCardAccent.opacity(0.2))
                    .frame(width: 44, height: 44)

                Image(systemName: "leaf.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(BlackbirdTheme.Colors.memberCardForeground)
            }

            // Tier info
            HStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("YOU'RE A")
                        .font(BlackbirdTheme.Fonts.memberTierLabel(10))
                        .foregroundStyle(BlackbirdTheme.Colors.memberCardForeground.opacity(0.6))
                        .tracking(0.5)

                    Text(vm.user.membershipTier.name)
                        .font(BlackbirdTheme.Fonts.memberTierValue())
                        .foregroundStyle(BlackbirdTheme.Colors.memberCardForeground)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("EARNING")
                        .font(BlackbirdTheme.Fonts.memberTierLabel(10))
                        .foregroundStyle(BlackbirdTheme.Colors.memberCardForeground.opacity(0.6))
                        .tracking(0.5)

                    Text("\(vm.user.membershipTier.multiplier) \(vm.user.membershipTier.label)")
                        .font(BlackbirdTheme.Fonts.memberTierValue())
                        .foregroundStyle(BlackbirdTheme.Colors.memberCardForeground)
                }
            }

            Spacer()

            // Chevron
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(BlackbirdTheme.Colors.memberCardForeground.opacity(0.5))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(BlackbirdTheme.Colors.memberCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: BlackbirdTheme.Layout.memberCardCornerRadius))
    }

    // MARK: - Map Widget

    private var mapWidget: some View {
        VStack(spacing: 0) {
            mapFilters
            mapContainer
        }
        .padding(.horizontal, BlackbirdTheme.Layout.horizontalPadding)
    }

    private var mapFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Specials filter (always prominent)
                specialsFilterPill

                // Time-of-day filters
                ForEach(vm.timeOfDayFilters) { period in
                    filterPill(period)
                }
            }
        }
        .padding(.bottom, 12)
    }

    private var specialsFilterPill: some View {
        Button {
            vm.send(.toggleSpecials)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 12, weight: .semibold))

                Text("Specials")
                    .font(BlackbirdTheme.Fonts.filterPill())

                if vm.specialsCount > 0 {
                    Text("\(vm.specialsCount)")
                        .font(BlackbirdTheme.Fonts.specialBadge())
                        .foregroundStyle(
                            vm.isSpecialsFilterActive
                                ? BlackbirdTheme.Colors.filterPillSelectedText
                                : BlackbirdTheme.Colors.specialsBadge
                        )
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            vm.isSpecialsFilterActive
                                ? Color.white.opacity(0.2)
                                : BlackbirdTheme.Colors.specialsAccent.opacity(0.2)
                        )
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 16)
            .frame(height: BlackbirdTheme.Layout.filterPillHeight)
            .background(
                vm.isSpecialsFilterActive
                    ? BlackbirdTheme.Colors.specialsBadge
                    : BlackbirdTheme.Colors.specialsAccent.opacity(0.15)
            )
            .foregroundStyle(
                vm.isSpecialsFilterActive
                    ? Color.white
                    : BlackbirdTheme.Colors.specialsBadge
            )
            .clipShape(Capsule())
        }
    }

    private func filterPill(_ period: MealPeriod) -> some View {
        let isActive = vm.activeFilters.contains(period)

        return Button {
            vm.send(.toggleFilter(period))
        } label: {
            HStack(spacing: 6) {
                Image(systemName: period.icon)
                    .font(.system(size: 12))

                Text(period.rawValue)
                    .font(BlackbirdTheme.Fonts.filterPill())
            }
            .padding(.horizontal, 16)
            .frame(height: BlackbirdTheme.Layout.filterPillHeight)
            .background(
                isActive
                    ? BlackbirdTheme.Colors.filterPillSelected
                    : BlackbirdTheme.Colors.filterPillBackground
            )
            .foregroundStyle(
                isActive
                    ? BlackbirdTheme.Colors.filterPillSelectedText
                    : BlackbirdTheme.Colors.filterPillText
            )
            .clipShape(Capsule())
        }
    }

    private var mapContainer: some View {
        MapWidgetView(
            restaurants: vm.filteredRestaurants,
            onTap: { vm.send(.expandMap) },
            onRestaurantTap: { vm.send(.tapRestaurant($0)) }
        )
        .frame(height: BlackbirdTheme.Layout.mapWidgetHeight)
        .clipShape(RoundedRectangle(cornerRadius: BlackbirdTheme.Layout.cornerRadius))
    }
}

#Preview {
    HomeView()
        .environmentObject(LocationService())
}
