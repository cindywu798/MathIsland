import SwiftUI

struct QuizSessionView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store: AppStore
    @StateObject private var vm: QuizSessionViewModel

    @MainActor
    init(mode: QuizSessionMode, store: AppStore) {
        self.store = store
        _vm = StateObject(wrappedValue: QuizSessionViewModel(mode: mode, store: store))
    }

    var body: some View {
        ZStack {
            AppTheme.canvas.ignoresSafeArea()

            if let summary = vm.summary {
                SessionSummaryView(
                    mode: vm.mode,
                    summary: summary,
                    profile: store.profile,
                    onDone: { dismiss() }
                )
            } else if vm.questions.isEmpty {
                emptyMistakeView
            } else if let question = vm.currentQuestion {
                VStack(spacing: 0) {
                    sessionTopBar
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 14) {
                            questionCard(question)
                            inputSection(for: question)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 6)
                        .padding(.bottom, 18)
                        .frame(maxWidth: 560)
                        .frame(maxWidth: .infinity)
                    }

                    bottomActionBar(for: question)
                }
            }
        }
        .onDisappear {
            vm.endEarly()
        }
    }

    // MARK: - Top Bar

    private var sessionTopBar: some View {
        HStack(spacing: 12) {
            Button {
                SoundManager.shared.playTap()
                vm.endEarly()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.textSecondary)
                    .frame(width: 36, height: 36)
                    .background(Color.white)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(AppTheme.border, lineWidth: 1.5))
            }
            .buttonStyle(.plain)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(hex: 0xE2EAF2))
                        .frame(height: 12)
                    Capsule()
                        .fill(vm.mode.isTimed ? (vm.secondsRemaining <= 10 ? AppTheme.coral : AppTheme.orange) : AppTheme.green)
                        .frame(width: max(12, geo.size.width * vm.progressFraction), height: 12)
                        .animation(.easeInOut(duration: 0.25), value: vm.progressFraction)
                }
            }
            .frame(height: 12)

            if vm.mode.isTimed {
                HStack(spacing: 4) {
                    Image(systemName: "timer")
                        .foregroundColor(vm.secondsRemaining <= 10 ? AppTheme.coral : AppTheme.orange)
                    Text("\(vm.secondsRemaining)s")
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundColor(vm.secondsRemaining <= 10 ? AppTheme.coral : AppTheme.textPrimary)
                        .monospacedDigit()
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.white)
                .clipShape(Capsule())
            } else if vm.mode.usesHearts {
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill")
                        .foregroundColor(AppTheme.coral)
                    Text("\(store.profile.hearts)")
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.white)
                .clipShape(Capsule())
            } else {
                Text("\(vm.currentIndex + 1)/\(vm.questions.count)")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
        .frame(maxWidth: 560)
    }

    // MARK: - Question Card

    private func questionCard(_ q: MathQuestion) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(q.badge)
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(hex: q.grade.deepHex))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(hex: q.grade.softBgHex))
                    .clipShape(Capsule())

                if vm.combo >= 2 {
                    HStack(spacing: 3) {
                        Image(systemName: "flame.fill")
                        Text("\(vm.combo) 连击")
                    }
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(AppTheme.orange)
                    .clipShape(Capsule())
                }

                Spacer()

                if !vm.mode.isTimed {
                    Button {
                        vm.toggleHint()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "lightbulb.fill")
                            Text("算算提示")
                        }
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.orangeDeep)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color(hex: 0xFFF4E0))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }

            Text(q.prompt)
                .font(.system(size: 19, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            if let expr = q.expression {
                Text(expr)
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(hex: q.grade.deepHex))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color(hex: q.grade.softBgHex).opacity(0.65))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }

            if let aid = q.visualAid {
                VisualAidView(aid: aid)
            }

            if vm.showHint {
                HStack(alignment: .top, spacing: 10) {
                    FoxMascotView(
                        stage: store.profile.petStage,
                        headAccessory: store.profile.headAccessory,
                        neckAccessory: store.profile.neckAccessory,
                        mood: .thinking,
                        size: 46,
                        animated: false
                    )
                    Text(q.hint)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(hex: 0x92400E))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(hex: 0xFFFBEB))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color(hex: 0xFDE68A), lineWidth: 1.5)
                )
            }
        }
        .islandCard(cornerRadius: 24, padding: 16)
    }

    // MARK: - Input Area

    @ViewBuilder
    private func inputSection(for q: MathQuestion) -> some View {
        switch q.inputMode {
        case .multipleChoice:
            let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
            let letters = ["A", "B", "C", "D"]
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(Array(q.options.enumerated()), id: \.offset) { idx, option in
                    choiceButton(
                        letter: idx < letters.count ? letters[idx] : "",
                        option: option,
                        question: q
                    )
                }
            }

        case .comparison:
            HStack(spacing: 14) {
                ForEach(q.options, id: \.self) { symbol in
                    comparisonButton(symbol: symbol, question: q)
                }
            }

        case .numericKeypad:
            VStack(spacing: 12) {
                HStack {
                    Text("我的答案")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.textSecondary)
                    Spacer()
                    Text(vm.inputText.isEmpty ? "点下方数字输入" : vm.inputText)
                        .font(.system(size: vm.inputText.isEmpty ? 16 : 28, weight: .heavy, design: .rounded))
                        .foregroundColor(answerBoxForeground)
                        .monospacedDigit()
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(answerBoxBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(answerBoxBorder, lineWidth: 2)
                )

                CustomMathKeypad(
                    allowDecimal: q.allowDecimal,
                    allowFraction: q.allowFraction,
                    disabled: vm.feedback != .answering,
                    onKey: { key in vm.appendKey(key) }
                )
            }
        }
    }

    private var answerBoxForeground: Color {
        switch vm.feedback {
        case .answering: return vm.inputText.isEmpty ? AppTheme.textSecondary : AppTheme.textPrimary
        case .correct: return AppTheme.greenDeep
        case .wrong: return AppTheme.coralDeep
        }
    }

    private var answerBoxBackground: Color {
        switch vm.feedback {
        case .answering: return Color.white
        case .correct: return Color(hex: 0xECFCCB)
        case .wrong: return Color(hex: 0xFEE2E2)
        }
    }

    private var answerBoxBorder: Color {
        switch vm.feedback {
        case .answering: return vm.inputText.isEmpty ? AppTheme.border : AppTheme.sky
        case .correct: return AppTheme.green
        case .wrong: return AppTheme.coral
        }
    }

    private func choiceButton(letter: String, option: String, question: MathQuestion) -> some View {
        let isSelected = vm.selectedOption == option
        let isCorrectOpt = question.matches(option)
        let borderColor: Color
        let bgColor: Color

        switch vm.feedback {
        case .answering:
            borderColor = isSelected ? AppTheme.sky : AppTheme.border
            bgColor = isSelected ? Color(hex: 0xE6F7FF) : Color.white
        case .correct:
            borderColor = isCorrectOpt ? AppTheme.green : AppTheme.border
            bgColor = isCorrectOpt ? Color(hex: 0xECFCCB) : Color.white
        case .wrong:
            if isCorrectOpt {
                borderColor = AppTheme.green
                bgColor = Color(hex: 0xECFCCB)
            } else if isSelected {
                borderColor = AppTheme.coral
                bgColor = Color(hex: 0xFEE2E2)
            } else {
                borderColor = AppTheme.border
                bgColor = Color.white
            }
        }

        return Button {
            vm.pickOption(option)
        } label: {
            HStack(spacing: 8) {
                Text(letter)
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(isSelected ? .white : AppTheme.textSecondary)
                    .frame(width: 24, height: 24)
                    .background(isSelected ? AppTheme.sky : Color(hex: 0xEEF2F7))
                    .clipShape(Circle())
                Text(option)
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                    .minimumScaleFactor(0.75)
                    .lineLimit(2)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(bgColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(borderColor, lineWidth: 2.2)
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(vm.feedback != .answering)
    }

    private func comparisonButton(symbol: String, question: MathQuestion) -> some View {
        let isSelected = vm.selectedOption == symbol
        let isCorrectOpt = question.matches(symbol)
        let fill: Color
        let shadow: Color

        switch vm.feedback {
        case .answering:
            fill = isSelected ? AppTheme.sky : Color.white
            shadow = isSelected ? AppTheme.skyDeep : AppTheme.border
        case .correct:
            fill = isCorrectOpt ? AppTheme.green : Color.white
            shadow = isCorrectOpt ? AppTheme.greenDeep : AppTheme.border
        case .wrong:
            if isCorrectOpt {
                fill = AppTheme.green; shadow = AppTheme.greenDeep
            } else if isSelected {
                fill = AppTheme.coral; shadow = AppTheme.coralDeep
            } else {
                fill = Color.white; shadow = AppTheme.border
            }
        }

        return Button {
            vm.pickOption(symbol)
        } label: {
            Text(symbol)
                .font(.system(size: 32, weight: .black, design: .rounded))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
        }
        .buttonStyle(ChunkyButtonStyle(
            fill: fill,
            shadow: shadow,
            foreground: fill == Color.white ? AppTheme.textPrimary : .white,
            cornerRadius: 20,
            depth: 5
        ))
        .disabled(vm.feedback != .answering)
    }

    // MARK: - Bottom Bar & Feedback Drawer

    private func bottomActionBar(for q: MathQuestion) -> some View {
        VStack(spacing: 10) {
            switch vm.feedback {
            case .answering:
                Button {
                    vm.submitCurrentAnswer()
                } label: {
                    Text(vm.mode.isTimed ? "提交答下一题" : "确认答案")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(
                    fill: vm.canSubmit ? AppTheme.green : Color(hex: 0xCBD5E1),
                    shadow: vm.canSubmit ? AppTheme.greenDeep : Color(hex: 0x94A3B8)
                ))
                .disabled(!vm.canSubmit)

            case .correct:
                if !vm.mode.isTimed {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(AppTheme.greenDeep)
                            Text(vm.combo >= 3 ? "太厉害啦！\(vm.combo) 连击！" : "答对啦！真棒！")
                                .font(.system(size: 18, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.greenDeep)
                        }
                        Text(q.explanation)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)

                        Button {
                            SoundManager.shared.playTap()
                            vm.advanceToNext()
                        } label: {
                            Text("下一题")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(ChunkyButtonStyle(fill: AppTheme.green, shadow: AppTheme.greenDeep))
                    }
                    .padding(14)
                    .background(Color(hex: 0xECFCCB))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }

            case .wrong:
                if !vm.mode.isTimed {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "lightbulb.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(AppTheme.coralDeep)
                            Text("差一点点！正确答案：\(q.correctAnswer)")
                                .font(.system(size: 17, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.coralDeep)
                        }
                        Text(q.explanation)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)

                        Button {
                            SoundManager.shared.playTap()
                            vm.advanceToNext()
                        } label: {
                            Text("记住了，下一题")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(ChunkyButtonStyle(fill: AppTheme.coral, shadow: AppTheme.coralDeep))
                    }
                    .padding(14)
                    .background(Color(hex: 0xFEE2E2))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: 560)
        .background(Color.white.opacity(0.96).ignoresSafeArea(edges: .bottom))
    }

    private var emptyMistakeView: some View {
        VStack(spacing: 18) {
            FoxMascotView(
                stage: store.profile.petStage,
                headAccessory: store.profile.headAccessory,
                neckAccessory: store.profile.neckAccessory,
                mood: .cheering,
                size: 130
            )
            Text("错题本空空如也！")
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
            Text("你把之前的难题都消灭光啦，去地图挑战新关卡吧！")
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
            Button("返回") { dismiss() }
                .buttonStyle(ChunkyButtonStyle(fill: AppTheme.green, shadow: AppTheme.greenDeep))
        }
        .padding(28)
    }
}

// MARK: - Custom Math Keypad

private struct CustomMathKeypad: View {
    let allowDecimal: Bool
    let allowFraction: Bool
    let disabled: Bool
    let onKey: (String) -> Void

    private var bottomLeftKey: String {
        if allowDecimal { return "." }
        if allowFraction { return "/" }
        return "CLR"
    }

    private var rows: [[String]] {
        [
            ["1", "2", "3"],
            ["4", "5", "6"],
            ["7", "8", "9"],
            [bottomLeftKey, "0", "DEL"]
        ]
    }

    var body: some View {
        VStack(spacing: 8) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { key in
                        Button {
                            onKey(key)
                        } label: {
                            Group {
                                if key == "DEL" {
                                    Image(systemName: "delete.left.fill")
                                        .font(.system(size: 20, weight: .bold))
                                } else if key == "CLR" {
                                    Text("清空")
                                        .font(.system(size: 15, weight: .bold, design: .rounded))
                                } else {
                                    Text(key)
                                        .font(.system(size: 23, weight: .heavy, design: .rounded))
                                }
                            }
                            .foregroundColor(key == "DEL" || key == "CLR" ? AppTheme.textSecondary : AppTheme.textPrimary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(
                                ZStack {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color(hex: 0xCBD5E1))
                                        .offset(y: 3)
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(key == "DEL" || key == "CLR" ? Color(hex: 0xEEF2F7) : Color.white)
                                }
                            )
                            .padding(.bottom, 3)
                        }
                        .buttonStyle(.plain)
                        .disabled(disabled)
                    }
                }
            }
        }
    }
}

