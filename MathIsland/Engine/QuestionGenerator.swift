import Foundation

/// 覆盖小学 1–6 年级新课标 24 个核心单元的智能出题与数形图解引擎
enum QuestionGenerator {

    // MARK: - Public Entry Points

    static func generateQuestions(for stage: AdventureStage) -> [MathQuestion] {
        var results: [MathQuestion] = []
        var seenKeys = Set<String>()
        var attempts = 0

        while results.count < stage.questionCount && attempts < stage.questionCount * 10 {
            attempts += 1
            let q = makeQuestion(topic: stage.topic, difficulty: stage.tier)
            let key = "\(q.prompt)|\(q.expression ?? "")|\(q.correctAnswer)"
            if !seenKeys.contains(key) {
                seenKeys.insert(key)
                results.append(q)
            }
        }
        return results
    }

    static func generateUnitPractice(for unit: MathUnit, count: Int = 8) -> [MathQuestion] {
        var results: [MathQuestion] = []
        var seenKeys = Set<String>()
        var attempts = 0

        while results.count < count && attempts < count * 10 {
            attempts += 1
            let tier = (results.count % 3) + 1
            let q = makeQuestion(topic: unit.topic, difficulty: tier)
            let key = "\(q.prompt)|\(q.expression ?? "")|\(q.correctAnswer)"
            if !seenKeys.contains(key) {
                seenKeys.insert(key)
                results.append(q)
            }
        }
        return results
    }

    /// 60 秒极速口算单题（纯数字键盘作答，节奏极快）
    static func generateSpeedQuestion(for grade: GradeLevel) -> MathQuestion {
        switch grade {
        case .grade1:
            if Bool.random() {
                let a = Int.random(in: 5...9)
                let b = Int.random(in: (11 - a)...9)
                let ans = a + b
                return MathQuestion(
                    grade: .grade1, topic: .g1AddSub20, badge: "闪电口算",
                    prompt: "快速算出得数", expression: "\(a) + \(b) = ?",
                    inputMode: .numericKeypad, correctAnswer: "\(ans)",
                    hint: "凑十法：\(a) 差 \(10 - a) 凑成 10，再加剩下的 \(b - (10 - a))。",
                    explanation: "\(a) + \(b) = \(ans)"
                )
            } else {
                let ans = Int.random(in: 3...9)
                let b = Int.random(in: 4...9)
                let a = ans + b
                return MathQuestion(
                    grade: .grade1, topic: .g1AddSub20, badge: "闪电口算",
                    prompt: "快速算出得数", expression: "\(a) - \(b) = ?",
                    inputMode: .numericKeypad, correctAnswer: "\(ans)",
                    hint: "破十法：10 - \(b) = \(10 - b)，再加上个位 \(a - 10)。",
                    explanation: "\(a) - \(b) = \(ans)"
                )
            }

        case .grade2:
            let roll = Int.random(in: 0...2)
            if roll == 0 {
                let a = Int.random(in: 2...9)
                let b = Int.random(in: 2...9)
                return MathQuestion(
                    grade: .grade2, topic: .g2Multiply99, badge: "闪电口诀",
                    prompt: "快速算出得数", expression: "\(a) × \(b) = ?",
                    inputMode: .numericKeypad, correctAnswer: "\(a * b)",
                    hint: "背一背乘法口诀表哦！",
                    explanation: "\(a) × \(b) = \(a * b)"
                )
            } else if roll == 1 {
                let d = Int.random(in: 2...9)
                let q = Int.random(in: 2...9)
                return MathQuestion(
                    grade: .grade2, topic: .g2Division, badge: "闪电除法",
                    prompt: "快速算出得数", expression: "\(d * q) ÷ \(d) = ?",
                    inputMode: .numericKeypad, correctAnswer: "\(q)",
                    hint: "想一想：\(d) 乘几等于 \(d * q)？",
                    explanation: "\(d * q) ÷ \(d) = \(q)"
                )
            } else {
                let a = Int.random(in: 18...65)
                let b = Int.random(in: 14...34)
                return MathQuestion(
                    grade: .grade2, topic: .g2AddSub100, badge: "闪电口算",
                    prompt: "快速算出得数", expression: "\(a) + \(b) = ?",
                    inputMode: .numericKeypad, correctAnswer: "\(a + b)",
                    hint: "十位加十位，个位加个位，满十进一！",
                    explanation: "\(a) + \(b) = \(a + b)"
                )
            }

        case .grade3:
            if Bool.random() {
                let a = Int.random(in: 12...48)
                let b = Int.random(in: 3...9)
                return MathQuestion(
                    grade: .grade3, topic: .g3MultiMulDiv, badge: "闪电速算",
                    prompt: "快速算出得数", expression: "\(a) × \(b) = ?",
                    inputMode: .numericKeypad, correctAnswer: "\(a * b)",
                    hint: "把 \(a) 拆成 \((a / 10) * 10) 和 \(a % 10)，分别乘以 \(b) 再相加。",
                    explanation: "\((a / 10) * 10) × \(b) + \(a % 10) × \(b) = \(a * b)"
                )
            } else {
                let d = Int.random(in: 3...9)
                let q = Int.random(in: 11...25)
                return MathQuestion(
                    grade: .grade3, topic: .g3MultiMulDiv, badge: "闪电速算",
                    prompt: "快速算出得数", expression: "\(d * q) ÷ \(d) = ?",
                    inputMode: .numericKeypad, correctAnswer: "\(q)",
                    hint: "先算高位，再算个位。",
                    explanation: "\(d * q) ÷ \(d) = \(q)"
                )
            }

        case .grade4:
            let roll = Int.random(in: 0...2)
            if roll == 0 {
                let a = Int.random(in: 11...29)
                let b = Int.random(in: 3...8)
                let c = Int.random(in: 10...40)
                let ans = a * b + c
                return MathQuestion(
                    grade: .grade4, topic: .g4MixedOps, badge: "脱式闪电",
                    prompt: "先乘除后加减", expression: "\(a) × \(b) + \(c) = ?",
                    inputMode: .numericKeypad, correctAnswer: "\(ans)",
                    hint: "先算 \(a) × \(b) = \(a * b)，再加上 \(c)。",
                    explanation: "\(a * b) + \(c) = \(ans)"
                )
            } else if roll == 1 {
                let a10 = Int.random(in: 12...88)
                let b10 = Int.random(in: 11...65)
                let sum10 = a10 + b10
                return MathQuestion(
                    grade: .grade4, topic: .g4Decimals, badge: "小数速算",
                    prompt: "对齐小数点相加", expression: "\(formatTenths(a10)) + \(formatTenths(b10)) = ?",
                    inputMode: .numericKeypad, correctAnswer: formatTenths(sum10),
                    allowDecimal: true,
                    hint: "十分位和十分位相加，满 10 向个位进 1。",
                    explanation: "\(formatTenths(a10)) + \(formatTenths(b10)) = \(formatTenths(sum10))"
                )
            } else {
                let k = Int.random(in: 2...9)
                return MathQuestion(
                    grade: .grade4, topic: .g4MixedOps, badge: "巧算提速",
                    prompt: "运用乘法结合律口算", expression: "25 × \(4 * k) = ?",
                    inputMode: .numericKeypad, correctAnswer: "\(100 * k)",
                    hint: "25 × 4 = 100，把 \(4 * k) 拆成 4 × \(k)。",
                    explanation: "25 × 4 × \(k) = 100 × \(k) = \(100 * k)"
                )
            }

        case .grade5:
            if Bool.random() {
                let a10 = Int.random(in: 12...45)
                let b = [2, 4, 5, 6, 8].randomElement() ?? 4
                let prod10 = a10 * b
                return MathQuestion(
                    grade: .grade5, topic: .g5DecimalMulDiv, badge: "小数乘法",
                    prompt: "快速算出积", expression: "\(formatTenths(a10)) × \(b) = ?",
                    inputMode: .numericKeypad, correctAnswer: formatTenths(prod10),
                    allowDecimal: true,
                    hint: "先算 \(a10) × \(b) = \(prod10)，再点上 1 位小数点。",
                    explanation: "\(formatTenths(a10)) × \(b) = \(formatTenths(prod10))"
                )
            } else {
                let x = Int.random(in: 3...15)
                let k = Int.random(in: 2...6)
                let b = Int.random(in: 4...20)
                let rhs = k * x + b
                return MathQuestion(
                    grade: .grade5, topic: .g5EquationPoly, badge: "极速方程",
                    prompt: "求未知数 x 的值", expression: "\(k)x + \(b) = \(rhs)",
                    inputMode: .numericKeypad, correctAnswer: "\(x)",
                    hint: "先用 \(rhs) - \(b) = \(k * x)，再除以 \(k)。",
                    explanation: "\(k)x = \(rhs - b)，所以 x = \(x)。"
                )
            }

        case .grade6:
            if Bool.random() {
                let base = [40, 50, 60, 80, 100, 120, 200, 250].randomElement() ?? 100
                let pct = [10, 15, 20, 25, 30, 40, 50, 75].randomElement() ?? 20
                let ans100 = base * pct // divided by 100
                let ansText = formatHundredths(ans100)
                return MathQuestion(
                    grade: .grade6, topic: .g6PercentDiscount, badge: "百分数速算",
                    prompt: "计算百分比", expression: "\(base) × \(pct)% = ?",
                    inputMode: .numericKeypad, correctAnswer: ansText,
                    allowDecimal: true,
                    hint: "\(pct)% 就是 \(formatHundredths(pct))，与 \(base) 相乘即可。",
                    explanation: "\(base) × \(pct)% = \(ansText)"
                )
            } else {
                let r = [2, 3, 4, 5, 6, 10].randomElement() ?? 5
                let ans100 = 2 * 314 * r
                let ansText = formatHundredths(ans100)
                return MathQuestion(
                    grade: .grade6, topic: .g6CircleGeo, badge: "圆周速算",
                    prompt: "半径 r = \(r)，求圆周长 (π取3.14)", expression: "C = 2 × 3.14 × \(r) = ?",
                    inputMode: .numericKeypad, correctAnswer: ansText,
                    allowDecimal: true,
                    hint: "先算 2 × \(r) = \(2 * r)，再乘 3.14。",
                    explanation: "C = 2πr = \(2 * r) × 3.14 = \(ansText)"
                )
            }
        }
    }

