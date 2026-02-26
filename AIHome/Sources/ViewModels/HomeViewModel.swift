import Foundation
import CoreLocation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    // MARK: - Published State

    @Published var user: User = .mock
    @Published var searchText: String = ""
    @Published var restaurants: [Restaurant] = Restaurant.mocks
    @Published var activeFilters: Set<MealPeriod> = []
    @Published var isSpecialsFilterActive: Bool = false
    @Published var isMapExpanded: Bool = false

    // MARK: - Computed

    var greeting: String {
        GreetingService.greeting()
    }

    var timeOfDayFilters: [MealPeriod] {
        TimeOfDayFilter.filtersForCurrentTime()
    }

    var filteredRestaurants: [Restaurant] {
        var results = restaurants

        if isSpecialsFilterActive {
            results = results.filter { $0.hasActiveSpecial }
        }

        return results
    }

    var savedRestaurants: [Restaurant] {
        restaurants.filter { !$0.listTypes.isEmpty }
    }

    var specialsCount: Int {
        restaurants.filter { $0.hasActiveSpecial }.count
    }

    // MARK: - Input

    enum Input {
        case onAppear
        case toggleFilter(MealPeriod)
        case toggleSpecials
        case expandMap
        case collapseMap
        case searchChanged(String)
        case tapRestaurant(Restaurant)
    }

    func send(_ input: Input) {
        switch input {
        case .onAppear:
            break

        case .toggleFilter(let period):
            if activeFilters.contains(period) {
                activeFilters.remove(period)
            } else {
                activeFilters.insert(period)
            }

        case .toggleSpecials:
            isSpecialsFilterActive.toggle()

        case .expandMap:
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                isMapExpanded = true
            }

        case .collapseMap:
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                isMapExpanded = false
            }

        case .searchChanged(let text):
            searchText = text

        case .tapRestaurant:
            break
        }
    }
}
