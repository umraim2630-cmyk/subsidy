import Foundation

/// 制度カタログ。
/// 金額・条件は代表的な目安であり、年度・自治体によって変わります。
/// 本番運用ではサーバー配信のデータに置き換える想定です。
enum BenefitCatalog {

    static let all: [Benefit] = housing + car + appliance + childbirth + childcare
        + education + moving + jobChange + leave + medical + everyone

    // MARK: 住宅

    static let housing: [Benefit] = [
        Benefit(
            id: "housing.kosodate-eco-home",
            name: "子育てグリーン住宅支援事業",
            kind: .subsidy,
            category: .housing,
            agency: "国土交通省（登録事業者経由で申請）",
            summary: "子育て世帯・若者夫婦世帯が省エネ性能の高い新築住宅を取得する際に受けられる補助金です。省エネリフォームは全世帯が対象になります。",
            amountText: "新築で最大160万円／リフォームで最大60万円",
            estimatedMaxYen: 1_600_000,
            deadline: "予算上限に達し次第終了（例年、年末より前に締切）",
            conditions: [
                "18歳以下の子がいる世帯、または夫婦いずれかが39歳以下の世帯（新築の場合）",
                "対象の省エネ性能（GX志向型住宅・ZEH水準など）を満たす住宅",
                "補助事業に登録された事業者と契約すること"
            ],
            rules: [
                .lifeEvent(.housing)
            ],
            localVariation: false,
            steps: [
                ActionStep(
                    title: "住宅会社が補助事業の登録事業者か確認する",
                    detail: "この補助金は個人ではなく建築事業者・販売事業者が申請します。契約前に「子育てグリーン住宅支援事業の登録事業者ですか？」と必ず確認してください。未登録の場合は補助金を受けられません。",
                    place: "契約予定の住宅会社・工務店",
                    note: "契約前に確認するのが最重要ポイント"
                ),
                ActionStep(
                    title: "対象となる住宅性能を満たすか確認する",
                    detail: "GX志向型住宅・長期優良住宅・ZEH水準住宅など、性能区分によって補助額が変わります。見積もりの段階で「どの区分でいくら補助されるか」を書面でもらいましょう。",
                    place: "住宅会社",
                    note: "性能区分ごとに補助額が異なる"
                ),
                ActionStep(
                    title: "工事請負契約・売買契約を締結する",
                    detail: "契約書に補助金の取り扱い（補助額の還元方法）が明記されているか確認します。一般的には最終支払い額から差し引く形で還元されます。",
                    place: "住宅会社"
                ),
                ActionStep(
                    title: "事業者による交付申請の完了を確認する",
                    detail: "着工後、事業者が交付申請を行います。予算消化が早い年度は締切前に受付終了することがあるため、申請時期を事業者に確認し、申請番号を控えておきましょう。",
                    note: "予算の消化状況は公式サイトで随時公表される"
                ),
                ActionStep(
                    title: "補助金の還元を受ける",
                    detail: "完了報告後、補助金は事業者経由で還元されます。最終請求書で補助額が正しく差し引かれているか確認してください。",
                    place: "住宅会社"
                )
            ],
            documents: [
                RequiredDocument(name: "工事請負契約書または売買契約書", obtainFrom: "住宅会社"),
                RequiredDocument(name: "住民票の写し", obtainFrom: "市区町村役場・コンビニ交付"),
                RequiredDocument(name: "申請書 下書きシート", obtainFrom: "このアプリで作成", templateID: .applicationDraft)
            ],
            officialURL: "https://kosodate-green.mlit.go.jp"
        ),
        Benefit(
            id: "housing.loan-deduction",
            name: "住宅ローン控除（住宅借入金等特別控除）",
            kind: .taxBreak,
            category: .housing,
            agency: "税務署（初年度は確定申告）",
            summary: "年末の住宅ローン残高の0.7%を最大13年間、所得税・住民税から控除できる制度です。初年度に確定申告を忘れると受けられません。",
            amountText: "年末ローン残高の0.7%を最大13年間控除（総額で数百万円規模）",
            estimatedMaxYen: 4_095_000,
            deadline: "入居した年の翌年の確定申告（原則2月16日〜3月15日）",
            conditions: [
                "返済期間10年以上の住宅ローンを利用していること",
                "床面積50㎡以上（所得1,000万円以下なら40㎡以上の特例あり）",
                "合計所得金額2,000万円以下",
                "2024年以降入居の新築は省エネ基準適合が必須"
            ],
            rules: [
                .lifeEvent(.housing),
                .maxHouseholdIncome(2_000)
            ],
            steps: [
                ActionStep(
                    title: "住宅の省エネ性能の証明書を確保する",
                    detail: "2024年以降に入居する新築住宅は、省エネ基準適合の証明書（建設住宅性能評価書など）がないと控除を受けられません。引き渡し時に住宅会社から必ず受け取ってください。",
                    place: "住宅会社",
                    note: "後から取得すると手間と費用がかかる"
                ),
                ActionStep(
                    title: "必要書類を集める",
                    detail: "①金融機関の「年末残高等証明書」（10〜11月頃郵送）②登記事項証明書（法務局）③売買契約書・請負契約書のコピー④源泉徴収票を揃えます。",
                    place: "金融機関・法務局・勤務先"
                ),
                ActionStep(
                    title: "初年度の確定申告をする",
                    detail: "会社員でも初年度は確定申告が必要です。国税庁の「確定申告書等作成コーナー」でe-Tax申告するのが最も簡単です。「（特定増改築等）住宅借入金等特別控除額の計算明細書」も作成します。",
                    place: "e-Tax または 税務署",
                    note: "入居翌年の2月16日〜3月15日。還付申告なら1月から可能"
                ),
                ActionStep(
                    title: "2年目以降は年末調整で手続きする",
                    detail: "税務署から送られてくる「年末調整のための控除証明書」と金融機関の残高証明書を勤務先に提出すれば、2年目以降は年末調整だけで控除されます。",
                    place: "勤務先",
                    note: "自営業者は毎年確定申告で控除"
                )
            ],
            documents: [
                RequiredDocument(name: "住宅取得資金に係る借入金の年末残高等証明書", obtainFrom: "借入先の金融機関（毎年10〜11月頃郵送）"),
                RequiredDocument(name: "登記事項証明書", obtainFrom: "法務局・オンライン請求"),
                RequiredDocument(name: "省エネ基準適合の証明書類", obtainFrom: "住宅会社"),
                RequiredDocument(name: "源泉徴収票", obtainFrom: "勤務先")
            ],
            officialURL: "https://www.nta.go.jp/taxes/shiraberu/taxanswer/shotoku/1211.htm"
        ),
        Benefit(
            id: "housing.tax-reduction",
            name: "不動産取得税・登録免許税の軽減措置",
            kind: .taxBreak,
            category: .housing,
            agency: "都道府県税事務所・法務局",
            summary: "住宅の取得にかかる不動産取得税と登記の登録免許税は、要件を満たすと大幅に軽減されます。不動産取得税は自分で申告しないと軽減されない自治体が多い点に注意。",
            amountText: "数十万円規模の減税（物件による）",
            estimatedMaxYen: 300_000,
            deadline: "不動産取得税は取得後60日以内の申告が原則（都道府県による）",
            conditions: [
                "床面積50〜240㎡の自己居住用住宅（新築の場合）",
                "中古住宅は新耐震基準への適合など築年要件あり"
            ],
            rules: [
                .lifeEvent(.housing)
            ],
            localVariation: true,
            steps: [
                ActionStep(
                    title: "登録免許税の軽減は登記時に適用する",
                    detail: "所有権保存・移転登記の際、市区町村発行の「住宅用家屋証明書」を添付すると税率が軽減されます。通常は司法書士が手続きしますが、費用明細で軽減が適用されているか確認しましょう。",
                    place: "司法書士・法務局"
                ),
                ActionStep(
                    title: "不動産取得税の納税通知が来る前に軽減の申告をする",
                    detail: "都道府県税事務所に「不動産取得税減額申告書」を提出します。期限を過ぎても還付請求できる場合が多いですが、取得後60日以内の申告が原則です。",
                    place: "都道府県税事務所",
                    note: "取得後60日以内が原則"
                ),
                ActionStep(
                    title: "納税通知書の金額を確認する",
                    detail: "軽減適用後の税額になっているか確認します。新築の一般的な住宅では課税標準から1,200万円（認定長期優良住宅は1,300万円）が控除されます。",
                    place: "自宅（郵送で届く）"
                )
            ],
            documents: [
                RequiredDocument(name: "不動産取得税減額申告書", obtainFrom: "都道府県税事務所・Webサイト"),
                RequiredDocument(name: "住宅用家屋証明書", obtainFrom: "市区町村役場"),
                RequiredDocument(name: "売買契約書・登記事項証明書", obtainFrom: "手元・法務局")
            ]
        )
    ]

