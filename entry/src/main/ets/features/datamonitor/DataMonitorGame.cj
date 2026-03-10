/*
* Copyright (c) 2025 Cangjie Kids App
* 流量监控模块 - 网络流量统计与显示
*/

package datamonitor

import ohos.base.*
import ohos.component.*
import ohos.state.*
import ohos.net.*
import ohos.telephony.*
import common.*
import models.*

// ================ 流量数据模型 ================

public class TrafficData {
    public var packageName: String = ""
    public var appName: String = ""
    public var rxBytes: Int64 = 0  // 接收字节数
    public var txBytes: Int64 = 0  // 发送字节数
    public var totalBytes: Int64 = 0  // 总字节数
    public var date: String = ""

    public init() {}

    public func getMB(): Float64 {
        return (this.totalBytes as Float64) / (1024.0 * 1024.0)
    }
}

public class DailyTraffic {
    public var date: String = ""
    public var totalBytes: Int64 = 0
    public var mobileBytes: Int64 = 0
    public var wifiBytes: Int64 = 0

    public init() {}

    public func getTotalMB(): Float64 {
        return (this.totalBytes as Float64) / (1024.0 * 1024.0)
    }
}

// ================ 流量监控主组件 ================

@Component
public class DataMonitorGame {
    @State public var todayTraffic: DailyTraffic = DailyTraffic()
    @State public var monthTraffic: DailyTraffic = DailyTraffic()
    @State public var appTrafficList: Array<TrafficData> = []
    @State public var weeklyData: Array<DailyTraffic> = []
    @State public var isRefreshing: Bool = false
    @State public var dataLimit: Int64 = 1024 * 1024 * 1024  // 默认1GB
    @State public var warningThreshold: Float64 = 0.8  // 80%预警

    // 初始化
    public func initMonitor() {
        this.loadTodayTraffic()
        this.loadMonthTraffic()
        this.loadAppTraffic()
        this.loadWeeklyData()
        this.loadSettings()
    }

    // 加载今日流量
    public func loadTodayTraffic() {
        let today = TimeUtil.getCurrentDateString()
        this.todayTraffic = this.getDailyTraffic(today)
    }

    // 加载本月流量
    public func loadMonthTraffic() {
        let monthData = this.getMonthTraffic()
        this.monthTraffic = monthData
    }

    // 加载应用流量排行
    public func loadAppTraffic() {
        // 模拟应用流量数据
        this.appTrafficList = [
            this.createTrafficData("com.example.app1", "视频应用", 500 * 1024 * 1024),
            this.createTrafficData("com.example.app2", "游戏应用", 300 * 1024 * 1024),
            this.createTrafficData("com.example.app3", "社交应用", 200 * 1024 * 1024),
            this.createTrafficData("com.example.app4", "浏览器", 150 * 1024 * 1024),
            this.createTrafficData("com.example.app5", "音乐应用", 100 * 1024 * 1024)
        ]
    }

    // 加载周数据
    public func loadWeeklyData() {
        var data: Array<DailyTraffic> = []
        for (i in 0..7) {
            let date = this.getDateByOffset(-i)
            let daily = this.getDailyTraffic(date)
            data.append(daily)
        }
        this.weeklyData = data
    }

    // 加载设置
    public func loadSettings() {
        let progress = DataManager.getInstance().getProgress(MODULE_DATAMONITOR)
        if (progress.bestScore > 0) {
            this.dataLimit = progress.bestScore
        }
    }

    // 获取指定日期的流量数据
    private func getDailyTraffic(date: String): DailyTraffic {
        var daily = DailyTraffic()
        daily.date = date

        // 模拟流量数据（实际应从系统API获取）
        let randomBytes = RandomUtil.nextLong(100 * 1024 * 1024, 500 * 1024 * 1024)
        daily.totalBytes = randomBytes
        daily.mobileBytes = (randomBytes * 3) / 5  // 60% 移动数据
        daily.wifiBytes = (randomBytes * 2) / 5  // 40% WiFi

        return daily
    }

    // 获取本月流量数据
    private func getMonthTraffic(): DailyTraffic {
        var month = DailyTraffic()
        month.date = TimeUtil.getCurrentDateString().substring(0, 7)  // YYYY-MM

        // 模拟本月流量数据
        let randomBytes = RandomUtil.nextLong(1024 * 1024 * 1024, 5 * 1024 * 1024 * 1024)
        month.totalBytes = randomBytes
        month.mobileBytes = (randomBytes * 3) / 5
        month.wifiBytes = (randomBytes * 2) / 5

        return month
    }

