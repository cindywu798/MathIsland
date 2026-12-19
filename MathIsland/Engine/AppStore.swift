import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    private static let storageKey = "MathIsland.playerProfile.v1"

    @Published var profile: PlayerProfile
    @Published var soundEnabled: Bool {
        didSet { SoundManager.shared.isMuted = !soundEnabled }
    }
    @Published var hapticsEnabled: Bool {
        didSet { HapticsManager.shared.isEnabled = hapticsEnabled }
    }

    init() {
        self.soundEnabled = !SoundManager.shared.isMuted
        self.hapticsEnabled = HapticsManager.shared.isEnabled

        if let data = UserDefaults.standard.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode(PlayerProfile.self, from: data) {
            self.profile = decoded
        } else {
            self.profile = PlayerProfile()
        }

        refreshDailyStateIfNeeded()
    }

    // MARK: - Persistence & Day Tracking

    func save() {
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    var todayKey: String {
        Self.dayKey(for: Date())
    }

    static func dayKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    func refreshDailyStateIfNeeded() {
        let today = todayKey
        if profile.lastHeartRefreshDay != today {
            profile.hearts = 5
            profile.lastHeartRefreshDay = today
            save()
        }
    }

    private func touchStudyStreak() {
        let today = todayKey
        guard profile.lastStudyDay != today else { return }

        if let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()),
           profile.lastStudyDay == Self.dayKey(for: yesterday) {
            profile.streakDays += 1
        } else {
            profile.streakDays = 1
        }
        profile.lastStudyDay = today
    }

    // MARK: - Onboarding & Profile

    func completeOnboarding(nickname: String, grade: GradeLevel) {
        let trimmed = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.nickname = trimmed.isEmpty ? "小小数学家" : trimmed
        profile.selectedGrade = grade
        profile.hasCompletedOnboarding = true
        refreshDailyStateIfNeeded()
        save()
    }

    func selectGrade(_ grade: GradeLevel) {
        profile.selectedGrade = grade
        save()
    }

    func updateNickname(_ nickname: String) {
        let trimmed = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            profile.nickname = trimmed
            save()
        }
    }

    func setDailyGoal(_ goal: Int) {
        profile.dailyGoal = max(5, min(50, goal))
        save()
    }

    // MARK: - Stage Progression

    func stars(for stage: AdventureStage) -> Int {
        profile.stageStars[stage.id] ?? 0
    }

    /// 同一单元内第 1 关解锁后，或每个年级第 1 个单元第 1 关默认解锁；通关上一关自动解锁下一关
    func isStageUnlocked(_ stage: AdventureStage) -> Bool {
        let gradeStages = stage.grade.allStages
        guard let idx = gradeStages.firstIndex(where: { $0.id == stage.id }) else {
            return true
        }
        if idx == 0 { return true }
        let prev = gradeStages[idx - 1]
        return (profile.stageStars[prev.id] ?? 0) > 0
    }

    func nextPlayableStage(for grade: GradeLevel) -> AdventureStage {
        let all = grade.allStages
        for stage in all {
            if isStageUnlocked(stage) && stars(for: stage) == 0 {
                return stage
            }
        }
        return all.last ?? CurriculumCatalog.allUnits[0].stages[0]
    }

    func gradeProgress(for grade: GradeLevel) -> (cleared: Int, total: Int, stars: Int, maxStars: Int) {
        let stages = grade.allStages
        let cleared = stages.filter { stars(for: $0) > 0 }.count
        let earnedStars = stages.reduce(0) { $0 + stars(for: $1) }
        return (cleared, stages.count, earnedStars, stages.count * 3)
    }

    // MARK: - Answering & Session Rewards

    func recordAnswer(question: MathQuestion, userAnswer: String, isCorrect: Bool, currentCombo: Int, usesHearts: Bool) {
        touchStudyStreak()
        profile.totalAnswered += 1
        profile.dailyLog[todayKey, default: 0] += 1

        if isCorrect {
            profile.totalCorrect += 1
            profile.gradeCorrectCounts[question.grade.rawValue, default: 0] += 1
            profile.bestCombo = max(profile.bestCombo, currentCombo)
            profile.petMood = min(100, profile.petMood + 1)
        } else {
            if usesHearts {
                profile.hearts = max(0, profile.hearts - 1)
            }
            addWrongQuestion(question, wrongAnswer: userAnswer)
        }
        save()
    }

    private func addWrongQuestion(_ question: MathQuestion, wrongAnswer: String) {
        if let idx = profile.wrongQuestions.firstIndex(where: {
            $0.question.prompt == question.prompt && $0.question.expression == question.expression
        }) {
            profile.wrongQuestions[idx].mistakeCount += 1
            profile.wrongQuestions[idx].wrongAnswer = wrongAnswer
            profile.wrongQuestions[idx].createdAt = Date()
        } else {
            let record = WrongQuestionRecord(
                id: UUID().uuidString,
                question: question,
                wrongAnswer: wrongAnswer,
                createdAt: Date(),
                mistakeCount: 1
            )
            profile.wrongQuestions.insert(record, at: 0)
            if profile.wrongQuestions.count > 40 {
                profile.wrongQuestions = Array(profile.wrongQuestions.prefix(40))
            }
        }
    }

    func resolveMistake(questionId: String) {
        if let idx = profile.wrongQuestions.firstIndex(where: { $0.question.id == questionId }) {
            profile.wrongQuestions.remove(at: idx)
            profile.mistakesClearedCount += 1
            profile.hearts = min(5, profile.hearts + 1)
            profile.coins += 8
            profile.xp += 12
            save()
        }
    }

    func finishStage(_ stage: AdventureStage, correctCount: Int, totalCount: Int) -> (stars: Int, coinsEarned: Int, xpEarned: Int, berryEarned: Bool) {
        let ratio = totalCount > 0 ? Double(correctCount) / Double(totalCount) : 0
        let earnedStars: Int
        if ratio >= 0.9 {
            earnedStars = 3
        } else if ratio >= 0.7 {
            earnedStars = 2
        } else if ratio >= 0.5 {
            earnedStars = 1
        } else {
            earnedStars = 0
        }

        let oldBest = profile.stageStars[stage.id] ?? 0
        if earnedStars > oldBest {
            profile.stageStars[stage.id] = earnedStars
        }

        let multiplier = earnedStars == 3 ? 1.25 : (earnedStars == 2 ? 1.0 : (earnedStars == 1 ? 0.75 : 0.35))
        let coinsEarned = Int((Double(stage.rewardCoins) * multiplier).rounded())
        let xpEarned = Int((Double(stage.rewardXP) * multiplier).rounded())
        let berryEarned = earnedStars >= 2

        profile.coins += coinsEarned
        profile.xp += xpEarned
        if berryEarned {
            profile.berriesCount += 1
        }
        profile.petMood = min(100, profile.petMood + (earnedStars * 4))
        save()
        return (earnedStars, coinsEarned, xpEarned, berryEarned)
    }

    func finishSpeedDrill(score: Int) -> (coinsEarned: Int, xpEarned: Int, isNewRecord: Bool) {
        let isNewRecord = score > profile.bestSpeedScore
        if isNewRecord {
            profile.bestSpeedScore = score
        }
        let coinsEarned = max(5, score * 3)
        let xpEarned = max(10, score * 4)
        profile.coins += coinsEarned
        profile.xp += xpEarned
        save()
        return (coinsEarned, xpEarned, isNewRecord)
    }

    func finishUnitPractice(correctCount: Int) -> (coinsEarned: Int, xpEarned: Int) {
        let coinsEarned = max(5, correctCount * 3)
        let xpEarned = max(10, correctCount * 5)
        profile.coins += coinsEarned
        profile.xp += xpEarned
        save()
        return (coinsEarned, xpEarned)
    }

    // MARK: - Pet & Shop Interactions

    func restoreHeartWithCoins() -> Bool {
        guard profile.hearts < 5, profile.coins >= 20 else { return false }
        profile.coins -= 20
        profile.hearts = 5
        save()
        return true
    }

    func feedPet() -> Bool {
        guard profile.berriesCount > 0 else { return false }
        profile.berriesCount -= 1
        profile.petMood = min(100, profile.petMood + 15)
        profile.xp += 15
        save()
        return true
    }

    func buyBerry() -> Bool {
        guard profile.coins >= 15 else { return false }
        profile.coins -= 15
        profile.berriesCount += 1
        save()
        return true
    }

    func isOwned(_ accessory: PetAccessory) -> Bool {
        if !accessory.isShopItem { return true }
        return profile.ownedAccessories.contains(accessory.rawValue)
    }

    func isEquipped(_ accessory: PetAccessory) -> Bool {
        switch accessory.slot {
        case .head: return profile.headAccessory == accessory
        case .neck: return profile.neckAccessory == accessory
        }
    }

    func buyOrEquip(_ accessory: PetAccessory) -> Bool {
        if !isOwned(accessory) {
            guard profile.coins >= accessory.price else { return false }
            profile.coins -= accessory.price
            profile.ownedAccessories.append(accessory.rawValue)
        }
        switch accessory.slot {
        case .head:
            profile.equippedHeadAccessory = (profile.headAccessory == accessory) ? PetAccessory.noneHead.rawValue : accessory.rawValue
        case .neck:
            profile.equippedNeckAccessory = (profile.neckAccessory == accessory) ? PetAccessory.noneNeck.rawValue : accessory.rawValue
        }
        save()
        return true
    }

    // MARK: - 7-Day Activity

    func lastSevenDaysActivity() -> [(label: String, count: Int, isToday: Bool)] {
        let cal = Calendar.current
        let weekdayNames = ["日", "一", "二", "三", "四", "五", "六"]
        let today = Date()
        return (0..<7).reversed().map { offset in
            let date = cal.date(byAdding: .day, value: -offset, to: today) ?? today
            let key = Self.dayKey(for: date)
            let wd = cal.component(.weekday, from: date) - 1
            let label = offset == 0 ? "今" : weekdayNames[max(0, min(6, wd))]
            return (label: label, count: profile.dailyLog[key] ?? 0, isToday: offset == 0)
        }
    }

    func resetAllProgress() {
        let currentGrade = profile.selectedGrade
        profile = PlayerProfile()
        profile.selectedGrade = currentGrade
        profile.hasCompletedOnboarding = true
        refreshDailyStateIfNeeded()
        save()
    }
}
