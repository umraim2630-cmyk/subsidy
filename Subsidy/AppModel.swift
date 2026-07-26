import Foundation
import Observation

/// アプリ全体の状態。プロフィール・課金状態・やることリストの進捗を保持する。
@Observable
final class AppModel {

    private enum Keys {
        static let profile = "app.profile"
        static let premium = "app.isPremium"
        static let completedSteps = "app.completedSteps"
    }

    var profile: UserProfile? {
        didSet { persistProfile() }
    }

    /// 年額プラン購入済みか（デモではローカルフラグ。本番は StoreKit 2 の Transaction 検証に置き換える）
    var isPremium: Bool {
        didSet { UserDefaults.standard.set(isPremium, forKey: Keys.premium) }
    }

    /// 制度IDごとの完了済みステップ番号
    private(set) var completedSteps: [String: Set<Int>] {
        didSet { persistCompletedSteps() }
    }

    init() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: Keys.profile),
           let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            profile = decoded
        } else {
            profile = nil
        }
        isPremium = defaults.bool(forKey: Keys.premium)
        if let data = defaults.data(forKey: Keys.completedSteps),
           let decoded = try? JSONDecoder().decode([String: Set<Int>].self, from: data) {
            completedSteps = decoded
        } else {
            completedSteps = [:]
        }
    }

    // MARK: - マッチング

    var matches: [MatchResult] {
        guard let profile else { return [] }
        return MatchingEngine.matches(for: profile)
    }

    var totalMaxYen: Int {
        MatchingEngine.totalMaxYen(matches)
    }

    // MARK: - やることリスト進捗

    func isStepDone(benefitID: String, index: Int) -> Bool {
        completedSteps[benefitID]?.contains(index) ?? false
    }

    func toggleStep(benefitID: String, index: Int) {
        var set = completedSteps[benefitID] ?? []
        if set.contains(index) {
            set.remove(index)
        } else {
            set.insert(index)
        }
        completedSteps[benefitID] = set
    }

    func progress(for benefit: Benefit) -> Double {
        guard !benefit.steps.isEmpty else { return 0 }
        let done = completedSteps[benefit.id]?.count ?? 0
        return Double(done) / Double(benefit.steps.count)
    }

    // MARK: - リセット

    func resetAll() {
        profile = nil
        isPremium = false
        completedSteps = [:]
    }

    // MARK: - 永続化

    private func persistProfile() {
        let defaults = UserDefaults.standard
        if let profile, let data = try? JSONEncoder().encode(profile) {
            defaults.set(data, forKey: Keys.profile)
        } else {
            defaults.removeObject(forKey: Keys.profile)
        }
    }

    private func persistCompletedSteps() {
        if let data = try? JSONEncoder().encode(completedSteps) {
            UserDefaults.standard.set(data, forKey: Keys.completedSteps)
        }
    }
}
