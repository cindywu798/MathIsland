import Foundation

/// 小狐狸「算算」的 5 阶成长进化形态
enum PetEvolutionStage: Int, CaseIterable, Codable {
    case baby = 0
    case explorer = 1
    case starMage = 2
    case geoSage = 3
    case galaxyKing = 4

    var title: String {
        switch self {
        case .baby: return "奶团小狐"
        case .explorer: return "探险学徒狐"
        case .starMage: return "星光魔法狐"
        case .geoSage: return "几何智者狐"
        case .galaxyKing: return "银河数学王"
        }
    }

    var requiredXP: Int {
        switch self {
        case .baby: return 0
        case .explorer: return 150
        case .starMage: return 450
        case .geoSage: return 950
        case .galaxyKing: return 1800
        }
    }

    var motto: String {
        switch self {
        case .baby: return "今天也要和数字做朋友呀！"
        case .explorer: return "带上放大镜，一起破解数学谜题！"
        case .starMage: return "星星和算式都在向我们眨眼呢！"
        case .geoSage: return "看透数形规律，难题迎刃而解！"
        case .galaxyKing: return "全宇宙的数学星海都属于你！"
        }
    }

    var auraHex: UInt {
        switch self {
        case .baby: return 0xFFE8CC
        case .explorer: return 0xD9F9D4
        case .starMage: return 0xE5DBFF
        case .geoSage: return 0xD4F1FF
        case .galaxyKing: return 0xFFF0B8
        }
    }

    static func stage(for xp: Int) -> PetEvolutionStage {
        var current: PetEvolutionStage = .baby
        for stage in Self.allCases where xp >= stage.requiredXP {
            current = stage
        }
        return current
    }

    var nextStage: PetEvolutionStage? {
        PetEvolutionStage(rawValue: rawValue + 1)
    }
}

enum PetAccessorySlot: String, Codable {
    case head
    case neck
}

enum PetAccessory: String, CaseIterable, Codable, Identifiable {
    case noneHead
    case glasses
    case scholarCap
    case wizardHat
    case crown
    case noneNeck
    case scarf
    case starCape

    var id: String { rawValue }

    var slot: PetAccessorySlot {
        switch self {
        case .noneHead, .glasses, .scholarCap, .wizardHat, .crown: return .head
        case .noneNeck, .scarf, .starCape: return .neck
        }
    }

    var title: String {
        switch self {
        case .noneHead: return "无头饰"
        case .glasses: return "学霸圆眼镜"
        case .scholarCap: return "博士学士帽"
        case .wizardHat: return "星光巫师帽"
        case .crown: return "黄金小皇冠"
        case .noneNeck: return "无配饰"
        case .scarf: return "闪电红围巾"
        case .starCape: return "星辰魔法披风"
        }
    }

    var price: Int {
        switch self {
        case .noneHead, .noneNeck: return 0
        case .glasses: return 0
        case .scarf: return 50
        case .scholarCap: return 80
        case .wizardHat: return 120
        case .starCape: return 150
        case .crown: return 220
        }
    }

    var icon: String {
        switch self {
        case .noneHead, .noneNeck: return "nosign"
        case .glasses: return "eyeglasses"
        case .scholarCap: return "graduationcap.fill"
        case .wizardHat: return "wand.and.stars"
        case .crown: return "crown.fill"
        case .scarf: return "flame.fill"
        case .starCape: return "sparkles"
        }
    }

    var isShopItem: Bool {
        self != .noneHead && self != .noneNeck
    }
}

struct AchievementBadge: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let colorHex: UInt
    let unlocked: Bool
    let progressText: String
}

struct PlayerProfile: Codable {
    var nickname: String = "小小数学家"
    var selectedGrade: GradeLevel = .grade1
    var hasCompletedOnboarding: Bool = false

    var xp: Int = 0
    var coins: Int = 60
    var hearts: Int = 5
    var lastHeartRefreshDay: String = ""

    var streakDays: Int = 1
    var lastStudyDay: String = ""
    var dailyGoal: Int = 10
    var dailyLog: [String: Int] = [:]

    var stageStars: [String: Int] = [:]
    var totalAnswered: Int = 0
    var totalCorrect: Int = 0
    var bestCombo: Int = 0
    var bestSpeedScore: Int = 0
    var mistakesClearedCount: Int = 0
    var gradeCorrectCounts: [Int: Int] = [:]

    var petName: String = "算算"
    var petMood: Int = 85
    var berriesCount: Int = 3
    var ownedAccessories: [String] = [PetAccessory.glasses.rawValue]
    var equippedHeadAccessory: String = PetAccessory.glasses.rawValue
    var equippedNeckAccessory: String = PetAccessory.noneNeck.rawValue

    var wrongQuestions: [WrongQuestionRecord] = []

    var accuracyRate: Int {
        guard totalAnswered > 0 else { return 100 }
        return Int((Double(totalCorrect) / Double(totalAnswered) * 100.0).rounded())
    }

