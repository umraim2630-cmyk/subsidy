import Foundation

// MARK: - 就業状況

enum EmploymentStatus: String, Codable, CaseIterable, Identifiable {
    case employee = "会社員"
    case publicServant = "公務員"
    case selfEmployed = "自営業・フリーランス"
    case partTime = "パート・アルバイト"
    case student = "学生"
    case unemployed = "無職・求職中"

    var id: String { rawValue }
}

// MARK: - ライフイベントカテゴリ

enum LifeEventCategory: String, Codable, CaseIterable, Identifiable {
    case housing = "住宅の購入・リフォーム"
    case car = "車の購入"
    case appliance = "家電の買い替え"
    case childbirth = "妊娠・出産"
    case childcare = "子育て"
    case education = "受験・進学"
    case moving = "引っ越し・移住"
    case jobChange = "転職・退職"
    case leave = "休職・療養"
    case medical = "医療費がかさんだ"
    case everyone = "すべての人"

    var id: String { rawValue }

    /// プロフィール入力で選択できるライフイベント（「すべての人」を除く）
    static var selectable: [LifeEventCategory] {
        allCases.filter { $0 != .everyone }
    }

    var icon: String {
        switch self {
        case .housing: return "house.fill"
        case .car: return "car.fill"
        case .appliance: return "powerplug.fill"
        case .childbirth: return "figure.and.child.holdinghands"
        case .childcare: return "figure.2.and.child.holdinghands"
        case .education: return "graduationcap.fill"
        case .moving: return "shippingbox.fill"
        case .jobChange: return "briefcase.fill"
        case .leave: return "cross.case.fill"
        case .medical: return "heart.text.square.fill"
        case .everyone: return "person.3.fill"
        }
    }
}

// MARK: - ユーザープロフィール

struct UserProfile: Codable, Equatable {
    var prefecture: String = "東京都"
    var municipality: String = ""
    var age: Int = 35
    /// 世帯年収（万円）
    var householdIncomeMan: Int = 500
    var employment: EmploymentStatus = .employee
    var hasSpouse: Bool = false
    /// 子どもの年齢リスト
    var childAges: [Int] = []
    /// 直近1年以内にあった・これから予定しているライフイベント
    var lifeEvents: Set<LifeEventCategory> = []

    var hasChildren: Bool { !childAges.isEmpty }
}

// MARK: - 受給条件ルール

enum EligibilityRule {
    case lifeEvent(LifeEventCategory)
    case anyLifeEvent([LifeEventCategory])
    /// 世帯年収の上限（万円）
    case maxHouseholdIncome(Int)
    /// 世帯年収の下限（万円）
    case minHouseholdIncome(Int)
    case hasChildren
    case anyChildAgeAtMost(Int)
    case anyChildAgeBetween(Int, Int)
    case noSpouse
    case employmentIn([EmploymentStatus])
    case ageAtMost(Int)
    case always

    func isSatisfied(by profile: UserProfile) -> Bool {
        switch self {
        case .lifeEvent(let event):
            return profile.lifeEvents.contains(event)
        case .anyLifeEvent(let events):
            return events.contains { profile.lifeEvents.contains($0) }
        case .maxHouseholdIncome(let limit):
            return profile.householdIncomeMan <= limit
        case .minHouseholdIncome(let limit):
            return profile.householdIncomeMan >= limit
        case .hasChildren:
            return profile.hasChildren
        case .anyChildAgeAtMost(let age):
            return profile.childAges.contains { $0 <= age }
        case .anyChildAgeBetween(let lower, let upper):
            return profile.childAges.contains { $0 >= lower && $0 <= upper }
        case .noSpouse:
            return !profile.hasSpouse
        case .employmentIn(let statuses):
            return statuses.contains(profile.employment)
        case .ageAtMost(let age):
            return profile.age <= age
        case .always:
            return true
        }
    }
}

// MARK: - 制度の種類

enum BenefitKind: String, Codable, CaseIterable {
    case subsidy = "補助金・給付金"
    case taxBreak = "税制優遇"
    case socialInsurance = "社会保険の給付"
}

// MARK: - やることステップ

struct ActionStep: Identifiable, Hashable {
    let title: String
    let detail: String
    /// 手続き場所（市区町村役場、税務署、ハローワーク等）
    let place: String?
    /// 期限や所要時間などの補足
    let note: String?

    init(title: String, detail: String, place: String? = nil, note: String? = nil) {
        self.title = title
        self.detail = detail
        self.place = place
        self.note = note
    }

    var id: String { title }
}

// MARK: - 必要書類

