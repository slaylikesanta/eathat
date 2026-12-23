import SwiftUI

/// The stock as Crouton's "Groceries": "…" at the top right, a large title, then a white rounded row per
/// product (tick box, amount in blue, name), one group per place. Tick products to eat or throw them all at once
/// from Crouton's bottom bar; tap a name for its sheet.
struct StockScreen: View {
    @Environment(KitchenStore.self) private var store
    @State private var picked: Set<StockLine.ID> = []
    @State private var opened: StockLine?
    @State private var isWasting = false

    var body: some View {
        NavigationStack {
            ScrollView { list }
                .background(Crouton.canvas)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { toolbar }
                .safeAreaInset(edge: .bottom) {
                    if !picked.isEmpty {
                        CroutonBottomBar(
                            secondary: "Jeté",
                            primary: pickedLines.count == 1 ? "Mangé" : "Mangé (\(pickedLines.count))",
                            secondaryAction: { isWasting = true },
                            primaryAction: { run(.consume(quantity: nil)) }
                        )
                    }
                }
                .refreshable { await store.load() }
                .overlay { KitchenPlaceholder() }
                .sheet(item: $opened) { StockLineSheet(line: $0) }
                .confirmationDialog(wasteQuestion, isPresented: $isWasting, titleVisibility: .visible) {
                    Button("Jeter", role: .destructive) { run(.waste(quantity: nil, reason: nil)) }
                }
                .kitchenErrorAlert()
                .animation(.snappy, value: picked)
        }
        .tint(Crouton.blue)
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 10) {
            CroutonTitle("Mon stock")
            UrgentCard(lines: StockShelves.urgent(store.lines))
            ForEach(store.shelves, id: \.location) { shelf in
                ShelfHeader(location: shelf.location, count: shelf.lines.count)
                ForEach(shelf.lines) { line in
                    GroceryRow(
                        lead: StockFormat.lead(line.quantity, unit: line.unit),
                        name: line.name,
                        thumb: line,
                        trailing: dateText(line),
                        trailingTone: StockFormat.tone(line.daysLeft),
                        isChecked: picked.contains(line.id),
                        toggle: { toggle(line) },
                        open: { opened = line }
                    )
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
        .readableWidth()
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu("Plus", systemImage: "ellipsis") {
                if picked.isEmpty {
                    Button("Tout cocher", systemImage: "checkmark.circle") {
                        picked = Set(store.shelves.flatMap(\.lines).map(\.id))
                    }
                } else {
                    Button("Tout décocher", systemImage: "circle") { picked = [] }
                }
                Button("Actualiser", systemImage: "arrow.clockwise") { Task { await store.load() } }
            }
            .tint(.primary)
        }
    }

    private var pickedLines: [StockLine] {
        store.shelves.flatMap(\.lines).filter { picked.contains($0.id) }
    }

    private var wasteQuestion: String {
        pickedLines.count == 1 ? "Jeter ce produit ?" : "Jeter ces \(pickedLines.count) produits ?"
    }

    /// The date only when it matters, within the week.
    private func dateText(_ line: StockLine) -> String? {
        StockFormat.tone(line.daysLeft) == .calm ? nil : StockFormat.days(line.daysLeft)
    }

    private func toggle(_ line: StockLine) {
        if picked.contains(line.id) { picked.remove(line.id) } else { picked.insert(line.id) }
    }

    private func run(_ action: StockAction) {
        let targets = pickedLines
        picked = []
        Task { await store.perform(action, onAll: targets) }
    }
}

/// A place's header: its symbol and name in grey, how many products at the right.
private struct ShelfHeader: View {
    let location: StorageLocation
    let count: Int

    var body: some View {
        HStack {
            Label(location.title, systemImage: location.systemImage)
                .font(.system(size: 15, weight: .semibold))
            Spacer()
            Text(StockFormat.products(count))
                .font(.system(size: 14))
                .monospacedDigit()
        }
        .foregroundStyle(.secondary)
        .padding(.horizontal, 6)
        .padding(.top, 14)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// What to finish fast, above the shelves: a flame on orange, the count and the first names. Hidden when nothing
/// is about to go off.
private struct UrgentCard: View {
    let lines: [StockLine]

    var body: some View {
        if !lines.isEmpty {
            HStack(alignment: .top, spacing: 12) {
                IconTile(systemImage: "flame", color: Crouton.heat, size: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text(lines.count == 1 ? "1 produit à finir vite" : "\(lines.count) produits à finir vite")
                        .font(.system(size: 17, weight: .semibold))
                    Text(names)
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
            .croutonCard(padding: 14)
            .accessibilityElement(children: .combine)
        }
    }

    /// "Lait, Pain, Crème et 2 autres".
    private var names: String {
        let shown = lines.prefix(3).map(\.name)
        let rest = lines.count - shown.count
        return RecipeRescue.list(rest > 0 ? shown + [rest == 1 ? "1 autre" : "\(rest) autres"] : shown)
    }
}

#if DEBUG
#Preview {
    let store = KitchenStore(service: PreviewKitchenService())
    StockScreen()
        .environment(store)
        .task { await store.load() }
}
#endif
