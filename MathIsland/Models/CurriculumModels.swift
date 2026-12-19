import Foundation

/// 小学 1–6 年级课程体系（对接义务教育数学新课标 / 人教版）
enum GradeLevel: Int, CaseIterable, Codable, Identifiable, Hashable {
    case grade1 = 1
    case grade2 = 2
    case grade3 = 3
    case grade4 = 4
    case grade5 = 5
    case grade6 = 6

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .grade1: return "一年级"
        case .grade2: return "二年级"
        case .grade3: return "三年级"
        case .grade4: return "四年级"
        case .grade5: return "五年级"
        case .grade6: return "六年级"
        }
    }

    var shortTitle: String {
        "\(rawValue)年级"
    }

    var islandName: String {
        switch self {
        case .grade1: return "暖阳启蒙岛"
        case .grade2: return "蜂蜜乘法岛"
        case .grade3: return "蔚蓝思维岛"
        case .grade4: return "琥珀逻辑岛"
        case .grade5: return "紫晶星轨岛"
        case .grade6: return "银河大师岛"
        }
    }

    var summary: String {
        switch self {
        case .grade1: return "凑十破十 · 钟表 · 元角分"
        case .grade2: return "百内加减 · 九九乘除 · 单位"
        case .grade3: return "多位数乘除 · 分数 · 周长面积"
        case .grade4: return "混合巧算 · 小数 · 三角形 · 鸡兔同笼"
        case .grade5: return "小数乘除 · 因数倍数 · 简易方程"
        case .grade6: return "比和比例 · 百分数 · 圆与圆柱"
        }
    }

    var symbolName: String {
        switch self {
        case .grade1: return "sun.max.fill"
        case .grade2: return "leaf.fill"
        case .grade3: return "water.waves"
        case .grade4: return "gearshape.2.fill"
        case .grade5: return "sparkles"
        case .grade6: return "moon.stars.fill"
        }
    }

    var primaryHex: UInt {
        switch self {
        case .grade1: return 0x58CC02
        case .grade2: return 0xFF9600
        case .grade3: return 0x1CB0F6
        case .grade4: return 0xF57C00
        case .grade5: return 0x8E5BFF
        case .grade6: return 0x3D5AFE
        }
    }

    var deepHex: UInt {
        switch self {
        case .grade1: return 0x46A302
        case .grade2: return 0xD97700
        case .grade3: return 0x1289C8
        case .grade4: return 0xC65D00
        case .grade5: return 0x6A38D9
        case .grade6: return 0x263CC8
        }
    }

    var softBgHex: UInt {
        switch self {
        case .grade1: return 0xEEFCE3
        case .grade2: return 0xFFF5E1
        case .grade3: return 0xE6F7FF
        case .grade4: return 0xFFF0E0
        case .grade5: return 0xF3ECFF
        case .grade6: return 0xEBF0FF
        }
    }

    var units: [MathUnit] {
        CurriculumCatalog.units(for: self)
    }

    var allStages: [AdventureStage] {
        units.flatMap { $0.stages }
    }
}

/// 24 个核心新课标数学知识单元
enum UnitTopic: String, CaseIterable, Codable, Hashable {
    // 一年级
    case g1AddSub20
    case g1ComparePattern
    case g1Clock
    case g1Money

    // 二年级
    case g2AddSub100
    case g2Multiply99
    case g2Division
    case g2MeasureTime

    // 三年级
    case g3MultiMulDiv
    case g3FractionIntro
    case g3PerimeterArea
    case g3WordProblems

    // 四年级
    case g4MixedOps
    case g4Decimals
    case g4TrianglesAngles
    case g4ClassicThinking

    // 五年级
    case g5DecimalMulDiv
    case g5FactorsPrimes
    case g5FractionOps
    case g5EquationPoly

    // 六年级
    case g6FractionRatio
    case g6PercentDiscount
    case g6CircleGeo
    case g6SolidMaster

