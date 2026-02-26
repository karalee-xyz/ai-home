import Foundation

struct GreetingService {
    static func greeting(for date: Date = .now) -> String {
        let hour = Calendar.current.component(.hour, from: date)

        switch hour {
        case 5..<12:
            return "Good morning"
        case 12..<17:
            return "Good afternoon"
        case 17..<24, 0..<5:
            return "Good evening"
        default:
            return "Hello"
        }
    }
}
