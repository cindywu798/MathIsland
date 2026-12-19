import SwiftUI

enum MainTab: Hashable {
    case map
    case practice
    case pet
    case profile
}

struct ContentView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedTab: MainTab = .map
    @State private var activeSession: QuizSessionMode? = nil

    var body: some View {
        Group {
            if !store.profile.hasCompletedOnboarding {
                OnboardingGradeView()
            } else {
                TabView(selection: $selectedTab) {
                    MapTabView(onStartSession: startSession)
                        .tabItem {
                            Label("闯关", systemImage: "map.fill")
                        }
                        .tag(MainTab.map)

                    PracticeTabView(onStartSession: startSession)
                        .tabItem {
                            Label("速算", systemImage: "bolt.circle.fill")
                        }
                        .tag(MainTab.practice)

                    PetTabView()
                        .tabItem {
                            Label("伙伴", systemImage: "pawprint.fill")
                        }
                        .tag(MainTab.pet)

                    ProfileTabView()
                        .tabItem {
                            Label("成长", systemImage: "chart.bar.fill")
                        }
                        .tag(MainTab.profile)
                }
                .tint(Color(hex: store.profile.selectedGrade.primaryHex))
                .fullScreenCover(item: $activeSession) { mode in
                    QuizSessionView(mode: mode, store: store)
                }
            }
        }
    }

    private func startSession(_ mode: QuizSessionMode) {
        SoundManager.shared.playTap()
        HapticsManager.shared.tap()
        activeSession = mode
    }
}

/// 首次启动年级选择与昵称欢迎页
private struct OnboardingGradeView: View {
    @EnvironmentObject private var store: AppStore
    @State private var nickname: String = ""
    @State private var pickedGrade: GradeLevel = .grade1

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0xEAF8FF), Color(hex: 0xFFFDF5)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    FoxMascotView(
                        stage: .baby,
                        headAccessory: .glasses,
                        neckAccessory: .noneNeck,
                        mood: .cheering,
                        size: 132
                    )
                    .padding(.top, 14)

                    VStack(spacing: 6) {
                        Text("欢迎来到「数趣岛」")
                            .font(.system(size: 28, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                        Text("选择你的年级，和小狐狸算算一起闯关升级！")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("你的探险家昵称")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)
                        TextField("例如：乐乐、朵朵（可不填）", text: $nickname)
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(AppTheme.border, lineWidth: 1.5)
                            )
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("选择小学年级（随时可以自由切换）")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)

                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(GradeLevel.allCases) { grade in
                                let selected = pickedGrade == grade
                                Button {
                                    SoundManager.shared.playTap()
                                    HapticsManager.shared.tap()
                                    pickedGrade = grade
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        HStack {
                                            Image(systemName: grade.symbolName)
                                                .font(.system(size: 18, weight: .bold))
                                                .foregroundColor(selected ? .white : Color(hex: grade.primaryHex))
                                            Spacer()
                                            if selected {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .foregroundColor(.white)
                                            }
                                        }
                                        Text(grade.title)
                                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                                            .foregroundColor(selected ? .white : AppTheme.textPrimary)
                                        Text(grade.summary)
                                            .font(.system(size: 11, weight: .medium, design: .rounded))
                                            .foregroundColor(selected ? .white.opacity(0.92) : AppTheme.textSecondary)
                                            .lineLimit(2)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    .padding(13)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .fill(selected ? Color(hex: grade.primaryHex) : Color.white)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                    .stroke(selected ? Color(hex: grade.deepHex) : AppTheme.border, lineWidth: 2)
                                            )
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    Button {
                        SoundManager.shared.playVictory()
                        HapticsManager.shared.success()
                        store.completeOnboarding(nickname: nickname, grade: pickedGrade)
                    } label: {
                        HStack(spacing: 8) {
                            Text("开启\(pickedGrade.title)数学大冒险")
                            Image(systemName: "arrow.right.circle.fill")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(ChunkyButtonStyle(
                        fill: Color(hex: pickedGrade.primaryHex),
                        shadow: Color(hex: pickedGrade.deepHex)
                    ))
                    .padding(.top, 6)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
    }
}
