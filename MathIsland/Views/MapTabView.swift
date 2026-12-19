import SwiftUI

struct MapTabView: View {
    @EnvironmentObject private var store: AppStore
    let onStartSession: (QuizSessionMode) -> Void

    @State private var showGradePicker = false
    @State private var showHeartSheet = false
    @State private var selectedStage: AdventureStage? = nil

    private var grade: GradeLevel { store.profile.selectedGrade }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: grade.softBgHex), AppTheme.canvas],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                topHudBar
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.white.opacity(0.95))
                    .overlay(
                        Rectangle()
                            .fill(AppTheme.border)
                            .frame(height: 1),
                        alignment: .bottom
                    )

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        dailyMissionBanner
                        islandPathView
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
                    .padding(.bottom, 36)
                    .frame(maxWidth: 580)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .sheet(isPresented: $showGradePicker) {
            GradeSwitcherSheet(currentGrade: grade) { newGrade in
                SoundManager.shared.playTap()
                HapticsManager.shared.tap()
                store.selectGrade(newGrade)
                showGradePicker = false
            }
        }
        .sheet(isPresented: $showHeartSheet) {
            HeartRecoverySheet(
                hearts: store.profile.hearts,
                coins: store.profile.coins,
                mistakeCount: store.profile.wrongQuestions.count,
                onRestoreCoins: {
                    if store.restoreHeartWithCoins() {
                        SoundManager.shared.playCoin()
                        HapticsManager.shared.success()
                        showHeartSheet = false
                    }
                },
                onOpenMistakeCamp: {
                    showHeartSheet = false
                    onStartSession(.mistakeCamp)
                }
            )
        }
        .sheet(item: $selectedStage) { stage in
            StagePreviewSheet(
                stage: stage,
                stars: store.stars(for: stage),
                hearts: store.profile.hearts,
                onPlay: {
                    selectedStage = nil
                    if store.profile.hearts > 0 {
                        onStartSession(.stage(stage))
                    } else {
                        showHeartSheet = true
                    }
                },
                onNeedHearts: {
                    selectedStage = nil
                    showHeartSheet = true
                }
            )
        }
    }

    // MARK: - Top HUD

    private var topHudBar: some View {
        HStack(spacing: 10) {
            Button {
                SoundManager.shared.playTap()
                HapticsManager.shared.tap()
                showGradePicker = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: grade.symbolName)
                        .font(.system(size: 13, weight: .bold))
                    Text(grade.title)
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                    Image(systemName: "chevron.down")
                        .font(.system(size: 11, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Color(hex: grade.primaryHex))
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Spacer()

            hudPill(icon: "flame.fill", value: "\(store.profile.streakDays)", color: AppTheme.orange)

            Button {
                SoundManager.shared.playTap()
                showHeartSheet = true
            } label: {
                hudPill(icon: "heart.fill", value: "\(store.profile.hearts)", color: AppTheme.coral)
            }
            .buttonStyle(.plain)

            hudPill(icon: "star.circle.fill", value: "\(store.profile.coins)", color: AppTheme.goldDeep)
        }
        .frame(maxWidth: 580)
    }

    private func hudPill(icon: String, value: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .background(Color(hex: 0xF3F6FA))
        .clipShape(Capsule())
    }

    // MARK: - Daily Mission Card

    private var dailyMissionBanner: some View {
        let todayCount = store.profile.todayCount(dayKey: store.todayKey)
        let goal = max(1, store.profile.dailyGoal)
        let ratio = min(1.0, Double(todayCount) / Double(goal))
        let nextStage = store.nextPlayableStage(for: grade)

        return VStack(spacing: 12) {
            HStack(spacing: 12) {
                FoxMascotView(
                    stage: store.profile.petStage,
                    headAccessory: store.profile.headAccessory,
                    neckAccessory: store.profile.neckAccessory,
                    mood: todayCount >= goal ? .cheering : .happy,
                    size: 66,
                    animated: false
                )

                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text("\(grade.islandName)")
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        Text(todayCount >= goal ? "今日已达标!" : "今日 \(todayCount)/\(goal) 题")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(todayCount >= goal ? AppTheme.greenDeep : AppTheme.orangeDeep)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(
                                (todayCount >= goal ? AppTheme.green : AppTheme.orange).opacity(0.15)
                            )
                            .clipShape(Capsule())
                    }

                    Text(grade.summary)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(AppTheme.textSecondary)

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color(hex: 0xE8EFF7))
                                .frame(height: 9)
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: grade.primaryHex), AppTheme.gold],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(12, geo.size.width * ratio), height: 9)
                        }
                    }
                    .frame(height: 9)
                }
            }

            HStack(spacing: 10) {
                Button {
                    if store.profile.hearts > 0 {
                        onStartSession(.stage(nextStage))
                    } else {
                        showHeartSheet = true
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "play.fill")
                        Text("继续闯关")
                    }
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(
                    fill: Color(hex: grade.primaryHex),
                    shadow: Color(hex: grade.deepHex),
                    cornerRadius: 14,
                    depth: 4
                ))

                Button {
                    onStartSession(.speedDrill(grade))
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "bolt.fill")
                        Text("60秒口算")
                    }
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(
                    fill: AppTheme.orange,
                    shadow: AppTheme.orangeDeep,
                    cornerRadius: 14,
                    depth: 4
                ))
            }
        }
        .islandCard(cornerRadius: 24, padding: 14)
    }

    // MARK: - Winding Adventure Path

    private var islandPathView: some View {
        let nextStageId = store.nextPlayableStage(for: grade).id
        return VStack(spacing: 24) {
            ForEach(grade.units) { unit in
                VStack(spacing: 14) {
                    unitBanner(unit)

                    VStack(spacing: 22) {
                        ForEach(Array(unit.stages.enumerated()), id: \.element.id) { idx, stage in
                            let xOffset = nodeHorizontalOffset(unitOrder: unit.order, stageIndex: idx)
                            let unlocked = store.isStageUnlocked(stage)
                            let earnedStars = store.stars(for: stage)
                            let isCurrent = stage.id == nextStageId

                            ZStack {
                                if idx < unit.stages.count - 1 {
                                    PathConnectorDots()
                                        .offset(x: xOffset * 0.45, y: 48)
                                }

                                StageNodeButton(
                                    stage: stage,
                                    grade: grade,
                                    unlocked: unlocked,
                                    stars: earnedStars,
                                    isCurrent: isCurrent
                                ) {
                                    SoundManager.shared.playTap()
                                    HapticsManager.shared.tap()
                                    selectedStage = stage
                                }
                                .offset(x: xOffset)
                            }
                        }
                    }
                    .padding(.vertical, 10)
                }
            }
        }
    }

    private func unitBanner(_ unit: MathUnit) -> some View {
        let clearedCount = unit.stages.filter { store.stars(for: $0) > 0 }.count
        return HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.22))
                    .frame(width: 44, height: 44)
                Image(systemName: unit.icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("第 \(unit.order) 单元 · \(unit.title)")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Text(unit.subtitle)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
            }

            Spacer()

            Text("\(clearedCount)/\(unit.stages.count)")
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.black.opacity(0.16))
                .clipShape(Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            LinearGradient(
                colors: [Color(hex: grade.primaryHex), Color(hex: grade.deepHex)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: Color(hex: grade.primaryHex).opacity(0.25), radius: 8, y: 4)
    }

    private func nodeHorizontalOffset(unitOrder: Int, stageIndex: Int) -> CGFloat {
        let sign: CGFloat = unitOrder % 2 == 1 ? 1 : -1
        switch stageIndex {
        case 0: return -48 * sign
        case 1: return 46 * sign
        default: return 0
        }
    }
}