    // MARK: 車

    static let car: [Benefit] = [
        Benefit(
            id: "car.cev",
            name: "CEV補助金（クリーンエネルギー自動車導入促進補助金）",
            kind: .subsidy,
            category: .car,
            agency: "次世代自動車振興センター",
            summary: "EV・PHEV・FCVなどのクリーンエネルギー自動車を購入すると受けられる国の補助金です。車種ごとに補助額が定められています。",
            amountText: "EVで最大90万円程度（車種により異なる）",
            estimatedMaxYen: 900_000,
            deadline: "登録（届出）日から原則1か月以内に申請。予算上限あり",
            conditions: [
                "対象車種一覧に掲載されたEV・PHEV・FCVなどの新車",
                "一定期間（3〜4年）の保有義務あり",
                "予算がなくなり次第、受付終了"
            ],
            rules: [
                .lifeEvent(.car)
            ],
            steps: [
                ActionStep(
                    title: "購入予定の車が対象車種か確認する",
                    detail: "次世代自動車振興センターの対象車種一覧で、車種・グレードごとの補助額を確認します。ディーラーでも確認できますが、申請主体は購入者本人です。",
                    place: "公式サイト・ディーラー"
                ),
                ActionStep(
                    title: "新車登録（届出）を完了する",
                    detail: "補助金の申請は登録後にしかできません。登録日から申請期限（原則1か月以内）が始まるため、登録日を必ず控えておきます。",
                    place: "ディーラー",
                    note: "登録日=申請期限の起算日"
                ),
                ActionStep(
                    title: "オンラインまたは郵送で交付申請する",
                    detail: "車検証・領収書・振込先口座などを揃えて申請します。ディーラーが申請代行してくれる場合も多いので、契約時に確認しましょう。",
                    place: "次世代自動車振興センター（オンライン申請可）",
                    note: "登録から1か月以内。書類不備での差し戻しに注意"
                ),
                ActionStep(
                    title: "交付決定・入金を確認する",
                    detail: "審査には数か月かかることがあります。交付決定通知が届いたら、指定口座への入金を確認してください。",
                    note: "保有義務期間内に売却すると返納が必要"
                )
            ],
            documents: [
                RequiredDocument(name: "自動車検査証（車検証）の写し", obtainFrom: "ディーラー・手元"),
                RequiredDocument(name: "車両代金の領収書の写し", obtainFrom: "ディーラー"),
                RequiredDocument(name: "振込先口座の通帳の写し", obtainFrom: "手元"),
                RequiredDocument(name: "申請書 下書きシート", obtainFrom: "このアプリで作成", templateID: .applicationDraft)
            ],
            officialURL: "https://www.cev-pc.or.jp"
        ),
        Benefit(
            id: "car.local-ev",
            name: "自治体のEV・充電設備補助金",
            kind: .subsidy,
            category: .car,
            agency: "都道府県・市区町村",
            summary: "国のCEV補助金に上乗せして、都道府県や市区町村が独自のEV補助金・充電設備補助金を設けている場合があります。併用できることが多いので必ず確認しましょう。",
            amountText: "自治体により数万〜60万円程度",
            estimatedMaxYen: 600_000,
            conditions: [
                "お住まいの自治体に制度があること",
                "多くは国のCEV補助金と併用可能",
                "申請期間・予算枠は自治体ごとに異なる"
            ],
            rules: [
                .lifeEvent(.car)
            ],
            localVariation: true,
            steps: [
                ActionStep(
                    title: "自治体の補助制度を検索する",
                    detail: "「お住まいの自治体名 + EV 補助金」で検索するか、自治体の環境政策課に電話で確認します。都道府県と市区町村の両方に制度がある場合、両方併用できることもあります。",
                    place: "自治体Webサイト・環境政策課"
                ),
                ActionStep(
                    title: "申請のタイミングを確認する",
                    detail: "「購入前の事前申請が必須」の自治体と「購入後の申請」の自治体があります。事前申請型で先に契約してしまうと対象外になるため、契約前に必ず確認してください。",
                    note: "事前申請型かどうかが最大の注意点"
                ),
                ActionStep(
                    title: "必要書類を揃えて申請する",
                    detail: "車検証・領収書・住民票などが一般的です。国のCEV補助金の交付決定通知が必要な自治体もあります。",
                    place: "自治体窓口・郵送・オンライン"
                )
            ],
            documents: [
                RequiredDocument(name: "住民票の写し", obtainFrom: "市区町村役場・コンビニ交付"),
                RequiredDocument(name: "車検証・領収書の写し", obtainFrom: "ディーラー")
            ]
        ),
        Benefit(
            id: "car.eco-car-tax",
            name: "エコカー減税・グリーン化特例",
            kind: .taxBreak,
            category: .car,
            agency: "国（購入時に自動適用）",
            summary: "燃費基準を満たす車は、自動車重量税（エコカー減税）や自動車税・軽自動車税（グリーン化特例）が減免されます。購入時に自動適用されますが、見積もりで確認しておくと安心です。",
            amountText: "重量税・自動車税が最大100%減免",
            estimatedMaxYen: 100_000,
            conditions: [
                "対象の燃費・排ガス基準を満たす新車",
                "EV・FCVなどは減免率が最大"
            ],
            rules: [
                .lifeEvent(.car)
            ],
            steps: [
                ActionStep(
                    title: "見積書で減税適用を確認する",
                    detail: "エコカー減税は購入時の諸費用に自動で反映されます。見積書の「自動車重量税」欄が減免後の金額になっているか、営業担当に確認しましょう。",
                    place: "ディーラー"
                ),
                ActionStep(
                    title: "翌年度の自動車税の減額を確認する",
                    detail: "グリーン化特例は購入の翌年度の自動車税に適用されます。翌年5月頃に届く納税通知書で減額されているか確認してください。",
                    place: "自宅（納税通知書）"
                )
            ]
        )
    ]

