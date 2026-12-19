import SwiftUI

enum FoxMood {
    case happy
    case cheering
    case thinking
    case oops
}

/// 纯 SwiftUI 矢量绘制的数学小狐狸「算算」，支持 5 阶进化光环与 6 种实时可穿戴装扮
struct FoxMascotView: View {
    let stage: PetEvolutionStage
    let headAccessory: PetAccessory
    let neckAccessory: PetAccessory
    var mood: FoxMood = .happy
    var size: CGFloat = 140
    var animated: Bool = true

    @State private var isFloating = false
    @State private var isBlinking = false

    var body: some View {
        ZStack {
            // 进化阶段柔光背景环
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(hex: stage.auraHex),
                            Color(hex: stage.auraHex).opacity(0.0)
                        ],
                        center: .center,
                        startRadius: size * 0.15,
                        endRadius: size * 0.56
                    )
                )
                .frame(width: size * 1.12, height: size * 1.12)

            // 魔法披风（在身体后面）
            if neckAccessory == .starCape {
                StarCapeShape()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x6C4DF6), Color(hex: 0x3B28A8)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.86, height: size * 0.55)
                    .offset(y: size * 0.24)
                    .overlay(
                        HStack(spacing: size * 0.28) {
                            Image(systemName: "sparkle")
                                .font(.system(size: size * 0.08))
                                .foregroundColor(AppTheme.gold)
                            Image(systemName: "star.fill")
                                .font(.system(size: size * 0.07))
                                .foregroundColor(AppTheme.gold)
                        }
                        .offset(y: size * 0.32)
                    )
            }

            // 蓬松大尾巴
            FoxTailView(size: size)
                .offset(x: -size * 0.30, y: size * 0.20)
                .rotationEffect(.degrees(isFloating ? -6 : 4))

            // 身体
            ZStack {
                RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0xFF9138), Color(hex: 0xEC6C16)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.44, height: size * 0.36)

                // 白色胸毛
                Ellipse()
                    .fill(Color(hex: 0xFFF7EB))
                    .frame(width: size * 0.24, height: size * 0.24)
                    .offset(y: size * 0.03)

                // 星星徽章（随进化变色）
                Image(systemName: stage.rawValue >= 3 ? "sparkles" : "star.fill")
                    .font(.system(size: size * 0.11, weight: .bold))
                    .foregroundColor(stage.rawValue >= 4 ? Color(hex: 0x38BDF8) : AppTheme.gold)
                    .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
                    .offset(y: size * 0.03)

                // 小爪子
                HStack(spacing: size * 0.22) {
                    Capsule()
                        .fill(Color(hex: 0x7A3818))
                        .frame(width: size * 0.10, height: size * 0.12)
                    Capsule()
                        .fill(Color(hex: 0x7A3818))
                        .frame(width: size * 0.10, height: size * 0.12)
                }
                .offset(y: size * 0.14)
            }
            .offset(y: size * 0.24)

            // 闪电围巾
            if neckAccessory == .scarf {
                ZStack {
                    Capsule()
                        .fill(Color(hex: 0xEF4444))
                        .frame(width: size * 0.44, height: size * 0.11)
                    RoundedRectangle(cornerRadius: size * 0.04)
                        .fill(Color(hex: 0xDC2626))
                        .frame(width: size * 0.11, height: size * 0.20)
                        .rotationEffect(.degrees(-12))
                        .offset(x: size * 0.12, y: size * 0.11)
                    Image(systemName: "bolt.fill")
                        .font(.system(size: size * 0.06, weight: .bold))
                        .foregroundColor(AppTheme.gold)
                        .offset(x: size * 0.12, y: size * 0.12)
                }
                .offset(y: size * 0.10)
            }

            // 头部
            ZStack {
                // 左右狐狸大耳朵
                HStack(spacing: size * 0.24) {
                    FoxEarView(size: size, isLeft: true)
                    FoxEarView(size: size, isLeft: false)
                }
                .offset(y: -size * 0.24)

                // 脸庞外轮廓
                Ellipse()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0xFFA24B), Color(hex: 0xF0751C)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.64, height: size * 0.50)

                // 白色脸颊毛
                HStack(spacing: -size * 0.06) {
                    Ellipse()
                        .fill(Color(hex: 0xFFF7EB))
                        .frame(width: size * 0.34, height: size * 0.26)
                    Ellipse()
                        .fill(Color(hex: 0xFFF7EB))
                        .frame(width: size * 0.34, height: size * 0.26)
                }
                .offset(y: size * 0.10)

                // 腮红
                HStack(spacing: size * 0.34) {
                    Ellipse()
                        .fill(Color(hex: 0xFF7B89).opacity(0.45))
                        .frame(width: size * 0.11, height: size * 0.06)
                    Ellipse()
                        .fill(Color(hex: 0xFF7B89).opacity(0.45))
                        .frame(width: size * 0.11, height: size * 0.06)
                }
                .offset(y: size * 0.06)

                // 眉毛
                HStack(spacing: size * 0.18) {
                    Capsule()
                        .fill(Color(hex: 0xFFF4E2))
                        .frame(width: size * 0.08, height: size * 0.032)
                        .rotationEffect(.degrees(mood == .thinking ? -12 : -6))
                    Capsule()
                        .fill(Color(hex: 0xFFF4E2))
                        .frame(width: size * 0.08, height: size * 0.032)
                        .rotationEffect(.degrees(mood == .thinking ? 18 : 6))
                }
                .offset(y: -size * 0.10)

                // 眼睛
                HStack(spacing: size * 0.16) {
                    FoxEyeView(size: size, isBlinking: isBlinking, mood: mood)
                    FoxEyeView(size: size, isBlinking: isBlinking, mood: mood)
                }
                .offset(y: -size * 0.01)

                // 鼻头与嘴巴
                VStack(spacing: size * 0.025) {
                    Ellipse()
                        .fill(Color(hex: 0x3B2314))
                        .frame(width: size * 0.09, height: size * 0.06)

                    FoxMouthView(mood: mood, size: size)
                }
                .offset(y: size * 0.09)

                // 头饰（眼镜 / 博士帽 / 巫师帽 / 皇冠）
                FoxHeadAccessoryView(accessory: headAccessory, size: size)
            }
            .offset(y: -size * 0.10)
        }
        .frame(width: size, height: size)
        .offset(y: animated && isFloating ? -4 : 0)
        .onAppear {
            guard animated else { return }
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                isFloating = true
            }
        }
        .task(id: animated) {
            guard animated else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 3_400_000_000)
                guard !Task.isCancelled else { break }
                isBlinking = true
                try? await Task.sleep(nanoseconds: 140_000_000)
                isBlinking = false
            }
        }
    }
}