private struct PathConnectorDots: View {
    var body: some View {
        VStack(spacing: 6) {
            Circle().fill(Color(hex: 0xCBD5E1)).frame(width: 6, height: 6)
            Circle().fill(Color(hex: 0xCBD5E1)).frame(width: 6, height: 6)
            Circle().fill(Color(hex: 0xCBD5E1)).frame(width: 6, height: 6)
        }
    }
}

private struct StageNodeButton: View {
    let stage: AdventureStage
    let grade: GradeLevel
    let unlocked: Bool
    let stars: Int
    let isCurrent: Bool
    let action: () -> Void

    private var fillColor: Color {
        if !unlocked { return Color(hex: 0xD9E2EC) }
        if stars > 0 { return AppTheme.gold }
        return stage.isBoss ? AppTheme.coral : Color(hex: grade.primaryHex)
    }

    private var shadowColor: Color {
        if !unlocked { return Color(hex: 0xB8C5D4) }
        if stars > 0 { return AppTheme.goldDeep }
        return stage.isBoss ? AppTheme.coralDeep : Color(hex: grade.deepHex)
    }

    var body: some View {
        VStack(spacing: 6) {
            if isCurrent {
                Text("点我闯关!")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(hex: grade.deepHex))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(Color(hex: grade.primaryHex), lineWidth: 1.5))
                    .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
            }