    // MARK: 家電

    static let appliance: [Benefit] = [
        Benefit(
            id: "appliance.local-energy",
            name: "省エネ家電の買い替え補助・ポイント還元",
            kind: .subsidy,
            category: .appliance,
            agency: "都道府県・市区町村",
            summary: "エアコン・冷蔵庫・給湯器などの省エネ家電への買い替えに対し、自治体がポイントや商品券で還元する制度です（例：東京ゼロエミポイント）。",
            amountText: "自治体により数千円〜8万円程度",
            estimatedMaxYen: 80_000,
            conditions: [
                "お住まいの自治体に制度があること",
                "対象は統一省エネラベルの星の数などで指定される",
                "購入前の手続きが必要な場合あり"
            ],
            rules: [
                .lifeEvent(.appliance)
            ],
            localVariation: true,
            steps: [
                ActionStep(
                    title: "自治体の制度と対象製品を確認する",
                    detail: "「お住まいの自治体名 + 省エネ家電 補助」で検索します。東京都なら「東京ゼロエミポイント」が代表例で、対象店舗での購入時に値引きされる方式です。",
                    place: "自治体Webサイト"
                ),
                ActionStep(
                    title: "対象店舗・対象製品を選んで購入する",
                    detail: "制度によっては登録店舗での購入のみが対象です。購入前に店頭で「この製品は補助対象ですか」と確認し、レシート・保証書は必ず保管してください。",
                    place: "家電量販店",
                    note: "レシート・保証書の原本が申請に必要な場合が多い"
                ),
                ActionStep(
                    title: "申請してポイント・商品券を受け取る",
                    detail: "店頭即時値引き型でない場合は、購入後にオンラインまたは郵送で申請します。申請期限（購入から◯日以内）に注意してください。",
                    place: "オンライン・郵送"
                )
            ],
            documents: [
                RequiredDocument(name: "レシート・領収書の原本", obtainFrom: "購入店舗"),
                RequiredDocument(name: "製品の保証書の写し", obtainFrom: "購入店舗"),
                RequiredDocument(name: "リサイクル券の控え（買い替えの場合）", obtainFrom: "購入店舗")
            ]
        )
    ]

    // MARK: 妊娠・出産

    static let childbirth: [Benefit] = [
        Benefit(
            id: "birth.lump-sum",
            name: "出産育児一時金",
            kind: .socialInsurance,
            category: .childbirth,
            agency: "加入している健康保険（健保組合・協会けんぽ・国保）",
            summary: "出産時に健康保険から原則50万円が支給されます。多くの場合「直接支払制度」で出産費用に充当でき、まとまったお金を用意する必要がありません。",
            amountText: "子ども1人につき原則50万円",
            estimatedMaxYen: 500_000,
            deadline: "出産日の翌日から2年以内",
            conditions: [
                "健康保険の被保険者または被扶養者であること",
                "妊娠4か月（85日）以上の出産（死産・流産を含む）"
            ],
            rules: [
                .lifeEvent(.childbirth)
            ],
            steps: [
                ActionStep(
                    title: "出産予定の病院で直接支払制度を確認する",
                    detail: "ほとんどの病院では「直接支払制度」が使えます。病院が保険者に直接請求するため、窓口では出産費用と50万円の差額のみ支払えばOKです。入院予約時に合意文書にサインします。",
                    place: "出産予定の病院"
                ),
                ActionStep(
                    title: "出産費用が50万円未満なら差額を請求する",
                    detail: "出産費用が50万円を下回った場合、差額は自動では振り込まれないことがあります。健康保険に「差額申請書」を提出して受け取りましょう。",
                    place: "健康保険組合・協会けんぽ・市区町村（国保）",
                    note: "申請しないともらい損ねる代表例"
                ),
                ActionStep(
                    title: "直接支払制度を使わなかった場合は事後申請する",
                    detail: "海外出産や制度未対応の施設で出産した場合は、出産後に出産育児一時金の支給申請書を提出します。医師の証明または出生を証明する書類が必要です。",
                    place: "加入している健康保険",
                    note: "出産日の翌日から2年で時効"
                )
            ],
            documents: [
                RequiredDocument(name: "出産育児一時金 差額申請書／支給申請書", obtainFrom: "健康保険のWebサイト・窓口"),
                RequiredDocument(name: "出産費用の領収・明細書の写し", obtainFrom: "出産した病院"),
                RequiredDocument(name: "申請書 下書きシート", obtainFrom: "このアプリで作成", templateID: .applicationDraft)
            ]
        ),
        Benefit(
            id: "birth.support-grant",
            name: "妊婦のための支援給付（妊娠・出産時の給付金）",
            kind: .subsidy,
            category: .childbirth,
            agency: "市区町村",
            summary: "妊娠届出時と出産後にそれぞれ5万円相当（合計10万円相当）が支給される制度です。面談とセットで支給されます。",
            amountText: "合計10万円相当（妊娠時5万円＋出産後5万円）",
            estimatedMaxYen: 100_000,
            conditions: [
                "妊娠届出をした妊婦",
                "市区町村の面談を受けること"
            ],
            rules: [
                .lifeEvent(.childbirth)
            ],
            localVariation: true,
            steps: [
                ActionStep(
                    title: "妊娠届を提出し母子健康手帳を受け取る",
                    detail: "病院で妊娠が確認できたら、市区町村の窓口に妊娠届を提出します。このとき保健師等との面談があり、面談後に1回目の給付（5万円相当）の申請案内があります。",
                    place: "市区町村の子育て支援窓口・保健センター"
                ),
                ActionStep(
                    title: "1回目の給付を申請する",
                    detail: "面談時に案内される申請書に振込先口座などを記入して提出します。電子申請に対応している自治体もあります。",
                    place: "市区町村"
                ),
                ActionStep(
                    title: "出産後の面談を受けて2回目を申請する",
                    detail: "出産後の新生児訪問（赤ちゃん訪問）などの面談を受けた後、2回目の給付（5万円相当）を申請します。案内を見落とさないようにしましょう。",
                    place: "市区町村",
                    note: "現金ではなくクーポン等で支給する自治体もある"
                )
            ],
            documents: [
                RequiredDocument(name: "妊娠届出書（医師の証明）", obtainFrom: "病院・市区町村"),
                RequiredDocument(name: "振込先口座がわかるもの", obtainFrom: "手元")
            ]
        )
    ]