private struct FoxEarView: View {
    let size: CGFloat
    let isLeft: Bool

    var body: some View {
        ZStack {
            TriangleShape()
                .fill(Color(hex: 0xE76A15))
                .frame(width: size * 0.24, height: size * 0.28)
            TriangleShape()
                .fill(Color(hex: 0xFFF3DE))
                .frame(width: size * 0.14, height: size * 0.18)
                .offset(y: size * 0.03)
        }
        .rotationEffect(.degrees(isLeft ? -20 : 20))
    }
}

private struct FoxEyeView: View {
    let size: CGFloat
    let isBlinking: Bool
    let mood: FoxMood

    var body: some View {
        if isBlinking || mood == .cheering {
            ArcSmileShape()
                .stroke(Color(hex: 0x3B2314), style: StrokeStyle(lineWidth: max(2, size * 0.025), lineCap: .round))
                .frame(width: size * 0.11, height: size * 0.06)
                .rotationEffect(.degrees(180))
        } else {
            ZStack {
                Circle()
                    .fill(Color(hex: 0x3B2314))
                    .frame(width: size * 0.11, height: size * 0.11)
                Circle()
                    .fill(Color.white)
                    .frame(width: size * 0.04, height: size * 0.04)
                    .offset(x: -size * 0.02, y: -size * 0.022)
                Circle()
                    .fill(Color.white.opacity(0.85))
                    .frame(width: size * 0.02, height: size * 0.02)
                    .offset(x: size * 0.022, y: size * 0.022)
            }
        }
    }
}

private struct FoxMouthView: View {
    let mood: FoxMood
    let size: CGFloat

