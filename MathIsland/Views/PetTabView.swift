import SwiftUI

struct PetTabView: View {
    @EnvironmentObject private var store: AppStore

    @State private var speechText: String = ""
    @State private var foxMood: FoxMood = .happy
    @State private var bounceTrigger = false

    private let encouragements = [
        "算算最喜欢和你一起破译数学密码啦！",
        "每答对一道题，我就会离下一次进化更近一步哦！",
        "遇到难题别害怕，点「算算提示」我来帮你画图！",
        "每天坚持打卡 10 道题，很快就能变身银河数学王！",
        "摸摸头好开心呀～快给我戴上酷酷的帽子吧！"
    ]

    private var stage: PetEvolutionStage { store.profile.petStage }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    habitatStageCard
                    evolutionProgressCard
                    careActionRow
                    accessoryShopSection
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .frame(maxWidth: 580)
                .frame(maxWidth: .infinity)
            }
            .background(AppTheme.canvas.ignoresSafeArea())
            .navigationTitle("伙伴小屋")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 5) {
                        Image(systemName: "star.circle.fill")
                            .foregroundColor(AppTheme.goldDeep)
                        Text("\(store.profile.coins)")
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white)
                    .clipShape(Capsule())
                }
            }
            .onAppear {
                if speechText.isEmpty {
                    speechText = stage.motto
                }
            }
        }
    }

    // MARK: - Interactive Habitat

    private var habitatStageCard: some View {
        VStack(spacing: 12) {
            // 气泡对话框
            Text(speechText.isEmpty ? stage.motto : speechText)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.94))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: .black.opacity(0.06), radius: 5, y: 2)

            Button {
                SoundManager.shared.playPetHappy()
                HapticsManager.shared.tap()
                foxMood = .cheering
                speechText = encouragements.randomElement() ?? stage.motto
                withAnimation(.spring(response: 0.3, dampingFraction: 0.45)) {
                    bounceTrigger.toggle()
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    foxMood = .happy
                }
            } label: {
                FoxMascotView(
                    stage: stage,
                    headAccessory: store.profile.headAccessory,
                    neckAccessory: store.profile.neckAccessory,
                    mood: foxMood,
                    size: 176
                )
                .scaleEffect(bounceTrigger ? 1.07 : 1.0)
            }
            .buttonStyle(.plain)

            HStack(spacing: 12) {
                Label("\(store.profile.petName) · \(stage.title)", systemImage: "sparkles")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill")
                        .foregroundColor(AppTheme.coral)
                    Text("心情 \(store.profile.petMood)%")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.85))
                .clipShape(Capsule())
            }
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [Color(hex: 0xD8F3FF), Color(hex: 0xE7FBE5)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(Color.white, lineWidth: 2)
        )
    }

    // MARK: - Evolution Progress

    private var evolutionProgressCard: some View {
        let next = stage.nextStage
        let progress: Double = {
            guard let nextStage = next else { return 1.0 }
            let span = max(1, nextStage.requiredXP - stage.requiredXP)
            return min(1.0, max(0.0, Double(store.profile.xp - stage.requiredXP) / Double(span)))
        }()

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("成长进化路线")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                if let nextStage = next {
                    Text("距「\(nextStage.title)」还差 \(max(0, nextStage.requiredXP - store.profile.xp)) XP")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.violetDeep)
                } else {
                    Text("已进化至最高形态！")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.goldDeep)
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(hex: 0xE2EAF2)).frame(height: 11)
                    Capsule()
                        .fill(LinearGradient(colors: [AppTheme.violet, AppTheme.sky], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(14, geo.size.width * progress), height: 11)
                }
            }
            .frame(height: 11)

            HStack(spacing: 6) {
                ForEach(PetEvolutionStage.allCases, id: \.rawValue) { item in
                    let reached = store.profile.xp >= item.requiredXP
                    VStack(spacing: 4) {
                        Circle()
                            .fill(reached ? AppTheme.violet : Color(hex: 0xE2EAF2))
                            .frame(width: 24, height: 24)
                            .overlay(
                                Text("\(item.rawValue + 1)")
                                    .font(.system(size: 11, weight: .black, design: .rounded))
                                    .foregroundColor(reached ? .white : AppTheme.textSecondary)
                            )
                        Text(item.title)
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(reached ? AppTheme.textPrimary : AppTheme.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .islandCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Feed & Buy Berries

    private var careActionRow: some View {
        HStack(spacing: 12) {
            Button {
                if store.feedPet() {
                    SoundManager.shared.playPetHappy()
                    HapticsManager.shared.success()
                    foxMood = .cheering
                    speechText = "能量果真香甜！经验 +15，心情满满！"
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                        foxMood = .happy
                    }
                } else {
                    SoundManager.shared.playWrong()
                    speechText = "能量果吃光啦，通关或用星星币买一颗吧！"
                }
            } label: {
                VStack(spacing: 3) {
                    HStack(spacing: 5) {
                        Image(systemName: "leaf.fill")
                        Text("喂能量果 (\(store.profile.berriesCount))")
                    }
                    Text("+15 XP · +15 心情")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .opacity(0.9)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(ChunkyButtonStyle(
                fill: store.profile.berriesCount > 0 ? AppTheme.green : Color(hex: 0xCBD5E1),
                shadow: store.profile.berriesCount > 0 ? AppTheme.greenDeep : Color(hex: 0x94A3B8),
                cornerRadius: 16,
                depth: 4
            ))

            Button {
                if store.buyBerry() {
                    SoundManager.shared.playCoin()
                    HapticsManager.shared.tap()
                    speechText = "买到新鲜的能量果啦！"
                } else {
                    SoundManager.shared.playWrong()
                    speechText = "还需要攒够 15 枚星星币才能买哦！"
                }
            } label: {
                VStack(spacing: 3) {
                    HStack(spacing: 5) {
                        Image(systemName: "bag.fill")
                        Text("买能量果")
                    }
                    Text("15 星星币")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .opacity(0.9)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(ChunkyButtonStyle(
                fill: AppTheme.orange,
                shadow: AppTheme.orangeDeep,
                cornerRadius: 16,
                depth: 4
            ))
        }
    }

    // MARK: - Accessory Shop

    private var accessoryShopSection: some View {
        let items = PetAccessory.allCases.filter { $0.isShopItem }
        let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

        return VStack(alignment: .leading, spacing: 12) {
            Text("小狐狸装扮屋")
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            LazyVGrid(columns: cols, spacing: 12) {
                ForEach(items) { item in
                    let owned = store.isOwned(item)
                    let equipped = store.isEquipped(item)
                    let canAfford = store.profile.coins >= item.price

                    Button {
                        if store.buyOrEquip(item) {
                            SoundManager.shared.playCoin()
                            HapticsManager.shared.success()
                            foxMood = .cheering
                            speechText = store.isEquipped(item) ? "哇！戴上「\(item.title)」好神气！" : "先收好「\(item.title)」啦！"
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                                foxMood = .happy
                            }
                        } else {
                            SoundManager.shared.playWrong()
                            speechText = "攒够 \(item.price) 星星币就能解锁「\(item.title)」！"
                        }
                    } label: {
                        VStack(spacing: 10) {
                            ZStack {
                                Circle()
                                    .fill(equipped ? AppTheme.violet.opacity(0.16) : Color(hex: 0xF3F6FA))
                                    .frame(width: 52, height: 52)
                                Image(systemName: item.icon)
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(equipped ? AppTheme.violet : AppTheme.orange)
                            }

                            Text(item.title)
                                .font(.system(size: 15, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.textPrimary)

                            Text(equipped ? "已佩戴 · 点此摘下" : (owned ? "点击佩戴" : "\(item.price) 星星币"))
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(
                                    equipped ? .white : (owned ? AppTheme.greenDeep : (canAfford ? AppTheme.orangeDeep : AppTheme.textSecondary))
                                )
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(
                                    equipped ? AppTheme.violet : (owned ? Color(hex: 0xECFCCB) : Color(hex: 0xFFF4E0))
                                )
                                .clipShape(Capsule())
                        }
                        .frame(maxWidth: .infinity)
                        .islandCard(cornerRadius: 20, padding: 14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(equipped ? AppTheme.violet : Color.clear, lineWidth: 2.2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