    // MARK: 子育て

    static let childcare: [Benefit] = [
        Benefit(
            id: "childcare.jido-teate",
            name: "児童手当",
            kind: .subsidy,
            category: .childcare,
            agency: "市区町村（公務員は勤務先）",
            summary: "高校生年代までの子どもがいる世帯に支給される手当です。2024年10月から所得制限が撤廃され、第3子以降は月3万円に増額されました。申請した月の翌月分からの支給のため、出生・転入後は速やかな申請が重要です。",
            amountText: "月1万〜3万円／子（3歳未満・第3子以降は月3万円）",
            estimatedMaxYen: 2_340_000,
            deadline: "出生・転入から15日以内の申請で切れ目なく受給可能",
            conditions: [
                "18歳到達後最初の3月31日までの子どもを養育していること",
                "所得制限なし（2024年10月分以降）"
            ],
            rules: [
                .hasChildren,
                .anyChildAgeAtMost(18)
            ],
            steps: [
                ActionStep(
                    title: "認定請求書を提出する",
                    detail: "出生届・転入届とは別に「児童手当 認定請求書」の提出が必要です。出生や転入から15日以内に申請すれば、申請月からの支給として扱われます（15日特例）。",
                    place: "市区町村役場（公務員は勤務先）",
                    note: "15日を過ぎると遅れた月分はもらえない"
                ),
                ActionStep(
                    title: "支給スケジュールを確認する",
                    detail: "原則偶数月に2か月分ずつ振り込まれます。振込がない場合は現況の届出漏れがないか確認しましょう。",
                    place: "市区町村"
                ),
                ActionStep(
                    title: "転居・転職時は再手続きする",
                    detail: "他の市区町村へ引っ越した場合は転入先で改めて認定請求が必要です。公務員になった/辞めた場合も切り替え手続きがあります。",
                    place: "転入先の市区町村",
                    note: "ここでの手続き漏れが最も多い"
                )
            ],
            documents: [
                RequiredDocument(name: "児童手当 認定請求書", obtainFrom: "市区町村窓口・Webサイト"),
                RequiredDocument(name: "請求者名義の振込先口座がわかるもの", obtainFrom: "手元"),
                RequiredDocument(name: "請求者の健康保険証の写し等", obtainFrom: "手元")
            ]
        ),
        Benefit(
            id: "childcare.jifu-teate",
            name: "児童扶養手当（ひとり親家庭）",
            kind: .subsidy,
            category: .childcare,
            agency: "市区町村",
            summary: "ひとり親家庭等に支給される手当です。所得に応じて全部支給・一部支給が決まります。",
            amountText: "月最大4.6万円程度（第1子・全部支給の場合）",
            estimatedMaxYen: 550_000,
            conditions: [
                "18歳到達後最初の3月31日までの子どもを養育するひとり親等",
                "所得制限あり"
            ],
            rules: [
                .hasChildren,
                .anyChildAgeAtMost(18),
                .noSpouse,
                .maxHouseholdIncome(400)
            ],
            steps: [
                ActionStep(
                    title: "窓口で事前相談する",
                    detail: "支給要件や所得の判定が複雑なため、まずは市区町村のひとり親支援窓口で相談します。必要書類のリストをもらいましょう。",
                    place: "市区町村のひとり親支援窓口"
                ),
                ActionStep(
                    title: "認定請求書と必要書類を提出する",
                    detail: "戸籍謄本や養育費に関する申告書などが必要です。認定されると申請月の翌月分から支給されます。",
                    place: "市区町村"
                ),
                ActionStep(
                    title: "毎年8月に現況届を提出する",
                    detail: "現況届を出さないと支給が止まります。案内が届いたら期限内に必ず提出してください。",
                    place: "市区町村",
                    note: "毎年8月・提出忘れに注意"
                )
            ],
            documents: [
                RequiredDocument(name: "戸籍謄本（請求者と児童）", obtainFrom: "本籍地の市区町村"),
                RequiredDocument(name: "認定請求書", obtainFrom: "市区町村窓口")
            ]
        )
    ]

    // MARK: 受験・進学

    static let education: [Benefit] = [
        Benefit(
            id: "edu.koko-shugakushien",
            name: "高等学校等就学支援金（高校授業料の実質無償化）",
            kind: .subsidy,
            category: .education,
            agency: "在籍する高校経由で都道府県に申請",
            summary: "高校の授業料を国が支援する制度です。2025年度から所得制限が撤廃され、公立・私立を問わず支援が拡充されています。入学時に学校経由で申請します。",
            amountText: "年額約12万〜45万円程度（授業料に充当）",
            estimatedMaxYen: 1_368_000,
            deadline: "入学時（4月）に学校から案内される期限まで",
            conditions: [
                "高校等に在学する生徒",
                "私立の加算支援には所得要件が残る場合あり"
            ],
            rules: [
                .hasChildren,
                .anyChildAgeBetween(14, 18)
            ],
            steps: [
                ActionStep(
                    title: "入学時に学校からの案内を確認する",
                    detail: "申請書類は入学時に学校から配布されます。オンライン申請システム（e-Shien）を使う学校が多く、ログインIDも学校から配布されます。",
                    place: "在籍する高校",
                    note: "案内プリントの見落としに注意"
                ),
                ActionStep(
                    title: "e-Shienで申請しマイナンバー関連書類を提出する",
                    detail: "保護者のマイナンバーカードの写し等を提出し、課税情報の確認に同意します。両親分の情報が必要です。",
                    place: "e-Shien（オンライン）・学校"
                ),
                ActionStep(
                    title: "毎年7月頃の継続手続きを忘れない",
                    detail: "収入状況の届出を毎年行います。学校からの案内に従い期限内に手続きしてください。",
                    place: "e-Shien",
                    note: "手続きを忘れると支援が停止する"
                )
            ],
            documents: [
                RequiredDocument(name: "保護者のマイナンバーカードの写し等", obtainFrom: "手元"),
                RequiredDocument(name: "受給資格認定申請書", obtainFrom: "学校（e-Shien）")
            ],
            officialURL: "https://www.mext.go.jp/a_menu/shotou/mushouka/index.htm"
        ),
        Benefit(
            id: "edu.kyufu-shogakukin",
            name: "高等教育の修学支援新制度（給付型奨学金＋授業料減免）",
            kind: .subsidy,
            category: .education,
            agency: "日本学生支援機構（JASSO）・在籍校",
            summary: "大学・短大・高専・専門学校の授業料減免と返済不要の給付型奨学金がセットになった制度です。2025年度から多子世帯（子3人以上）は所得制限なしで授業料が無償化されました。",
            amountText: "授業料減免 最大約70万円/年＋給付奨学金 最大約91万円/年",
            estimatedMaxYen: 3_000_000,
            deadline: "高3の春の予約採用申込（在学採用も毎年春・秋にあり）",
            conditions: [
                "住民税非課税世帯とそれに準ずる世帯（段階的に支援）",
                "子ども3人以上の多子世帯は所得制限なし（2025年度〜）",
                "学業成績・学修意欲の要件あり"
            ],
            rules: [
                .hasChildren,
                .anyChildAgeBetween(15, 22),
                .maxHouseholdIncome(600)
            ],
            steps: [
                ActionStep(
                    title: "高校での予約採用に申し込む",
                    detail: "高3の4〜7月頃に高校経由でJASSOの予約採用に申し込みます。進学先が決まっていなくても申込可能です。スカラネットでのオンライン申請とマイナンバー提出が必要です。",
                    place: "在籍する高校・スカラネット",
                    note: "高3の春が最初のチャンス。忘れても在学採用で申込可"
                ),
                ActionStep(
                    title: "進学後に進学届を提出する",
                    detail: "採用候補者になったら、進学先の大学等で進学届を提出して支援が開始されます。授業料減免は大学の窓口へ別途申請します。",
                    place: "進学先の大学等"
                ),
                ActionStep(
                    title: "毎年の継続手続きと成績基準を確認する",
                    detail: "毎年「継続願」の提出が必要で、成績等によっては支援が打ち切られることがあります。",
                    place: "在籍校・スカラネット"
                )
            ],
            documents: [
                RequiredDocument(name: "スカラネット入力下書き用紙", obtainFrom: "高校・JASSO"),
                RequiredDocument(name: "生計維持者のマイナンバー提出書", obtainFrom: "JASSO")
            ],
            officialURL: "https://www.mext.go.jp/kyufu/"
        )
    ]

