import SwiftUI

struct HomeView: View {
    @Environment(AppModel.self) private var model
    @State private var showPaywall = false
    @State private var animatedTotal: Int = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    heroCard

                    if !model.isPremium {
                        premiumBanner
                    }

                    if model.matches.isEmpty {
                        emptyState
                    } else {
                        ForEach(MatchingEngine.grouped(model.matches), id: \.category) { group in
                            categorySection(group.category, items: group.items)
                        }
                    }

                    DisclaimerText()
                        .padding(.horizontal, 4)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("もらえるナビ")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .onAppear {
                animatedTotal = 0
                withAnimation(.spring(duration: 1.2)) {
                    animatedTotal = model.totalMaxYen
                }
            }
            .onChange(of: model.totalMaxYen) { _, newValue in
                withAnimation(.spring(duration: 0.8)) {
                    animatedTotal = newValue
                }
            }
        }
    }

    // MARK: - ヒーローカード

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("あなたが受け取れる可能性のある金額", systemImage: "sparkles")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.9))

            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text("最大")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
                Text(animatedTotal.yenCompact)
                    .font(.system(size: 42, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText(value: Double(animatedTotal)))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            }

            HStack(spacing: 8) {
                statChip(count: model.matches.count, label: "該当制度")
                statChip(count: MatchingEngine.count(of: .subsidy, in: model.matches), label: "補助金・給付金")
                statChip(count: MatchingEngine.count(of: .taxBreak, in: model.matches), label: "税制優遇")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(LinearGradient.hero, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: Color.blue.opacity(0.3), radius: 12, y: 6)
    }

    private func statChip(count: Int, label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(count)")
                .font(.headline)
                .foregroundStyle(.white)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - プレミアム誘導

    private var premiumBanner: some View {
        Button {
            showPaywall = true
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "lock.open.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
                VStack(alignment: .leading, spacing: 3) {
                    Text("受け取りまでの全手順を解放")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                    Text("やることリスト・書類作成が使える年額プラン")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.9))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding(16)
            .background(LinearGradient.premium, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - カテゴリセクション

    private func categorySection(_ category: LifeEventCategory, items: [MatchResult]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(category.rawValue, systemImage: category.icon)
                .font(.headline)
                .foregroundStyle(category.tint)

            ForEach(items) { result in
                NavigationLink {
                    BenefitDetailView(result: result)
                } label: {
                    BenefitCard(result: result)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 空状態

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "tray.fill")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("該当する制度が見つかりませんでした")
                .font(.headline)
            Text("ライフイベントを追加すると、使える制度が見つかる可能性があります。設定からプロフィールを更新してみてください。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .cardStyle()
    }
}

// MARK: - 制度カード

struct BenefitCard: View {
    @Environment(AppModel.self) private var model
    let result: MatchResult

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                KindBadge(kind: result.benefit.kind)
                Spacer()
                if model.isPremium, model.progress(for: result.benefit) > 0 {
                    ZStack {
                        ProgressRing(progress: model.progress(for: result.benefit), lineWidth: 4, tint: result.benefit.category.tint)
                            .frame(width: 26, height: 26)
                        if model.progress(for: result.benefit) >= 1 {
                            Image(systemName: "checkmark")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(result.benefit.category.tint)
                        }
                    }
                }
            }

            Text(result.benefit.name)
                .font(.headline)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)

            Text(result.benefit.amountText)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(result.benefit.category.tint)

            HStack {
                ConfidenceBadge(confidence: result.confidence)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}
