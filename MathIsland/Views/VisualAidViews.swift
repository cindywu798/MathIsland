import SwiftUI

/// 数形结合原生矢量图解：十格阵、卡通钟表、分数披萨、乘法点阵、长方形标尺、三角形内角、圆形、方程天平
struct VisualAidView: View {
    let aid: VisualAid

    var body: some View {
        Group {
            switch aid {
            case .tenFrame(let a, let b, let isSubtraction):
                TenFrameAidView(a: a, b: b, isSubtraction: isSubtraction)
            case .clock(let hour, let minute):
                ClockAidView(hour: hour, minute: minute)
            case .fractionPie(let num, let den, let num2, let den2):
                FractionPieAidView(numerator: num, denominator: den, secondNumerator: num2, secondDenominator: den2)
            case .arrayGrid(let rows, let cols):
                ArrayGridAidView(rows: rows, cols: cols)
            case .rectangle(let w, let h, let unit, let showArea):
                RectangleAidView(widthVal: w, heightVal: h, unit: unit, showArea: showArea)
            case .triangleAngles(let a, let b, let unknown):
                TriangleAnglesAidView(angleA: a, angleB: b, unknownLabel: unknown)
            case .circle(let value, let isDiameter, let unit):
                CircleAidView(value: value, isDiameter: isDiameter, unit: unit)
            case .balanceScale(let leftText, let rightText):
                BalanceScaleAidView(leftText: leftText, rightText: rightText)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(hex: 0xF8FBFF))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color(hex: 0xDDE8F5), lineWidth: 1.5)
                )
        )
    }
}

// MARK: - 1. 十格阵（凑十法 / 破十法）

private struct TenFrameAidView: View {
    let a: Int
    let b: Int
    let isSubtraction: Bool

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                singleFrame(startIndex: 0)
                singleFrame(startIndex: 10)
            }
            Text(isSubtraction ? "灰色叉号表示划掉 \(b) 个" : "橙色 \(a) 个 + 蓝色 \(b) 个")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
        }
    }

    private func singleFrame(startIndex: Int) -> some View {
        VStack(spacing: 4) {
            ForEach(0..<2, id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(0..<5, id: \.self) { col in
                        let idx = startIndex + row * 5 + col
                        ZStack {
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .stroke(Color(hex: 0xCBD5E1), lineWidth: 1.2)
                                )
                                .frame(width: 24, height: 24)
                            dotContent(at: idx)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func dotContent(at idx: Int) -> some View {
        if isSubtraction {
            if idx < a {
                let crossed = idx >= (a - b)
                ZStack {
                    Circle()
                        .fill(crossed ? Color(hex: 0xCBD5E1) : AppTheme.orange)
                        .frame(width: 15, height: 15)
                    if crossed {
                        Image(systemName: "xmark")
                            .font(.system(size: 9, weight: .black))
                            .foregroundColor(AppTheme.coral)
                    }
                }
            }
        } else {
            if idx < a {
                Circle()
                    .fill(AppTheme.orange)
                    .frame(width: 15, height: 15)
            } else if idx < a + b {
                Circle()
                    .fill(AppTheme.sky)
                    .frame(width: 15, height: 15)
            }
        }
    }
}

// MARK: - 2. 卡通钟表

private struct ClockAidView: View {
    let hour: Int
    let minute: Int

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 136, height: 136)
                .overlay(
                    Circle()
                        .stroke(AppTheme.sky, lineWidth: 5)
                )
                .shadow(color: AppTheme.sky.opacity(0.15), radius: 6, y: 3)

            ForEach(1...12, id: \.self) { num in
                let angle = Double(num) * 30.0 * .pi / 180.0
                let radius: CGFloat = 50
                Text("\(num)")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                    .offset(
                        x: CGFloat(sin(angle)) * radius,
                        y: CGFloat(-cos(angle)) * radius
                    )
            }

            // 分针（长、蓝色）
            let minAngle = Double(minute) * 6.0
            Capsule()
                .fill(AppTheme.sky)
                .frame(width: 4, height: 46)
                .offset(y: -23)
                .rotationEffect(.degrees(minAngle))

            // 时针（短、橙红）
            let hourAngle = (Double(hour % 12) + Double(minute) / 60.0) * 30.0
            Capsule()
                .fill(AppTheme.coral)
                .frame(width: 6, height: 32)
                .offset(y: -16)
                .rotationEffect(.degrees(hourAngle))

            Circle()
                .fill(AppTheme.textPrimary)
                .frame(width: 10, height: 10)
        }
        .frame(height: 146)
    }
}

// MARK: - 3. 分数披萨图