    // MARK: 引っ越し・移住

    static let moving: [Benefit] = [
        Benefit(
            id: "moving.iju-shien",
            name: "移住支援金（東京圏からの地方移住）",
            kind: .subsidy,
            category: .moving,
            agency: "移住先の都道府県・市区町村",
            summary: "東京23区に在住または通勤していた人が地方へ移住し、就業等の要件を満たすと支給される支援金です。子育て世帯には大幅な加算があります。",
            amountText: "単身60万円／世帯100万円＋18歳未満の子1人につき最大100万円加算",
            estimatedMaxYen: 3_000_000,
            deadline: "移住後、自治体が定める期間内（転入後3か月〜1年以内など）",
            conditions: [
                "移住直前の10年間で通算5年以上、東京23区に在住または通勤",
                "移住先の対象求人への就業、テレワーク継続、または起業等",
                "移住先に5年以上継続して居住する意思があること"
            ],
            rules: [
                .lifeEvent(.moving)
            ],
            localVariation: true,
            steps: [
                ActionStep(
                    title: "移住先の自治体が制度を実施しているか確認する",
                    detail: "すべての自治体が実施しているわけではありません。移住先候補の自治体の移住支援窓口に、対象要件と申請期間を確認します。",
                    place: "移住先自治体の移住支援窓口"
                ),
                ActionStep(
                    title: "就業要件を満たす仕事を確保する",
                    detail: "都道府県のマッチングサイトに掲載された対象求人への就職、プロフェッショナル人材事業、テレワーク継続、起業支援金の交付決定などが対象です。転職前に対象求人か確認しましょう。",
                    place: "都道府県のマッチングサイト",
                    note: "普通の転職では対象外の場合がある"
                ),
                ActionStep(
                    title: "転入後に申請する",
                    detail: "転入して住民票を移した後、自治体の定める期間内に申請します。在住・通勤歴を証明する書類（住民票の除票、勤務先の証明等）が必要です。",
                    place: "移住先の市区町村",
                    note: "5年以内に転出すると返還義務が生じる"
                )
            ],
            documents: [
                RequiredDocument(name: "住民票の写し・除票", obtainFrom: "現住所・旧住所の市区町村"),
                RequiredDocument(name: "就業証明書", obtainFrom: "勤務先"),
                RequiredDocument(name: "引っ越し手続きチェックリスト", obtainFrom: "このアプリで作成", templateID: .movingChecklist)
            ]
        ),
        Benefit(
            id: "moving.local-support",
            name: "自治体の引っ越し・家賃補助（新婚・子育て世帯向け等）",
            kind: .subsidy,
            category: .moving,
            agency: "市区町村",
            summary: "結婚新生活支援事業（新婚世帯の家賃・引っ越し費用補助）や、子育て世帯向けの家賃補助など、自治体独自の引っ越し関連補助です。",
            amountText: "自治体により最大30〜60万円",
            estimatedMaxYen: 600_000,
            conditions: [
                "お住まい（転入先）の自治体に制度があること",
                "年齢・所得要件が設定されていることが多い"
            ],
            rules: [
                .lifeEvent(.moving)
            ],
            localVariation: true,
            steps: [
                ActionStep(
                    title: "転入先自治体の制度を調べる",
                    detail: "「自治体名 + 引っ越し 補助」「自治体名 + 結婚新生活支援」で検索します。契約前の申請が必要な制度もあるため、賃貸契約・引っ越し前に確認するのが安全です。",
                    place: "自治体Webサイト"
                ),
                ActionStep(
                    title: "対象費用の領収書を保管する",
                    detail: "引っ越し業者の領収書、賃貸契約の初期費用の明細などが申請に必要です。すべて原本を保管しておきましょう。",
                    place: "手元"
                ),
                ActionStep(
                    title: "期限内に申請する",
                    detail: "転入から◯か月以内などの期限があります。必要書類を揃えて窓口またはオンラインで申請します。",
                    place: "市区町村"
                )
            ],
            documents: [
                RequiredDocument(name: "引っ越し費用の領収書", obtainFrom: "引っ越し業者"),
                RequiredDocument(name: "賃貸借契約書の写し", obtainFrom: "不動産会社"),
                RequiredDocument(name: "引っ越し手続きチェックリスト", obtainFrom: "このアプリで作成", templateID: .movingChecklist)
            ]
        )
    ]

    // MARK: 転職・退職

