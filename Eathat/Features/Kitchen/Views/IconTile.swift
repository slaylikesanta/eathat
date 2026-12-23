import SwiftUI

/// Crouton's settings icon: a white symbol on a coloured rounded square.
struct IconTile: View {
    let systemImage: String
    let color: Color
    var size: CGFloat = 30

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: size * 0.5, weight: .semibold))
            .symbolVariant(.fill)
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(color.gradient, in: .rect(cornerRadius: size * 0.27))
            .accessibilityHidden(true)
    }
}

/// A best-before date in a tinted capsule: red once past, orange within two days, grey within the week.
struct UrgencyBadge: View {
    let text: String
    let tone: UrgencyTone

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(color)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(color.opacity(tone == .soon ? 0.1 : 0.14), in: .capsule)
    }

    private var color: Color {
        switch tone {
        case .expired: .red
        case .urgent: Crouton.heat
        case .soon, .calm: .secondary
        }
    }
}

/// The anti-waste note of a recipe: a leaf on mint, and what cooking it saves from the bin ("Épinards (dans 2 j)").
struct RescueBanner: View {
    let items: [String]

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            IconTile(systemImage: "leaf", color: Crouton.green, size: 34)
            VStack(alignment: .leading, spacing: 2) {
                Text(items.count == 1 ? "Sauve un produit" : "Sauve \(items.count) produits")
                    .font(.system(size: 17, weight: .semibold))
                Text(RecipeRescue.list(items))
                    .font(.system(size: 15))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Crouton.mint.opacity(0.55), in: .rect(cornerRadius: 22))
        .accessibilityElement(children: .combine)
    }
}
