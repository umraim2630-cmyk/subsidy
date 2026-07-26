import SwiftUI

// MARK: - PDF 共通パーツ

private struct PDFHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 22, weight: .bold))
            Text(subtitle)
                .font(.system(size: 10))
                .foregroundStyle(.gray)
            Rectangle()
                .fill(Color.black)
                .frame(height: 1.5)
                .padding(.top, 6)
        }
    }
}

private struct PDFFooter: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Rectangle().fill(Color.gray.opacity(0.4)).frame(height: 0.5)
            Text("もらえるナビで作成 ｜ 本書類は下書き・集計用です。提出前に正式な様式・最新の制度情報をご確認ください。")
                .font(.system(size: 8))
                .foregroundStyle(.gray)
        }
    }
}

private func todayString() -> String {
    Date.now.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: Locale(identifier: "ja_JP")))
}

// MARK: - 医療費集計表 PDF

struct MedicalExpensePDFSheet: View {
    let items: [MedicalExpenseItem]
    let total: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            PDFHeader(
                title: "医療費集計表",
                subtitle: "医療費控除の明細書 作成用 ｜ 作成日: \(todayString())"
            )

            Grid(alignment: .leading, horizontalSpacing: 0, verticalSpacing: 0) {
                GridRow {
                    headerCell("医療を受けた人", width: 110)
                    headerCell("病院・薬局など", width: 190)
                    headerCell("区分", width: 120)
                    headerCell("支払額（円）", width: 95)
                }
                ForEach(items) { item in
                    GridRow {
                        bodyCell(item.person, width: 110)
                        bodyCell(item.payee, width: 190)
                        bodyCell(item.category, width: 120)
                        bodyCell(item.amount.formatted(), width: 95, alignment: .trailing)
                    }
                }
                GridRow {
                    bodyCell("", width: 110)
                    bodyCell("", width: 190)
                    bodyCell("合計", width: 120)
                    bodyCell(total.formatted(), width: 95, alignment: .trailing, bold: true)
                }
            }
            .border(Color.black, width: 1)

            VStack(alignment: .leading, spacing: 4) {
                Text("メモ")
                    .font(.system(size: 10, weight: .bold))
                Text("・保険金などで補填される金額は差し引いてください。\n・領収書は提出不要ですが、5年間の保管義務があります。\n・確定申告書等作成コーナー（e-Tax）の「医療費控除の明細書」に転記してください。")
                    .font(.system(size: 9))
                    .foregroundStyle(.gray)
            }

            Spacer()
            PDFFooter()
        }
        .padding(36)
        .foregroundStyle(.black)
    }

    private func headerCell(_ text: String, width: CGFloat) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .bold))
            .frame(width: width, alignment: .leading)
            .padding(6)
            .background(Color.gray.opacity(0.15))
            .border(Color.black.opacity(0.5), width: 0.5)
    }

    private func bodyCell(_ text: String, width: CGFloat, alignment: Alignment = .leading, bold: Bool = false) -> some View {
        Text(text)
            .font(.system(size: 10, weight: bold ? .bold : .regular))
            .frame(width: width, alignment: alignment)
            .padding(6)
            .border(Color.black.opacity(0.5), width: 0.5)
    }
}

// MARK: - 申請書 下書きシート PDF

struct ApplicationDraftPDFSheet: View {
    let benefit: Benefit?
    let name: String
    let address: String
    let phone: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            PDFHeader(
                title: "申請書 下書きシート",
                subtitle: "窓口での申請準備用 ｜ 作成日: \(todayString())"
            )

            if let benefit {
                sectionBox(title: "申請する制度") {
                    infoRow("制度名", benefit.name)
                    infoRow("種類", benefit.kind.rawValue)
                    infoRow("申請先", benefit.agency)
                    infoRow("金額の目安", benefit.amountText)
                    if let deadline = benefit.deadline {
                        infoRow("期限", deadline)
                    }
                }
            }

            sectionBox(title: "申請者情報") {
                infoRow("氏名", name)
                infoRow("住所", address)
                infoRow("電話番号", phone)
            }

            if let benefit, !benefit.documents.isEmpty {
                sectionBox(title: "持ち物チェックリスト") {
                    ForEach(benefit.documents) { document in
                        HStack(alignment: .top, spacing: 6) {
                            Text("□")
                                .font(.system(size: 11))
                            VStack(alignment: .leading, spacing: 1) {
                                Text(document.name)
                                    .font(.system(size: 10, weight: .semibold))
                                Text("入手先: \(document.obtainFrom)")
                                    .font(.system(size: 8))
                                    .foregroundStyle(.gray)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }

            Spacer()
            PDFFooter()
        }
        .padding(36)
        .foregroundStyle(.black)
    }

    private func sectionBox<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
            VStack(alignment: .leading, spacing: 5) {
                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .border(Color.black.opacity(0.6), width: 0.8)
        }
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(label)
                .font(.system(size: 9, weight: .bold))
                .frame(width: 70, alignment: .leading)
                .foregroundStyle(.gray)
            Text(value.isEmpty ? "　" : value)
                .font(.system(size: 10))
        }
    }
}

// MARK: - 引っ越し手続きチェックリスト PDF

struct MovingChecklistPDFSheet: View {
    let movingDate: Date

    private static let sections: [(String, [String])] = [
        ("引っ越し前", [
            "転出届の提出（旧住所の市区町村・引っ越し14日前から）",
            "電気・ガス・水道の解約と新居での開始手続き",
            "インターネット回線の移転手続き",
            "郵便物の転送届（e転居）",
            "国民健康保険の資格喪失手続き（加入者のみ）"
        ]),
        ("引っ越し後 14日以内", [
            "転入届の提出（新住所の市区町村）",
            "マイナンバーカードの住所変更",
            "国民健康保険・国民年金の住所変更（加入者のみ）",
            "児童手当の認定請求（15日以内・子どもがいる場合）",
            "印鑑登録"
        ]),
        ("あわせて確認", [
            "運転免許証の住所変更（警察署・運転免許センター）",
            "車庫証明の変更（車を持っている場合）",
            "銀行・クレジットカード・保険の住所変更",
            "勤務先への住所変更届",
            "自治体の引っ越し関連補助金の確認"
        ])
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            PDFHeader(
                title: "引っ越し手続きチェックリスト",
                subtitle: "引っ越し予定日: \(movingDate.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: Locale(identifier: "ja_JP")))) ｜ 作成日: \(todayString())"
            )

            ForEach(Self.sections, id: \.0) { section in
                VStack(alignment: .leading, spacing: 5) {
                    Text(section.0)
                        .font(.system(size: 12, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.gray.opacity(0.15))

                    ForEach(section.1, id: \.self) { task in
                        HStack(alignment: .top, spacing: 6) {
                            Text("□")
                                .font(.system(size: 11))
                            Text(task)
                                .font(.system(size: 10))
                        }
                    }
                }
            }

            Spacer()
            PDFFooter()
        }
        .padding(36)
        .foregroundStyle(.black)
    }
}