            Button(action: action) {
                ZStack {
                    if isCurrent {
                        Circle()
                            .stroke(Color(hex: grade.primaryHex).opacity(0.32), lineWidth: 6)
                            .frame(width: 90, height: 90)
                    }

                    Circle()
                        .fill(shadowColor)
                        .frame(width: 74, height: 74)
                        .offset(y: 6)

                    Circle()
                        .fill(fillColor)
                        .frame(width: 74, height: 74)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.45), lineWidth: 3)
                                .padding(4)
                        )

                    Image(systemName: nodeIcon)
                        .font(.system(size: 28, weight: .black))
                        .foregroundColor(unlocked ? .white : Color(hex: 0x94A3B8))
                }
            }
            .buttonStyle(.plain)
            .disabled(!unlocked)

            // 3 星级展示
            HStack(spacing: 3) {
                ForEach(1...3, id: \.self) { i in
                    Image(systemName: i <= stars ? "star.fill" : "star")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(i <= stars ? AppTheme.gold : Color(hex: 0xCBD5E1))
                }
            }

            Text(stage.title)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(unlocked ? AppTheme.textPrimary : AppTheme.textSecondary)
        }
    }

    private var nodeIcon: String {
        if !unlocked { return "lock.fill" }
        if stage.isBoss { return "crown.fill" }
        if stars > 0 { return "checkmark" }
        return stage.tier == 1 ? "star.fill" : "bolt.fill"
    }
}

// MARK: - Sheets

private struct GradeSwitcherSheet: View {
    let currentGrade: GradeLevel
    let onSelect: (GradeLevel) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(GradeLevel.allCases) { g in
                        let isSelected = g == currentGrade
                        Button {
                            onSelect(g)
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color(hex: g.primaryHex))
                                        .frame(width: 48, height: 48)
                                    Image(systemName: g.symbolName)
                                        .font(.system(size: 22, weight: .bold))
                                        .foregroundColor(.white)
                                }

                                VStack(alignment: .leading, spacing: 3) {
                                    Text("\(g.title) · \(g.islandName)")
                                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                                        .foregroundColor(AppTheme.textPrimary)
                                    Text(g.summary)
                                        .font(.system(size: 13, weight: .medium, design: .rounded))
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                                Spacer()
                                if isSelected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(Color(hex: g.primaryHex))
                                }
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(isSelected ? Color(hex: g.softBgHex) : Color.white)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .stroke(isSelected ? Color(hex: g.primaryHex) : AppTheme.border, lineWidth: 2)
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(AppTheme.canvas)
            .navigationTitle("切换小学年级")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
}