    // MARK: - Topic Dispatcher

    static func makeQuestion(topic: UnitTopic, difficulty: Int) -> MathQuestion {
        switch topic {
        case .g1AddSub20: return makeG1AddSub20(difficulty)
        case .g1ComparePattern: return makeG1ComparePattern(difficulty)
        case .g1Clock: return makeG1Clock(difficulty)
        case .g1Money: return makeG1Money(difficulty)

        case .g2AddSub100: return makeG2AddSub100(difficulty)
        case .g2Multiply99: return makeG2Multiply99(difficulty)
        case .g2Division: return makeG2Division(difficulty)
        case .g2MeasureTime: return makeG2MeasureTime(difficulty)

        case .g3MultiMulDiv: return makeG3MultiMulDiv(difficulty)
        case .g3FractionIntro: return makeG3FractionIntro(difficulty)
        case .g3PerimeterArea: return makeG3PerimeterArea(difficulty)
        case .g3WordProblems: return makeG3WordProblems(difficulty)

        case .g4MixedOps: return makeG4MixedOps(difficulty)
        case .g4Decimals: return makeG4Decimals(difficulty)
        case .g4TrianglesAngles: return makeG4TrianglesAngles(difficulty)
        case .g4ClassicThinking: return makeG4ClassicThinking(difficulty)

        case .g5DecimalMulDiv: return makeG5DecimalMulDiv(difficulty)
        case .g5FactorsPrimes: return makeG5FactorsPrimes(difficulty)
        case .g5FractionOps: return makeG5FractionOps(difficulty)
        case .g5EquationPoly: return makeG5EquationPoly(difficulty)

        case .g6FractionRatio: return makeG6FractionRatio(difficulty)
        case .g6PercentDiscount: return makeG6PercentDiscount(difficulty)
        case .g6CircleGeo: return makeG6CircleGeo(difficulty)
        case .g6SolidMaster: return makeG6SolidMaster(difficulty)
        }
    }

    // MARK: - 一年级

    private static func makeG1AddSub20(_ diff: Int) -> MathQuestion {
        let useSub = diff >= 2 && Bool.random()
        if !useSub {
            let a = Int.random(in: 6...9)
            let b = Int.random(in: max(2, 11 - a)...9)
            let ans = a + b
            let need = 10 - a
            let remain = b - need
            let mode: QuestionInputMode = diff == 1 ? .multipleChoice : .numericKeypad
            return MathQuestion(
                grade: .grade1, topic: .g1AddSub20, badge: "凑十法",
                prompt: "看十格阵算一算，一共多少个圆点？",
                expression: "\(a) + \(b) = ?",
                inputMode: mode,
                options: mode == .multipleChoice ? intChoices(correct: ans, spread: 4, minVal: 10) : [],
                correctAnswer: "\(ans)",
                hint: "把 \(b) 分成 \(need) 和 \(remain)：先算 \(a) + \(need) = 10，再算 10 + \(remain)！",
                explanation: "凑十法：\(a) + \(need) = 10，10 + \(remain) = \(ans)。",
                visualAid: .tenFrame(a: a, b: b, isSubtraction: false)
            )
        } else {
            let ans = Int.random(in: 2...9)
            let b = Int.random(in: max(3, 11 - ans)...9)
            let a = ans + b
            let ones = a - 10
            let mode: QuestionInputMode = diff == 3 ? .numericKeypad : (Bool.random() ? .numericKeypad : .multipleChoice)
            return MathQuestion(
                grade: .grade1, topic: .g1AddSub20, badge: "破十法",
                prompt: "划掉 \(b) 个圆点后，还剩多少个？",
                expression: "\(a) - \(b) = ?",
                inputMode: mode,
                options: mode == .multipleChoice ? intChoices(correct: ans, spread: 4, minVal: 1) : [],
                correctAnswer: "\(ans)",
                hint: "破十法：把 \(a) 分成 10 和 \(ones)，先算 10 - \(b) = \(10 - b)，再加 \(ones)。",
                explanation: "10 - \(b) = \(10 - b)，\(10 - b) + \(ones) = \(ans)。",
                visualAid: .tenFrame(a: a, b: b, isSubtraction: true)
            )
        }
    }

    private static func makeG1ComparePattern(_ diff: Int) -> MathQuestion {
        if Bool.random() {
            let a = Int.random(in: 4...12)
            let b = Int.random(in: 2...8)
            let leftVal = a + b
            let delta = [-2, -1, 0, 1, 2].randomElement() ?? 0
            let rightVal = max(4, leftVal + delta)
            let rightExpr: String
            if diff >= 2 {
                let c = Int.random(in: 2...max(2, rightVal - 2))
                rightExpr = "\(c) + \(rightVal - c)"
            } else {
                rightExpr = "\(rightVal)"
            }
            let sym = leftVal > rightVal ? ">" : (leftVal < rightVal ? "<" : "=")
            return MathQuestion(
                grade: .grade1, topic: .g1ComparePattern, badge: "算式比大小",
                prompt: "在圆圈里填入正确的大小符号",
                expression: "\(a) + \(b)  ○  \(rightExpr)",
                inputMode: .comparison,
                options: ["<", "=", ">"],
                correctAnswer: sym,
                hint: "先分别算出两边的结果：左边 = \(leftVal)，右边 = \(rightVal)。",
                explanation: "因为 \(leftVal) \(sym) \(rightVal)，所以填「\(sym)」。"
            )
        } else {
            let step = diff == 1 ? [1, 2].randomElement()! : [2, 3, 5].randomElement()!
            let start = Int.random(in: 1...8)
            let seq = (0..<5).map { start + $0 * step }
            let ans = seq[4]
            return MathQuestion(
                grade: .grade1, topic: .g1ComparePattern, badge: "数列找规律",
                prompt: "找出规律，括号里应该填几？",
                expression: "\(seq[0]),  \(seq[1]),  \(seq[2]),  \(seq[3]),  ( ? )",
                inputMode: .multipleChoice,
                options: intChoices(correct: ans, spread: step * 2, minVal: 1),
                correctAnswer: "\(ans)",
                hint: "看看相邻两个数相差多少？每次都加 \(step) 哦！",
                explanation: "每个数比前一个数多 \(step)，所以 \(seq[3]) + \(step) = \(ans)。"
            )
        }
    }