    // 创建流量数据
    private func createTrafficData(packageName: String, appName: String, bytes: Int64): TrafficData {
        var data = TrafficData()
        data.packageName = packageName
        data.appName = appName
        data.rxBytes = (bytes * 3) / 5  // 60% 下载
        data.txBytes = (bytes * 2) / 5  // 40% 上传
        data.totalBytes = bytes
        data.date = TimeUtil.getCurrentDateString()
        return data
    }

    // 根据偏移量获取日期
    private func getDateByOffset(offset: Int32): String {
        // 简化实现，返回模拟日期
        let now = TimeUtil.currentTimeMillis()
        let dayInMillis = 24 * 60 * 60 * 1000
        let targetTime = now - (offset * dayInMillis)
        return TimeUtil.formatDate(targetTime, "yyyy-MM-dd")
    }

    // 刷新数据
    public func refreshData() {
        this.isRefreshing = true

        // 模拟网络请求延迟
        TimeUtil.delay(1000) {
            this.loadTodayTraffic()
            this.loadMonthTraffic()
            this.loadAppTraffic()
            this.loadWeeklyData()
            this.isRefreshing = false
        }
    }

    // 格式化字节大小
    public func formatBytes(bytes: Int64): String {
        let mb = (bytes as Float64) / (1024.0 * 1024.0)
        let gb = mb / 1024.0

        if (gb >= 1.0) {
            return String.format("%.2f GB", gb)
        } else {
            return String.format("%.2f MB", mb)
        }
    }

    // 获取流量使用百分比
    public func getUsagePercent(): Float64 {
        if (this.dataLimit == 0) {
            return 0.0
        }
        return (this.monthTraffic.totalBytes as Float64) / (this.dataLimit as Float64)
    }

    // 是否超出限制
    public func isOverLimit(): Bool {
        return this.monthTraffic.totalBytes > this.dataLimit
    }

    // 是否需要预警
    public func shouldWarn(): Bool {
        return this.getUsagePercent() >= this.warningThreshold
    }

    // 构建今日流量卡片
    @Builder
    public func buildTodayCard() {
        CommonCard(
            title = "今日流量",
            subtitle = this.formatBytes(this.todayTraffic.totalBytes)
        ) {
            Column() {
                // 移动数据和WiFi流量对比
                Row() {
                    Column() {
                        Text("移动数据")
                            .fontSize(FONT_SIZE_SM)
                            .fontColor("#999999")
                            .margin(bottom: 4)

                        Text(this.formatBytes(this.todayTraffic.mobileBytes))
                            .fontSize(FONT_SIZE_MD)
                            .fontWeight(FontWeight.Bold)
                            .fontColor("#FF6B6B")
                    }
                    .layoutWeight(1)

                    Column() {
                        Text("WiFi")
                            .fontSize(FONT_SIZE_SM)
                            .fontColor("#999999")
                            .margin(bottom: 4)

                        Text(this.formatBytes(this.todayTraffic.wifiBytes))
                            .fontSize(FONT_SIZE_MD)
                            .fontWeight(FontWeight.Bold)
                            .fontColor("#4CAF50")
                    }
                    .layoutWeight(1)
                }
                .width("100%")
                .margin(top: 8)
            }
        }
    }

    // 构建本月流量卡片
    @Builder
    public func buildMonthCard() {
        let usagePercent = this.getUsagePercent()
        let isOver = this.isOverLimit()
        let shouldWarn = this.shouldWarn()

        CommonCard(
            title = "本月流量",
            subtitle = "${this.formatBytes(this.monthTraffic.totalBytes)} / ${this.formatBytes(this.dataLimit)}"
        ) {
            Column() {
                // 进度条
                Column() {
                    Row() {
                        Text("使用量")
                            .fontSize(FONT_SIZE_SM)
                            .fontColor("#666666")

                        Blank()

                        Text("${Int32(usagePercent * 100)}%")
                            .fontSize(FONT_SIZE_SM)
                            .fontWeight(FontWeight.Bold)
                            .fontColor(if (isOver) { "#F44336" } else if (shouldWarn) { "#FF9800" } else { "#4CAF50" })
                    }
                    .width("100%")
                    .margin(bottom: 8)

                    // 进度条
                    Column() {
                        Blank()
                            .width("100%")
                            .height(8)
                            .backgroundColor("#E0E0E0")
                            .cornerRadius(4)

                        Column() {
                            Blank()
                        }
                        .width("${Int32(usagePercent * 100)}%")
                        .height(8)
                        .backgroundColor(if (isOver) { "#F44336" } else if (shouldWarn) { "#FF9800" } else { "#4CAF50" })
                        .cornerRadius(4)
                    }
                    .clip(true)
                    .width("100%")
                }
                .width("100%")
                .margin(top: 8)

                // 预警提示
                if (shouldWarn) {
                    Text(if (isOver) { "⚠️ 已超出流量限制" } else { "⚠️ 流量使用已超过${Int32(this.warningThreshold * 100)}%" })
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#FF9800")
                        .margin(top: 8)
                }
            }
        }
    }