    static let jobChange: [Benefit] = [
        Benefit(
            id: "job.kihon-teate",
            name: "雇用保険の基本手当（失業給付）",
            kind: .socialInsurance,
            category: .jobChange,
            agency: "ハローワーク",
            summary: "離職後、求職活動をしている期間に支給される手当です。離職前賃金の50〜80%程度が90〜330日分支給されます。手続きが遅れるとその分もらえる期間が減ることがあります。",
            amountText: "離職前賃金の50〜80%を90〜330日分",
            estimatedMaxYen: 1_500_000,
            deadline: "離職の翌日から1年以内（受給期間）",
            conditions: [
                "離職前2年間に雇用保険の被保険者期間が通算12か月以上（会社都合等は6か月）",
                "就職する意思と能力があり、求職活動を行っていること"
            ],
            rules: [
                .lifeEvent(.jobChange),
                .employmentIn([.employee, .partTime, .unemployed, .publicServant])
            ],
            steps: [
                ActionStep(
                    title: "離職票を受け取る",
                    detail: "退職後10日前後で会社から「離職票-1」「離職票-2」が届きます。届かない場合は会社かハローワークに催促してください。離職理由の記載が自己都合か会社都合かで給付開始時期と日数が大きく変わるため、内容を必ず確認します。",
                    place: "退職した会社",
                    note: "離職理由に異議があればハローワークで申し立て可能"
                ),
                ActionStep(
                    title: "ハローワークで求職申込みと受給資格の決定を受ける",
                    detail: "住所地を管轄するハローワークへ、離職票・マイナンバーカード・写真・通帳を持参します。ここで受給資格が決定し、7日間の待期期間が始まります。",
                    place: "住所地管轄のハローワーク",
                    note: "手続きした日からしかカウントされない。早く行くほど有利"
                ),
                ActionStep(
                    title: "雇用保険受給者初回説明会に出席する",
                    detail: "指定された日時の説明会に出席し、雇用保険受給資格者証と失業認定申告書を受け取ります。",
                    place: "ハローワーク"
                ),
                ActionStep(
                    title: "4週間ごとの失業認定日に求職活動を報告する",
                    detail: "原則2回以上の求職活動実績（求人応募、職業相談等）を失業認定申告書に記入して提出します。認定されると約1週間で振り込まれます。",
                    place: "ハローワーク",
                    note: "認定日を忘れるとその期間分の支給が先送りに"
                )
            ],
            documents: [
                RequiredDocument(name: "離職票-1・離職票-2", obtainFrom: "退職した会社"),
                RequiredDocument(name: "マイナンバーカード（または通知カード＋身分証）", obtainFrom: "手元"),
                RequiredDocument(name: "証明写真2枚・本人名義の通帳", obtainFrom: "手元")
            ]
        ),
        Benefit(
            id: "job.saishushoku-teate",
            name: "再就職手当",
            kind: .socialInsurance,
            category: .jobChange,
            agency: "ハローワーク",
            summary: "基本手当の支給日数を1/3以上残して早期に再就職すると、残日数に応じて最大70%が一時金として支給されます。「早く再就職すると損」を防ぐ制度です。",
            amountText: "基本手当の残日数 × 60〜70%",
            estimatedMaxYen: 800_000,
            deadline: "就職日の翌日から1か月以内の申請が原則",
            conditions: [
                "基本手当の支給残日数が所定給付日数の1/3以上",
                "1年を超えて勤務することが確実な就職",
                "待期期間経過後の就職（給付制限中は最初の1か月はハローワーク等の紹介）"
            ],
            rules: [
                .lifeEvent(.jobChange),
                .employmentIn([.employee, .partTime, .unemployed, .publicServant])
            ],
            steps: [
                ActionStep(
                    title: "採用が決まったらハローワークに就職の報告をする",
                    detail: "就職日の前日までにハローワークへ「採用証明書」を提出し、失業認定を受けます。このとき再就職手当の案内と申請書をもらいます。",
                    place: "ハローワーク"
                ),
                ActionStep(
                    title: "再就職手当支給申請書を提出する",
                    detail: "新しい勤務先に証明欄を記入してもらい、就職日の翌日から1か月以内に提出します。郵送でも申請できます。",
                    place: "ハローワーク（郵送可）",
                    note: "勤務先の証明が必要なので早めに依頼する"
                ),
                ActionStep(
                    title: "支給決定を待つ",
                    detail: "在籍確認が行われるため、支給まで1〜2か月程度かかります。さらに、再就職後の賃金が下がった場合は「就業促進定着手当」も申請できます。",
                    note: "6か月後に「就業促進定着手当」もチェック"
                )
            ],
            documents: [
                RequiredDocument(name: "再就職手当支給申請書", obtainFrom: "ハローワーク"),
                RequiredDocument(name: "採用証明書", obtainFrom: "新しい勤務先")
            ]
        ),
        Benefit(
            id: "job.kyoiku-kunren",
            name: "教育訓練給付金",
            kind: .socialInsurance,
            category: .jobChange,
            agency: "ハローワーク",
            summary: "厚生労働大臣指定の講座（資格取得・スキルアップ）を受講すると、受講費用の20〜80%が支給されます。転職・キャリアアップの強い味方です。",
            amountText: "受講費用の20〜80%（最大年間64万円）",
            estimatedMaxYen: 640_000,
            deadline: "受講修了日の翌日から1か月以内に申請（専門実践は事前手続きあり）",
            conditions: [
                "雇用保険の被保険者期間が1年以上（種類により3年以上）",
                "離職後1年以内の受講開始（離職者の場合）",
                "厚生労働大臣指定の講座であること"
            ],
            rules: [
                .anyLifeEvent([.jobChange]),
                .employmentIn([.employee, .partTime, .unemployed, .publicServant])
            ],
            steps: [
                ActionStep(
                    title: "受けたい講座が指定講座か検索する",
                    detail: "「教育訓練給付制度 厚生労働大臣指定教育訓練講座 検索システム」で講座を検索します。一般（20%）・特定一般（40〜50%）・専門実践（50〜80%）の3種類があり、支給率が異なります。",
                    place: "厚労省の講座検索システム"
                ),
                ActionStep(
                    title: "専門実践・特定一般はキャリアコンサルティングを受ける",
                    detail: "専門実践教育訓練は受講開始の2週間前までに、訓練前キャリアコンサルティングとハローワークでの受給資格確認が必要です。一般教育訓練は事前手続き不要です。",
                    place: "ハローワーク",
                    note: "専門実践は受講開始2週間前までの事前手続きが必須"
                ),
                ActionStep(
                    title: "講座を修了し、1か月以内に支給申請する",
                    detail: "修了証明書・領収書等を揃えて、修了日の翌日から1か月以内にハローワークへ申請します。",
                    place: "ハローワーク"
                )
            ],
            documents: [
                RequiredDocument(name: "教育訓練給付金支給申請書", obtainFrom: "ハローワーク・講座実施校"),
                RequiredDocument(name: "修了証明書・領収書", obtainFrom: "講座実施校")
            ]
        )
    ]

    // MARK: 休職・療養