    private static func makeG1Clock(_ diff: Int) -> MathQuestion {
        let hour = Int.random(in: 1...12)
        let minute = diff == 1 ? 0 : (Bool.random() ? 0 : 30)
        let formatted = minute == 0 ? "\(hour)时" : "\(hour)时30分"

        if diff == 3 && Bool.random() {
            let nextHour = hour == 12 ? 1 : hour + 1
            let ans = minute == 0 ? "\(nextHour)时" : "\(nextHour)时30分"
            var opts = Set<String>([ans])
            let candidates = [
                "\(hour)时",
                "\(hour)时30分",
                "\(nextHour == 12 ? 1 : nextHour + 1)时",
                "\(hour == 1 ? 12 : hour - 1)时30分",
                "\(nextHour)时",
                "\(nextHour)时30分"
            ]
            for c in candidates where opts.count < 4 { opts.insert(c) }
            return MathQuestion(
                grade: .grade1, topic: .g1Clock, badge: "时间推算",
                prompt: "钟面上现在是几时？再过 1 小时是几时？",
                expression: "过 1 小时后 = ?",
                inputMode: .multipleChoice,
                options: Array(opts).sorted(),
                correctAnswer: ans,
                hint: "先认出表盘上的当前时间是 \(formatted)，再把时针往后拨 1 大格。",
                explanation: "表盘现在是 \(formatted)，过 1 小时后是 \(ans)。",
                visualAid: .clock(hour: hour, minute: minute)
            )
        } else {
            var opts = Set<String>([formatted])
            let h2 = hour == 12 ? 1 : hour + 1
            let h3 = hour == 1 ? 12 : hour - 1
            let pool = ["\(hour)时", "\(hour)时30分", "\(h2)时", "\(h2)时30分", "\(h3)时", "\(h3)时30分"]
            for p in pool where opts.count < 4 { opts.insert(p) }
            return MathQuestion(
                grade: .grade1, topic: .g1Clock, badge: "认识钟表",
                prompt: "仔细看时针（短针）和分针（长针），现在是几时？",
                inputMode: .multipleChoice,
                options: Array(opts).shuffled(),
                correctAnswer: formatted,
                hint: minute == 0 ? "分针指着 12，就是整点哦！看时针指着哪个数。" : "分针指着 6 就是半点（30分），时针刚过哪个数就是几时半。",
                explanation: "时针指向 \(hour)\(minute == 30 ? "和\(hour == 12 ? 1 : hour + 1)中间" : "")，分针指向 \(minute == 0 ? "12" : "6")，所以是 \(formatted)。",
                visualAid: .clock(hour: hour, minute: minute)
            )
        }
    }

    private static func makeG1Money(_ diff: Int) -> MathQuestion {
        if diff == 1 || Bool.random() {
            let yuan = Int.random(in: 1...6)
            let jiao = Int.random(in: 1...9)
            let ans = yuan * 10 + jiao
            return MathQuestion(
                grade: .grade1, topic: .g1Money, badge: "元角分换算",
                prompt: "人民币单位换算，填一填：",
                expression: "\(yuan)元\(jiao)角 = ( ? )角",
                inputMode: .numericKeypad,
                correctAnswer: "\(ans)",
                hint: "记住口诀：1 元 = 10 角，所以 \(yuan) 元 = \(yuan * 10) 角。",
                explanation: "\(yuan)元 = \(yuan * 10)角，加上 \(jiao)角，一共是 \(ans)角。"
            )
        } else {
            let itemName = ["彩色铅笔", "橡皮擦", "小笔记本", "尺子"].randomElement()!
            let price = Int.random(in: 3...9)
            let paid = [10, 20].randomElement()!
            let change = paid - price
            return MathQuestion(
                grade: .grade1, topic: .g1Money, badge: "小小收银员",
                prompt: "小狐狸买一把\(itemName)花了 \(price) 元，付给收银员 \(paid) 元，应找回多少元？",
                expression: "\(paid)元 - \(price)元 = ?元",
                inputMode: .multipleChoice,
                options: intChoices(correct: change, spread: 4, minVal: 1).map { "\($0)元" },
                correctAnswer: "\(change)元",
                hint: "付出的钱减去物品的价格，就是找回的钱。",
                explanation: "\(paid) - \(price) = \(change)（元），所以应找回 \(change) 元。"
            )
        }
    }

    // MARK: - 二年级

    private static func makeG2AddSub100(_ diff: Int) -> MathQuestion {
        let isAdd = Bool.random()
        if isAdd {
            let a = Int.random(in: 16...58)
            let b = Int.random(in: 15...39)
            let ans = a + b
            return MathQuestion(
                grade: .grade2, topic: .g2AddSub100, badge: "进位加法",
                prompt: "用竖式或口算算出得数",
                expression: "\(a) + \(b) = ?",
                inputMode: diff == 1 ? .multipleChoice : .numericKeypad,
                options: diff == 1 ? intChoices(correct: ans, spread: 12, minVal: 20) : [],
                correctAnswer: "\(ans)",
                hint: "先算个位 \(a % 10) + \(b % 10) = \(a % 10 + b % 10)，满十记得向十位进 1！",
                explanation: "\(a) + \(b) = \(ans)。"
            )
        } else {
            let b = Int.random(in: 14...48)
            let ans = Int.random(in: 13...49)
            let a = ans + b
            return MathQuestion(
                grade: .grade2, topic: .g2AddSub100, badge: "退位减法",
                prompt: "注意个位不够减要向十位借 1 当 10 哦",
                expression: "\(a) - \(b) = ?",
                inputMode: diff == 1 ? .multipleChoice : .numericKeypad,
                options: diff == 1 ? intChoices(correct: ans, spread: 12, minVal: 5) : [],
                correctAnswer: "\(ans)",
                hint: "把 \(b) 拆成 \((b / 10) * 10) 和 \(b % 10)：先减 \((b / 10) * 10) 得 \(a - (b / 10) * 10)，再减 \(b % 10)。",
                explanation: "\(a) - \(b) = \(ans)。"
            )
        }
    }

    private static func makeG2Multiply99(_ diff: Int) -> MathQuestion {
        let rows = Int.random(in: 2...(diff == 1 ? 6 : 9))
        let cols = Int.random(in: 2...(diff == 1 ? 6 : 9))
        let prod = rows * cols

        if diff == 3 && Bool.random() {
            return MathQuestion(
                grade: .grade2, topic: .g2Multiply99, badge: "口诀反填",
                prompt: "括号里应该填几？",
                expression: "\(rows) × ( ? ) = \(prod)",
                inputMode: .numericKeypad,
                correctAnswer: "\(cols)",
                hint: "想一想关于 \(rows) 的乘法口诀：几乘 \(rows) 等于 \(prod)？",
                explanation: "因为 \(rows) × \(cols) = \(prod)，所以括号里填 \(cols)。",
                visualAid: rows <= 6 && cols <= 7 ? .arrayGrid(rows: rows, cols: cols) : nil
            )
        } else {
            return MathQuestion(
                grade: .grade2, topic: .g2Multiply99, badge: "乘法点阵",
                prompt: "每行有 \(cols) 颗星星，共有 \(rows) 行，一共多少颗？",
                expression: "\(rows) × \(cols) = ?",
                inputMode: diff == 1 ? .multipleChoice : .numericKeypad,
                options: diff == 1 ? intChoices(correct: prod, spread: max(5, rows), minVal: 4) : [],
                correctAnswer: "\(prod)",
                hint: "\(rows) 个 \(cols) 相加就是 \(rows) × \(cols)。",
                explanation: "根据乘法口诀，\(rows) × \(cols) = \(prod)。",
                visualAid: rows <= 6 && cols <= 7 ? .arrayGrid(rows: rows, cols: cols) : nil
            )
        }
    }

