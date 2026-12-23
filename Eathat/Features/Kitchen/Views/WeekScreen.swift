import SwiftUI

/// The week as Crouton's "Meal Plan": "…" in a circle at the top right, a large title, then one white
/// card per day for the next seven days (today's ringed in blue), each with its grey header ("Lundi 16 nov.", "+",
/// "…"), slot pills (Midi, Soir) and the recipes planned, by Claude or with "+". Tap a recipe to open it.
struct WeekScreen: View {
    @Environment(KitchenStore.self) private var store
    @State private var adding: MealWeek.Day?
    @State private var opened: StockLine?

    var body: some View {
        NavigationStack {
            ScrollView { days }
            .background(Crouton.canvas)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu("Plus", systemImage: "ellipsis") {
                        Button("Actualiser", systemImage: "arrow.clockwise") { Task { await store.load() } }
                    }
                    .tint(.primary)
                }
            }
            .refreshable { await store.load() }
            .overlay { KitchenPlaceholder() }
            .navigationDestination(for: Recipe.ID.self) { RecipeDetailScreen(recipeId: $0) }
            .sheet(item: $adding) { AddMealSheet(day: $0) }
            .sheet(item: $opened) { StockLineSheet(line: $0) }
            .kitchenErrorAlert()
        }
        .tint(Crouton.blue)
    }
}

private extension WeekScreen {
    var days: some View {
        VStack(alignment: .leading, spacing: 12) {
            HomeHeader()
            hero
            if !urgent.isEmpty {
                UrgentStrip(lines: urgent) { opened = $0 }
                    .padding(.top, 8)
            }
            HomeSectionTitle(title: "Cette semaine", systemImage: "calendar")
                .padding(.top, 8)
            ForEach(store.week) { day in
                DayCard(day: day) { adding = day }
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
        .readableWidth()
    }

    /// The next meal planned, large; when none, the recipe that saves the most, with a button to plan it tonight.
    var hero: some View {
        TimelineView(.everyMinute) { context in
            let hour = Calendar.current.component(.hour, from: context.date)
            if let next = MealWeek.next(in: store.week, hour: hour), let recipe = store.recipe(id: next.meal.recipeId) {
                NavigationLink(value: recipe.id) {
                    HomeHero(recipe: recipe, eyebrow: next.label, eyebrowImage: next.meal.slot.systemImage,
                             rescued: store.rescued(by: recipe).count)
                }
                .buttonStyle(.plain)
            } else if let suggestion = store.recipesByUrgency.first {
                idea(suggestion)
            }
        }
    }

    func idea(_ recipe: Recipe) -> some View {
        NavigationLink(value: recipe.id) {
            HomeHero(recipe: recipe, eyebrow: "Idée anti-gaspi", eyebrowImage: "leaf.fill",
                     rescued: store.rescued(by: recipe).count)
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            Button {
                guard let today = store.week.first else { return }
                Task { await store.addToPlan(recipe, day: today.day, slot: .soir) }
            } label: {
                Label("Ce soir", systemImage: "plus")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Crouton.blue)
                    .padding(.horizontal, 14)
                    .frame(height: 36)
                    .background(.white, in: .capsule)
                    .shadow(color: .black.opacity(0.15), radius: 6, y: 2)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Planifier ce soir")
            .padding(14)
        }
    }

    var urgent: [StockLine] {
        StockShelves.urgent(store.lines)
    }
}

/// Loading and failure over a kitchen screen.
struct KitchenPlaceholder: View {
    @Environment(KitchenStore.self) private var store

    var body: some View {
        switch store.phase {
        case .idle, .loading:
            ProgressView()

        case let .failed(message) where store.lines.isEmpty:
            ContentUnavailableView(
                "Stock indisponible",
                systemImage: "wifi.exclamationmark",
                description: Text(message)
            )

        default:
            EmptyView()
        }
    }
}

extension View {
    /// "Ça n'a pas marché" when a quick action failed.
    func kitchenErrorAlert() -> some View {
        modifier(KitchenErrorAlert())
    }
}

private struct KitchenErrorAlert: ViewModifier {
    @Environment(KitchenStore.self) private var store

    func body(content: Content) -> some View {
        content.alert("Ça n'a pas marché", isPresented: hasError) {
            Button("OK", role: .cancel) { store.actionError = nil }
        } message: {
            Text(store.actionError ?? "")
        }
    }

    private var hasError: Binding<Bool> {
        Binding { store.actionError != nil } set: { if !$0 { store.actionError = nil } }
    }
}

#if DEBUG
#Preview {
    let store = KitchenStore(service: PreviewKitchenService())
    WeekScreen()
        .environment(store)
        .task { await store.load() }
}
#endif
