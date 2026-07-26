import SwiftUI

struct BenefitDetailView: View {
    @Environment(AppModel.self) private var model
    let benefit: Benefit
    let confidence: MatchConfidence?

    @State private var showPaywall = false
    @State private var documentTemplate: DocumentTemplateID?

    init(benefit: Benefit, confidence: MatchConfidence? = nil) {
        self.benefit = benefit
        self.confidence = confidence
    }

    init(result: MatchResult) {
        self.benefit = result.benefit
        self.confidence = result.confidence
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                conditionsCard
                stepsCard
                if !benefit.documents.isEmpty {
                    documentsCard
                }
                footerInfo
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(benefit.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        .sheet(item: $documentTemplate) { template in
            NavigationStack {
                DocumentBuilderView(template: template)
            }
        }
    }

    // MARK: - ヘッダー

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                KindBadge(kind: benefit.kind)
                if let confidence {
                    ConfidenceBadge(confidence: confidence)
                }
            }

            Text(benefit.name)
                .font(.title2.bold())

            Text(benefit.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 6) {
                Label(benefit.amountText, systemImage: "yensign.circle.fill")
                    .font(.headline)
                    .foregroundStyle(benefit.category.tint)
                if let deadline = benefit.deadline {
                    Label(deadline, systemImage: "calendar.badge.exclamationmark")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.red)
                }
                Label(benefit.agency, systemImage: "building.columns.fill")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(benefit.category.tint.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    // MARK: - 条件

    private var conditionsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("主な条件", systemImage: "checkmark.seal.fill")
                .font(.headline)

            ForEach(benefit.conditions, id: \.self) { condition in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 6))
                        .foregroundStyle(benefit.category.tint)
                        .padding(.top, 6)
                    Text(condition)
                        .font(.subheadline)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    // MARK: - やることリスト

    private var stepsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("やることリスト", systemImage: "checklist")
                    .font(.headline)
                Spacer()
                if model.isPremium {
                    Text("\(model.completedStepsCount(for: benefit))/\(benefit.steps.count) 完了")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }

            ForEach(Array(benefit.steps.enumerated()), id: \.element.id) { index, step in
                if model.isPremium || index == 0 {
                    StepRow(
                        index: index,
                        step: step,
                        tint: benefit.category.tint,
                        isDone: model.isStepDone(benefitID: benefit.id, index: index),
                        isLast: index == benefit.steps.count - 1
                    ) {
                        model.toggleStep(benefitID: benefit.id, index: index)
                    }
                } else {
                    LockedStepRow(index: index, title: step.title, isLast: index == benefit.steps.count - 1) {
                        showPaywall = true
                    }
                }
            }

            if !model.isPremium {
                Button {
                    showPaywall = true
                } label: {
                    Label("すべての手順を解放する", systemImage: "lock.open.fill")
                        .font(.subheadline.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    // MARK: - 必要書類

    private var documentsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("必要書類", systemImage: "doc.on.doc.fill")
                .font(.headline)

            ForEach(benefit.documents) { document in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: document.canCreateInApp ? "doc.badge.plus" : "doc.text")
                        .foregroundStyle(document.canCreateInApp ? benefit.category.tint : .secondary)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(document.name)
                            .font(.subheadline.weight(.semibold))
                        Text("入手先: \(document.obtainFrom)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if let templateID = document.templateID {
                            Button {
                                if model.isPremium {
                                    documentTemplate = templateID
                                } else {
                                    showPaywall = true
                                }
                            } label: {
                                Label(
                                    model.isPremium ? "このアプリで作成する" : "作成機能を解放する",
                                    systemImage: model.isPremium ? "square.and.pencil" : "lock.fill"
                                )
                                .font(.caption.weight(.bold))
                            }
                            .buttonStyle(.bordered)
                            .tint(benefit.category.tint)
                            .padding(.top, 2)
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    // MARK: - フッター

    private var footerInfo: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let urlString = benefit.officialURL, let url = URL(string: urlString) {
                Link(destination: url) {
                    Label("公式サイトで最新情報を確認", systemImage: "safari.fill")
                        .font(.subheadline.weight(.semibold))
                }
            }
            DisclaimerText()
        }
        .padding(.horizontal, 4)
    }
}

// MARK: - ステップ行

struct StepRow: View {
    let index: Int
    let step: ActionStep
    let tint: Color
    let isDone: Bool
    let isLast: Bool
    let toggle: () -> Void

    @State private var expanded = true

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                Button(action: toggle) {
                    ZStack {
                        Circle()
                            .fill(isDone ? tint : tint.opacity(0.12))
                            .frame(width: 30, height: 30)
                        if isDone {
                            Image(systemName: "checkmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(.white)
                        } else {
                            Text("\(index + 1)")
                                .font(.footnote.weight(.bold))
                                .foregroundStyle(tint)
                        }
                    }
                }
                .buttonStyle(.plain)
                .sensoryFeedback(.success, trigger: isDone)

                if !isLast {
                    Rectangle()
                        .fill(tint.opacity(0.2))
                        .frame(width: 2)
                        .frame(minHeight: 24)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Button {
                    withAnimation(.spring(duration: 0.25)) { expanded.toggle() }
                } label: {
                    HStack {
                        Text(step.title)
                            .font(.subheadline.weight(.bold))
                            .strikethrough(isDone, color: .secondary)
                            .foregroundStyle(isDone ? .secondary : .primary)
                            .multilineTextAlignment(.leading)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.tertiary)
                            .rotationEffect(.degrees(expanded ? 0 : -90))
                    }
                }
                .buttonStyle(.plain)

                if expanded {
                    Text(step.detail)
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    if let place = step.place {
                        Label(place, systemImage: "mappin.circle.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(tint)
                    }
                    if let note = step.note {
                        Label(note, systemImage: "exclamationmark.triangle.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.orange)
                    }
                }
            }
            .padding(.bottom, isLast ? 0 : 12)
        }
    }
}

// MARK: - ロックされたステップ行

struct LockedStepRow: View {
    let index: Int
    let title: String
    let isLast: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 12) {
                VStack(spacing: 0) {
                    ZStack {
                        Circle()
                            .fill(Color.secondary.opacity(0.12))
                            .frame(width: 30, height: 30)
                        Image(systemName: "lock.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                    if !isLast {
                        Rectangle()
                            .fill(Color.secondary.opacity(0.15))
                            .frame(width: 2)
                            .frame(minHeight: 16)
                    }
                }

                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .blur(radius: 3)
                    .multilineTextAlignment(.leading)

                Spacer()
            }
            .padding(.bottom, isLast ? 0 : 12)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - AppModel ヘルパー

extension AppModel {
    func completedStepsCount(for benefit: Benefit) -> Int {
        min(completedSteps[benefit.id]?.count ?? 0, benefit.steps.count)
    }
}