    private static func makeG2Division(_ diff: Int) -> MathQuestion {
        if diff == 1 {
            let d = Int.random(in: 2...8)
            let q = Int.random(in: 2...9)
            let total = d * q
            return MathQuestion(
                grade: .grade2, topic: .g2Division, badge: "平均分",
                prompt: "把 \(total) 颗糖平均分给 \(d) 只小狐狸，每只分到几颗？",
                expression: "\(total) ÷ \(d) = ?",
                inputMode: .numericKeypad,
                correctAnswer: "\(q)",
                hint: "想乘法口诀：\(d) × ( ) = \(total)？",
                explanation: "\(total) ÷ \(d) = \(q)（颗）。"
            )
        } else {
            let d = Int.random(in: 3...8)
            let q = Int.random(in: 3...8)
            let r = Int.random(in: 1...(d - 1))
            let total = d * q + r
            if Bool.random() {
                return MathQuestion(
                    grade: .grade2, topic: .g2Division, badge: "有余数除法",
                    prompt: "\(total) ÷ \(d) = \(q) …… ( ? )，余数是几？",
                    expression: "\(total) ÷ \(d) 余 ?",
                    inputMode: .multipleChoice,
                    options: intChoices(correct: r, spread: 3, minVal: 1),
                    correctAnswer: "\(r)",
                    hint: "余数 = 被除数 - 除数 × 商 = \(total) - \(d) × \(q)，且余数一定比除数 \(d) 小！",
                    explanation: "\(d) × \(q) = \(d * q)，\(total) - \(d * q) = \(r)，所以余数是 \(r)。"
                )
            } else {
                let boats = q + 1
                return MathQuestion(
                    grade: .grade2, topic: .g2Division, badge: "进一法应用",
                    prompt: "有 \(total) 名同学去划船，每条船最多坐 \(d) 人，至少需要租几条船？",
                    inputMode: .multipleChoice,
                    options: intChoices(correct: boats, spread: 2, minVal: 2).map { "\($0)条" },
                    correctAnswer: "\(boats)条",
                    hint: "\(total) ÷ \(d) = \(q)（条）…… \(r)（人），剩下的 \(r) 人也需要再租 1 条船哦！",
                    explanation: "商是 \(q) 余 \(r)，剩下的 \(r) 人还要 1 条船，共 \(q) + 1 = \(boats) 条。"
                )
            }
        }
    }

    private static func makeG2MeasureTime(_ diff: Int) -> MathQuestion {
        let roll = Int.random(in: 0...2)
        if roll == 0 {
            let meters = Int.random(in: 2...8)
            let cm = diff == 1 ? 0 : Int.random(in: 10...80)
            let ans = meters * 100 + cm
            let expr = cm == 0 ? "\(meters)米 = ( ? )厘米" : "\(meters)米\(cm)厘米 = ( ? )厘米"
            return MathQuestion(
                grade: .grade2, topic: .g2MeasureTime, badge: "长度换算",
                prompt: "填出正确的厘米数",
                expression: expr,
                inputMode: .numericKeypad,
                correctAnswer: "\(ans)",
                hint: "1 米 = 100 厘米，先把米换算成厘米再相加。",
                explanation: "\(meters)米 = \(meters * 100)厘米，\(cm > 0 ? "加上 \(cm)厘米等于 " : "即 ")\(ans)厘米。"
            )
        } else if roll == 1 {
            let mins = Int.random(in: 1...3)
            let secs = [15, 20, 30, 45].randomElement()!
            let ans = mins * 60 + secs
            return MathQuestion(
                grade: .grade2, topic: .g2MeasureTime, badge: "时间换算",
                prompt: "1 分 = 60 秒，请换算成秒：",
                expression: "\(mins)分\(secs)秒 = ( ? )秒",
                inputMode: .multipleChoice,
                options: intChoices(correct: ans, spread: 25, minVal: 60).map { "\($0)秒" },
                correctAnswer: "\(ans)秒",
                hint: "\(mins) 分 = \(mins * 60) 秒，再加上 \(secs) 秒。",
                explanation: "\(mins * 60) + \(secs) = \(ans) 秒。"
            )
        } else {
            let items: [(String, String, [String], String)] = [
                ("一支铅笔的长度大约是 18（  ）", "厘米", ["米", "厘米", "分米", "千米"], "铅笔长度通常用「厘米」作单位，大约 18 厘米。"),
                ("教室门的高度大约是 2（  ）", "米", ["米", "厘米", "毫米", "千米"], "教室门高约 2 米。"),
                ("小学生跑完 50 米大约需要 10（  ）", "秒", ["时", "分", "秒", "天"], "短跑 50 米用「秒」计量，大约 10 秒。"),
                ("一节数学课的时间是 40（  ）", "分", ["时", "分", "秒", "天"], "小学一节课通常是 40 分钟。")
            ]
            let pick = items.randomElement()!
            return MathQuestion(
                grade: .grade2, topic: .g2MeasureTime, badge: "生活单位",
                prompt: pick.0,
                inputMode: .multipleChoice,
                options: pick.2,
                correctAnswer: pick.1,
                hint: "联系身边的真实大小或时长想一想！",
                explanation: pick.3
            )
        }
    }

    // MARK: - 三年级

    private static func makeG3MultiMulDiv(_ diff: Int) -> MathQuestion {
        if diff == 1 {
            let a = Int.random(in: 23...89)
            let b = Int.random(in: 3...7)
            return MathQuestion(
                grade: .grade3, topic: .g3MultiMulDiv, badge: "多位数乘法",
                prompt: "计算出准确结果",
                expression: "\(a) × \(b) = ?",
                inputMode: .numericKeypad,
                correctAnswer: "\(a * b)",
                hint: "拆分法：\((a / 10) * 10) × \(b) = \((a / 10) * 10 * b)，\(a % 10) × \(b) = \((a % 10) * b)。",
                explanation: "\((a / 10) * 10 * b) + \((a % 10) * b) = \(a * b)。"
            )
        } else if diff == 2 {
            let a = Int.random(in: 12...28)
            let b = Int.random(in: 11...19)
            return MathQuestion(
                grade: .grade3, topic: .g3MultiMulDiv, badge: "两位数相乘",
                prompt: "两位数乘两位数，试试拆成整十和个位！",
                expression: "\(a) × \(b) = ?",
                inputMode: .numericKeypad,
                correctAnswer: "\(a * b)",
                hint: "先算 \(a) × 10 = \(a * 10)，再算 \(a) × \(b - 10) = \(a * (b - 10))，两数相加。",
                explanation: "\(a * 10) + \(a * (b - 10)) = \(a * b)。"
            )
        } else {
            let d = Int.random(in: 4...9)
            let q = Int.random(in: 14...36)
            return MathQuestion(
                grade: .grade3, topic: .g3MultiMulDiv, badge: "三位数除法",
                prompt: "算出商是多少",
                expression: "\(d * q) ÷ \(d) = ?",
                inputMode: .numericKeypad,
                correctAnswer: "\(q)",
                hint: "从最高位除起，不够除就看前两位。",
                explanation: "因为 \(d) × \(q) = \(d * q)，所以商是 \(q)。"
            )
        }
    }

    private static func makeG3FractionIntro(_ diff: Int) -> MathQuestion {
        let den = [4, 5, 6, 8].randomElement()!
        if diff == 1 {
            let num = Int.random(in: 1...(den - 1))
            let ans = "\(num)/\(den)"
            var opts = Set<String>([ans])
            for candidate in ["\(max(1, num - 1))/\(den)", "\(min(den, num + 1))/\(den)", "\(den - num)/\(den)", "\(num)/\(den + 1)", "1/\(den)", "\(num)/\(den + 2)", "\(max(1, den - 1))/\(den)"] {
                if opts.count < 4 { opts.insert(candidate) }
            }
            return MathQuestion(
                grade: .grade3, topic: .g3FractionIntro, badge: "认识分数",
                prompt: "涂色部分占整个圆形披萨的几分之几？",
                inputMode: .multipleChoice,
                options: Array(opts).shuffled(),
                correctAnswer: ans,
                hint: "数一数圆形被平均分成了几份（分母），涂色的有几份（分子）。",
                explanation: "平均分成 \(den) 份，涂色占 \(num) 份，写作 \(ans)。",
                visualAid: .fractionPie(numerator: num, denominator: den, secondNumerator: nil, secondDenominator: nil)
            )
        } else {
            let a = Int.random(in: 1...(den - 2))
            let b = Int.random(in: 1...(den - a))
            let sum = a + b
            let ans = sum == den ? "1" : "\(sum)/\(den)"
            var opts = Set<String>([ans])
            for cand in ["\(max(1, sum - 1))/\(den)", "\(min(den, sum + 1))/\(den)", "\(a)/\(den)", "\(sum)/\(den * 2)", "1/\(den)", "\(b)/\(den)", "\(sum)/\(den + 1)"] {
                if opts.count < 4 { opts.insert(cand) }
            }
            return MathQuestion(
                grade: .grade3, topic: .g3FractionIntro, badge: "同分母加法",
                prompt: "看披萨涂色块，计算同分母分数相加：",
                expression: "\(a)/\(den) + \(b)/\(den) = ?",
                inputMode: .multipleChoice,
                options: Array(opts).shuffled(),
                correctAnswer: ans,
                hint: "分母不变，只要把分子 \(a) 和 \(b) 相加哦！",
                explanation: "同分母分数相加，分母 \(den) 不变，分子 \(a) + \(b) = \(sum)，结果是 \(ans)。",
                visualAid: .fractionPie(numerator: a, denominator: den, secondNumerator: b, secondDenominator: den)
            )
        }
    }

