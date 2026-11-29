/*
* Copyright (c) 2025 Cangjie Kids App
* 定位追踪模块 - 位置服务API集成
*/

package location

import ohos.base.*
import ohos.component.*
import ohos.state.*
import ohos.location.*
import ohos.geo.*
import common.*
import models.*

// ================ 位置数据模型 ================

public class LocationInfo {
    public var latitude: Float64 = 0.0
    public var longitude: Float64 = 0.0
    public var altitude: Float64 = 0.0
    public var accuracy: Float64 = 0.0
    public var speed: Float64 = 0.0
    public var timestamp: Int64 = 0
    public var address: String = ""
    public var isIndoor: Bool = false

    public init() {}

    public func getCoordinateText(): String {
        return "${String.format("%.6f", this.latitude)}, ${String.format("%.6f", this.longitude)}"
    }

    public func getSpeedText(): String {
        if (this.speed < 1.0) {
            return "静止"
        }
        return "${String.format("%.1f", this.speed * 3.6)} km/h"
    }
}

public class LocationHistory {
    public var locations: Array<LocationInfo> = []
    public var maxCount: Int32 = 100

    public func addLocation(location: LocationInfo) {
        this.locations.append(location)
        if (this.locations.size > this.maxCount) {
            this.locations.removeAt(0)
        }
    }

    public func getLatest(): LocationInfo? {
        if (this.locations.size > 0) {
            return this.locations[this.locations.size - 1]
        }
        return None
    }

    public func getTodayCount(): Int32 {
        let today = TimeUtil.getCurrentDateString()
        var count: Int32 = 0
        for (loc in this.locations) {
            let locDate = TimeUtil.formatDate(loc.timestamp, "yyyy-MM-dd")
            if (locDate == today) {
                count++
            }
        }
        return count
    }
}

// ================ 定位追踪主组件 ================

@Component
public class LocationGame {
    @State public var currentLocation: LocationInfo = LocationInfo()
    @State public var locationHistory: LocationHistory = LocationHistory()
    @State public var isLocating: Bool = false
    @State public var locationEnabled: Bool = true
    @State public var updateInterval: Int32 = 5000  // 5秒更新一次
    @State public var lastUpdateTime: Int64 = 0
    @State public var totalUpdates: Int32 = 0

    // 定位请求配置
    private var requestConfig: LocationRequestConfig = LocationRequestConfig()

    // 初始化
    public func initLocation() {
        this.loadSettings()
        this.checkLocationEnabled()
        if (this.locationEnabled) {
            this.startLocation()
        }
    }

    // 加载设置
    private func loadSettings() {
        let progress = DataManager.getInstance().getProgress(MODULE_LOCATION)
        this.updateInterval = if (progress.bestScore > 0) { progress.bestScore } else { 5000 }
    }

    // 检查定位是否启用
    public func checkLocationEnabled() {
        // 实际应调用系统API检查
        this.locationEnabled = true
    }

    // 开始定位
    public func startLocation() {
        if (this.isLocating) {
            return
        }

        this.isLocating = true

        // 模拟定位过程（实际应使用系统LocationManager）
        this.requestLocationUpdate()
    }

    // 停止定位
    public func stopLocation() {
        this.isLocating = false
    }

    // 请求位置更新
    private func requestLocationUpdate() {
        if (!this.isLocating) {
            return
        }

        // 模拟位置更新（实际应使用系统API）
        let location = this.simulateLocation()
        this.updateLocation(location)

        // 定时更新
        TimeUtil.delay(this.updateInterval) {
            if (this.isLocating) {
                this.requestLocationUpdate()
            }
        }
    }

    // 模拟位置数据（实际应使用系统LocationManager）
    private func simulateLocation(): LocationInfo {
        var location = LocationInfo()

        // 模拟北京天安门附近位置
        location.latitude = 39.9042 + RandomUtil.nextDouble(-0.001, 0.001)
        location.longitude = 116.4074 + RandomUtil.nextDouble(-0.001, 0.001)
        location.altitude = RandomUtil.nextDouble(40, 60)
        location.accuracy = RandomUtil.nextDouble(5, 20)
        location.speed = RandomUtil.nextDouble(0, 5)
        location.timestamp = TimeUtil.currentTimeMillis()
        location.address = "北京市东城区长安街"
        location.isIndoor = false

        return location
    }

