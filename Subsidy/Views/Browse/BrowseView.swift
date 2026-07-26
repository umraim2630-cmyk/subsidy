import SwiftUI

/// すべての制度をカテゴリ・キーワードで探す画面。
struct BrowseView: View {
    @Environment(AppModel.self) private var model
    @State private var searchText = ""
    @State private var selectedCategory: LifeEventCategory?

    private var matchedIDs: Set<String> {
        Set(model.matches.map(\.id))
    }

    private var filtered: [Benefit] {
        BenefitCatalog.all.filter { benefit in
            let categoryOK = selectedCategory == nil || benefit.category == selectedCategory
            let searchOK = searchText.isEmpty
                || benefit.name.localizedCaseInsensitiveContains(searchText)
                || benefit.summary.localizedCaseInsensitiveContains(searchText)
            return categoryOK && searchOK
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                categoryFilter

                List {
                    ForEach(filtered) { benefit in
                        NavigationLink {
                            BenefitDetailView(
                                benefit: benefit,
                                confidence: model.matches.first { $0.id == benefit.id }?.confidence
                            )
                        } label: {
                            BrowseRow(benefit: benefit, isMatched: matchedIDs.contains(benefit.id))
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .overlay {
                    if filtered.isEmpty {
                        ContentUnavailableView.search(text: searchText)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("制度をさがす")
            .searchable(text: $searchText, prompt: "制度名・キーワードで検索")
        }
    }

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(label: "すべて", icon: "square.grid.2x2", category: nil)
                ForEach(LifeEventCategory.allCases) { category in
                    filterChip(label: category.rawValue, icon: category.icon, category: category)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
    }

    private func filterChip(label: String, icon: String, category: LifeEventCategory?) -> some View {
        let isSelected = selectedCategory == category
        return Button {
            withAnimation(.spring(duration: 0.25)) {
                selectedCategory = category
            }
        } label: {
            Label(label, systemImage: icon)
                .font(.footnote.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    isSelected ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(Color(.secondarySystemGroupedBackground)),
                    in: Capsule()
                )
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

struct BrowseRow: View {
    let benefit: Benefit
    let isMatched: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: benefit.category.icon)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(benefit.category.tint, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(benefit.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                Text(benefit.amountText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                if isMatched {
                    Label("あなたに該当", systemImage: "checkmark.seal.fill")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.green)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
