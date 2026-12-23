import SwiftUI

/// The top of the home: today's date small and grey, then "Bonjour" or "Bonsoir" large.
struct HomeHeader: View {
    var body: some View {
        TimelineView(.everyMinute) { context in
            VStack(alignment: .leading, spacing: 2) {
                Text(MealWeek.dateLine(today: context.date).uppercased())
                    .font(.system(size: 13, weight: .semibold))
                    .tracking(0.6)
                    .foregroundStyle(.secondary)
                Text(MealWeek.greeting(hour: Calendar.current.component(.hour, from: context.date)))
                    .font(.system(size: 34, weight: .bold))
            }
            .padding(.horizontal, 4)
            .padding(.top, 4)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
        }
    }
}

/// The big photo of the next meal (or of an idea when nothing is planned): the photo darkened at the bottom, a
/// frosted capsule saying when ("Ce soir"), the title large in white, then time, servings and what it saves.
struct HomeHero: View {
    let recipe: Recipe
    let eyebrow: String
    let eyebrowImage: String
    let rescued: Int

    var body: some View {
        RecipePhoto(recipe: recipe, emojiSize: 120)
            .frame(height: 300)
            .overlay {
                LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
                    .accessibilityHidden(true)
            }
            .overlay(alignment: .bottomLeading) { words }
            .clipShape(.rect(cornerRadius: 30))
            .contentShape(.rect(cornerRadius: 30))
            .shadow(color: .black.opacity(0.12), radius: 16, y: 8)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(eyebrow, systemImage: eyebrowImage)
                .font(.system(size: 13, weight: .bold))
                .textCase(.uppercase)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.ultraThinMaterial, in: .capsule)
                .environment(\.colorScheme, .dark)
            Text(recipe.title)
                .font(.system(size: 28, weight: .bold))
                .lineLimit(3)
                .minimumScaleFactor(0.85)
                .multilineTextAlignment(.leading)
            Text(meta)
                .font(.system(size: 15, weight: .medium))
                .opacity(0.85)
        }
        .foregroundStyle(.white)
        .padding(18)
        .padding(.trailing, 24)
    }

    private var meta: String {
        let timing = RecipeMeta.timing(recipe)
        return rescued > 0 ? "\(timing) · sauve \(StockFormat.products(rescued).lowercased())" : timing
    }
}

/// "À finir vite" on the home: a row of small cards that scrolls sideways, one per product about to go off.
struct UrgentStrip: View {
    let lines: [StockLine]
    let open: (StockLine) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HomeSectionTitle(title: "À finir vite", systemImage: "flame.fill", tint: Crouton.heat)
            ScrollView(.horizontal) {
                HStack(spacing: 10) {
                    ForEach(lines) { line in
                        Button { open(line) } label: { ProductCard(line: line) }
                            .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 4)
            }
            .scrollIndicators(.hidden)
            .padding(.horizontal, -16)
        }
    }
}

/// A product about to go off: its picture, its name, when it expires in a tinted badge.
private struct ProductCard: View {
    let line: StockLine

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ProductThumb(line: line, size: 48)
            Text(line.name)
                .font(.system(size: 15, weight: .semibold))
                .lineLimit(1)
            UrgencyBadge(text: StockFormat.days(line.daysLeft), tone: StockFormat.tone(line.daysLeft))
        }
        .padding(12)
        .frame(width: 132, alignment: .leading)
        .background(Crouton.card, in: .rect(cornerRadius: 22))
        .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
        .contentShape(.rect(cornerRadius: 22))
    }
}

/// A section of the home: a coloured symbol and a bold name.
struct HomeSectionTitle: View {
    let title: String
    let systemImage: String
    var tint: Color = Crouton.blue

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
                .foregroundStyle(tint)
                .accessibilityHidden(true)
            Text(title)
        }
        .font(.system(size: 21, weight: .bold))
        .padding(.horizontal, 4)
        .padding(.top, 8)
        .accessibilityAddTraits(.isHeader)
    }
}
