# WeightFlow

iOS 体重记录 App — SwiftUI + SwiftData + MVVM,1:1 还原 Design 包里的视觉设计。

## 快速开始

### 1. 安装 XcodeGen (一次性)

```bash
brew install xcodegen
```

### 2. 生成 Xcode 项目

```bash
cd Code
./setup.sh
```

或者手动:

```bash
cd Code
xcodegen generate
```

### 3. 打开项目

```bash
open WeightFlow.xcodeproj
```

### 4. 运行

- 顶部工具栏选择 **iPhone 15 / iPhone 16** 模拟器
- 按 **Cmd + R** 构建并运行

---

## 项目结构

```
Code/
├── project.yml                  # XcodeGen 配置(项目元数据)
├── setup.sh                     # 一键生成 Xcode 项目
├── WeightFlow.xcodeproj/        # 自动生成,不要手动改
└── WeightFlow/                  # 所有源码
    ├── App/
    │   └── WeightFlowApp.swift          # @main + ModelContainer
    ├── Models/
    │   ├── Enums.swift                  # WeightUnit / QuickTag / TrendRange 等
    │   ├── WeightRecord.swift           # @Model (id/date/weight/note/createdAt)
    │   ├── UserProfile.swift            # @Model (用户档案 + 提醒配置)
    │   └── Schema.swift                 # VersionedSchema + MigrationPlan
    ├── Repositories/
    │   └── WeightRecordRepository.swift # CRUD(add/latest/history/delete)
    ├── Services/
    │   ├── BMIService.swift             # BMI 计算
    │   ├── MotivationService.swift      # 激励语库
    │   ├── NotificationManager.swift    # 每日提醒 (新)
    │   ├── NotificationService.swift    # 旧版(保留)
    │   └── UnitConversionService.swift  # kg ↔ lb
    ├── Theme/
    │   └── Color+Theme.swift            # Color(hex:) + wfGreen / wfInk 等
    ├── ViewModels/                      # (空,具体页面按需添加)
    └── Views/
        ├── Components/                  # 跨页面复用
        │   ├── CardSurface.swift
        │   ├── ChangePill.swift
        │   ├── ChartAxisLabels.swift
        │   ├── MiniLineChart.swift      # 含 ChartPoint 模型
        │   ├── ProgressRing.swift
        │   ├── RecordCTAButton.swift
        │   ├── SectionTitle.swift
        │   └── StreakIndicator.swift
        ├── Home/                        # 首页(1:1 还原)
        │   ├── HomeView.swift
        │   ├── HomeViewModel.swift      # mock 数据
        │   └── Components/
        ├── Record/                      # 录入流程 + 成功动画
        │   ├── RecordSheet.swift        # 入口(sheet 容器)
        │   ├── RecordViewModel.swift
        │   ├── WeightInputView.swift
        │   └── MotivationView.swift
        ├── Trend/                       # 趋势分析 + Swift Charts
        │   ├── TrendView.swift
        │   ├── TrendViewModel.swift
        │   └── Components/
        │       ├── TrendChart.swift     # ⭐ 独立 Chart 组件
        │       ├── ChartTooltip.swift
        │       ├── KPICard.swift
        │       ├── StatsCard.swift
        │       └── TimeRangeSelector.swift
        └── RootView.swift               # TabView 根(4 Tab)
```

---

## 技术栈

| 层 | 技术 | 备注 |
|----|------|------|
| UI | SwiftUI | iOS 17+ |
| 图表 | Swift Charts | `AreaMark` / `LineMark` / `PointMark` / `RuleMark` |
| 数据 | SwiftData | `@Model` + `ModelContainer` + VersionedSchema |
| 架构 | MVVM | `@Observable` ViewModels |
| 通知 | UserNotifications | 本地推送 + 日历 trigger |

---

## 功能完成度

| 功能 | 状态 |
|------|------|
| Home Dashboard | ✅ 1:1 还原(mock 数据) |
| Record Weight | ✅ SwiftData 写入 + 成功动画 + 随机激励语 |
| Weight Trends | ✅ Swift Charts + 时间范围 + KPI / Stats |
| Daily Reminder | ✅ NotificationManager(开关 + 时间) |
| History | 🚧 占位符 |
| Settings | 🚧 占位符 |
| 真实数据接入 | 🚧 Home 仍用 mock |

---

## 修改项目配置后

```bash
cd Code
xcodegen generate
```

新增 / 删除 / 移动 Swift 文件不需要重跑,XcodeGen 会在 `project.yml` 不变时增量同步。但改了 `project.yml` 必须重跑。

---

## 已知事项

- **模拟器首次启动**:模型字段有调整,建议 **Erase All Content and Settings** 再运行,避免 SwiftData schema mismatch。
- **AppIcon**:目前是空 placeholder,Xcode 会显示默认图标。正式发布前替换 `AppIcon.appiconset/` 里的 PNG。
- **DEVELOPMENT_TEAM**:留空。模拟器跑没问题,真机调试需要在 Xcode 里改成自己的 Apple ID 团队。

---

## 开发顺序(已完成)

1. ✅ 项目骨架 + SwiftData ModelContainer
2. ✅ Models / Repositories / Theme / Services 基础
3. ✅ Home Dashboard 1:1 还原
4. ✅ 真实数据层(WeightRecord + Repository CRUD)
5. ✅ Record Weight 页面 + 成功动画
6. ✅ Weight Trends 页面 + Swift Charts
7. ✅ NotificationManager(每日提醒)
8. ✅ XcodeGen 项目生成