    var petStage: PetEvolutionStage {
        PetEvolutionStage.stage(for: xp)
    }

    var headAccessory: PetAccessory {
        PetAccessory(rawValue: equippedHeadAccessory) ?? .noneHead
    }

    var neckAccessory: PetAccessory {
        PetAccessory(rawValue: equippedNeckAccessory) ?? .noneNeck
    }

    var totalStarsEarned: Int {
        stageStars.values.reduce(0, +)
    }

    var bossStagesCleared: Int {
        stageStars.keys.filter { $0.hasSuffix("_s3") }.count
    }

    func todayCount(dayKey: String) -> Int {
        dailyLog[dayKey] ?? 0
    }

    func achievements() -> [AchievementBadge] {
        [
            AchievementBadge(
                id: "first_stage",
                title: "登岛起航",
                subtitle: "完成第 1 个冒险关卡",
                icon: "flag.fill",
                colorHex: 0x58CC02,
                unlocked: !stageStars.isEmpty,
                progressText: "\(min(stageStars.count, 1))/1"
            ),
            AchievementBadge(
                id: "combo_10",
                title: "十连神算",
                subtitle: "单局连续答对 10 题",
                icon: "flame.fill",
                colorHex: 0xFF9600,
                unlocked: bestCombo >= 10,
                progressText: "\(min(bestCombo, 10))/10"
            ),
            AchievementBadge(
                id: "correct_50",
                title: "小小算术星",
                subtitle: "累计答对 50 道数学题",
                icon: "star.fill",
                colorHex: 0xFFC800,
                unlocked: totalCorrect >= 50,
                progressText: "\(min(totalCorrect, 50))/50"
            ),
            AchievementBadge(
                id: "correct_200",
                title: "百题大师",
                subtitle: "累计答对 200 道数学题",
                icon: "crown.fill",
                colorHex: 0xF57C00,
                unlocked: totalCorrect >= 200,
                progressText: "\(min(totalCorrect, 200))/200"
            ),
            AchievementBadge(
                id: "speed_15",
                title: "口算闪电侠",
                subtitle: "60秒口算单局答对 15 题",
                icon: "bolt.fill",
                colorHex: 0x1CB0F6,
                unlocked: bestSpeedScore >= 15,
                progressText: "\(min(bestSpeedScore, 15))/15"
            ),
            AchievementBadge(
                id: "mistake_5",
                title: "错题克星",
                subtitle: "消灭 5 道错题本难题",
                icon: "checkmark.shield.fill",
                colorHex: 0x00B894,
                unlocked: mistakesClearedCount >= 5,
                progressText: "\(min(mistakesClearedCount, 5))/5"
            ),
            AchievementBadge(
                id: "boss_3",
                title: "Boss 征服者",
                subtitle: "通过 3 个单元 Boss 试炼",
                icon: "trophy.fill",
                colorHex: 0xFF4B4B,
                unlocked: bossStagesCleared >= 3,
                progressText: "\(min(bossStagesCleared, 3))/3"
            ),
            AchievementBadge(
                id: "stars_30",
                title: "摘星旅人",
                subtitle: "累计点亮 30 颗关卡金星",
                icon: "sparkles",
                colorHex: 0x8E5BFF,
                unlocked: totalStarsEarned >= 30,
                progressText: "\(min(totalStarsEarned, 30))/30"
            ),
            AchievementBadge(
                id: "streak_7",
                title: "七日学霸",
                subtitle: "连续打卡学习 7 天",
                icon: "calendar.badge.checkmark",
                colorHex: 0xFF6B6B,
                unlocked: streakDays >= 7,
                progressText: "\(min(streakDays, 7))/7"
            ),
            AchievementBadge(
                id: "pet_mage",
                title: "星光驯狐师",
                subtitle: "小狐狸进化至星光魔法狐",
                icon: "wand.and.stars",
                colorHex: 0x9B59B6,
                unlocked: petStage.rawValue >= PetEvolutionStage.starMage.rawValue,
                progressText: "Lv.\(petStage.rawValue + 1)/3"
            ),
            AchievementBadge(
                id: "fashionista",
                title: "潮流小狐",
                subtitle: "收集 3 件以上小狐狸配饰",
                icon: "tshirt.fill",
                colorHex: 0xEC4899,
                unlocked: ownedAccessories.count >= 3,
                progressText: "\(min(ownedAccessories.count, 3))/3"
            ),
            AchievementBadge(
                id: "all_rounder",
                title: "跨年级探险家",
                subtitle: "在 3 个不同年级答对过题目",
                icon: "globe.asia.australia.fill",
                colorHex: 0x3D5AFE,
                unlocked: gradeCorrectCounts.values.filter { $0 > 0 }.count >= 3,
                progressText: "\(min(gradeCorrectCounts.values.filter { $0 > 0 }.count, 3))/3"
            )
        ]
    }
}