    // 更新位置
    private func updateLocation(location: LocationInfo) {
        this.currentLocation = location
        this.locationHistory.addLocation(location)
        this.lastUpdateTime = location.timestamp
        this.totalUpdates++

        // 保存定位记录
        this.saveLocationRecord(location)
    }

    // 保存定位记录
    private func saveLocationRecord(location: LocationInfo) {
        // 简化保存逻辑
        let progress = DataManager.getInstance().getProgress(MODULE_LOCATION)
        progress.playCount = this.totalUpdates
        DataManager.getInstance().updateProgress(MODULE_LOCATION, progress)
    }

    // 切换定位状态
    public func toggleLocation() {
        if (this.isLocating) {
            this.stopLocation()
        } else {
            this.startLocation()
        }
    }

    // 手动刷新位置
    public func refreshLocation() {
        if (!this.locationEnabled) {
            return
        }

        this.isLocating = true
        let location = this.simulateLocation()
        this.updateLocation(location)
    }

    // 设置更新间隔
    public func setUpdateInterval(interval: Int32) {
        this.updateInterval = interval

        // 保存设置
        let progress = DataManager.getInstance().getProgress(MODULE_LOCATION)
        progress.bestScore = interval
        DataManager.getInstance().updateProgress(MODULE_LOCATION, progress)
    }

    // 获取距离文本
    public func getDistanceText(lat1: Float64, lon1: Float64, lat2: Float64, lon2: Float64): String {
        let distance = this.calculateDistance(lat1, lon1, lat2, lon2)
        if (distance < 1000) {
            return "${Int32(distance)}m"
        } else {
            return "${String.format("%.1f", distance / 1000)}km"
        }
    }

