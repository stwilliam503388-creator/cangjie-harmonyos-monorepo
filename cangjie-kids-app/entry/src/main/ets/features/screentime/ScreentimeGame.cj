/*
* Copyright (c) 2025 Cangjie Kids App
* 防沉迷控制模块 - 屏幕时间管理
*/

package screentime

import ohos.base.*
import ohos.component.*
import ohos.state.*
import common.*
import models.*

// ================ 时间使用数据模型 ================

public class AppUsage {
    public var appName: String = ""
    public var packageName: String = ""
    public var usageTime: Int64 = 0  // 毫秒
    public var launchCount: Int32 = 0
    public var lastUsed: Int64 = 0

    public init() {}

    public func getUsageMinutes(): Int32 {
        return Int32(this.usageTime / 60000)
    }

    public func getUsageText(): String {
        let minutes = this.getUsageMinutes()
        if (minutes < 60) {
            return "${minutes}分钟"
        }
        let hours = minutes / 60
        let mins = minutes % 60
        return "${hours}小时${mins}分钟"
    }
}

public class DailyLimit {
    public var dailyLimit: Int32 = 120  // 默认2小时（分钟）
    public var remainingTime: Int32 = 120
    public var isWarningShown: Bool = false
    public var isTimeUp: Bool = false
    public var warningThreshold: Float64 = 0.8  // 80%时警告

    public init() {}

    public func getUsagePercent(): Float64 {
        if (this.dailyLimit == 0) {
            return 0.0
        }
        return 1.0 - ((this.remainingTime as Float64) / (this.dailyLimit as Float64))
    }
}

// ================ 防沉迷控制主组件 ================

@Component
public class ScreentimeGame {
    @State public var dailyLimit: DailyLimit = DailyLimit()
    @State public var appUsageList: Array<AppUsage> = []
    @State public var todayUsage: Int32 = 0  // 今日总使用时间（分钟）
    @State public var isMonitoring: Bool = true
    @State public var selectedLimit: Int32 = 120

    // 预设应用使用数据
    private var usageData: Array<AppUsage> = []

    // 初始化
    public func initScreenTime() {
        this.loadSettings()
        this.loadUsageData()
        this.calculateTodayUsage()
    }

    // 加载设置
    private func loadSettings() {
        let progress = DataManager.getInstance().getProgress(MODULE_SCREENTIME)
        this.selectedLimit = if (progress.bestScore > 0) { progress.bestScore } else { 120 }
        this.dailyLimit.dailyLimit = this.selectedLimit
        this.dailyLimit.remainingTime = this.selectedLimit
    }

    // 加载使用数据
    private func loadUsageData() {
        // 模拟应用使用数据
        this.usageData = [
            this.createAppUsage("视频应用", "com.example.video", 45, 5),
            this.createAppUsage("游戏应用", "com.example.game", 30, 10),
            this.createAppUsage("社交应用", "com.example.social", 20, 15),
            this.createAppUsage("学习应用", "com.example.study", 15, 8),
            this.createAppUsage("其他应用", "com.example.other", 10, 3)
        ]
        this.appUsageList = this.usageData
    }

    // 创建应用使用记录
    private func createAppUsage(name: String, package: String, minutes: Int32, launches: Int32): AppUsage {
        var usage = AppUsage()
        usage.appName = name
        usage.packageName = package
        usage.usageTime = minutes * 60000
        usage.launchCount = launches
        usage.lastUsed = TimeUtil.currentTimeMillis() - RandomUtil.nextLong(0, 3600000)
        return usage
    }

    // 计算今日总使用时间
    private func calculateTodayUsage() {
        var total: Int64 = 0
        for (usage in this.appUsageList) {
            total = total + usage.usageTime
        }
        this.todayUsage = Int32(total / 60000)
        this.dailyLimit.remainingTime = this.dailyLimit.dailyLimit - this.todayUsage

        if (this.dailyLimit.remainingTime < 0) {
            this.dailyLimit.remainingTime = 0
        }

        this.checkLimits()
    }

    // 检查限制
    private func checkLimits() {
        let usagePercent = this.dailyLimit.getUsagePercent()

        if (usagePercent >= 1.0) {
            this.dailyLimit.isTimeUp = true
            this.showTimeUpDialog()
        } else if (usagePercent >= this.dailyLimit.warningThreshold && !this.dailyLimit.isWarningShown) {
            this.dailyLimit.isWarningShown = true
            this.showWarningDialog()
        }
    }