private struct FractionPieAidView: View {
    let numerator: Int
    let denominator: Int
    let secondNumerator: Int?
    let secondDenominator: Int?

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                ForEach(0..<max(1, denominator), id: \.self) { idx in
                    let start = Double(idx) / Double(denominator) * 360.0 - 90.0
                    let end = Double(idx + 1) / Double(denominator) * 360.0 - 90.0
                    let fillColor: Color = {
                        if idx < numerator {
                            return AppTheme.orange
                        }
                        if let n2 = secondNumerator, idx < numerator + n2 {
                            return AppTheme.sky
                        }
                        return Color.white
                    }()
                    PieWedgeShape(startAngle: .degrees(start), endAngle: .degrees(end))
                        .fill(fillColor)
                    PieWedgeShape(startAngle: .degrees(start), endAngle: .degrees(end))
                        .stroke(Color(hex: 0x334155), lineWidth: 1.8)
                }
            }
            .frame(width: 118, height: 118)

            if let n2 = secondNumerator {
                HStack(spacing: 14) {
                    legendDot(color: AppTheme.orange, text: "\(numerator)/\(denominator)")
                    legendDot(color: AppTheme.sky, text: "\(n2)/\(secondDenominator ?? denominator)")
                }
            }
        }
    }

    private func legendDot(color: Color, text: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(text)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
        }
    }
}

private struct PieWedgeShape: Shape {
    let startAngle: Angle
    let endAngle: Angle

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var path = Path()
        path.move(to: center)
        path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        path.closeSubpath()
        return path
    }
}

// MARK: - 4. 乘法点阵

private struct ArrayGridAidView: View {
    let rows: Int
    let cols: Int

    var body: some View {
        VStack(spacing: 6) {
            ForEach(0..<rows, id: \.self) { _ in
                HStack(spacing: 8) {
                    ForEach(0..<cols, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.system(size: 15))
                            .foregroundColor(AppTheme.gold)
                    }
                }
            }
            Text("\(rows) 行 × 每行 \(cols) 颗")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
                .padding(.top, 2)
        }
    }
}

// MARK: - 5. 长方形周长与面积

private struct RectangleAidView: View {
    let widthVal: Int
    let heightVal: Int
    let unit: String
    let showArea: Bool

    var body: some View {
        VStack(spacing: 6) {
            Text("\(widthVal) \(unit)")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.skyDeep)

            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(showArea ? AppTheme.sky.opacity(0.22) : Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(showArea ? AppTheme.sky : AppTheme.orange, lineWidth: 3)
                    )
                    .overlay(
                        Text(showArea ? "面积 = ?" : "周长 = ?")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                    )
                    .frame(width: 150, height: 82)

                Text("\(heightVal) \(unit)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.orangeDeep)
            }
        }
    }
}

// MARK: - 6. 三角形内角

private struct TriangleAnglesAidView: View {
    let angleA: Int
    let angleB: Int
    let unknownLabel: String

    var body: some View {
        ZStack {
            GeometryTriangleShape()
                .fill(AppTheme.violet.opacity(0.14))
                .overlay(
                    GeometryTriangleShape()
                        .stroke(AppTheme.violet, style: StrokeStyle(lineWidth: 3, lineJoin: .round))
                )
                .frame(width: 168, height: 106)

            Text(unknownLabel)
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.coral)
                .offset(y: -24)

            HStack(spacing: 78) {
                Text("\(angleA)°")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.violetDeep)
                Text("\(angleB)°")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.violetDeep)
            }
            .offset(y: 36)
        }
        .frame(height: 122)
    }
}

private struct GeometryTriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - 7. 圆形半径 / 直径

private struct CircleAidView: View {
    let value: Int
    let isDiameter: Bool
    let unit: String

    var body: some View {
        ZStack {
            Circle()
                .fill(AppTheme.sky.opacity(0.14))
                .frame(width: 118, height: 118)
                .overlay(Circle().stroke(AppTheme.sky, lineWidth: 3))

            if isDiameter {
                Rectangle()
                    .fill(AppTheme.coral)
                    .frame(width: 114, height: 2.5)
            } else {
                Rectangle()
                    .fill(AppTheme.coral)
                    .frame(width: 57, height: 2.5)
                    .offset(x: 28.5)
            }

            Circle()
                .fill(AppTheme.textPrimary)
                .frame(width: 7, height: 7)

            Text("\(isDiameter ? "d" : "r") = \(value)\(unit)")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.coral)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.white.opacity(0.92))
                .clipShape(Capsule())
                .offset(x: isDiameter ? 0 : 24, y: -16)
        }
        .frame(height: 126)
    }
}

// MARK: - 8. 简易方程天平

private struct BalanceScaleAidView: View {
    let leftText: String
    let rightText: String

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 28) {
                Text(leftText)
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(AppTheme.violet)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                Text("=")
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)

                Text(rightText)
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(AppTheme.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            Capsule()
                .fill(Color(hex: 0x475569))
                .frame(width: 200, height: 5)

            GeometryTriangleShape()
                .fill(Color(hex: 0x64748B))
                .frame(width: 24, height: 16)
        }
    }
}
