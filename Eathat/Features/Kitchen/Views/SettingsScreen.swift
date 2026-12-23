import SwiftUI

/// Settings as Crouton's: a large title, then white rounded cards of rows with thin separators and grey notes
/// under them. Shows where the kitchen lives and the preferences Claude cooks by.
struct SettingsScreen: View {
    @Environment(KitchenStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    CroutonTitle("Réglages")
                    kitchen
                    preferences
                    footer
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
                .readableWidth()
            }
            .background(Crouton.canvas)
            .navigationBarTitleDisplayMode(.inline)
            .refreshable { await store.load() }
        }
        .tint(Crouton.blue)
    }

    private var kitchen: some View {
        SettingsCard {
            SettingsRow(title: "Synchronisation", detail: syncText, icon: syncIcon, color: Crouton.blue) {
                Button("Actualiser") { Task { await store.load() } }
                    .fontWeight(.medium)
                    .disabled(store.phase == .loading)
            }
            SettingsDivider()
            SettingsRow(title: "En stock", detail: nil, icon: "basket", color: Crouton.orange) {
                Text(StockFormat.products(store.shelves.flatMap(\.lines).count)).foregroundStyle(.secondary)
            }
            SettingsDivider()
            SettingsRow(title: "Recettes", detail: nil, icon: "book.closed", color: Crouton.green) {
                Text("\(store.recipes.count)").foregroundStyle(.secondary)
            }
            SettingsDivider()
            SettingsRow(title: "Repas cuisinés", detail: nil, icon: "fork.knife", color: Crouton.purple) {
                Text("\(store.eaten.count)").foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder private var preferences: some View {
        SectionTitle(text: "Préférences")
        if !store.preferences.isEmpty {
            SettingsCard {
                ForEach(Array(store.preferences.enumerated()), id: \.element.id) { index, preference in
                    SettingsRow(
                        title: preference.label,
                        detail: preference.value,
                        icon: preference.systemImage,
                        color: Self.tints[index % Self.tints.count]
                    ) { EmptyView() }
                    if preference != store.preferences.last { SettingsDivider() }
                }
            }
        }
        Text("Claude lit ces préférences avant chaque recette. Pour en changer une, dis-le-lui.")
            .font(.system(size: 14))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 16)
    }

    private var footer: some View {
        VStack(spacing: 4) {
            Image(systemName: "leaf.fill")
                .font(.system(size: 18))
                .foregroundStyle(Crouton.green)
                .accessibilityHidden(true)
            Text("Eathat \(Self.version)")
                .font(.system(size: 14, weight: .semibold))
            Text("Cuisiner ce qu'on a, sans rien jeter.")
                .font(.system(size: 13))
        }
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity)
        .padding(.top, 32)
    }

    private var syncIcon: String {
        if case .failed = store.phase { return "exclamationmark.icloud" }
        return "arrow.triangle.2.circlepath"
    }

    private static let tints = [Crouton.purple, Crouton.green, Crouton.heat, Crouton.blue, Crouton.orange]

    private static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    private var syncText: String {
        switch store.phase {
        case .idle, .loading: "Chargement…"
        case .loaded: "À jour avec Claude"
        case let .failed(message): message
        }
    }
}

/// Crouton's settings card: white, big corners.
private struct SettingsCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) { content }
            .background(Crouton.card, in: .rect(cornerRadius: 26))
    }
}

/// A settings row as Crouton's: a coloured icon tile, the title (a grey line under it), something at the right.
private struct SettingsRow<Accessory: View>: View {
    let title: String
    let detail: String?
    let icon: String
    let color: Color
    @ViewBuilder let accessory: Accessory

    var body: some View {
        HStack(spacing: 14) {
            IconTile(systemImage: icon, color: color)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 17, weight: .medium))
                if let detail {
                    Text(detail)
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 8)
            accessory
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .frame(minHeight: 54)
    }
}

/// The thin line between two rows, starting after the icon tiles as iOS draws it.
private struct SettingsDivider: View {
    var body: some View {
        Divider().padding(.leading, 60)
    }
}

/// A grey section name above a card.
private struct SectionTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 6)
            .padding(.top, 20)
            .accessibilityAddTraits(.isHeader)
    }
}

#if DEBUG
#Preview {
    let store = KitchenStore(service: PreviewKitchenService())
    SettingsScreen()
        .environment(store)
        .task { await store.load() }
}
#endif
