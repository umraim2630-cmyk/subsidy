import SwiftUI

/// プロフィール入力フォーム。オンボーディングと設定からの編集の両方で使う。
struct ProfileFormView: View {
    let initial: UserProfile?
    let submitLabel: String
    let onComplete: (UserProfile) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draft: UserProfile
    @State private var stepIndex: Int = 0

    private let stepTitles = ["基本情報", "世帯の情報", "ライフイベント"]

    init(initial: UserProfile?, submitLabel: String = "診断する", onComplete: @escaping (UserProfile) -> Void) {
        self.initial = initial
        self.submitLabel = submitLabel
        self.onComplete = onComplete
        _draft = State(initialValue: initial ?? UserProfile())
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            TabView(selection: $stepIndex) {
                basicsStep.tag(0)
                householdStep.tag(1)
                lifeEventStep.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            footer
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("あなたの情報")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - ヘッダー（進捗）

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                ForEach(0..<stepTitles.count, id: \.self) { index in
                    Capsule()
                        .fill(index <= stepIndex ? Color.accentColor : Color.secondary.opacity(0.2))
                        .frame(height: 5)
                }
            }
            Text("STEP \(stepIndex + 1)/\(stepTitles.count)　\(stepTitles[stepIndex])")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
        .padding(.top, 12)
        .animation(.spring(duration: 0.3), value: stepIndex)
    }

    // MARK: - STEP 1: 基本情報

    private var basicsStep: some View {
        Form {
            Section("お住まい") {
                Picker("都道府県", selection: $draft.prefecture) {
                    ForEach(Japan.prefectures, id: \.self) { Text($0) }
                }
                TextField("市区町村（例: 港区）", text: $draft.municipality)
            }
            Section("年齢") {
                Stepper("\(draft.age) 歳", value: $draft.age, in: 18...100)
            }
            Section("働き方") {
                Picker("就業状況", selection: $draft.employment) {
                    ForEach(EmploymentStatus.allCases) { status in
                        Text(status.rawValue).tag(status)
                    }
                }
                .pickerStyle(.menu)
            }
        }
        .scrollContentBackground(.hidden)
    }

    // MARK: - STEP 2: 世帯

    private var householdStep: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("世帯年収")
                        Spacer()
                        Text("約 \(draft.householdIncomeMan.formatted()) 万円")
                            .font(.headline)
                            .foregroundStyle(Color.accentColor)
                            .contentTransition(.numericText())
                    }
                    Slider(
                        value: Binding(
                            get: { Double(draft.householdIncomeMan) },
                            set: { draft.householdIncomeMan = Int($0 / 10) * 10 }
                        ),
                        in: 0...2000
                    )
                    Text("所得制限のある制度の判定に使います。おおよそでかまいません。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            } header: {
                Text("収入")
            }

            Section("配偶者") {
                Toggle("配偶者がいる", isOn: $draft.hasSpouse)
            }

            Section {
                ForEach(draft.childAges.indices, id: \.self) { index in
                    Stepper(
                        "第\(index + 1)子　\(draft.childAges[index]) 歳",
                        value: $draft.childAges[index],
                        in: 0...25
                    )
                }
                .onDelete { draft.childAges.remove(atOffsets: $0) }

                Button {
                    withAnimation { draft.childAges.append(0) }
                } label: {
                    Label("子どもを追加", systemImage: "plus.circle.fill")
                }
            } header: {
                Text("子ども")
            } footer: {
                Text("児童手当や高校無償化など、年齢で判定される制度があります。左にスワイプで削除できます。")
            }
        }
        .scrollContentBackground(.hidden)
    }

    // MARK: - STEP 3: ライフイベント

    private var lifeEventStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("この1年にあった・これから予定していることを選んでください")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(LifeEventCategory.selectable) { event in
                        LifeEventChip(
                            event: event,
                            isSelected: draft.lifeEvents.contains(event)
                        ) {
                            withAnimation(.spring(duration: 0.25)) {
                                if draft.lifeEvents.contains(event) {
                                    draft.lifeEvents.remove(event)
                                } else {
                                    draft.lifeEvents.insert(event)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)

                Text("あとから設定でいつでも変更できます。ライフイベントが変わったら更新すると、使える制度が最新になります。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            }
            .padding(.vertical)
        }
    }

    // MARK: - フッター

    private var footer: some View {
        HStack(spacing: 12) {
            if stepIndex > 0 {
                Button {
                    withAnimation { stepIndex -= 1 }
                } label: {
                    Text("戻る")
                        .frame(maxWidth: 100)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.bordered)
            }

            Button {
                if stepIndex < stepTitles.count - 1 {
                    withAnimation { stepIndex += 1 }
                } else {
                    onComplete(draft)
                    dismiss()
                }
            } label: {
                Text(stepIndex < stepTitles.count - 1 ? "次へ" : submitLabel)
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .background(.bar)
    }
}

// MARK: - ライフイベント選択チップ

struct LifeEventChip: View {
    let event: LifeEventCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: event.icon)
                    .font(.title2)
                    .foregroundStyle(isSelected ? .white : event.tint)
                    .frame(height: 28)
                Text(event.rawValue)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(isSelected ? .white : .primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .padding(.horizontal, 8)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? AnyShapeStyle(event.tint) : AnyShapeStyle(Color(.secondarySystemGroupedBackground)))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isSelected ? event.tint : Color.secondary.opacity(0.15), lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isSelected)
    }
}