// MARK: - Session Summary Overlay

private struct SessionSummaryView: View {
    let mode: QuizSessionMode
    let summary: SessionResultSummary
    let profile: PlayerProfile
    let onDone: () -> Void

    private var accuracy: Int {
        guard summary.totalCount > 0 else { return 0 }
        return Int((Double(summary.correctCount) / Double(summary.totalCount) * 100.0).rounded())
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                FoxMascotView(
                    stage: profile.petStage,
                    headAccessory: profile.headAccessory,
                    neckAccessory: profile.neckAccessory,
                    mood: summary.outOfHearts ? .oops : .cheering,
                    size: 144
                )
                .padding(.top, 24)

                Text(summaryTitle)
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)

                if summary.isNewSpeedRecord {
                    Text("刷新 60 秒口算历史最高纪录！")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(AppTheme.orange)
                        .clipShape(Capsule())
                }

                HStack(spacing: 12) {
                    ForEach(1...3, id: \.self) { i in
                        Image(systemName: i <= summary.stars ? "star.fill" : "star")
                            .font(.system(size: 40))
                            .foregroundColor(i <= summary.stars ? AppTheme.gold : Color(hex: 0xCBD5E1))
                            .scaleEffect(i == 2 ? 1.15 : 1.0)
                    }
                }