    var grade: GradeLevel {
        switch self {
        case .g1AddSub20, .g1ComparePattern, .g1Clock, .g1Money: return .grade1
        case .g2AddSub100, .g2Multiply99, .g2Division, .g2MeasureTime: return .grade2
        case .g3MultiMulDiv, .g3FractionIntro, .g3PerimeterArea, .g3WordProblems: return .grade3
        case .g4MixedOps, .g4Decimals, .g4TrianglesAngles, .g4ClassicThinking: return .grade4
        case .g5DecimalMulDiv, .g5FactorsPrimes, .g5FractionOps, .g5EquationPoly: return .grade5
        case .g6FractionRatio, .g6PercentDiscount, .g6CircleGeo, .g6SolidMaster: return .grade6
        }
    }

    var title: String {
        switch self {
        case .g1AddSub20: return "20以内加减与凑十法"
        case .g1ComparePattern: return "比大小与数列规律"
        case .g1Clock: return "认识钟表与整半点"
        case .g1Money: return "元角分与趣味购物"

        case .g2AddSub100: return "100以内进退位加减"
        case .g2Multiply99: return "九九乘法大闯关"
        case .g2Division: return "表内除法与余数"
        case .g2MeasureTime: return "长度与时间换算"

        case .g3MultiMulDiv: return "多位数乘除与巧算"
        case .g3FractionIntro: return "分数的初步认识"
        case .g3PerimeterArea: return "长方形与正方形"
        case .g3WordProblems: return "和差倍与生活应用"

        case .g4MixedOps: return "四则混合与运算律"
        case .g4Decimals: return "小数的意义与加减"
        case .g4TrianglesAngles: return "三角形与角的度量"
        case .g4ClassicThinking: return "行程与鸡兔同笼"

        case .g5DecimalMulDiv: return "小数乘除法精算"
        case .g5FactorsPrimes: return "因数倍数与质数"
        case .g5FractionOps: return "异分母分数运算"
        case .g5EquationPoly: return "简易方程与多边形"

        case .g6FractionRatio: return "分数乘除与比和比例"
        case .g6PercentDiscount: return "百分数与折扣利润"
        case .g6CircleGeo: return "圆的周长与面积"
        case .g6SolidMaster: return "圆柱圆锥与压轴思维"
        }
    }

    var subtitle: String {
        switch self {
        case .g1AddSub20: return "十格阵图解 · 凑十破十"
        case .g1ComparePattern: return "符号比较 · 规律推理"
        case .g1Clock: return "表盘认读 · 整点半点"
        case .g1Money: return "单位换算 · 找零实战"

        case .g2AddSub100: return "心算进位 · 退位连算"
        case .g2Multiply99: return "点阵理解 · 口诀反填"
        case .g2Division: return "平均分配 · 余数奥秘"
        case .g2MeasureTime: return "米厘米 · 时分秒换算"

        case .g3MultiMulDiv: return "竖式口算 · 凑整提速"
        case .g3FractionIntro: return "披萨图解 · 同分母运算"
        case .g3PerimeterArea: return "几何标尺 · 周长与面积"
        case .g3WordProblems: return "归一思维 · 年龄与植树"

        case .g4MixedOps: return "脱式顺序 · 乘法分配律"
        case .g4Decimals: return "小数位值 · 小数点移动"
        case .g4TrianglesAngles: return "内角和180° · 图形分类"
        case .g4ClassicThinking: return "路程速度 · 假设法破题"

        case .g5DecimalMulDiv: return "小数定位 · 积商规律"
        case .g5FactorsPrimes: return "公因数 · 最小公倍数"
        case .g5FractionOps: return "通分约分 · 分数加减"
        case .g5EquationPoly: return "天平解方程 · 梯形面积"

        case .g6FractionRatio: return "最简整数比 · 按比分配"
        case .g6PercentDiscount: return "折率计算 · 增长百分比"
        case .g6CircleGeo: return "半径直径 · π=3.14"
        case .g6SolidMaster: return "体积公式 · 工程与浓度"
        }
    }