    private static func makeG3PerimeterArea(_ diff: Int) -> MathQuestion {
        let w = Int.random(in: 5...14)
        let h = Int.random(in: 3...9)
        let askArea = diff >= 2 && Bool.random()
        if askArea {
            let area = w * h
            return MathQuestion(
                grade: .grade3, topic: .g3PerimeterArea, badge: "面积计算",
                prompt: "求下面长方形的面积（单位：平方厘米）",
                expression: "长 \(w)cm，宽 \(h)cm，面积 = ?",
                inputMode: .numericKeypad,
                correctAnswer: "\(area)",
                hint: "长方形面积 = 长 × 宽。",
                explanation: "面积 = \(w) × \(h) = \(area)（平方厘米）。",
                visualAid: .rectangle(width: w, height: h, unit: "cm", showArea: true)
            )
        } else {
            let peri = 2 * (w + h)
            return MathQuestion(
                grade: .grade3, topic: .g3PerimeterArea, badge: "周长标尺",
                prompt: "求下面长方形的周长（单位：厘米）",
                expression: "长 \(w)cm，宽 \(h)cm，周长 = ?",
                inputMode: .numericKeypad,
                correctAnswer: "\(peri)",
                hint: "长方形周长 = (长 + 宽) × 2。",
                explanation: "周长 = (\(w) + \(h)) × 2 = \(w + h) × 2 = \(peri)（厘米）。",
                visualAid: .rectangle(width: w, height: h, unit: "cm", showArea: false)
            )
        }
    }

    private static func makeG3WordProblems(_ diff: Int) -> MathQuestion {
        let roll = Int.random(in: 0...2)
        if roll == 0 {
            // 归一问题
            let unitPrice = Int.random(in: 4...12)
            let n1 = Int.random(in: 3...5)
            let n2 = Int.random(in: 6...9)
            let cost1 = unitPrice * n1
            let ans = unitPrice * n2
            return MathQuestion(
                grade: .grade3, topic: .g3WordProblems, badge: "归一思维",
                prompt: "买 \(n1) 本故事书花了 \(cost1) 元，照这样计算，买 \(n2) 本同样的故事书需要多少元？",
                inputMode: .numericKeypad,
                correctAnswer: "\(ans)",
                hint: "先求 1 本书多少钱：\(cost1) ÷ \(n1) = \(unitPrice) 元，再乘以 \(n2)。",
                explanation: "单价 = \(cost1) ÷ \(n1) = \(unitPrice)（元），\(n2) 本需要 \(unitPrice) × \(n2) = \(ans)（元）。"
            )
        } else if roll == 1 {
            // 年龄差不变
            let kidAge = Int.random(in: 7...11)
            let momAge = kidAge + Int.random(in: 24...30)
            let yearsLater = Int.random(in: 5...12)
            let ans = momAge - kidAge
            return MathQuestion(
                grade: .grade3, topic: .g3WordProblems, badge: "年龄差不变",
                prompt: "小明今年 \(kidAge) 岁，妈妈今年 \(momAge) 岁。再过 \(yearsLater) 年，妈妈比小明大多少岁？",
                inputMode: .multipleChoice,
                options: intChoices(correct: ans, spread: 6, minVal: 18).map { "\($0)岁" },
                correctAnswer: "\(ans)岁",
                hint: "两个人每年都会同时长大 1 岁，年龄差永远不会变哦！",
                explanation: "年龄差不变：\(momAge) - \(kidAge) = \(ans)（岁）。"
            )
        } else {
            // 植树问题（两端都栽）
            let spacing = [4, 5, 6, 8].randomElement()!
            let gaps = Int.random(in: 5...(diff == 1 ? 8 : 12))
            let totalLen = spacing * gaps
            let trees = gaps + 1
            return MathQuestion(
                grade: .grade3, topic: .g3WordProblems, badge: "植树问题",
                prompt: "一条长 \(totalLen) 米的小路一边种树，每隔 \(spacing) 米种一棵，两端都要种，一共种多少棵？",
                inputMode: .multipleChoice,
                options: intChoices(correct: trees, spread: 2, minVal: 3).map { "\($0)棵" },
                correctAnswer: "\(trees)棵",
                hint: "两端都种树时：棵数 = 间隔数 + 1！先算间隔数 \(totalLen) ÷ \(spacing)。",
                explanation: "间隔数 = \(totalLen) ÷ \(spacing) = \(gaps)，两端都栽需 \(gaps) + 1 = \(trees) 棵。"
            )
        }
    }

    // MARK: - 四年级

    private static func makeG4MixedOps(_ diff: Int) -> MathQuestion {
        if diff == 1 {
            let a = Int.random(in: 12...35)
            let b = Int.random(in: 4...9)
            let c = Int.random(in: 15...50)
            let ans = a * b + c
            return MathQuestion(
                grade: .grade4, topic: .g4MixedOps, badge: "四则混合",
                prompt: "牢记运算顺序，算出结果",
                expression: "\(c) + \(a) × \(b) = ?",
                inputMode: .numericKeypad,
                correctAnswer: "\(ans)",
                hint: "没有括号时，先算乘法 \(a) × \(b) = \(a * b)，再加 \(c)。",
                explanation: "\(c) + \(a * b) = \(ans)。"
            )
        } else if diff == 2 {
            let k = Int.random(in: 14...68)
            let p1 = Int.random(in: 24...66)
            let p2 = 100 - p1
            let ans = k * 100
            return MathQuestion(
                grade: .grade4, topic: .g4MixedOps, badge: "乘法分配律",
                prompt: "用乘法分配律巧算，一秒出答案！",
                expression: "\(k) × \(p1) + \(k) × \(p2) = ?",
                inputMode: .numericKeypad,
                correctAnswer: "\(ans)",
                hint: "提取公因数 \(k)：原式 = \(k) × (\(p1) + \(p2))。",
                explanation: "\(k) × (\(p1) + \(p2)) = \(k) × 100 = \(ans)。"
            )
        } else {
            let a = Int.random(in: 12...25)
            let b = Int.random(in: 6...14)
            let c = Int.random(in: 3...7)
            let ans = (a + b) * c
            return MathQuestion(
                grade: .grade4, topic: .g4MixedOps, badge: "含括号脱式",
                prompt: "先算小括号里面的哦！",
                expression: "(\(a) + \(b)) × \(c) = ?",
                inputMode: .numericKeypad,
                correctAnswer: "\(ans)",
                hint: "先算 \(a) + \(b) = \(a + b)，再乘以 \(c)。",
                explanation: "(\(a) + \(b)) × \(c) = \(a + b) × \(c) = \(ans)。"
            )
        }
    }