    // 显示警告对话框
    private func showWarningDialog() {
        // 简化实现，实际应使用Dialog组件
        let remaining = this.dailyLimit.remainingTime
        // 显示警告："已使用${usagePercent}%，剩余${remaining}分钟"
    }

    // 显示时间到对话框
    private func showTimeUpDialog() {
        // 简化实现，实际应使用Dialog组件
        // 显示："今日使用时间已到，请休息"
    }

    // 设置每日限制
    public func setDailyLimit(minutes: Int32) {
        this.selectedLimit = minutes
        this.dailyLimit.dailyLimit = minutes
        this.dailyLimit.remainingTime = minutes - this.todayUsage

        // 保存设置
        let progress = DataManager.getInstance().getProgress(MODULE_SCREENTIME)
        progress.bestScore = minutes
        DataManager.getInstance().updateProgress(MODULE_SCREENTIME, progress)
    }

    // 切换监控状态
    public func toggleMonitoring() {
        this.isMonitoring = !this.isMonitoring
    }

    // 重置今日数据
    public func resetToday() {
        this.todayUsage = 0
        this.dailyLimit.remainingTime = this.dailyLimit.dailyLimit
        this.dailyLimit.isWarningShown = false
        this.dailyLimit.isTimeUp = false
    }

    // 获取使用进度百分比
    public func getUsagePercent(): Int32 {
        if (this.dailyLimit.dailyLimit == 0) {
            return 0
        }
        return ((this.dailyLimit.dailyLimit - this.dailyLimit.remainingTime) * 100) / this.dailyLimit.dailyLimit
    }

