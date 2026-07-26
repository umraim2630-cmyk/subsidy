import SwiftUI

// MARK: - カテゴリカラー

extension LifeEventCategory {
    var tint: Color {
        switch self {
        case .housing: return Color(red: 0.13, green: 0.52, blue: 0.96)
        case .car: return Color(red: 0.00, green: 0.65, blue: 0.72)
        case .appliance: return Color(red: 0.42, green: 0.56, blue: 0.14)
        case .childbirth: return Color(red: 0.95, green: 0.42, blue: 0.55)
        case .childcare: return Color(red: 0.95, green: 0.52, blue: 0.19)
        case .education: return Color(red: 0.48, green: 0.36, blue: 0.94)
        case .moving: return Color(red: 0.18, green: 0.66, blue: 0.44)
        case .jobChange: return Color(red: 0.36, green: 0.44, blue: 0.90)
        case .leave: return Color(red: 0.83, green: 0.36, blue: 0.36)
        case .medical: return Color(red: 0.87, green: 0.28, blue: 0.47)
        case .everyone: return Color(red: 0.55, green: 0.48, blue: 0.30)
        }
    }
}

extension BenefitKind {
    var tint: Color {
        switch self {
        case .subsidy: return .green
        case .taxBreak: return .blue
        case .socialInsurance: return .orange
        }
    }

    var icon: String {
        switch self {
        case .subsidy: return "yensign.circle.fill"
        case .taxBreak: return "percent"
        case .socialInsurance: return "shield.lefthalf.filled"
        }
    }
}

// MARK: - 共通スタイル

extension LinearGradient {
    static let hero = LinearGradient(
        colors: [
            Color(red: 0.10, green: 0.35, blue: 0.95),
            Color(red: 0.25, green: 0.60, blue: 0.98),
            Color(red: 0.15, green: 0.75, blue: 0.75)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let premium = LinearGradient(
        colors: [
            Color(red: 0.95, green: 0.60, blue: 0.15),
            Color(red: 0.95, green: 0.35, blue: 0.45)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardBackground())
    }
}

// MARK: - バッジ

struct KindBadge: View {
    let kind: BenefitKind

    var body: some View {
        Label(kind.rawValue, systemImage: kind.icon)
            .font(.caption2.weight(.semibold))
            .labelStyle(.titleAndIcon)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(kind.tint.opacity(0.15), in: Capsule())
            .foregroundStyle(kind.tint)
    }
}

struct ConfidenceBadge: View {
    let confidence: MatchConfidence

    var body: some View {
        Label(
            confidence.rawValue,
            systemImage: confidence == .eligible ? "checkmark.seal.fill" : "magnifyingglass.circle.fill"
        )
        .font(.caption2.weight(.semibold))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            (confidence == .eligible ? Color.green : Color.orange).opacity(0.15),
            in: Capsule()
        )
        .foregroundStyle(confidence == .eligible ? Color.green : Color.orange)
    }
}

// MARK: - 進捗リング

struct ProgressRing: View {
    let progress: Double
    var lineWidth: CGFloat = 5
    var tint: Color = .accentColor

    var body: some View {
        ZStack {
            Circle()
                .stroke(tint.opacity(0.15), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(duration: 0.5), value: progress)
        }
    }
}

// MARK: - 免責事項

struct DisclaimerText: View {
    var body: some View {
        Text("表示される金額・条件は代表的な目安です。制度は年度や自治体によって変わるため、申請前に必ず公式情報をご確認ください。")
            .font(.caption2)
            .foregroundStyle(.secondary)
    }
}