    var icon: String {
        switch self {
        case .g1AddSub20: return "plus.forwardslash.minus"
        case .g1ComparePattern: return "lessthan.circle.fill"
        case .g1Clock: return "clock.fill"
        case .g1Money: return "yensign.circle.fill"

        case .g2AddSub100: return "number.circle.fill"
        case .g2Multiply99: return "multiply.circle.fill"
        case .g2Division: return "divide.circle.fill"
        case .g2MeasureTime: return "ruler.fill"

        case .g3MultiMulDiv: return "bolt.circle.fill"
        case .g3FractionIntro: return "chart.pie.fill"
        case .g3PerimeterArea: return "square.dashed"
        case .g3WordProblems: return "lightbulb.fill"

        case .g4MixedOps: return "function"
        case .g4Decimals: return "00.circle.fill"
        case .g4TrianglesAngles: return "triangle.fill"
        case .g4ClassicThinking: return "hare.fill"

        case .g5DecimalMulDiv: return "percent"
        case .g5FactorsPrimes: return "square.grid.3x3.fill"
        case .g5FractionOps: return "circle.lefthalf.filled"
        case .g5EquationPoly: return "scalemass.fill"

        case .g6FractionRatio: return "slider.horizontal.3"
        case .g6PercentDiscount: return "tag.fill"
        case .g6CircleGeo: return "circle.circle.fill"
        case .g6SolidMaster: return "cube.fill"
        }
    }
}

struct MathUnit: Identifiable, Hashable {
    let id: String
    let topic: UnitTopic
    let grade: GradeLevel
    let order: Int
    let title: String
    let subtitle: String
    let icon: String
    let stages: [AdventureStage]
}

struct AdventureStage: Identifiable, Hashable {
    let id: String
    let unitId: String
    let topic: UnitTopic
    let grade: GradeLevel
    let tier: Int // 1 = 基础探索, 2 = 进阶挑战, 3 = Boss 试炼
    let title: String
    let subtitle: String
    let questionCount: Int
    let rewardCoins: Int
    let rewardXP: Int

    var isBoss: Bool { tier == 3 }
}

enum CurriculumCatalog {
    static let allUnits: [MathUnit] = {
        var result: [MathUnit] = []
        for grade in GradeLevel.allCases {
            let topics = UnitTopic.allCases.filter { $0.grade == grade }
            for (index, topic) in topics.enumerated() {
                let unitId = topic.rawValue
                let stages: [AdventureStage] = [
                    AdventureStage(
                        id: "\(unitId)_s1",
                        unitId: unitId,
                        topic: topic,
                        grade: grade,
                        tier: 1,
                        title: "基础探索",
                        subtitle: "轻松上手 · 6 题",
                        questionCount: 6,
                        rewardCoins: 20,
                        rewardXP: 30
                    ),
                    AdventureStage(
                        id: "\(unitId)_s2",
                        unitId: unitId,
                        topic: topic,
                        grade: grade,
                        tier: 2,
                        title: "进阶挑战",
                        subtitle: "思维提速 · 8 题",
                        questionCount: 8,
                        rewardCoins: 30,
                        rewardXP: 45
                    ),
                    AdventureStage(
                        id: "\(unitId)_s3",
                        unitId: unitId,
                        topic: topic,
                        grade: grade,
                        tier: 3,
                        title: "单元 Boss 试炼",
                        subtitle: "综合大考 · 10 题",
                        questionCount: 10,
                        rewardCoins: 50,
                        rewardXP: 75
                    )
                ]
                result.append(MathUnit(
                    id: unitId,
                    topic: topic,
                    grade: grade,
                    order: index + 1,
                    title: topic.title,
                    subtitle: topic.subtitle,
                    icon: topic.icon,
                    stages: stages
                ))
            }
        }
        return result
    }()

    static func units(for grade: GradeLevel) -> [MathUnit] {
        allUnits.filter { $0.grade == grade }
    }

    static func stage(by id: String) -> AdventureStage? {
        for unit in allUnits {
            if let match = unit.stages.first(where: { $0.id == id }) {
                return match
            }
        }
        return nil
    }
}