    // 构建时间限制卡片
    @Builder
    public func buildTimeLimitCard() {
        let usagePercent = this.getUsagePercent()
        let isWarning = usagePercent >= Int32(this.dailyLimit.warningThreshold * 100)
        let isTimeUp = this.dailyLimit.isTimeUp

        Column() {
            // 标题和剩余时间
            Row() {
                Column() {
                    Text("今日限制")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")

                    Text("${this.dailyLimit.remainingTime}分钟")
                        .fontSize(FONT_SIZE_XXXL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(if (isTimeUp) { "#F44336" } else if (isWarning) { "#FF9800" } else { "#4CAF50" })
                }
                .alignItems(HorizontalAlign.Start)

                Blank()

                // 环形进度指示器（简化版）
                Column() {
                    Text("${usagePercent}%")
                        .fontSize(FONT_SIZE_XL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(if (isTimeUp) { "#F44336" } else if (isWarning) { "#FF9800" } else { "#FF6B6B" })

                    Text("已使用")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                }
            }
            .width("100%")
            .margin(bottom: 16)

            // 进度条
            Column() {
                Blank()
                    .width("100%")
                    .height(12)
                    .backgroundColor("#E0E0E0")
                    .cornerRadius(6)

                Column() {
                    Blank()
                }
                .width("${usagePercent}%")
                .height(12)
                .backgroundColor(if (isTimeUp) { "#F44336" } else if (isWarning) { "#FF9800" } else { "#4CAF50" })
                .cornerRadius(6)
            }
            .clip(true)
            .width("100%")
            .margin(bottom: 12)

            // 状态提示
            if (isTimeUp) {
                Text("⏰ 今日使用时间已到")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#F44336")
                    .fontWeight(FontWeight.Bold)
            } else if (isWarning) {
                Text("⚠️ 即将达到时间限制")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#FF9800")
            } else {
                Text("✓ 使用时间正常")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#4CAF50")
            }
        }
        .padding(24)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
        .shadow(radius = ELEVATION_MD)
    }

    // 构建应用使用排行
    @Builder
    public func buildAppUsageList() {
        Column() {
            Text("应用使用排行")
                .fontSize(FONT_SIZE_LG)
                .fontWeight(FontWeight.Bold)
                .margin(bottom: 16)

            ForEach(this.appUsageList) { usage =>
                this.buildAppUsageItem(usage)
            }
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建应用使用项
    @Builder
    public func buildAppUsageItem(usage: AppUsage) {
        Row() {
            // 应用图标
            Column() {
                Blank()
                    .width(40)
                    .height(40)
                    .backgroundColor("#FF6B6B")
                    .cornerRadius(8)
            }
            .margin(right: 12)

            // 应用信息
            Column() {
                Text(usage.appName)
                    .fontSize(FONT_SIZE_MD)
                    .fontWeight(FontWeight.Medium)
                    .fontColor("#333333")
                    .margin(bottom: 4)

                Row() {
                    Text("使用${usage.getUsageText()}")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                        .margin(right: 12)

                    Text("启动${usage.launchCount}次")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                }
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            // 使用时间
            Column() {
                Text("${usage.getUsageMinutes()}分钟")
                    .fontSize(FONT_SIZE_MD)
                    .fontWeight(FontWeight.Bold)
                    .fontColor("#FF6B6B")
            }
        }
        .width("100%")
        .padding(12)
        .backgroundColor("#F5F5F5")
        .cornerRadius(RADIUS_MD)
        .margin(bottom: 8)
    }

    // 构建设置面板
    @Builder
    public func buildSettings() {
        Column() {
            Text("时间限制设置")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            // 限制选项
            Row() {
                Text("每日限制")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#333333")

                Blank()

                Text("${this.selectedLimit}分钟")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#FF6B6B")
            }
            .width("100%")
            .padding(12)
            .backgroundColor("#F5F5F5")
            .cornerRadius(RADIUS_MD)
            .margin(bottom: 8)

            // 时间选择
            Row() {
                this.buildLimitButton(30, "30分钟")
                this.buildLimitButton(60, "1小时")
                this.buildLimitButton(120, "2小时")
                this.buildLimitButton(180, "3小时")
            }
            .wrap(Arithmetic.Wrap)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建限制按钮
    @Builder
    public func buildLimitButton(minutes: Int32, text: String) {
        Text(text)
            .fontSize(FONT_SIZE_SM)
            .fontColor(if (this.selectedLimit == minutes) { "#FFFFFF" } else { "#666666" })
            .padding(left: 12, right: 12, top: 6, bottom: 6)
            .backgroundColor(if (this.selectedLimit == minutes) { "#FF6B6B" } else { "#F0F0F0" })
            .cornerRadius(RADIUS_MD)
            .margin(right: 8)
            .margin(bottom: 8)
            .onClick {
                this.setDailyLimit(minutes)
            }
    }

    // 构建控制按钮
    @Builder
    public func buildControls() {
        Column() {
            // 监控开关
            Row() {
                Text("防沉迷监控")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#333333")

                Blank()

                Row() {
                    Text(if (this.isMonitoring) { "开启" } else { "关闭" })
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#FFFFFF")
                        .padding(left: 12, right: 12, top: 6, bottom: 6)
                        .backgroundColor(if (this.isMonitoring) { "#4CAF50" } else { "#9E9E9E" })
                        .cornerRadius(RADIUS_SM)
                }
                .onClick {
                    this.toggleMonitoring()
                }
            }
            .width("100%")
            .padding(12)
            .backgroundColor("#F5F5F5")
            .cornerRadius(RADIUS_MD)
            .margin(bottom: 12)

            // 重置按钮
            CommonButton(
                text = "重置今日数据",
                type = ButtonType.Outline,
                size = ButtonSize.Medium
            ) {
                this.resetToday()
            }
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }
}

// ================ 防沉迷控制完整页面 ================

@Component
public class ScreentimeModulePage {
    private var game: ScreentimeGame = ScreentimeGame()

    public func aboutToAppear() {
        this.game.initScreenTime()
    }

    @Builder
    public func build() {
        Column() {
            // 顶部导航栏
            Row() {
                Image("icon_back")
                    .width(24)
                    .height(24)
                    .onClick {
                        Router.back()
                    }

                Text("防沉迷控制")
                    .fontSize(FONT_SIZE_XL)
                    .fontWeight(FontWeight.Bold)
                    .margin(left: 16)

                Blank()

                Image("icon_settings")
                    .width(24)
                    .height(24)
            }
            .width("100%")
            .padding(16)
            .backgroundColor(Color.White)

            // 防沉迷内容
            Scroll() {
                Column() {
                    // 说明文字
                    Text("管理屏幕使用时间，保护儿童视力")
                        .fontSize(FONT_SIZE_MD)
                        .fontColor("#666666")
                        .margin(bottom: 16)

                    // 时间限制卡片
                    this.game.buildTimeLimitCard()
                        .margin(bottom: 16)

                    // 设置面板
                    this.game.buildSettings()
                        .margin(bottom: 16)

                    // 控制按钮
                    this.game.buildControls()
                        .margin(bottom: 16)

                    // 应用使用排行
                    this.game.buildAppUsageList()
                }
                .padding(16)
            }
            .layoutWeight(1)
        }
        .width("100%")
        .height("100%")
        .backgroundColor("#FAFAFA")
    }
}