    // 计算两点距离（简化版）
    private func calculateDistance(lat1: Float64, lon1: Float64, lat2: Float64, lon2: Float64): Float64 {
        let R = 6371000.0  // 地球半径（米）
        let dLat = this.toRadians(lat2 - lat1)
        let dLon = this.toRadians(lon2 - lon1)

        let a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
                Math.cos(this.toRadians(lat1)) * Math.cos(this.toRadians(lat2)) *
                Math.sin(dLon / 2) * Math.sin(dLon / 2)

        let c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))
        return R * c
    }

    private func toRadians(degrees: Float64): Float64 {
        return degrees * Math.PI / 180.0
    }

    // 构建位置卡片
    @Builder
    public func buildLocationCard() {
        CommonCard(
            title = "当前位置",
            subtitle = this.currentLocation.address
        ) {
            Column() {
                // 坐标信息
                Row() {
                    Text("坐标")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                        .margin(right: 8)

                    Text(this.currentLocation.getCoordinateText())
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#333333")
                }
                .width("100%")
                .margin(bottom: 8)

                // 海拔和精度
                Row() {
                    Column() {
                        Text("海拔")
                            .fontSize(FONT_SIZE_XS)
                            .fontColor("#999999")
                            .margin(bottom: 4)

                        Text("${Int32(this.currentLocation.altitude)}m")
                            .fontSize(FONT_SIZE_SM)
                            .fontColor("#333333")
                    }
                    .layoutWeight(1)

                    Column() {
                        Text("精度")
                            .fontSize(FONT_SIZE_XS)
                            .fontColor("#999999")
                            .margin(bottom: 4)

                        Text("${Int32(this.currentLocation.accuracy)}m")
                            .fontSize(FONT_SIZE_SM)
                            .fontColor("#333333")
                    }
                    .layoutWeight(1)

                    Column() {
                        Text("速度")
                            .fontSize(FONT_SIZE_XS)
                            .fontColor("#999999")
                            .margin(bottom: 4)

                        Text(this.currentLocation.getSpeedText())
                            .fontSize(FONT_SIZE_SM)
                            .fontColor("#333333")
                    }
                    .layoutWeight(1)
                }
                .width("100%")

                // 更新时间
                Text("更新于 ${this.getUpdateTimeText()}")
                    .fontSize(FONT_SIZE_XS)
                    .fontColor("#999999")
                    .margin(top: 8)
            }
        }
    }

    // 获取更新时间文本
    private func getUpdateTimeText(): String {
        if (this.lastUpdateTime == 0) {
            return "未更新"
        }

        let elapsed = TimeUtil.currentTimeMillis() - this.lastUpdateTime
        if (elapsed < 60000) {
            return "${elapsed / 1000}秒前"
        } else if (elapsed < 3600000) {
            return "${elapsed / 60000}分钟前"
        } else {
            return TimeUtil.formatDate(this.lastUpdateTime, "HH:mm")
        }
    }

    // 构建控制面板
    @Builder
    public func buildControls() {
        Column() {
            Text("定位控制")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            // 定位开关
            Row() {
                Text("定位服务")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#333333")

                Blank()

                Row() {
                    Text(if (this.isLocating) { "开启" } else { "关闭" })
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#FFFFFF")
                        .padding(left: 12, right: 12, top: 6, bottom: 6)
                        .backgroundColor(if (this.isLocating) { "#4CAF50" } else { "#9E9E9E" })
                        .cornerRadius(RADIUS_SM)
                }
                .onClick {
                    this.toggleLocation()
                }
            }
            .width("100%")
            .padding(12)
            .backgroundColor("#F5F5F5")
            .cornerRadius(RADIUS_MD)

            // 刷新按钮
            CommonButton(
                text = "刷新位置",
                type = ButtonType.Primary,
                size = ButtonSize.Medium
            ) {
                this.refreshLocation()
            }
            .margin(top: 12)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建统计信息
    @Builder
    public func buildStatistics() {
        Column() {
            Text("统计信息")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            Row() {
                Column() {
                    Text("${this.totalUpdates}")
                        .fontSize(FONT_SIZE_XL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor("#FF6B6B")

                    Text("更新次数")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                }
                .layoutWeight(1)

                Column() {
                    Text("${this.locationHistory.getTodayCount()}")
                        .fontSize(FONT_SIZE_XL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor("#FF6B6B")

                    Text("今日记录")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                }
                .layoutWeight(1)

                Column() {
                    Text("${this.updateInterval / 1000}s")
                        .fontSize(FONT_SIZE_XL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor("#FF6B6B")

                    Text("更新间隔")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                }
                .layoutWeight(1)
            }
            .width("100%")
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建设置面板
    @Builder
    public func buildSettings() {
        Column() {
            Text("更新设置")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            // 更新间隔选择
            Row() {
                Text("更新间隔")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#333333")

                Blank()

                Text("${this.updateInterval / 1000}秒")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#FF6B6B")
            }
            .width("100%")
            .padding(12)
            .backgroundColor("#F5F5F5")
            .cornerRadius(RADIUS_MD)
            .margin(bottom: 8)

            // 间隔选项
            Row() {
                this.buildIntervalButton(5000, "5秒")
                this.buildIntervalButton(10000, "10秒")
                this.buildIntervalButton(30000, "30秒")
                this.buildIntervalButton(60000, "60秒")
            }
            .wrap(Arithmetic.Wrap)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建间隔按钮
    @Builder
    public func buildIntervalButton(interval: Int32, text: String) {
        Text(text)
            .fontSize(FONT_SIZE_SM)
            .fontColor(if (this.updateInterval == interval) { "#FFFFFF" } else { "#666666" })
            .padding(left: 12, right: 12, top: 6, bottom: 6)
            .backgroundColor(if (this.updateInterval == interval) { "#FF6B6B" } else { "#F0F0F0" })
            .cornerRadius(RADIUS_MD)
            .margin(right: 8)
            .margin(bottom: 8)
            .onClick {
                this.setUpdateInterval(interval)
            }
    }
}

// ================ 定位追踪完整页面 ================

@Component
public class LocationModulePage {
    private var game: LocationGame = LocationGame()

    public func aboutToAppear() {
        this.game.initLocation()
    }

    public func aboutToDisappear() {
        this.game.stopLocation()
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

                Text("定位追踪")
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

            // 定位内容
            Scroll() {
                Column() {
                    // 说明文字
                    Text("实时追踪儿童位置，确保安全")
                        .fontSize(FONT_SIZE_MD)
                        .fontColor("#666666")
                        .margin(bottom: 16)

                    // 位置卡片
                    this.game.buildLocationCard()
                        .margin(bottom: 16)

                    // 控制面板
                    this.game.buildControls()
                        .margin(bottom: 16)

                    // 统计信息
                    this.game.buildStatistics()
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