    private static func makeG4Decimals(_ diff: Int) -> MathQuestion {
        if diff == 3 && Bool.random() {
            let raw = Int.random(in: 125...895)
            let orig = formatHundredths(raw)
            let shiftRight = Bool.random()
            let factor = [10, 100].randomElement()!
            if shiftRight {
                let ans = factor == 10 ? formatTenths(raw) : "\(raw)"
                return MathQuestion(
                    grade: .grade4, topic: .g4Decimals, badge: "小数点移动",
                    prompt: "把 \(orig) 扩大到它的 \(factor) 倍是多少？",
                    expression: "\(orig) × \(factor) = ?",
                    inputMode: .numericKeypad,
                    correctAnswer: ans,
                    allowDecimal: true,
                    hint: "扩大 \(factor) 倍，小数点向右边移动 \(factor == 10 ? 1 : 2) 位！",
                    explanation: "小数点右移 \(factor == 10 ? 1 : 2) 位，\(orig) × \(factor) = \(ans)。"
                )
            } else {
                let n = Int.random(in: 12...96)
                let ans = formatTenths(n)
                return MathQuestion(
                    grade: .grade4, topic: .g4Decimals, badge: "小数点移动",
                    prompt: "把 \(n) 缩小到它的十分之一是多少？",
                    expression: "\(n) ÷ 10 = ?",
                    inputMode: .numericKeypad,
                    correctAnswer: ans,
                    allowDecimal: true,
                    hint: "除以 10，小数点向左边移动 1 位！",
                    explanation: "\(n) ÷ 10 = \(ans)。"
                )
            }
        } else {
            let a = Int.random(in: 25...145)
            let b = Int.random(in: 12...88)
            if Bool.random() {
                let ans = formatTenths(a + b)
                return MathQuestion(
                    grade: .grade4, topic: .g4Decimals, badge: "小数加法",
                    prompt: "小数点对齐，算出得数",
                    expression: "\(formatTenths(a)) + \(formatTenths(b)) = ?",
                    inputMode: .numericKeypad,
                    correctAnswer: ans,
                    allowDecimal: true,
                    hint: "把小数点上下对齐，按整数加法计算，最后点上小数点。",
                    explanation: "\(formatTenths(a)) + \(formatTenths(b)) = \(ans)。"
                )
            } else {
                let big = max(a, b) + 15
                let small = min(a, b)
                let ans = formatTenths(big - small)
                return MathQuestion(
                    grade: .grade4, topic: .g4Decimals, badge: "小数减法",
                    prompt: "小数点对齐，算出差",
                    expression: "\(formatTenths(big)) - \(formatTenths(small)) = ?",
                    inputMode: .numericKeypad,
                    correctAnswer: ans,
                    allowDecimal: true,
                    hint: "十分位不够减时，向个位借 1 当 10。",
                    explanation: "\(formatTenths(big)) - \(formatTenths(small)) = \(ans)。"
                )
            }
        }
    }

    private static func makeG4TrianglesAngles(_ diff: Int) -> MathQuestion {
        let a = Int.random(in: 35...75)
        let b = Int.random(in: 35...75)
        let c = 180 - a - b
        if diff == 1 {
            return MathQuestion(
                grade: .grade4, topic: .g4TrianglesAngles, badge: "三角形内角和",
                prompt: "已知三角形的两个内角，求未知角 ∠C 的度数",
                expression: "∠A = \(a)°，∠B = \(b)°，∠C = ?°",
                inputMode: .numericKeypad,
                correctAnswer: "\(c)",
                hint: "任意三角形的三个内角之和都等于 180°！",
                explanation: "∠C = 180° - \(a)° - \(b)° = \(c)°。",
                visualAid: .triangleAngles(angleA: a, angleB: b, unknownLabel: "?")
            )
        } else {
            let base = [40, 50, 55, 65, 70].randomElement()!
            let top = 180 - 2 * base
            return MathQuestion(
                grade: .grade4, topic: .g4TrianglesAngles, badge: "等腰三角形",
                prompt: "一个等腰三角形的底角是 \(base)°，它的顶角是多少度？",
                expression: "顶角 = ?°",
                inputMode: .numericKeypad,
                correctAnswer: "\(top)",
                hint: "等腰三角形两个底角相等，都是 \(base)°，再用 180° 减去两个底角。",
                explanation: "180° - \(base)° × 2 = \(top)°。",
                visualAid: .triangleAngles(angleA: base, angleB: base, unknownLabel: "顶角?")
            )
        }
    }

    private static func makeG4ClassicThinking(_ diff: Int) -> MathQuestion {
        if Bool.random() {
            // 鸡兔同笼（假设法保证正整数解）
            let chickens = Int.random(in: 3...9)
            let rabbits = Int.random(in: 2...8)
            let heads = chickens + rabbits
            let legs = chickens * 2 + rabbits * 4
            let askRabbit = Bool.random()
            let ans = askRabbit ? rabbits : chickens
            return MathQuestion(
                grade: .grade4, topic: .g4ClassicThinking, badge: "鸡兔同笼",
                prompt: "笼子里有鸡和兔共 \(heads) 只，数一数一共有 \(legs) 条腿。笼子里有几只\(askRabbit ? "兔" : "鸡")？",
                inputMode: .numericKeypad,
                correctAnswer: "\(ans)",
                hint: "假设全是鸡，共有 \(heads * 2) 条腿，少了 \(legs - heads * 2) 条腿；每把 1 只鸡换成兔多 2 条腿，所以兔有 \((legs - heads * 2) / 2) 只！",
                explanation: "兔 = (\(legs) - \(heads) × 2) ÷ 2 = \(rabbits) 只，鸡 = \(heads) - \(rabbits) = \(chickens) 只。"
            )
        } else {
            // 行程问题
            let speed = [45, 50, 60, 75, 80].randomElement()!
            let hours = Int.random(in: 2...6)
            let dist = speed * hours
            if diff >= 2 && Bool.random() {
                return MathQuestion(
                    grade: .grade4, topic: .g4ClassicThinking, badge: "行程问题",
                    prompt: "高铁每小时行驶 \(speed * 3) 千米，行驶 \(hours) 小时一共走多少千米？",
                    inputMode: .numericKeypad,
                    correctAnswer: "\(speed * 3 * hours)",
                    hint: "路程 = 速度 × 时间。",
                    explanation: "路程 = \(speed * 3) × \(hours) = \(speed * 3 * hours)（千米）。"
                )
            }
            return MathQuestion(
                grade: .grade4, topic: .g4ClassicThinking, badge: "速度时间路程",
                prompt: "一辆校车以每小时 \(speed) 千米的速度开了 \(hours) 小时到达科技馆，全程多少千米？",
                inputMode: .numericKeypad,
                correctAnswer: "\(dist)",
                hint: "记住黄金公式：路程 = 速度 × 时间。",
                explanation: "\(speed) × \(hours) = \(dist)（千米）。"
            )
        }
    }

    // MARK: - 五年级

    private static func makeG5DecimalMulDiv(_ diff: Int) -> MathQuestion {
        if Bool.random() {
            let a10 = Int.random(in: 12...48)
            let b10 = diff == 1 ? [20, 30, 40, 50].randomElement()! : [5, 12, 15, 25].randomElement()!
            let prod100 = a10 * b10
            let ans = formatHundredths(prod100)
            return MathQuestion(
                grade: .grade5, topic: .g5DecimalMulDiv, badge: "小数乘法",
                prompt: "先按整数乘，再数清小数位数",
                expression: "\(formatTenths(a10)) × \(formatTenths(b10)) = ?",
                inputMode: .numericKeypad,
                correctAnswer: ans,
                allowDecimal: true,
                hint: "两个因数共有 2 位小数，先算整数乘积再从右往左点小数点并去掉末尾的 0。",
                explanation: "\(formatTenths(a10)) × \(formatTenths(b10)) = \(ans)。"
            )
        } else {
            let divisor10 = [4, 5, 6, 8, 12, 15].randomElement()! // 0.4 ~ 1.5
            let quotient = Int.random(in: 3...12)
            let dividend10 = divisor10 * quotient
            return MathQuestion(
                grade: .grade5, topic: .g5DecimalMulDiv, badge: "小数除法",
                prompt: "运用商不变性质，把除数变成整数再除",
                expression: "\(formatTenths(dividend10)) ÷ \(formatTenths(divisor10)) = ?",
                inputMode: .numericKeypad,
                correctAnswer: "\(quotient)",
                hint: "被除数和除数同时扩大 10 倍，变成 \(dividend10) ÷ \(divisor10)。",
                explanation: "\(dividend10) ÷ \(divisor10) = \(quotient)。"
            )
        }
    }

