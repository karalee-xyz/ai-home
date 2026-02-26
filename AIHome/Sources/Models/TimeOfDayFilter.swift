import Foundation

enum MealPeriod: String, CaseIterable, Identifiable {
    case coffee = "Coffee"
    case breakfast = "Breakfast"
    case fastLunch = "Fast Lunch"
    case sitDown = "Sit Down"
    case snack = "Snack"
    case dinner = "Dinner"
    case drinks = "Drinks"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .coffee: return "cup.and.saucer.fill"
        case .breakfast: return "sunrise.fill"
        case .fastLunch: return "bolt.fill"
        case .sitDown: return "fork.knife"
        case .snack: return "carrot.fill"
        case .dinner: return "moon.stars.fill"
        case .drinks: return "wineglass.fill"
        }
    }
}

struct TimeOfDayFilter {
    static func filtersForCurrentTime(date: Date = .now) -> [MealPeriod] {
        let hour = Calendar.current.component(.hour, from: date)

        switch hour {
        case 5..<11:
            return [.coffee, .breakfast]
        case 11..<14:
            return [.fastLunch, .sitDown]
        case 14..<17:
            return [.snack, .coffee]
        case 17..<21:
            return [.dinner, .drinks]
        case 21..<24, 0..<5:
            return [.drinks, .dinner]
        default:
            return [.coffee]
        }
    }
}
