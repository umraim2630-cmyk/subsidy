import SwiftUI

/// 年額プランのペイウォール。
/// このデモではローカルフラグを切り替えるだけ。本番では StoreKit 2 の
/// Product.purchase() と Transaction 検証に置き換える。
struct PaywallView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header

                    VStack(alignment: .leading, spacing: 18) {
                        featureRow(
                            icon: "checklist",
                            title: "全制度のやることリスト",
                            detail: "申請場所・期限・つまずきポイントまで、受け取りまでの全手順を解放します。"
                        )
                        featureRow(
                            icon: "doc.badge.plus",
                            title: "書類作成とPDF出力",
                            detail: "医療費集計表・申請書の下書き・引っ越しチェックリストをアプリで作成できます。"
                        )
                        featureRow(
                            icon: "arrow.triangle.2.circlepath",
                            title: "ライフイベントの変化に追従",
                            detail: "プロフィールを更新するたびに、使える制度を何度でも再診断できます。"
                        )
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()

                    priceCard

                    Button {
                        withAnimation {
                            model.isPremium = true
                        }
                        dismiss()
                    } label: {
                        Text("年額プランをはじめる（デモ）")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)

                    Button("購入を復元する") {
                        // 本番では AppStore.sync() / Transaction.currentEntitlements を確認
                        dismiss()
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                    Text("これはデモ実装です。実際の課金は行われません。本番リリース時は StoreKit 2 による自動更新サブスクリプションとレシート検証を実装してください。")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "crown.fill")
                .font(.system(size: 44))
                .foregroundStyle(LinearGradient.premium)
            Text("もらい損ねゼロへ")
                .font(.title.bold())
            Text("診断だけで終わらせない。\n受け取るまでを、このアプリがガイドします。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 12)
    }

    private var priceCard: some View {
        VStack(spacing: 6) {
            Text("年額プラン")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text("¥3,600")
                    .font(.system(size: 38, weight: .heavy, design: .rounded))
                Text("/ 年")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            Text("月あたり300円。給付金1件で元が取れます。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(Color.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.orange.opacity(0.4), lineWidth: 1.5)
        )
    }

    private func featureRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.orange)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