private struct StagePreviewSheet: View {
    let stage: AdventureStage
    let stars: Int
    let hearts: Int
    let onPlay: () -> Void
    let onNeedHearts: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Capsule()
                .fill(Color(hex: 0xCBD5E1))
                .frame(width: 44, height: 5)
                .padding(.top, 8)

            ZStack {
                Circle()
                    .fill(Color(hex: stage.grade.softBgHex))
                    .frame(width: 78, height: 78)
                Image(systemName: stage.isBoss ? "crown.fill" : stage.topic.icon)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(stage.isBoss ? AppTheme.coral : Color(hex: stage.grade.primaryHex))
            }

            VStack(spacing: 5) {
                Text("\(stage.topic.title)")
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Text("\(stage.title) · \(stage.subtitle)")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)
            }

            HStack(spacing: 14) {
                rewardChip(icon: "star.circle.fill", text: "+\(stage.rewardCoins) 星星币", color: AppTheme.goldDeep)
                rewardChip(icon: "sparkles", text: "+\(stage.rewardXP) 经验", color: AppTheme.violet)
            }

            HStack(spacing: 6) {
                ForEach(1...3, id: \.self) { i in
                    Image(systemName: i <= stars ? "star.fill" : "star")
                        .font(.system(size: 22))
                        .foregroundColor(i <= stars ? AppTheme.gold : Color(hex: 0xCBD5E1))
                }
            }

            if hearts > 0 {
                Button(action: onPlay) {
                    Text(stars > 0 ? "再次挑战刷新星级" : "立即开始闯关")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(
                    fill: Color(hex: stage.grade.primaryHex),
                    shadow: Color(hex: stage.grade.deepHex)
                ))
            } else {
                Button(action: onNeedHearts) {
                    Text("红心已用完，去恢复体力")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(fill: AppTheme.coral, shadow: AppTheme.coralDeep))
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 26)
        .presentationDetents([.medium])
    }

    private func rewardChip(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(text)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(Color(hex: 0xF3F6FA))
        .clipShape(Capsule())
    }
}

private struct HeartRecoverySheet: View {
    let hearts: Int
    let coins: Int
    let mistakeCount: Int
    let onRestoreCoins: () -> Void
    let onOpenMistakeCamp: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 18) {
            Capsule()
                .fill(Color(hex: 0xCBD5E1))
                .frame(width: 44, height: 5)
                .padding(.top, 8)

            HStack(spacing: 8) {
                ForEach(0..<5, id: \.self) { i in
                    Image(systemName: i < hearts ? "heart.fill" : "heart")
                        .font(.system(size: 28))
                        .foregroundColor(i < hearts ? AppTheme.coral : Color(hex: 0xCBD5E1))
                }
            }

            Text(hearts >= 5 ? "体力满满，快去闯关吧！" : "红心体力每天自动回满 5 颗")
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            Text("在「错题消除营」每消灭 1 道错题也能免费恢复 1 颗红心哦！")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)

            if hearts < 5 {
                Button(action: onRestoreCoins) {
                    Text(coins >= 20 ? "用 20 星星币立即回满红心" : "星星币不足（需要 20 币）")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(
                    fill: coins >= 20 ? AppTheme.coral : Color(hex: 0xCBD5E1),
                    shadow: coins >= 20 ? AppTheme.coralDeep : Color(hex: 0x94A3B8)
                ))
                .disabled(coins < 20)

                if mistakeCount > 0 {
                    Button(action: onOpenMistakeCamp) {
                        Text("去错题消除营免费回血（\(mistakeCount) 题）")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(ChunkyButtonStyle(fill: AppTheme.sky, shadow: AppTheme.skyDeep))
                }
            } else {
                Button {
                    dismiss()
                } label: {
                    Text("我知道了")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(fill: AppTheme.green, shadow: AppTheme.greenDeep))
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 26)
        .presentationDetents([.medium])
    }
}