                HStack(spacing: 12) {
                    statBox(title: "答对题数", value: "\(summary.correctCount)/\(summary.totalCount)", color: AppTheme.green)
                    statBox(title: "正确率", value: "\(accuracy)%", color: AppTheme.sky)
                    statBox(title: "最高连击", value: "\(summary.bestCombo)", color: AppTheme.orange)
                }

                if !summary.outOfHearts {
                    VStack(spacing: 10) {
                        Text("本次冒险收获")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)

                        HStack(spacing: 16) {
                            rewardPill(icon: "star.circle.fill", text: "+\(summary.coinsEarned) 星星币", color: AppTheme.goldDeep)
                            rewardPill(icon: "sparkles", text: "+\(summary.xpEarned) 经验", color: AppTheme.violet)
                            if summary.berryEarned {
                                rewardPill(icon: "leaf.fill", text: "+1 能量果", color: AppTheme.greenDeep)
                            }
                        }
                    }
                    .islandCard(cornerRadius: 20, padding: 14)
                }

                Button(action: onDone) {
                    Text("返回数趣岛")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ChunkyButtonStyle(
                    fill: summary.outOfHearts ? AppTheme.sky : AppTheme.green,
                    shadow: summary.outOfHearts ? AppTheme.skyDeep : AppTheme.greenDeep
                ))
                .padding(.top, 8)
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 32)
            .frame(maxWidth: 540)
            .frame(maxWidth: .infinity)
        }
    }

    private var summaryTitle: String {
        if summary.outOfHearts { return "红心用完啦，休息一下！" }
        if case .speedDrill = mode { return "闪电口算结束！" }
        if summary.stars == 3 { return "三星完美通关！" }
        if summary.stars >= 1 { return "闯关成功！" }
        return "再接再厉，你一定行！"
    }

    private func statBox(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 5) {
            Text(value)
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundColor(color)
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .islandCard(cornerRadius: 18, padding: 12)
    }

    private func rewardPill(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon).foregroundColor(color)
            Text(text)
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
        }
    }
}
