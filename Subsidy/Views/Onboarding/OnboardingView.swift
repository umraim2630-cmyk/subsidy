import SwiftUI

struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @State private var showForm = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.hero
                    .ignoresSafeArea()

                VStack(spacing: 28) {
                    Spacer()

                    VStack(spacing: 14) {
                        Image(systemName: "yensign.circle.fill")
                            .font(.system(size: 72))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.2), radius: 10, y: 4)

                        Text("もらえるナビ")
                            .font(.system(size: 40, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)

                        Text("もらえたはずのお金を、\nもらい損ねないために。")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.95))
                            .multilineTextAlignment(.center)
                    }

                    VStack(alignment: .leading, spacing: 18) {
                        featureRow(
                            icon: "person.text.rectangle.fill",
                            title: "3分の入力で診断",
                            detail: "収入やライフイベントを入力すると、使える補助金・税制優遇と合計金額がわかります。"
                        )
                        featureRow(
                            icon: "checklist",
                            title: "やることリストで迷わない",
                            detail: "制度の検索で終わらせません。受け取るまでの手順を1ステップずつ案内します。"
                        )
                        featureRow(
                            icon: "doc.badge.plus",
                            title: "必要書類もアプリで作成",
                            detail: "医療費集計表や申請書の下書きをアプリで作ってPDF出力できます。"
                        )
                    }
                    .padding(20)
                    .background(.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .padding(.horizontal)

                    Spacer()

                    Button {
                        showForm = true
                    } label: {
                        Text("3分で診断をはじめる")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.white)
                    .foregroundStyle(Color(red: 0.10, green: 0.35, blue: 0.95))
                    .padding(.horizontal)
                    .padding(.bottom, 8)

                    Text("診断は無料・登録不要です")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                        .padding(.bottom)
                }
            }
            .navigationDestination(isPresented: $showForm) {
                ProfileFormView(initial: nil, submitLabel: "診断する") { profile in
                    model.profile = profile
                }
            }
        }
    }

    private func featureRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
    }
}
