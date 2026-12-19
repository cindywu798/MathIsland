import SwiftUI

struct ProfileTabView: View {
    @EnvironmentObject private var store: AppStore

    @State private var editingNickname = false
    @State private var draftNickname = ""
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    studentHeaderCard
                    weeklyActivityCard
                    gradeMasteryCard
                    achievementsSection
                    settingsCard
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .frame(maxWidth: 580)
                .frame(maxWidth: .infinity)
            }
            .background(AppTheme.canvas.ignoresSafeArea())
            .navigationTitle("成长档案")
            .navigationBarTitleDisplayMode(.large)
            .alert("修改昵称", isPresented: $editingNickname) {
                TextField("输入探险家昵称", text: $draftNickname)
                Button("取消", role: .cancel) {}
                Button("保存") {
                    store.updateNickname(draftNickname)
                }
            }
            .alert("重置所有学习记录？", isPresented: $showResetAlert) {
                Button("取消", role: .cancel) {}
                Button("确认重置", role: .destructive) {
                    store.resetAllProgress()
                }
            } message: {
                Text("将清空所有关卡星级、星星币、勋章和错题本记录，此操作不可撤销。")
            }
        }
    }

    // MARK: - Student Header

    private var studentHeaderCard: some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                FoxMascotView(
                    stage: store.profile.petStage,
                    headAccessory: store.profile.headAccessory,
                    neckAccessory: store.profile.neckAccessory,
                    mood: .happy,
                    size: 74,
                    animated: false
                )

                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Text(store.profile.nickname)
                            .font(.system(size: 21, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                        Button {
                            draftNickname = store.profile.nickname
                            editingNickname = true
                        } label: {
                            Image(systemName: "pencil.circle.fill")
                                .font(.system(size: 18))
                                .foregroundColor(AppTheme.sky)
                        }
                        .buttonStyle(.plain)
                    }

                    Text("\(store.profile.selectedGrade.title) · \(store.profile.petStage.title)")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.violetDeep)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(AppTheme.violet.opacity(0.12))
                        .clipShape(Capsule())
                }
                Spacer()
            }

            HStack(spacing: 10) {
                metricCell(value: "\(store.profile.totalCorrect)", label: "累计答对", color: AppTheme.green)
                metricCell(value: "\(store.profile.accuracyRate)%", label: "总正确率", color: AppTheme.sky)
                metricCell(value: "\(store.profile.totalStarsEarned)", label: "累计金星", color: AppTheme.goldDeep)
                metricCell(value: "\(store.profile.streakDays)天", label: "连续打卡", color: AppTheme.orange)
            }
        }
        .islandCard(cornerRadius: 24, padding: 16)
    }

    private func metricCell(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(hex: 0xF8FAFC))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - 7-Day Activity Bar Chart

    private var weeklyActivityCard: some View {
        let days = store.lastSevenDaysActivity()
        let maxVal = max(store.profile.dailyGoal, days.map { $0.count }.max() ?? 10)

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("近 7 天答题记录")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text("每日目标 \(store.profile.dailyGoal) 题")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)
            }

            HStack(alignment: .bottom, spacing: 10) {
                ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                    let heightRatio = maxVal > 0 ? CGFloat(day.count) / CGFloat(maxVal) : 0
                    let metGoal = day.count >= store.profile.dailyGoal
                    VStack(spacing: 5) {
                        Text("\(day.count)")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(day.count > 0 ? AppTheme.textPrimary : AppTheme.textSecondary)

                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(metGoal ? AppTheme.green : (day.isToday ? AppTheme.sky : Color(hex: 0xCBD5E1)))
                            .frame(height: max(10, heightRatio * 88))

                        Text(day.label)
                            .font(.system(size: 12, weight: day.isToday ? .heavy : .semibold, design: .rounded))
                            .foregroundColor(day.isToday ? AppTheme.skyDeep : AppTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 126, alignment: .bottom)
        }
        .islandCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Grade Mastery Bars

    private var gradeMasteryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("1–6 年级闯关进度")
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            ForEach(GradeLevel.allCases) { g in
                let prog = store.gradeProgress(for: g)
                let ratio = prog.maxStars > 0 ? Double(prog.stars) / Double(prog.maxStars) : 0
                VStack(spacing: 5) {
                    HStack {
                        Text("\(g.title) · \(g.islandName)")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        Text("\(prog.cleared)/\(prog.total) 关 · \(prog.stars)★")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color(hex: 0xE2EAF2)).frame(height: 8)
                            Capsule()
                                .fill(Color(hex: g.primaryHex))
                                .frame(width: max(ratio > 0 ? 10 : 0, geo.size.width * ratio), height: 8)
                        }
                    }
                    .frame(height: 8)
                }
            }
        }
        .islandCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - 12 Achievements Wall

    private var achievementsSection: some View {
        let badges = store.profile.achievements()
        let unlockedCount = badges.filter { $0.unlocked }.count
        let cols = [
            GridItem(.flexible(), spacing: 10),
            GridItem(.flexible(), spacing: 10),
            GridItem(.flexible(), spacing: 10)
        ]

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("荣誉勋章墙")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text("已解锁 \(unlockedCount)/\(badges.count)")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.orangeDeep)
            }

            LazyVGrid(columns: cols, spacing: 10) {
                ForEach(badges) { badge in
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(badge.unlocked ? Color(hex: badge.colorHex).opacity(0.18) : Color(hex: 0xEEF2F7))
                                .frame(width: 48, height: 48)
                            Image(systemName: badge.icon)
                                .font(.system(size: 21, weight: .bold))
                                .foregroundColor(badge.unlocked ? Color(hex: badge.colorHex) : Color(hex: 0x94A3B8))
                        }

                        Text(badge.title)
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundColor(badge.unlocked ? AppTheme.textPrimary : AppTheme.textSecondary)
                            .lineLimit(1)

                        Text(badge.unlocked ? "已达成" : badge.progressText)
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(badge.unlocked ? AppTheme.greenDeep : AppTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(badge.unlocked ? Color(hex: badge.colorHex).opacity(0.5) : AppTheme.border, lineWidth: 1.5)
                            )
                    )
                }
            }
        }
    }

    // MARK: - Settings & Parent Controls

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("学习与家长设置")
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            Toggle(isOn: $store.soundEnabled) {
                Label("音效反馈", systemImage: "speaker.wave.2.fill")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
            }
            .tint(AppTheme.green)

            Toggle(isOn: $store.hapticsEnabled) {
                Label("震动触感", systemImage: "iphone.radiowaves.left.and.right")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
            }
            .tint(AppTheme.green)

            HStack {
                Label("每日打卡目标", systemImage: "target")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                Spacer()
                Stepper("\(store.profile.dailyGoal) 题", value: Binding(
                    get: { store.profile.dailyGoal },
                    set: { store.setDailyGoal($0) }
                ), in: 5...50, step: 5)
                .fixedSize()
            }

            Divider()

            Button(role: .destructive) {
                showResetAlert = true
            } label: {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("重置全部学习进度")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                }
                .foregroundColor(AppTheme.coral)
            }
            .buttonStyle(.plain)
        }
        .islandCard(cornerRadius: 22, padding: 16)
    }
}
