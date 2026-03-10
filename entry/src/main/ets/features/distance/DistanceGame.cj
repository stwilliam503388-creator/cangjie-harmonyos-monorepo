/*
* Copyright (c) 2025 Cangjie Kids App
* 距离报警模块 - 蓝牙测距
*/

package distance

import ohos.base.*
import ohos.component.*
import ohos.state.*
import common.*
import models.*

// ================ 距离数据模型 ================

public class DistanceInfo {
    public var distance: Float64 = 0.0  // 米
    public var signalStrength: Int32 = 0  // 信号强度
    public var timestamp: Int64 = 0
    public var isInRange: Bool = true
    public var alertTriggered: Bool = false

    public init() {}

    public func getDistanceText(): String {
        if (this.distance < 1.0) {
            return "${Int32(this.distance * 100)}cm"
        }
        return "${String.format("%.1f", this.distance)}m"
    }
}

// ================ 距离报警主组件 ================

@Component
public class DistanceGame {
    @State public var distanceInfo: DistanceInfo = DistanceInfo()
    @State public var safeDistance: Float64 = 10.0  // 安全距离（米）
    @State public var warningDistance: Float64 = 5.0  // 警告距离
    @State public var isMonitoring: Bool = false
    @State public var alertCount: Int32 = 0

    // 初始化
    public func initDistance() {
        this.loadSettings()
        this.distanceInfo = this.simulateDistance()
    }

    // 加载设置
    private func loadSettings() {
        let progress = DataManager.getInstance().getProgress(MODULE_DISTANCE)
        this.safeDistance = if (progress.bestScore > 0) { progress.bestScore as Float64 } else { 10.0 }
    }

    // 模拟距离数据
    private func simulateDistance(): DistanceInfo {
        var info = DistanceInfo()
        info.distance = RandomUtil.nextDouble(1.0, 20.0)
        info.signalStrength = RandomUtil.nextInt(30, 100)
        info.timestamp = TimeUtil.currentTimeMillis()
        info.isInRange = info.distance <= this.safeDistance
        info.alertTriggered = info.distance > this.warningDistance
        return info
    }

    // 开始监控
    public func startMonitoring() {
        this.isMonitoring = true
    }

    // 停止监控
    public func stopMonitoring() {
        this.isMonitoring = false
    }

    // 切换监控状态
    public func toggleMonitoring() {
        if (this.isMonitoring) {
            this.stopMonitoring()
        } else {
            this.startMonitoring()
        }
    }

    // 刷新距离
    public func refreshDistance() {
        this.distanceInfo = this.simulateDistance()
        this.checkDistance()
    }

    // 检查距离
    private func checkDistance() {
        if (this.distanceInfo.distance > this.safeDistance) {
            this.alertCount++
            this.triggerAlert()
        }
    }

    // 触发报警
    private func triggerAlert() {
        // 实际应播放声音和显示通知
        // 简化实现
    }

    // 设置安全距离
    public func setSafeDistance(distance: Float64) {
        this.safeDistance = distance

        // 保存设置
        let progress = DataManager.getInstance().getProgress(MODULE_DISTANCE)
        progress.bestScore = Int32(distance)
        DataManager.getInstance().updateProgress(MODULE_DISTANCE, progress)
    }

    // 获取距离状态
    public func getDistanceStatus(): String {
        if (this.distanceInfo.distance <= this.warningDistance) {
            return "安全"
        } else if (this.distanceInfo.distance <= this.safeDistance) {
            return "警告"
        } else {
            return "危险"
        }
    }

    // 构建距离显示卡片
    @Builder
    public func buildDistanceCard() {
        let status = this.getDistanceStatus()
        let isSafe = status == "安全"
        let isWarning = status == "警告"
        let isDanger = status == "危险"

        Column() {
            // 距离显示
            Column() {
                Text(this.distanceInfo.getDistanceText())
                    .fontSize(FONT_SIZE_XXXL)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(if (isDanger) { "#F44336" } else if (isWarning) { "#FF9800" } else { "#4CAF50" })

                Text("当前距离")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#999999")
                    .margin(top: 8)
            }
            .margin(bottom: 16)

            // 状态指示
            Row() {
                Text("状态：${status}")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor(if (isDanger) { "#F44336" } else if (isWarning) { "#FF9800" } else { "#4CAF50" })
                    .fontWeight(FontWeight.Bold)

                Blank()

                // 信号强度
                Text("信号：${this.distanceInfo.signalStrength}%")
                    .fontSize(FONT_SIZE_SM)
                    .fontColor("#999999")
            }
            .width("100%")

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
                .width("${(this.distanceInfo.distance / this.safeDistance) * 100}%")
                .height(12)
                .backgroundColor(if (isDanger) { "#F44336" } else if (isWarning) { "#FF9800" } else { "#4CAF50" })
                .cornerRadius(6)
            }
            .clip(true)
            .width("100%")
            .margin(top: 12)
        }
        .padding(24)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
        .shadow(radius = ELEVATION_MD)
    }

    // 构建控制面板
    @Builder
    public func buildControls() {
        Column() {
            Text("距离监控")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            // 监控开关
            Row() {
                Text("距离监控")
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

            // 刷新按钮
            CommonButton(
                text = "刷新距离",
                type = ButtonType.Primary,
                size = ButtonSize.Medium
            ) {
                this.refreshDistance()
            }
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建设置面板
    @Builder
    public func buildSettings() {
        Column() {
            Text("安全距离设置")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            // 距离选择
            Row() {
                Text("安全距离")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#333333")

                Blank()

                Text("${Int32(this.safeDistance)}米")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#FF6B6B")
            }
            .width("100%")
            .padding(12)
            .backgroundColor("#F5F5F5")
            .cornerRadius(RADIUS_MD)
            .margin(bottom: 8)

            // 距离选项
            Row() {
                this.buildDistanceButton(5.0, "5米")
                this.buildDistanceButton(10.0, "10米")
                this.buildDistanceButton(15.0, "15米")
                this.buildDistanceButton(20.0, "20米")
            }
            .wrap(Arithmetic.Wrap)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建距离按钮
    @Builder
    public func buildDistanceButton(distance: Float64, text: String) {
        Text(text)
            .fontSize(FONT_SIZE_SM)
            .fontColor(if (this.safeDistance == distance) { "#FFFFFF" } else { "#666666" })
            .padding(left: 12, right: 12, top: 6, bottom: 6)
            .backgroundColor(if (this.safeDistance == distance) { "#FF6B6B" } else { "#F0F0F0" })
            .cornerRadius(RADIUS_MD)
            .margin(right: 8)
            .margin(bottom: 8)
            .onClick {
                this.setSafeDistance(distance)
            }
    }
}

// ================ 距离报警完整页面 ================

@Component
public class DistanceModulePage {
    private var game: DistanceGame = DistanceGame()

    public func aboutToAppear() {
        this.game.initDistance()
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

                Text("距离报警")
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

            // 距离内容
            Scroll() {
                Column() {
                    // 说明文字
                    Text("监控儿童距离，超出范围自动报警")
                        .fontSize(FONT_SIZE_MD)
                        .fontColor("#666666")
                        .margin(bottom: 16)

                    // 距离显示卡片
                    this.game.buildDistanceCard()
                        .margin(bottom: 16)

                    // 控制面板
                    this.game.buildControls()
                        .margin(bottom: 16)

                    // 设置面板
                    this.game.buildSettings()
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