    private static func makeG5FactorsPrimes(_ diff: Int) -> MathQuestion {
        let roll = Int.random(in: 0...2)
        if roll == 0 {
            let pairs = [(12, 18), (16, 24), (15, 25), (18, 27), (20, 30), (14, 21), (24, 36)]
            let (a, b) = pairs.randomElement()!
            let g = gcd(a, b)
            return MathQuestion(
                grade: .grade5, topic: .g5FactorsPrimes, badge: "最大公因数",
                prompt: "求 \(a) 和 \(b) 的最大公因数",
                expression: "gcd(\(a), \(b)) = ?",
                inputMode: .numericKeypad,
                correctAnswer: "\(g)",
                hint: "可以用短除法找出它们共同的质因数，再相乘！",
                explanation: "\(a) 和 \(b) 的最大公因数是 \(g)。"
            )
        } else if roll == 1 {
            let pairs = [(4, 6), (6, 8), (6, 9), (8, 12), (5, 8), (9, 12), (4, 10)]
            let (a, b) = pairs.randomElement()!
            let l = a * b / gcd(a, b)
            return MathQuestion(
                grade: .grade5, topic: .g5FactorsPrimes, badge: "最小公倍数",
                prompt: "求 \(a) 和 \(b) 的最小公倍数",
                expression: "lcm(\(a), \(b)) = ?",
                inputMode: .numericKeypad,
                correctAnswer: "\(l)",
                hint: "从大数 \(max(a, b)) 的倍数开始找，第一个能被 \(min(a, b)) 整除的就是！",
                explanation: "\(a) 和 \(b) 的最小公倍数是 \(l)。"
            )
        } else {
            let prime = [13, 17, 19, 23, 29, 31, 37].randomElement()!
            let composites = [15, 21, 27, 33, 39, 49, 51, 57].shuffled().prefix(3)
            let opts = ([prime] + composites).map { "\($0)" }.shuffled()
            return MathQuestion(
                grade: .grade5, topic: .g5FactorsPrimes, badge: "质数慧眼",
                prompt: "下面四个数中，哪一个是质数（只有 1 和它本身两个因数）？",
                inputMode: .multipleChoice,
                options: opts,
                correctAnswer: "\(prime)",
                hint: "检查一下每个数能不能被 2、3、5、7 整除哦！",
                explanation: "\(prime) 除了 1 和它本身没有其他因数，所以是质数。"
            )
        }
    }

    private static func makeG5FractionOps(_ diff: Int) -> MathQuestion {
        let items: [(Int, Int, Int, Int, Bool)] = [
            (1, 2, 1, 3, true),
            (1, 2, 1, 4, true),
            (1, 3, 1, 6, true),
            (2, 3, 1, 6, true),
            (3, 4, 1, 8, true),
            (1, 2, 1, 3, false),
            (3, 4, 1, 2, false),
            (5, 6, 1, 3, false),
            (2, 3, 1, 4, false)
        ]
        let (n1, d1, n2, d2, isAdd) = items.randomElement()!
        let commonD = d1 * d2 / gcd(d1, d2)
        let m1 = n1 * (commonD / d1)
        let m2 = n2 * (commonD / d2)
        let rawN = isAdd ? (m1 + m2) : (m1 - m2)
        let g = gcd(rawN, commonD)
        let simpN = rawN / g
        let simpD = commonD / g
        let ans = simpD == 1 ? "\(simpN)" : "\(simpN)/\(simpD)"
        let op = isAdd ? "+" : "-"

        var opts = Set<String>([ans])
        let decoys = [
            "\(max(1, simpN + 1))/\(simpD)",
            "\(max(1, simpN - 1))/\(simpD)",
            "\(n1 + n2)/\(d1 + d2)",
            "\(simpN)/\(simpD + 2)",
            "\(rawN)/\(commonD * 2)"
        ]
        for dec in decoys where opts.count < 4 { opts.insert(dec) }

        return MathQuestion(
            grade: .grade5, topic: .g5FractionOps, badge: "异分母通分",
            prompt: "先通分再计算，结果化成最简分数",
            expression: "\(n1)/\(d1) \(op) \(n2)/\(d2) = ?",
            inputMode: .multipleChoice,
            options: Array(opts).shuffled(),
            correctAnswer: ans,
            hint: "公分母是 \(commonD)：\(n1)/\(d1) = \(m1)/\(commonD)，\(n2)/\(d2) = \(m2)/\(commonD)。",
            explanation: "通分后计算：\(m1)/\(commonD) \(op) \(m2)/\(commonD) = \(rawN)/\(commonD)\(g > 1 ? " = \(ans)" : "")。",
            visualAid: .fractionPie(numerator: m1, denominator: commonD, secondNumerator: isAdd ? m2 : nil, secondDenominator: isAdd ? commonD : nil)
        )
    }

    private static func makeG5EquationPoly(_ diff: Int) -> MathQuestion {
        if diff <= 2 || Bool.random() {
            let x = Int.random(in: 3...14)
            let k = Int.random(in: 2...6)
            let b = Int.random(in: 4...18)
            let rhs = k * x + b
            return MathQuestion(
                grade: .grade5, topic: .g5EquationPoly, badge: "天平解方程",
                prompt: "保持天平两边平衡，求出未知数 x 的值",
                expression: "\(k)x + \(b) = \(rhs)",
                inputMode: .numericKeypad,
                correctAnswer: "\(x)",
                hint: "天平两边同时减去 \(b)，得到 \(k)x = \(k * x)，再两边同时除以 \(k)。",
                explanation: "\(k)x = \(rhs) - \(b) = \(k * x)，所以 x = \(k * x) ÷ \(k) = \(x)。",
                visualAid: .balanceScale(leftText: "\(k)x + \(b)", rightText: "\(rhs)")
            )
        } else {
            let top = Int.random(in: 4...10)
            let bottom = top + Int.random(in: 2...8)
            let height = [4, 6, 8, 10].randomElement()!
            let area = (top + bottom) * height / 2
            return MathQuestion(
                grade: .grade5, topic: .g5EquationPoly, badge: "梯形面积",
                prompt: "一个梯形上底 \(top)cm，下底 \(bottom)cm，高 \(height)cm，它的面积是多少平方厘米？",
                expression: "S = (\(top) + \(bottom)) × \(height) ÷ 2",
                inputMode: .numericKeypad,
                correctAnswer: "\(area)",
                hint: "梯形面积公式：(上底 + 下底) × 高 ÷ 2。",
                explanation: "(\(top) + \(bottom)) × \(height) ÷ 2 = \((top + bottom) * height) ÷ 2 = \(area)（平方厘米）。"
            )
        }
    }

    // MARK: - 六年级

    private static func makeG6FractionRatio(_ diff: Int) -> MathQuestion {
        if Bool.random() {
            let a = Int.random(in: 2...7)
            let b = Int.random(in: 2...7)
            let g = gcd(a, b)
            let sa = a / g
            let sb = b / g
            let mult = Int.random(in: 3...7)
            let ra = sa * mult
            let rb = sb * mult
            let ans = "\(sa):\(sb)"
            var opts = Set<String>([ans])
            for c in ["\(sb):\(sa)", "\(sa + 1):\(sb)", "\(sa):\(sb + 1)", "\(sa * 2):\(sb)"] {
                if opts.count < 4 { opts.insert(c) }
            }
            return MathQuestion(
                grade: .grade6, topic: .g6FractionRatio, badge: "化简最简比",
                prompt: "把下面的比化成最简整数比",
                expression: "\(ra) : \(rb) = ?",
                inputMode: .multipleChoice,
                options: Array(opts).shuffled(),
                correctAnswer: ans,
                hint: "前项和后项同时除以它们的最大公因数 \(mult)。",
                explanation: "\(ra) ÷ \(mult) = \(sa)，\(rb) ÷ \(mult) = \(sb)，所以最简整数比是 \(ans)。"
            )
        } else {
            let r1 = Int.random(in: 2...5)
            let r2 = Int.random(in: 3...7)
            let unit = Int.random(in: 4...12)
            let total = (r1 + r2) * unit
            let ans = r1 * unit
            return MathQuestion(
                grade: .grade6, topic: .g6FractionRatio, badge: "按比分配",
                prompt: "把 \(total) 本科普书按 \(r1) : \(r2) 分给六(1)班和六(2)班，六(1)班分到多少本？",
                inputMode: .numericKeypad,
                correctAnswer: "\(ans)",
                hint: "总份数是 \(r1) + \(r2) = \(r1 + r2) 份，先求出 1 份是 \(total) ÷ \(r1 + r2) = \(unit) 本。",
                explanation: "每份 \(unit) 本，六(1)班占 \(r1) 份，共 \(r1) × \(unit) = \(ans) 本。"
            )
        }
    }