    var body: some View {
        switch mood {
        case .happy, .cheering:
            ZStack {
                ArcSmileShape()
                    .fill(Color(hex: 0xD94E5A))
                    .frame(width: size * 0.13, height: size * 0.08)
                ArcSmileShape()
                    .stroke(Color(hex: 0x3B2314), style: StrokeStyle(lineWidth: max(1.8, size * 0.018), lineCap: .round))
                    .frame(width: size * 0.13, height: size * 0.08)
            }
        case .thinking:
            Capsule()
                .fill(Color(hex: 0x3B2314))
                .frame(width: size * 0.08, height: max(2, size * 0.02))
        case .oops:
            Circle()
                .stroke(Color(hex: 0x3B2314), lineWidth: max(2, size * 0.02))
                .frame(width: size * 0.07, height: size * 0.07)
        }
    }
}

private struct FoxTailView: View {
    let size: CGFloat

    var body: some View {
        ZStack(alignment: .topLeading) {
            Capsule()
                .fill(Color(hex: 0xF0751C))
                .frame(width: size * 0.22, height: size * 0.34)
                .rotationEffect(.degrees(-32))
            Circle()
                .fill(Color(hex: 0xFFF7EB))
                .frame(width: size * 0.16, height: size * 0.16)
                .offset(x: -size * 0.02, y: -size * 0.02)
        }
    }
}

private struct FoxHeadAccessoryView: View {
    let accessory: PetAccessory
    let size: CGFloat

    var body: some View {
        switch accessory {
        case .glasses:
            HStack(spacing: size * 0.05) {
                Circle()
                    .stroke(Color(hex: 0x4A2E1B), lineWidth: max(2, size * 0.026))
                    .frame(width: size * 0.21, height: size * 0.21)
                Circle()
                    .stroke(Color(hex: 0x4A2E1B), lineWidth: max(2, size * 0.026))
                    .frame(width: size * 0.21, height: size * 0.21)
            }
            .overlay(
                Rectangle()
                    .fill(Color(hex: 0x4A2E1B))
                    .frame(width: size * 0.06, height: max(2, size * 0.022))
            )
            .offset(y: -size * 0.01)

        case .scholarCap:
            ZStack {
                DiamondCapShape()
                    .fill(Color(hex: 0x1E293B))
                    .frame(width: size * 0.44, height: size * 0.16)
                RoundedRectangle(cornerRadius: size * 0.03)
                    .fill(Color(hex: 0x334155))
                    .frame(width: size * 0.24, height: size * 0.09)
                    .offset(y: size * 0.07)
                Circle()
                    .fill(AppTheme.gold)
                    .frame(width: size * 0.05, height: size * 0.05)
                    .offset(x: size * 0.18, y: size * 0.08)
            }
            .offset(y: -size * 0.28)

        case .wizardHat:
            ZStack {
                TriangleShape()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x7C3AED), Color(hex: 0x4C1D95)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.34, height: size * 0.34)
                Ellipse()
                    .fill(Color(hex: 0x5B21B6))
                    .frame(width: size * 0.50, height: size * 0.10)
                    .offset(y: size * 0.15)
                Image(systemName: "star.fill")
                    .font(.system(size: size * 0.08))
                    .foregroundColor(AppTheme.gold)
                    .offset(y: size * 0.02)
            }
            .offset(y: -size * 0.34)

        case .crown:
            CrownShape()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xFFE066), Color(hex: 0xF59E0B)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size * 0.32, height: size * 0.18)
                .overlay(
                    CrownShape()
                        .stroke(Color(hex: 0xB45309), lineWidth: max(1.5, size * 0.015))
                )
                .offset(y: -size * 0.29)

        default:
            EmptyView()
        }
    }
}

private struct TriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct ArcSmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY * 1.45)
        )
        return path
    }
}

private struct DiamondCapShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

private struct CrownShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.minY + rect.height * 0.25))
        path.addLine(to: CGPoint(x: rect.width * 0.30, y: rect.height * 0.62))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.width * 0.70, y: rect.height * 0.62))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.08, y: rect.minY + rect.height * 0.25))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct StarCapeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.28, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.width * 0.72, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.maxY * 0.86)
        )
        path.closeSubpath()
        return path
    }
}