    // 构建应用流量排行
    @Builder
    public func buildAppList() {
        Column() {
            Text("应用流量排行")
                .fontSize(FONT_SIZE_LG)
                .fontWeight(FontWeight.Bold)
                .margin(bottom: 16)

            ForEach(this.appTrafficList) { app =>
                this.buildAppItem(app)
            }
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建应用流量项
    @Builder
    public func buildAppItem(app: TrafficData) {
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
                Text(app.appName)
                    .fontSize(FONT_SIZE_MD)
                    .fontWeight(FontWeight.Medium)
                    .margin(bottom: 4)

                Text(this.formatBytes(app.totalBytes))
                    .fontSize(FONT_SIZE_SM)
                    .fontColor("#999999")
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            // 流量大小
            Text("${String.format("%.1f", app.getMB())} MB")
                .fontSize(FONT_SIZE_MD)
                .fontWeight(FontWeight.Bold)
                .fontColor("#FF6B6B")
        }
        .width("100%")
        .padding(12)
        .backgroundColor("#F5F5F5")
        .cornerRadius(RADIUS_MD)
        .margin(bottom: 8)
    }

    // 构建周流量图表
    @Builder
    public func buildWeeklyChart() {
        Column() {
            Text("近7天流量")
                .fontSize(FONT_SIZE_LG)
                .fontWeight(FontWeight.Bold)
                .margin(bottom: 16)

            // 简单的柱状图
            Row() {
                ForEach(this.weeklyData) { daily =>
                    Column() {
                        // 柱子
                        Column() {
                            Blank()
                        }
                        .width(30)
                        .height(this.getBarHeight(daily.totalBytes))
                        .backgroundColor("#FF6B6B")
                        .cornerRadius(4)
                        .margin(bottom: 4)

                        // 日期标签
                        Text(daily.date.substring(5))  // MM-DD
                            .fontSize(FONT_SIZE_XS)
                            .fontColor("#999999")
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Center)
                }
            }
            .width("100%")
            .justifyContent(FlexAlign.SpaceAround)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 获取柱状图高度
    private func getBarHeight(bytes: Int64): Int32 {
        let maxBytes = 1024 * 1024 * 1024  // 1GB作为最大值
        let ratio = (bytes as Float64) / (maxBytes as Float64)
        let maxHeight = 150  // 最大高度150
        return Int32(maxHeight * ratio)
    }

    // 构建刷新按钮
    @Builder
    public func buildRefreshButton() {
        CommonButton(
            text = if (this.isRefreshing) { "刷新中..." } else { "刷新数据" },
            type = ButtonType.Primary,
            size = ButtonSize.Medium,
            disabled = this.isRefreshing
        ) {
            if (!this.isRefreshing) {
                this.refreshData()
            }
        }
    }
}

// ================ 流量监控完整页面 ================

@Component
public class DataMonitorModulePage {
    private var monitor: DataMonitorGame = DataMonitorGame()

    public func aboutToAppear() {
        this.monitor.initMonitor()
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

                Text("流量监控")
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

            // 监控内容
            Scroll() {
                Column() {
                    // 今日流量
                    this.monitor.buildTodayCard()
                        .margin(bottom: 16)

                    // 本月流量
                    this.monitor.buildMonthCard()
                        .margin(bottom: 16)

                    // 刷新按钮
                    this.monitor.buildRefreshButton()
                        .margin(bottom: 16)

                    // 周流量图表
                    this.monitor.buildWeeklyChart()
                        .margin(bottom: 16)

                    // 应用流量排行
                    this.monitor.buildAppList()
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