    private static func makeG6PercentDiscount(_ diff: Int) -> MathQuestion {
        if Bool.random() {
            let orig = [100, 200, 300, 400].randomElement()!
            let discount = [70, 75, 80, 85, 90].randomElement()!
            let discountLabel = discount % 10 == 0 ? "\(discount / 10)折" : "\(discount / 10)\(discount % 10)折"
            let nowPrice = orig * discount / 100
            let askSave = diff >= 2 && Bool.random()
            let ans = askSave ? (orig - nowPrice) : nowPrice
            return MathQuestion(
                grade: .grade6, topic: .g6PercentDiscount, badge: "生活折扣",
                prompt: "一套数学绘本原价 \(orig) 元，六一儿童节打「\(discountLabel)」出售，\(askSave ? "现在买可以便宜多少元？" : "现价是多少元？")",
                inputMode: .numericKeypad,
                correctAnswer: "\(ans)",
                hint: "\(discountLabel)就是按原价的 \(discount)% 出售，现价 = \(orig) × \(discount)% = \(nowPrice) 元。",
                explanation: "现价 = \(orig) × \(discount)% = \(nowPrice) 元\(askSave ? "，便宜了 \(orig) - \(nowPrice) = \(ans) 元" : "")。"
            )
        } else {
            let base = [40, 80, 100, 120, 200].randomElement()!
            let pct = [10, 20, 25, 50].randomElement()!
            let inc = base * pct / 100
            let ans = base + inc
            return MathQuestion(
                grade: .grade6, topic: .g6PercentDiscount, badge: "增长百分比",
                prompt: "图书角原来有 \(base) 本书，这学期增加了 \(pct)%，现在一共有多少本书？",
                inputMode: .numericKeypad,
                correctAnswer: "\(ans)",
                hint: "单位「1」是原来的 \(base) 本，现在是 \(base) × (1 + \(pct)%)。",
                explanation: "增加了 \(base) × \(pct)% = \(inc) 本，现在共有 \(base) + \(inc) = \(ans) 本。"
            )
        }
    }

    private static func makeG6CircleGeo(_ diff: Int) -> MathQuestion {
        let r = [2, 3, 4, 5, 6, 10].randomElement()!
        let askArea = diff >= 2 && Bool.random()
        if askArea {
            let ans100 = 314 * r * r
            let ans = formatHundredths(ans100)
            return MathQuestion(
                grade: .grade6, topic: .g6CircleGeo, badge: "圆的面积",
                prompt: "看图计算圆的面积（π 取 3.14，单位：cm²）",
                expression: "r = \(r)cm，S = πr² = ?",
                inputMode: .numericKeypad,
                correctAnswer: ans,
                allowDecimal: true,
                hint: "圆的面积公式：S = 3.14 × r × r，先算 \(r) × \(r) = \(r * r)。",
                explanation: "S = 3.14 × \(r)² = 3.14 × \(r * r) = \(ans)（cm²）。",
                visualAid: .circle(value: r, isDiameter: false, unit: "cm")
            )
        } else {
            let useDiameter = diff == 3 && Bool.random()
            let shownVal = useDiameter ? (2 * r) : r
            let ans100 = 314 * 2 * r
            let ans = formatHundredths(ans100)
            return MathQuestion(
                grade: .grade6, topic: .g6CircleGeo, badge: "圆的周长",
                prompt: "看图计算圆的周长（π 取 3.14，单位：cm）",
                expression: "\(useDiameter ? "d" : "r") = \(shownVal)cm，C = ?",
                inputMode: .numericKeypad,
                correctAnswer: ans,
                allowDecimal: true,
                hint: useDiameter ? "已知直径 d，圆周长 C = πd = 3.14 × \(shownVal)。" : "已知半径 r，圆周长 C = 2πr = 2 × 3.14 × \(r)。",
                explanation: "C = 3.14 × \(2 * r) = \(ans)（cm）。",
                visualAid: .circle(value: shownVal, isDiameter: useDiameter, unit: "cm")
            )
        }
    }

    private static func makeG6SolidMaster(_ diff: Int) -> MathQuestion {
        if Bool.random() {
            // 圆柱 / 圆锥体积
            let baseArea = [12, 15, 18, 24, 30, 36].randomElement()!
            let height = [3, 4, 5, 6].randomElement()!
            let isCone = diff >= 2 && Bool.random()
            let vol = isCone ? (baseArea * height / 3) : (baseArea * height)
            return MathQuestion(
                grade: .grade6, topic: .g6SolidMaster, badge: isCone ? "圆锥体积" : "圆柱体积",
                prompt: "一个\(isCone ? "圆锥" : "圆柱")的底面积是 \(baseArea) cm²，高是 \(height) cm，它的体积是多少 cm³？",
                expression: isCone ? "V = 1/3 × S × h" : "V = S × h",
                inputMode: .numericKeypad,
                correctAnswer: "\(vol)",
                hint: isCone ? "等底等高的圆锥体积是圆柱的 1/3：V = 底面积 × 高 ÷ 3。" : "圆柱体积 = 底面积 × 高。",
                explanation: isCone ? "V = \(baseArea) × \(height) ÷ 3 = \(vol)（cm³）。" : "V = \(baseArea) × \(height) = \(vol)（cm³）。"
            )
        } else {
            // 工程合作问题
            let pairs: [(Int, Int, Int)] = [(6, 3, 2), (12, 4, 3), (10, 15, 6), (6, 12, 4), (15, 30, 10), (20, 30, 12)]
            let (aDays, bDays, ans) = pairs.randomElement()!
            return MathQuestion(
                grade: .grade6, topic: .g6SolidMaster, badge: "工程合作思维",
                prompt: "修一条小路，甲队单独做需要 \(aDays) 天，乙队单独做需要 \(bDays) 天。两队合作需要几天修完？",
                inputMode: .multipleChoice,
                options: intChoices(correct: ans, spread: 3, minVal: 1).map { "\($0)天" },
                correctAnswer: "\(ans)天",
                hint: "把工程总量看作单位「1」，合作效率 = 1/\(aDays) + 1/\(bDays)，合作天数 = 1 ÷ 合作效率。",
                explanation: "效率之和 = 1/\(aDays) + 1/\(bDays) = 1/\(ans)，所以合作需要 \(ans) 天。"
            )
        }
    }

    // MARK: - Helpers

    private static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = abs(a)
        var y = abs(b)
        while y != 0 {
            let t = x % y
            x = y
            y = t
        }
        return max(1, x)
    }

    private static func formatTenths(_ tenths: Int) -> String {
        let whole = tenths / 10
        let frac = abs(tenths % 10)
        return frac == 0 ? "\(whole)" : "\(whole).\(frac)"
    }

    private static func formatHundredths(_ hundredths: Int) -> String {
        let whole = hundredths / 100
        let frac = abs(hundredths % 100)
        if frac == 0 { return "\(whole)" }
        if frac % 10 == 0 { return "\(whole).\(frac / 10)" }
        return String(format: "%d.%02d", whole, frac)
    }

    private static func intChoices(correct: Int, spread: Int, minVal: Int) -> [String] {
        var values = Set<Int>([correct])
        let step = max(1, spread / 2)
        var guardLoop = 0
        while values.count < 4 && guardLoop < 40 {
            guardLoop += 1
            let offset = Int.random(in: -max(spread, 3)...max(spread, 3))
            let candidate = correct + (offset == 0 ? step : offset)
            if candidate >= minVal && candidate != correct {
                values.insert(candidate)
            }
        }
        var fallback = correct + 1
        while values.count < 4 {
            values.insert(fallback)
            fallback += 1
        }
        return Array(values).shuffled().map { "\($0)" }
    }
}
