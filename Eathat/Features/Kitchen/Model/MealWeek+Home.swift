import Foundation

extension MealWeek {
    /// The meal the home puts first, with when it is ("Ce soir", "Demain midi", "Mardi soir").
    struct Next: Equatable {
        let meal: PlannedMeal
        let label: String
    }

    /// Lunch counts as past from this hour on.
    static let lunchOver = 15

    /// The next meal to cook: today's still to come (lunch until mid-afternoon), else the first of the days ahead.
    static func next(in week: [Day], hour: Int) -> Next? {
        for day in week {
            let slots = day.offset == 0 && hour >= lunchOver ? [MealSlot.soir] : MealSlot.allCases
            for slot in slots {
                if let meal = day.meals.first(where: { $0.slot == slot }) {
                    return Next(meal: meal, label: label(day: day, slot: slot))
                }
            }
        }
        return nil
    }

    /// "Bonjour" from six until six in the evening, "Bonsoir" otherwise.
    static func greeting(hour: Int) -> String {
        (6..<18).contains(hour) ? "Bonjour" : "Bonsoir"
    }

    /// "Dimanche 15 novembre".
    static func dateLine(today: Date = .now) -> String {
        let words = KitchenDay.format(today, .dateTime.weekday(.wide).day().month(.wide))
        return words.prefix(1).uppercased() + words.dropFirst()
    }

    private static func label(day: Day, slot: MealSlot) -> String {
        let when = slot == .midi ? "midi" : "soir"
        switch day.offset {
        case 0:
            return slot == .midi ? "Ce midi" : "Ce soir"

        case 1:
            return "Demain \(when)"

        default:
            let date = KitchenDay.date(from: day.day) ?? .now
            let weekday = KitchenDay.format(date, .dateTime.weekday(.wide)).capitalized(with: KitchenDay.locale)
            return "\(weekday) \(when)"
        }
    }
}
