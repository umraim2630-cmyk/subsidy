import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @State private var showPaywall = false
    @State private var showResetConfirm = false

    var body: some View {
        NavigationStack {
            List {
                profileSection
                planSection
                aboutSection
                dangerSection
            }
            .navigationTitle("設定")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .confirmationDialog(
                "すべてのデータをリセットしますか？",
                isPresented: $showResetConfirm,
                titleVisibility: .visible
            ) {
                Button("リセットする", role: .destructive) {
                    model.resetAll()
                }
                Button("キャンセル", role: .cancel) {}
            } message: {
                Text("プロフィール・進捗・プラン状態（デモ）が削除されます。")
            }
        }
    }

    // MARK: - プロフィール

    private var profileSection: some View {
        Section("プロフィール") {
            if let profile = model.profile {
                LabeledContent("お住まい", value: "\(profile.prefecture)\(profile.municipality)")
                LabeledContent("年齢", value: "\(profile.age) 歳")
                LabeledContent("世帯年収", value: "約 \(profile.householdIncomeMan.formatted()) 万円")
                LabeledContent("子ども", value: profile.hasChildren ? "\(profile.childAges.count) 人" : "なし")
                LabeledContent("ライフイベント", value: "\(profile.lifeEvents.count) 件")

                NavigationLink {
                    ProfileFormView(initial: profile, submitLabel: "更新して再診断") { updated in
                        model.profile = updated
                    }
                } label: {
                    Label("プロフィールを更新して再診断", systemImage: "arrow.triangle.2.circlepath")
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
    }

    // MARK: - プラン

    private var planSection: some View {
        Section("プラン") {
            if model.isPremium {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("年額プラン利用中")
                            .font(.subheadline.weight(.semibold))
                        Text("すべての手順と書類作成が使えます")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } icon: {
                    Image(systemName: "crown.fill")
                        .foregroundStyle(.orange)
                }
            } else {
                Button {
                    showPaywall = true
                } label: {
                    Label("年額プランで全機能を解放", systemImage: "lock.open.fill")
                }
            }
        }
    }

    // MARK: - このアプリについて

    private var aboutSection: some View {
        Section("このアプリについて") {
            LabeledContent("バージョン", value: "1.0")
            NavigationLink("免責事項・情報の取り扱い") {
                DisclaimerDetailView()
            }
        }
    }

    // MARK: - リセット

    private var dangerSection: some View {
        Section {
            Button(role: .destructive) {
                showResetConfirm = true
            } label: {
                Label("すべてのデータをリセット", systemImage: "trash")
            }
        }
    }
}

struct DisclaimerDetailView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("免責事項")
                    .font(.title2.bold())

                Text("""
                本アプリに掲載している制度の内容・金額・条件は、公開情報をもとにした代表的な目安です。制度は年度・自治体・個別の状況によって異なり、予告なく変更・終了することがあります。

                受給の可否や金額を保証するものではありません。申請にあたっては、必ず各制度の公式サイト・窓口で最新情報をご確認ください。

                本アプリの利用により生じたいかなる損害についても、開発者は責任を負いかねます。
                """)
                .font(.subheadline)

                Text("情報の取り扱い")
                    .font(.title2.bold())
                    .padding(.top, 8)

                Text("""
                入力されたプロフィール情報は、この端末内にのみ保存され、外部サーバーには送信されません。
                """)
                .font(.subheadline)
            }
            .padding()
        }
        .navigationTitle("免責事項")
        .navigationBarTitleDisplayMode(.inline)
    }
}
