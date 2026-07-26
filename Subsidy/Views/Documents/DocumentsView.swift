import SwiftUI

/// 書類作成のトップ画面。テンプレートを選んで PDF を作成する。
struct DocumentsView: View {
    @Environment(AppModel.self) private var model
    @State private var showPaywall = false
    @State private var selectedTemplate: DocumentTemplateID?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("申請に使う書類の下書きや集計表を作成して、PDFで保存・共有できます。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    ForEach(DocumentTemplateID.allCases) { template in
                        Button {
                            if model.isPremium {
                                selectedTemplate = template
                            } else {
                                showPaywall = true
                            }
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: template.icon)
                                    .font(.title2)
                                    .foregroundStyle(.white)
                                    .frame(width: 48, height: 48)
                                    .background(LinearGradient.hero, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(template.rawValue)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    Text(template.summary)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.leading)
                                }

                                Spacer()

                                Image(systemName: model.isPremium ? "chevron.right" : "lock.fill")
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(16)
                            .cardStyle()
                        }
                        .buttonStyle(.plain)
                    }

                    if !model.isPremium {
                        Text("書類作成は年額プランの機能です。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    DisclaimerText()
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("書類作成")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .sheet(item: $selectedTemplate) { template in
                NavigationStack {
                    DocumentBuilderView(template: template)
                }
            }
        }
    }
}
