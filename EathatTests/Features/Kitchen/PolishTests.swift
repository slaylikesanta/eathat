@testable import Eathat
import Testing

@Suite("Words and picks of the polished screens")
struct PolishTests {
    @Test("what to finish fast: active lines expired or within two days, soonest first")
    func urgent() {
        let lines: [StockLine] = [
            .sample(id: 1, name: "Riz", daysLeft: 300),
            .sample(id: 2, name: "Lait", daysLeft: 2),
            .sample(id: 3, name: "Sel", daysLeft: nil),
            .sample(id: 4, name: "Crème", daysLeft: -1),
            .sample(id: 5, name: "Fini", daysLeft: 0, status: .fini),
            .sample(id: 6, name: "Pain", daysLeft: 0),
            .sample(id: 7, name: "Yaourt", daysLeft: 5),
        ]
        #expect(StockShelves.urgent(lines).map(\.name) == ["Crème", "Pain", "Lait"])
    }

    @Test("a count of products", arguments: [(0, "Aucun produit"), (1, "1 produit"), (12, "12 produits")])
    func products(count: Int, expected: String) {
        #expect(StockFormat.products(count) == expected)
    }

    @Test(
        "names as a French list",
        arguments: [([], ""), (["Lait"], "Lait"), (["Lait", "Œufs"], "Lait et Œufs"), (["A", "B", "C"], "A, B et C")]
    )
    func names(names: [String], expected: String) {
        #expect(RecipeRescue.list(names) == expected)
    }

    @Test(
        "a preference's symbol, a generic one for unknown keys",
        arguments: [
            ("foyer", "person.2"), ("regime", "leaf"), ("evite", "nosign"), ("nouvelle_cle", "slider.horizontal.3"),
        ]
    )
    func symbol(key: String, expected: String) {
        #expect(Preference(key: key, value: "x").systemImage == expected)
    }
}