enum DocumentTemplateID: String, CaseIterable, Identifiable {
    case medicalExpenseList = "医療費集計表"
    case applicationDraft = "申請書 下書きシート"
    case movingChecklist = "引っ越し手続きチェックリスト"

    var id: String { rawValue }

    var summary: String {
        switch self {
        case .medicalExpenseList:
            return "医療費控除の確定申告に添付する「医療費控除の明細書」のもとになる集計表を作成します。"
        case .applicationDraft:
            return "申請窓口で慌てないように、プロフィール情報から申請書の下書きを作成します。"
        case .movingChecklist:
            return "転出届から免許証の住所変更まで、引っ越しに伴う手続きを一覧化したチェックリストを作成します。"
        }
    }

    var icon: String {
        switch self {
        case .medicalExpenseList: return "cross.case.fill"
        case .applicationDraft: return "square.and.pencil"
        case .movingChecklist: return "checklist"
        }
    }
}

struct RequiredDocument: Identifiable {
    let name: String
    /// 入手先
    let obtainFrom: String
    /// アプリ内で作成できる場合はテンプレートID
    let templateID: DocumentTemplateID?

    init(name: String, obtainFrom: String, templateID: DocumentTemplateID? = nil) {
        self.name = name
        self.obtainFrom = obtainFrom
        self.templateID = templateID
    }

    var id: String { name }
    var canCreateInApp: Bool { templateID != nil }
}

// MARK: - 制度

struct Benefit: Identifiable {
    let id: String
    let name: String
    let kind: BenefitKind
    let category: LifeEventCategory
    /// 管轄・問い合わせ先
    let agency: String
    let summary: String
    /// 金額の説明（「最大◯◯万円」など）
    let amountText: String
    /// 概算の最大受給額（円）。合計金額の表示に使用
    let estimatedMaxYen: Int
    let deadline: String?
    /// 主な条件（表示用）
    let conditions: [String]
    /// 判定ルール（すべて満たすと該当）
    let rules: [EligibilityRule]
    /// 自治体によって内容が異なる制度
    let localVariation: Bool
    let steps: [ActionStep]
    let documents: [RequiredDocument]
    let officialURL: String?

    init(
        id: String,
        name: String,
        kind: BenefitKind,
        category: LifeEventCategory,
        agency: String,
        summary: String,
        amountText: String,
        estimatedMaxYen: Int,
        deadline: String? = nil,
        conditions: [String],
        rules: [EligibilityRule],
        localVariation: Bool = false,
        steps: [ActionStep],
        documents: [RequiredDocument] = [],
        officialURL: String? = nil
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.category = category
        self.agency = agency
        self.summary = summary
        self.amountText = amountText
        self.estimatedMaxYen = estimatedMaxYen
        self.deadline = deadline
        self.conditions = conditions
        self.rules = rules
        self.localVariation = localVariation
        self.steps = steps
        self.documents = documents
        self.officialURL = officialURL
    }
}

// MARK: - 判定結果

enum MatchConfidence: String {
    case eligible = "該当の可能性 大"
    case check = "要確認（自治体・条件による）"
}

struct MatchResult: Identifiable {
    let benefit: Benefit
    let confidence: MatchConfidence

    var id: String { benefit.id }
}

// MARK: - 金額フォーマット

extension Int {
    /// 12_000_000 → "1,200万円" のような表記
    var yenCompact: String {
        if self >= 100_000_000 {
            let oku = Double(self) / 100_000_000
            let text = oku.truncatingRemainder(dividingBy: 1) == 0
                ? String(format: "%.0f", oku)
                : String(format: "%.1f", oku)
            return "\(text)億円"
        }
        if self >= 10_000 {
            let man = self / 10_000
            return "\(man.formatted())万円"
        }
        return "\(self.formatted())円"
    }
}

// MARK: - 都道府県

enum Japan {
    static let prefectures: [String] = [
        "北海道", "青森県", "岩手県", "宮城県", "秋田県", "山形県", "福島県",
        "茨城県", "栃木県", "群馬県", "埼玉県", "千葉県", "東京都", "神奈川県",
        "新潟県", "富山県", "石川県", "福井県", "山梨県", "長野県", "岐阜県",
        "静岡県", "愛知県", "三重県", "滋賀県", "京都府", "大阪府", "兵庫県",
        "奈良県", "和歌山県", "鳥取県", "島根県", "岡山県", "広島県", "山口県",
        "徳島県", "香川県", "愛媛県", "高知県", "福岡県", "佐賀県", "長崎県",
        "熊本県", "大分県", "宮崎県", "鹿児島県", "沖縄県"
    ]
}
