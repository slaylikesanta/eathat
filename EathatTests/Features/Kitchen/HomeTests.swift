@testable import Eathat
import Foundation
import Testing

@Suite("Home")
struct HomeTests {
    /// Sunday 15 November 2026, noon in Paris.
    private let sunday = KitchenDay.date(from: "2026-11-15") ?? .now

    @Test("the next meal: today's lunch in the morning, with its words")
    func lunchFirst() {
        let week = MealWeek.days(
            [.sample(id: 1, day: "2026-11-15", slot: .soir), .sample(id: 2, day: "2026-11-15", slot: .midi)],
            today: sunday
        )
        let next = MealWeek.next(in: week, hour: 10)
        #expect(next?.meal.id == 2)
        #expect(next?.label == "Ce midi")
    }

    @Test("lunch is over by mid-afternoon: tonight's dinner")
    func dinnerAfterLunch() {
        let week = MealWeek.days(
            [.sample(id: 1, day: "2026-11-15", slot: .soir), .sample(id: 2, day: "2026-11-15", slot: .midi)],
            today: sunday
        )
        let next = MealWeek.next(in: week, hour: 16)
        #expect(next?.meal.id == 1)
        #expect(next?.label == "Ce soir")
    }

    @Test("nothing left today: the first meal of the days ahead, named by its day")
    func later() {
        let week = MealWeek.days(
            [.sample(id: 1, day: "2026-11-17", slot: .soir), .sample(id: 2, day: "2026-11-16", slot: .midi)],
            today: sunday
        )
        #expect(MealWeek.next(in: week, hour: 9)?.label == "Demain midi")
        let farther = MealWeek.days([.sample(id: 1, day: "2026-11-17", slot: .soir)], today: sunday)
        #expect(MealWeek.next(in: farther, hour: 9)?.label == "Mardi soir")
    }

    @Test("nothing planned: no next meal")
    func none() {
        #expect(MealWeek.next(in: MealWeek.days([], today: sunday), hour: 9) == nil)
    }

    @Test("hello by the hour", arguments: [(4, "Bonsoir"), (6, "Bonjour"), (17, "Bonjour"), (18, "Bonsoir")])
    func greeting(hour: Int, expected: String) {
        #expect(MealWeek.greeting(hour: hour) == expected)
    }

    @Test("today's date above the greeting")
    func dateLine() {
        #expect(MealWeek.dateLine(today: sunday) == "Dimanche 15 novembre")
    }
}
