# 数趣岛 · 小学数学大冒险 (MathIsland)

一款使用纯原生 **SwiftUI** 开发的面向小学 1–6 年级（对接中国新课标 / 人教版）的游戏化数学学习 iOS App（零第三方依赖，支持 iPhone 与 iPad，iOS 16.0+，已配齐 **Xcode Cloud / TestFlight** 归档配置与 Apple 隐私清单）。

- **显示名称**: `数趣岛`
- **Bundle Identifier**: `com.cindy.MathIsland`
- **目标设备**: iPhone & iPad (`iOS 16.0+`)
- **主入口**: `MathIsland.xcodeproj`（Scheme: `MathIsland`）

## 核心亮点

- **全小学 1–6 年级 24 单元 · 72 关岛屿冒险**：
  - **一年级（暖阳启蒙岛）**：20 以内凑十/破十法、算式比大小与找规律、认识钟表整半点、元角分购物。
  - **二年级（蜂蜜乘法岛）**：100 以内进退位加减、九九乘法点阵与反填、表内除法与余数、长度与时间换算。
  - **三年级（蔚蓝思维岛）**：多位数乘除、分数初步认识、长方形周长与面积、归一/年龄差/植树应用题。
  - **四年级（琥珀逻辑岛）**：四则混合与乘法分配律、小数加减与小数点移动、三角形内角和、行程与鸡兔同笼。
  - **五年级（紫晶星轨岛）**：小数乘除、最大公因数与最小公倍数、异分母通分运算、天平解简易方程与梯形面积。
  - **六年级（银河大师岛）**：最简整数比与按比分配、百分数折扣与增长率、圆的周长与面积（π=3.14）、圆柱圆锥与工程合作思维。
- **数形结合纯矢量图解**：内置 8 种原生 SwiftUI 动态图解（十格阵圆点、卡通模拟钟表、披萨分数饼图、乘法点阵、几何标尺长方形、三角形标角、圆半径直径、方程天平），搭配「算算提示」分步引导。
- **多模式练习与闭环提分**：
  - **多邻国式蜿蜒闯关地图**：每单元含「基础探索 → 进阶挑战 → Boss 试炼」，星级评分 + 红心体力 + 连续打卡。
  - **60 秒闪电口算挑战**：按年级智能出题，配自定义防误触数字键盘、连击火焰与最高分纪录。
  - **智能错题消除营**：自动收录错题，答对即可消灭错题并免费恢复红心与星星币。
- **小狐狸伙伴「算算」养成与装扮**：手绘 SwiftUI 矢量动画小狐狸，支持 5 阶成长进化（奶团小狐 → 银河数学王）、能量果喂养与 6 件实时可穿戴装扮（圆眼镜、闪电围巾、博士帽、巫师帽、星辰披风、黄金皇冠）。
- **成长档案与 12 枚荣誉勋章**：近 7 天答题柱状图、1–6 年级掌握度进度条、12 枚成就勋章、音效/震动/每日目标等家长设置。
- **原生音效与合规配置**：内置 `AVAudioEngine` 程序化合成音效与 `UIKit` 震动触感；完整配置 `PrivacyInfo.xcprivacy`（`UserDefaults` `CA92.1`）、`ITSAppUsesNonExemptEncryption = false` 与 1024×1024 不透明 AppIcon。

## 网页交互预览

仓库内置 [`WebPreview/index.html`](WebPreview/index.html)，直接在浏览器打开即可体验完整的 1–6 年级闯关、数形图解、60 秒口算与小狐狸装扮系统。

## 通过 Xcode Cloud 直出 TestFlight（无需 Mac）

1. 在 [Apple Developer Identifiers](https://developer.apple.com/account/resources/identifiers/list) 注册 App ID：`com.cindy.MathIsland`。
2. 在 [App Store Connect](https://appstoreconnect.apple.com) 新建 iOS App，选择上述 Bundle ID（`com.cindy.MathIsland`）。
3. 进入该 App 的 **Xcode Cloud** 标签页，点击 **Get Started**，授权并绑定本 GitHub 仓库（`cindywu798/MathIsland`）。
4. 在 Workflow 配置中确认：
   - **Scheme**: `MathIsland`
   - **Action**: `Archive - iOS`（Deployment Preparation 选择 **TestFlight and App Store**）
   - **Post-Actions**: 添加 **TestFlight Internal Testing**，选中内部测试组。
5. 点击 **Start Build**，等待云端 macOS 编译归档完成后，即可在 iPhone / iPad 的 **TestFlight** 中直接安装体验！

## 通过 Mac 的 Xcode 本地运行或打包

1. 克隆本仓库并用 Xcode 15+ 打开 `MathIsland.xcodeproj`。
2. 在 **Signing & Capabilities** 中确认你的 Apple Developer Team。
3. 选择 iPhone / iPad 模拟器运行，或选择 **Any iOS Device (arm64)** 点击 **Product → Archive** 上传 TestFlight / App Store。

## App Store 正式上架资料包

- **完整提交文案与审核指南**：[`AppStoreAssets/APP_STORE_METADATA.md`](AppStoreAssets/APP_STORE_METADATA.md)
- **Apple 2026 规范截图**（iPhone 6.3" `1206×2622`、iPhone 6.9" `1320×2868`、iPad 13" `2064×2752`）：[`AppStoreAssets/Screenshots/`](AppStoreAssets/Screenshots/)
- **在线隐私政策页**：https://cindywu798.github.io/MathIsland/privacy.html
- **在线技术支持页**：https://cindywu798.github.io/MathIsland/support.html