    static let leave: [Benefit] = [
        Benefit(
            id: "leave.shobyo-teate",
            name: "傷病手当金",
            kind: .socialInsurance,
            category: .leave,
            agency: "加入している健康保険（健保組合・協会けんぽ）",
            summary: "病気やケガで連続3日以上仕事を休み、給与が出ない場合に、標準報酬日額の2/3が最長1年6か月支給されます。会社員・公務員の休職時の生活を支える中心的な制度です。",
            amountText: "標準報酬日額の2/3 × 休んだ日数（最長1年6か月）",
            estimatedMaxYen: 2_000_000,
            deadline: "働けなかった日ごとに、その翌日から2年で時効",
            conditions: [
                "業務外の病気・ケガによる療養であること（業務上は労災）",
                "連続する3日間の待期の後、4日目以降の休業が対象",
                "休業期間中に給与の支払いがない（または傷病手当金より少ない）こと"
            ],
            rules: [
                .lifeEvent(.leave),
                .employmentIn([.employee, .publicServant])
            ],
            steps: [
                ActionStep(
                    title: "会社に休職の相談をし、制度を確認する",
                    detail: "人事・総務に休職制度と傷病手当金の申請フローを確認します。申請書には会社の証明欄があるため、会社経由で申請するのが一般的です。",
                    place: "勤務先の人事・総務"
                ),
                ActionStep(
                    title: "医師に「労務不能」の意見を書いてもらう",
                    detail: "申請書の療養担当者記入欄に、主治医から労務不能である旨を記入してもらいます。文書料がかかる場合があります。",
                    place: "主治医・通院先の病院"
                ),
                ActionStep(
                    title: "申請書を提出する（1〜2か月ごとが目安）",
                    detail: "本人記入欄・事業主証明欄・医師記入欄が揃ったら健康保険に提出します。長期休職の場合は1〜2か月分ずつまとめて申請すると、定期的に振り込まれます。",
                    place: "健康保険組合・協会けんぽ",
                    note: "初回は支給まで1か月以上かかることがある"
                ),
                ActionStep(
                    title: "退職後の継続給付の要件を確認する",
                    detail: "被保険者期間が1年以上あり、退職日に受給中（または受給できる状態）なら、退職後も引き続き受給できます。退職日に出勤すると継続給付が受けられなくなる点に注意。",
                    note: "退職日の過ごし方で受給資格が変わる重要ポイント"
                )
            ],
            documents: [
                RequiredDocument(name: "傷病手当金支給申請書", obtainFrom: "健康保険のWebサイト・勤務先"),
                RequiredDocument(name: "医師の意見書（申請書内の記入欄）", obtainFrom: "主治医"),
                RequiredDocument(name: "申請書 下書きシート", obtainFrom: "このアプリで作成", templateID: .applicationDraft)
            ]
        ),
        Benefit(
            id: "leave.ikuji-kyugyo",
            name: "育児休業給付金",
            kind: .socialInsurance,
            category: .leave,
            agency: "ハローワーク（勤務先経由で申請）",
            summary: "育児休業中に賃金の67%（181日目からは50%）が支給されます。2025年からは出生後休業支援給付により、一定条件で最初の28日間が実質手取り10割相当になりました。",
            amountText: "休業開始時賃金の67%（181日目以降50%）",
            estimatedMaxYen: 2_000_000,
            conditions: [
                "雇用保険の被保険者で、休業開始前2年間に賃金支払基礎日数11日以上の月が12か月以上",
                "原則1歳（保育所に入れない場合等は最長2歳）までの子を養育するための休業"
            ],
            rules: [
                .anyLifeEvent([.leave, .childbirth, .childcare]),
                .employmentIn([.employee, .publicServant, .partTime])
            ],
            steps: [
                ActionStep(
                    title: "育休の取得時期を会社に申し出る",
                    detail: "原則、休業開始の1か月前までに会社へ申し出ます。男性は出生時育児休業（産後パパ育休）も利用できます。給付金の申請は原則会社が行うため、担当者に申請スケジュールを確認しましょう。",
                    place: "勤務先の人事・総務",
                    note: "休業開始1か月前までの申し出が原則"
                ),
                ActionStep(
                    title: "受給資格確認と初回申請を会社に依頼する",
                    detail: "母子健康手帳の写しや振込先口座など、会社から求められる書類を提出します。初回支給は休業開始から2〜3か月後になることが多いため、家計の準備をしておきましょう。",
                    place: "勤務先経由でハローワーク"
                ),
                ActionStep(
                    title: "2か月ごとの追加申請を確認する",
                    detail: "給付金は2か月分ずつ申請・支給されます。会社が手続きを忘れていないか、支給決定通知書で確認してください。",
                    note: "社会保険料は育休中免除される（別途手続き）"
                )
            ],
            documents: [
                RequiredDocument(name: "育児休業給付受給資格確認票・支給申請書", obtainFrom: "勤務先（ハローワーク様式）"),
                RequiredDocument(name: "母子健康手帳の写し", obtainFrom: "手元")
            ]
        )
    ]

    // MARK: 医療

