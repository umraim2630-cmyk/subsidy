import Foundation

/// プロフィールと制度カタログを突き合わせて、該当する制度を判定するエンジン。
enum MatchingEngine {

    static func matches(for profile: UserProfile, catalog: [Benefit] = BenefitCatalog.all) -> [MatchResult] {
        catalog.compactMap { benefit in
            guard benefit.rules.allSatisfy({ $0.isSatisfied(by: profile) }) else { return nil }
            let confidence: MatchConfidence = benefit.localVariation ? .check : .eligible
            return MatchResult(benefit: benefit, confidence: confidence)
        }
    }

    static func totalMaxYen(_ results: [MatchResult]) -> Int {
        results.reduce(0) { $0 + $1.benefit.estimatedMaxYen }
    }

    static func grouped(_ results: [MatchResult]) -> [(category: LifeEventCategory, items: [MatchResult])] {
        LifeEventCategory.allCases.compactMap { category in
            let items = results.filter { $0.benefit.category == category }
            return items.isEmpty ? nil : (category, items)
        }
    }

    static func count(of kind: BenefitKind, in results: [MatchResult]) -> Int {
        results.filter { $0.benefit.kind == kind }.count
    }
}
