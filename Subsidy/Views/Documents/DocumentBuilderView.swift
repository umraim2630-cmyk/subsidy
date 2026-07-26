import SwiftUI

/// テンプレートごとの入力フォームと PDF 出力。
struct DocumentBuilderView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let template: DocumentTemplateID

    // 医療費集計表
    @State private var medicalItems: [MedicalExpenseItem] = [MedicalExpenseItem()]

    // 申請書 下書きシート
    @State private var applicantName = ""
    @State private var addressDetail = ""
    @State private var phone = ""
    @State private var selectedBenefitID: String = ""

    // 引っ越しチェックリスト
    @State private var movingDate = Date()

    @State private var pdfURL: URL?

    private var candidateBenefits: [Benefit] {
        model.matches.isEmpty ? BenefitCatalog.all : model.matches.map(\.benefit)
    }

    private var selectedBenefit: Benefit? {
        candidateBenefits.first { $0.id == selectedBenefitID } ?? candidateBenefits.first
    }

    var body: some View {
        Form {
            switch template {
            case .medicalExpenseList: medicalForm
            case .applicationDraft: applicationForm
            case .movingChecklist: movingForm
            }

            exportSection
        }
        .navigationTitle(template.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("閉じる") { dismiss() }
            }
        }
        .onAppear {
            if selectedBenefitID.isEmpty {
                selectedBenefitID = candidateBenefits.first?.id ?? ""
            }
        }
    }

    // MARK: - 医療費集計表

    private var medicalForm: some View {
        Group {
            Section {
                ForEach($medicalItems) { $item in
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("医療を受けた人（例: 本人）", text: $item.person)
                        TextField("病院・薬局などの名称", text: $item.payee)
                        Picker("区分", selection: $item.category) {
                            ForEach(MedicalExpenseItem.categories, id: \.self) { Text($0) }
                        }
                        HStack {
                            Text("支払額")
                            TextField("金額（円）", value: $item.amount, format: .number)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                            Text("円")
                        }
                    }
                    .padding(.vertical, 4)
                }
                .onDelete { medicalItems.remove(atOffsets: $0) }

                Button {
                    withAnimation { medicalItems.append(MedicalExpenseItem()) }
                } label: {
                    Label("明細を追加", systemImage: "plus.circle.fill")
                }
            } header: {
                Text("医療費の明細")
            } footer: {
                Text("領収書は5年間の保管が必要です。保険金などで補填された金額は差し引いて記入してください。")
            }

            Section {
                HStack {
                    Text("合計")
                    Spacer()
                    Text("\(medicalTotal.formatted()) 円")
                        .font(.headline)
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
    }

    private var medicalTotal: Int {
        medicalItems.reduce(0) { $0 + $1.amount }
    }

    // MARK: - 申請書 下書きシート

    private var applicationForm: some View {
        Group {
            Section("対象の制度") {
                Picker("制度", selection: $selectedBenefitID) {
                    ForEach(candidateBenefits) { benefit in
                        Text(benefit.name).tag(benefit.id)
                    }
                }
                .pickerStyle(.navigationLink)
            }
            Section("申請者情報") {
                TextField("氏名", text: $applicantName)
                LabeledContent("住所") {
                    Text("\(model.profile?.prefecture ?? "")\(model.profile?.municipality ?? "")")
                }
                TextField("番地・建物名など", text: $addressDetail)
                TextField("電話番号", text: $phone)
                    .keyboardType(.phonePad)
            }
        }
    }

    // MARK: - 引っ越しチェックリスト

    private var movingForm: some View {
        Section("引っ越し情報") {
            DatePicker("引っ越し予定日", selection: $movingDate, displayedComponents: .date)
            LabeledContent("転入先") {
                Text("\(model.profile?.prefecture ?? "")\(model.profile?.municipality ?? "")")
            }
        }
    }

    // MARK: - PDF 出力

    private var exportSection: some View {
        Section {
            Button {
                generatePDF()
            } label: {
                Label("PDFを作成", systemImage: "doc.badge.arrow.up.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }

            if let pdfURL {
                ShareLink(item: pdfURL) {
                    Label("PDFを共有・保存", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
            }
        } footer: {
            if pdfURL != nil {
                Text("PDFを作成しました。共有からファイルに保存・印刷ができます。")
            }
        }
    }

    @MainActor
    private func generatePDF() {
        let content: AnyView
        switch template {
        case .medicalExpenseList:
            content = AnyView(MedicalExpensePDFSheet(items: medicalItems, total: medicalTotal))
        case .applicationDraft:
            content = AnyView(
                ApplicationDraftPDFSheet(
                    benefit: selectedBenefit,
                    name: applicantName,
                    address: "\(model.profile?.prefecture ?? "")\(model.profile?.municipality ?? "")\(addressDetail)",
                    phone: phone
                )
            )
        case .movingChecklist:
            content = AnyView(MovingChecklistPDFSheet(movingDate: movingDate))
        }
        pdfURL = PDFExporter.export(content, fileName: template.rawValue)
    }
}

// MARK: - 医療費明細アイテム

struct MedicalExpenseItem: Identifiable {
    let id = UUID()
    var person: String = ""
    var payee: String = ""
    var category: String = "診察・治療"
    var amount: Int = 0

    static let categories = ["診察・治療", "医薬品購入", "介護保険サービス", "通院交通費", "その他"]
}