    static let medical: [Benefit] = [
        Benefit(
            id: "medical.kogaku-ryoyo",
            name: "高額療養費制度",
            kind: .socialInsurance,
            category: .medical,
            agency: "加入している健康保険",
            summary: "1か月の医療費の自己負担が所得に応じた上限額を超えた場合、超えた分が払い戻される制度です。事前に限度額適用認定証（またはマイナ保険証）を使えば窓口payを上限までに抑えられます。",
            amountText: "自己負担上限額（月約5.8万〜25万円等）を超えた分を払い戻し",
            estimatedMaxYen: 500_000,
            deadline: "診療月の翌月1日から2年以内",
            conditions: [
                "同一月の医療費の自己負担額が所得区分ごとの上限を超えたこと",
                "保険適用の医療費が対象（差額ベッド代・先進医療は対象外）"
            ],
            rules: [
                .lifeEvent(.medical)
            ],
            steps: [
                ActionStep(
                    title: "マイナ保険証または限度額適用認定証を用意する",
                    detail: "入院や高額な治療が事前にわかっている場合、マイナ保険証を使えば窓口での支払いが自動的に上限額までになります。マイナ保険証がない場合は健康保険から「限度額適用認定証」を取り寄せます。",
                    place: "病院窓口・健康保険",
                    note: "事前準備で立て替え払いを防げる"
                ),
                ActionStep(
                    title: "上限を超えて支払った場合は払い戻しを申請する",
                    detail: "健康保険に高額療養費の支給申請書を提出します。協会けんぽ等では、該当者に申請案内が届く場合もありますが、自分から申請しないと戻らないケースもあります。",
                    place: "健康保険組合・協会けんぽ・市区町村（国保）",
                    note: "診療月の翌月1日から2年で時効"
                ),
                ActionStep(
                    title: "世帯合算・多数回該当を確認する",
                    detail: "同じ世帯の自己負担を合算できる場合や、直近12か月で3回以上該当すると4回目から上限が下がる「多数回該当」があります。該当しそうなら健康保険に確認しましょう。",
                    place: "健康保険"
                )
            ],
            documents: [
                RequiredDocument(name: "高額療養費支給申請書", obtainFrom: "健康保険のWebサイト・窓口"),
                RequiredDocument(name: "医療費の領収書", obtainFrom: "医療機関"),
                RequiredDocument(name: "医療費集計表", obtainFrom: "このアプリで作成", templateID: .medicalExpenseList)
            ]
        ),
        Benefit(
            id: "medical.iryohi-kojo",
            name: "医療費控除",
            kind: .taxBreak,
            category: .medical,
            agency: "税務署（確定申告）",
            summary: "1年間の医療費が10万円（または所得の5%）を超えた場合、超えた分を所得から控除できます。家族全員分を合算でき、通院の交通費や薬局の医薬品も対象です。",
            amountText: "（医療費 − 10万円）× 税率分の還付（最大200万円まで控除）",
            estimatedMaxYen: 400_000,
            deadline: "対象年の翌年1月1日から5年間申告可能",
            conditions: [
                "1年間（1〜12月）の医療費の自己負担が10万円（総所得200万円未満は所得の5%）超",
                "生計を一にする家族の分を合算可能"
            ],
            rules: [
                .lifeEvent(.medical)
            ],
            steps: [
                ActionStep(
                    title: "1年分の医療費を集計する",
                    detail: "病院・歯科・薬局の領収書、通院の交通費（電車・バス）、ドラッグストアの医薬品を家族全員分集計します。マイナポータル連携やこのアプリの医療費集計表を使うと簡単です。",
                    place: "自宅",
                    note: "保険金・高額療養費で補填された額は差し引く"
                ),
                ActionStep(
                    title: "医療費控除の明細書を作成する",
                    detail: "領収書の提出は不要になり、代わりに「医療費控除の明細書」を作成して添付します（領収書は5年間保管）。健康保険の「医療費のお知らせ」を添付すれば明細記入を省略できます。",
                    place: "自宅・e-Tax"
                ),
                ActionStep(
                    title: "確定申告する",
                    detail: "国税庁の確定申告書等作成コーナーで、源泉徴収票と医療費の集計を入力すればe-Taxで完結します。還付申告は翌年1月1日から5年間いつでも可能です。",
                    place: "e-Tax または 税務署",
                    note: "確定申告すると住民税も自動的に安くなる"
                )
            ],
            documents: [
                RequiredDocument(name: "医療費控除の明細書", obtainFrom: "国税庁サイト・確定申告書等作成コーナー"),
                RequiredDocument(name: "医療費集計表", obtainFrom: "このアプリで作成", templateID: .medicalExpenseList),
                RequiredDocument(name: "源泉徴収票", obtainFrom: "勤務先")
            ],
            officialURL: "https://www.nta.go.jp/taxes/shiraberu/taxanswer/shotoku/1120.htm"
        )
    ]

    // MARK: すべての人

    static let everyone: [Benefit] = [
        Benefit(
            id: "everyone.furusato",
            name: "ふるさと納税",
            kind: .taxBreak,
            category: .everyone,
            agency: "各自治体・ポータルサイト",
            summary: "自治体への寄附額のうち2,000円を除いた全額が税金から控除され、返礼品を受け取れる制度です。収入に応じた上限額の範囲で使えば実質2,000円の負担で返礼品がもらえます。",
            amountText: "収入に応じた控除上限まで（年収500万円単身で約6万円）",
            estimatedMaxYen: 60_000,
            deadline: "その年の12月31日までの寄附が当年分",
            conditions: [
                "所得税・住民税を納めていること",
                "控除上限額は年収と家族構成で決まる"
            ],
            rules: [
                .minHouseholdIncome(200)
            ],
            steps: [
                ActionStep(
                    title: "控除上限額をシミュレーションする",
                    detail: "ポータルサイトのシミュレーターに年収・家族構成を入力して上限額を確認します。上限を超えた分は自己負担になるため、少し余裕を持った金額にしましょう。",
                    place: "ふるさと納税ポータルサイト"
                ),
                ActionStep(
                    title: "寄附して返礼品を受け取る",
                    detail: "年内（12月31日決済分まで）の寄附がその年の控除対象です。「寄附金受領証明書」または寄附金控除に関する証明書（XMLデータ）を保管します。",
                    place: "ポータルサイト"
                ),
                ActionStep(
                    title: "ワンストップ特例または確定申告で控除を受ける",
                    detail: "寄附先が5自治体以内で確定申告が不要な会社員は、翌年1月10日までにワンストップ特例申請書を各自治体へ提出。確定申告する人（医療費控除等がある人）は申告書に寄附金控除として記入します。",
                    place: "各自治体（郵送・オンライン）または e-Tax",
                    note: "ワンストップ申請後に確定申告するとワンストップは無効になるので注意"
                )
            ],
            documents: [
                RequiredDocument(name: "ワンストップ特例申請書", obtainFrom: "寄附先自治体・ポータルサイト"),
                RequiredDocument(name: "寄附金受領証明書", obtainFrom: "寄附先自治体")
            ]
        ),
        Benefit(
            id: "everyone.ideco",
            name: "iDeCo（個人型確定拠出年金）の所得控除",
            kind: .taxBreak,
            category: .everyone,
            agency: "金融機関・国民年金基金連合会",
            summary: "iDeCoの掛金は全額が所得控除の対象になり、所得税・住民税が軽減されます。老後資金を作りながら毎年節税できる制度です。",
            amountText: "掛金全額が所得控除（年間数万円規模の節税）",
            estimatedMaxYen: 80_000,
            conditions: [
                "65歳未満の国民年金被保険者等",
                "掛金上限は働き方・企業年金の有無で異なる（月2.3万円など）"
            ],
            rules: [
                .ageAtMost(64),
                .minHouseholdIncome(150)
            ],
            steps: [
                ActionStep(
                    title: "金融機関を選んで加入を申し込む",
                    detail: "口座管理手数料と商品ラインナップで金融機関を比較します。会社員は勤務先に「事業主の証明書」の記入を依頼する必要がある場合があります（2024年12月から原則不要化）。",
                    place: "証券会社・銀行"
                ),
                ActionStep(
                    title: "掛金額と運用商品を設定する",
                    detail: "無理なく続けられる掛金額を設定します。掛金は年1回変更可能です。",
                    place: "金融機関のWebサイト"
                ),
                ActionStep(
                    title: "年末調整または確定申告で控除を受ける",
                    detail: "毎年10月頃に届く「小規模企業共済等掛金払込証明書」を年末調整の書類に添付します。給与天引きの場合は不要です。",
                    place: "勤務先・e-Tax",
                    note: "証明書ハガキを失くしたら再発行可能"
                )
            ],
            documents: [
                RequiredDocument(name: "小規模企業共済等掛金払込証明書", obtainFrom: "国民年金基金連合会（毎年10月頃郵送）")
            ]
        )
    ]
}
