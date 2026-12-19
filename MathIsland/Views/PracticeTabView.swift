import SwiftUI

struct PracticeTabView: View {
    @EnvironmentObject private var store: AppStore
    let onStartSession: (QuizSessionMode) -> Void

    @State private var expandedWrongId: String? = nil

    private var grade: GradeLevel { store.profile.selectedGrade }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    speedDrillCard
                    mistakeCampCard
                    unitPracticeSection
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .frame(maxWidth: 580)
                .frame(maxWidth: .infinity)
            }
            .background(AppTheme.canvas.ignoresSafeArea())
            .navigationTitle("极速口算 & 错题营")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - 60 秒闪电口算

    private var speedDrillCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.22))
                        .frame(width: 54, height: 54)
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 28, weight: .black))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("60 秒闪电口算挑战")
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Text("当前年级：\(grade.title) · 历史最高 \(store.profile.bestSpeedScore) 题")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.92))
                }
                Spacer()
            }

            Button {
                onStartSession(.speedDrill(grade))
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                    Text("立刻开冲！不扣红心")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(ChunkyButtonStyle(
                fill: Color.white,
                shadow: Color(hex: 0xC2570A),
                foreground: AppTheme.orangeDeep,
                cornerRadius: 16,
                depth: 4
            ))
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [Color(hex: 0xFF9F1C), Color(hex: 0xFF6B00)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: AppTheme.orange.opacity(0.28), radius: 10, y: 5)
    }

    // MARK: - 智能错题消除营

    private var mistakeCampCard: some View {
        let wrongList = store.profile.wrongQuestions
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 22))
                        .foregroundColor(AppTheme.sky)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("智能错题消除营")
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                        Text("每消灭 1 道错题恢复 1 颗红心 + 8 星星币")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }
                Spacer()
                Text("\(wrongList.count) 题")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(wrongList.isEmpty ? AppTheme.greenDeep : AppTheme.coral)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background((wrongList.isEmpty ? AppTheme.green : AppTheme.coral).opacity(0.14))
                    .clipShape(Capsule())
            }

            if wrongList.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "sparkles")
                        .foregroundColor(AppTheme.green)
                    Text("目前没有错题！答错的题目会自动收录到这里帮你强化复习。")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(AppTheme.textSecondary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(hex: 0xF3F9EE))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else {
                Button {
                    onStartSession(.mistakeCamp)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "wand.and.stars")
                        Text("开始消灭错题（最多 10 题）")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(
                    fill: AppTheme.sky,
                    shadow: AppTheme.skyDeep,
                    cornerRadius: 16,
                    depth: 4
                ))

                VStack(spacing: 8) {
                    ForEach(wrongList.prefix(3)) { record in
                        let isExpanded = expandedWrongId == record.id
                        VStack(alignment: .leading, spacing: 6) {
                            Button {
                                SoundManager.shared.playTap()
                                expandedWrongId = isExpanded ? nil : record.id
                            } label: {
                                HStack {
                                    Text(record.question.badge)
                                        .font(.system(size: 11, weight: .bold, design: .rounded))
                                        .foregroundColor(AppTheme.coral)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 3)
                                        .background(Color(hex: 0xFEE2E2))
                                        .clipShape(Capsule())
                                    Text(record.question.expression ?? record.question.prompt)
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundColor(AppTheme.textPrimary)
                                        .lineLimit(1)
                                    Spacer()
                                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                            }
                            .buttonStyle(.plain)

                            if isExpanded {
                                Text("正确答案：\(record.question.correctAnswer) · \(record.question.explanation)")
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundColor(AppTheme.textSecondary)
                                    .padding(.top, 2)
                            }
                        }
                        .padding(11)
                        .background(Color(hex: 0xF8FAFC))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
            }
        }
        .islandCard(cornerRadius: 24, padding: 16)
    }

    // MARK: - 知识点自由专项

    private var unitPracticeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(grade.title) · 知识点自由专项")
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
            LazyVGrid(columns: cols, spacing: 12) {
                ForEach(grade.units) { unit in
                    Button {
                        onStartSession(.unitPractice(unit))
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                ZStack {
                                    Circle()
                                        .fill(Color(hex: grade.softBgHex))
                                        .frame(width: 40, height: 40)
                                    Image(systemName: unit.icon)
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(Color(hex: grade.primaryHex))
                                }
                                Spacer()
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(Color(hex: grade.primaryHex))
                            }
                            Text(unit.title)
                                .font(.system(size: 15, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.textPrimary)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(unit.subtitle)
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundColor(AppTheme.textSecondary)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .islandCard(cornerRadius: 20, padding: 14)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
