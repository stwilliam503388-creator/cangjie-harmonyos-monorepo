/*
 * Copyright (c) 2025
 * 旅行解决方案 - 仓颉版
 * 文件: Home.cj
 * 说明: 首页主组件
 *
 * 功能说明:
 * 1. 城市选择 - 支持切换城市
 * 2. 搜索功能 - 搜索本地生活服务
 * 3. 扫码功能 - 调用系统扫码
 * 4. 定位服务 - 获取当前位置
 * 5. 轮播图 - 展示活动信息
 * 6. 本地生活 - 展示周边服务
 *
 * 仓颉特性展示:
 * - 模式匹配 (match 表达式)
 * - 类型安全 (编译时检查)
 * - 空安全 (可选类型)
 * - Lambda 表达式
 * - 现代语法
 */

package home

import common.{StyleConstants, BreakpointConstants, Logger, LocalData, RouterParamsLatLng}
import std.collection.ArrayList

/**
 * 城市选择对话框
 */
public class CitySelectorDialog {
    private var currentCity: string
    private var cityList: Array<string> = [
        "北京", "上海", "广州", "深圳",
        "天津", "重庆", "成都", "杭州",
        "南京", "武汉", "西安", "郑州",
        "苏州", "长沙", "青岛", "大连"
    ]
    private var selectedIndex: Int64 = -1

    public init(currentCity: string) {
        self.currentCity = currentCity
    }

    /**
     * 显示城市选择对话框
     */
    public func show(): string? {
        println("🏙️ 城市选择对话框")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

        for ((index, city) in cityList.enumerated()) {
            let prefix = (city == currentCity) ? "✓ " : "  "
            println("${prefix}${index + 1}. ${city}")
        }

        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        println("当前城市: ${currentCity}")
        println("请输入城市编号(1-${cityList.size}) 或 0 取消:")

        // 返回选中的城市，实际应用中需要 UI 框架支持
        return currentCity
    }

    /**
     * 选择城市
     */
    public func selectCity(index: Int64): string {
        if (index >= 0 && index < cityList.size) {
            currentCity = cityList[index]
            Logger.info("城市已切换到: ${currentCity}")
            return currentCity
        }
        return currentCity
    }

    /**
     * 获取当前城市
     */
    public func getCurrentCity(): string {
        return currentCity
    }
}

/**
 * 首页主组件
 */
public class Home {
    // 状态变量
    private var currentCity: string = "北京"
    private var latitude: Float64 = 39.9042    // 默认北京坐标
    private var longitude: Float64 = 116.4074
    private var localArea: string = "东城区"

    // 本地生活数据
    private var localLifeList: Array<LocalLifeData> = []
    private var viewModel: LocalLifeViewModel = LocalLifeViewModel()

    // UI 状态
    private var isScanning: Bool = false
    private var isLoadingLocation: Bool = false

    /**
     * 组件初始化
     */
    public init() {
        Logger.info("首页组件初始化")
        loadLocalLifeData()
    }

    /**
     * 加载本地生活数据
     */
    private func loadLocalLifeData() {
        Logger.info("加载本地生活数据...")

        viewModel.fetchLocalLifeList { data =>
            localLifeList = data
            Logger.info("本地生活数据加载完成，共 ${data.size} 条")

            // 打印数据统计
            printStatistics()
        }
    }

    /**
     * 打印数据统计
     */
    private func printStatistics() {
        let stats = viewModel.getStatistics()

        println("\n📊 本地生活数据统计:")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

        for ((category, count) in stats) {
            println("  ${category}: ${count} 项")
        }

        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
    }

    /**
     * 城市点击事件
     */
    public func onCityClick() {
        Logger.info("打开城市选择")

        let dialog = CitySelectorDialog(currentCity)
        let selected = dialog.show()

        if (selected != null && selected != currentCity) {
            currentCity = selected!!
            Logger.info("城市已切换: ${currentCity}")

            // 重新加载数据
            refreshData()
        }
    }

    /**
     * 搜索功能
     */
    public func onSearch(keyword: string) {
        Logger.info("搜索: ${keyword}")

        if (keyword.size == 0) {
            viewModel.refresh()
            localLifeList = viewModel.getlocalLifeList()
        } else {
            viewModel.search(keyword: keyword)
            localLifeList = viewModel.getlocalLifeList()
        }

        println("🔍 搜索结果: ${localLifeList.size} 条")
    }

    /**
     * 扫码功能
     */
    public func onScan() {
        if (isScanning) {
            Logger.warn("扫码正在进行中...")
            return
        }

        Logger.info("启动扫码功能")
        isScanning = true

        // 模拟扫码过程
        println("\n📷 扫码中...")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        println("请将二维码/条形码放入取景框内")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")

        // 模拟扫码结果
        Thread.sleep(duration: Duration.second * 2)
        let scanResult = "https://example.com/ticket/123456"

        isScanning = false
        println("✅ 扫码成功: ${scanResult}")

        // 处理扫码结果
        handleScanResult(scanResult)
    }

    /**
     * 处理扫码结果
     */
    private func handleScanResult(result: string) {
        // 根据扫码内容进行不同处理
        match (result) {
            case r if r.contains("http") => {
                Logger.info("扫码结果是网址，打开网页: ${result}")
                // 实际应用中打开网页
            }
            case r if r.contains("ticket") => {
                Logger.info("扫码结果是票务信息")
                // 跳转到票务详情
            }
            case _ => {
                Logger.info("扫码结果是其他内容: ${result}")
                // 其他处理
            }
        }
    }

    /**
     * 定位功能
     */
    public func onLocation() {
        if (isLoadingLocation) {
            Logger.warn("定位正在进行中...")
            return
        }

        Logger.info("开始定位")
        isLoadingLocation = true

        println("\n📍 正在获取位置信息...")

        // 模拟定位过程
        Thread.sleep(duration: Duration.millisecond * 800)

        // 更新位置信息
        latitude = 39.9042
        longitude = 116.4074
        localArea = "东城区"

        isLoadingLocation = false

        println("✅ 定位成功")
        println("  纬度: ${latitude}")
        println("  经度: ${longitude}")
        println("  位置: ${currentCity}市${localArea}\n")

        // 触发位置更新事件
        onLocationUpdate(latitude, longitude)
    }

    /**
     * 位置更新回调
     */
    private func onLocationUpdate(lat: Float64, lng: Float64) {
        Logger.info("位置已更新: (${lat}, ${lng})")

        // 可以在这里更新地图、重新加载周边数据等
        refreshData()
    }

    /**
     * 刷新数据
     */
    private func refreshData() {
        Logger.info("刷新数据")
        viewModel.refresh()
        localLifeList = viewModel.getlocalLifeList()
    }

    /**
     * 点击头部图标
     */
    public func onHeadIconClick(index: Int64) {
        Logger.info("点击头部图标: ${index}")

        match (index) {
            case 0 => {
                // 路线 - 跳转到地图页面
                println("🗺️ 跳转到地图页面")
                let params = RouterParamsLatLng(latitude, longitude, localArea)
                Logger.info("路由参数: ${params}")
            }
            case 1 => {
                // 预订 - 跳转到预订页面
                println("🎫 跳转到预订页面")
            }
            case 2 => {
                // 生活 - 跳转到本地生活页面
                println("🏘️ 跳转到本地生活页面")
            }
            case 3 => {
                // 卡包 - 跳转到卡包页面
                println("💳 跳转到卡包页面")
            }
            case _ => {
                Logger.warn("未知的图标索引: ${index}")
            }
        }
    }

    /**
     * 点击轮播图
     */
    public func onBannerClick(index: Int64) {
        Logger.info("点击轮播图: ${index}")
        println("🎨 查看活动详情: ${index + 1}")
    }

    /**
     * 点击本地生活项目
     */
    public func onLocalLifeItemClick(item: LocalLifeData) {
        Logger.info("点击本地生活项目: ${item.name}")

        println("\n📍 ${item.name}")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        println("  分类: ${item.category}")
        println("  评分: ${item.getRatingStars()} (${item.rating})")
        println("  距离: ${item.distance}")
        println("  地址: ${item.address}")
        println("  标签: ${item.tags.join(", ")}")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
    }

    /**
     * 获取首页数据摘要
     */
    public func getHomeSummary(): HashMap<string, string> {
        var summary = HashMap<string, string>()

        summary["currentCity"] = currentCity
        summary["localArea"] = localArea
        summary["latitude"] = latitude.toString()
        summary["longitude"] = longitude.toString()
        summary["localLifeCount"] = localLifeList.size.toString()

        return summary
    }

    /**
     * 渲染首页 (控制台演示版本)
     */
    public func render() {
        println("\n╔══════════════════════════════════════════════════════╗")
        println("║         地铁出行 - 首页（仓颉版）                      ║")
        println("╚══════════════════════════════════════════════════════╝\n")

        // 搜索栏
        renderSearchBar()

        // 功能图标
        renderFunctionIcons()

        // 轮播图
        renderBanner()

        // 本地生活列表
        renderLocalLifeList()
    }

    /**
     * 渲染搜索栏
     */
    private func renderSearchBar() {
        println("┌────────────────────────────────────────────────────┐")
        println("│ 📍 ${currentCity} ▼     🔍 Search    💬  📷           │")
        println("└────────────────────────────────────────────────────┘\n")
    }

    /**
     * 渲染功能图标
     */
    private func renderFunctionIcons() {
        println("  🗺️ 路线     🎫 预订     🏘️ 生活     💳 卡包\n")
    }

    /**
     * 渲染轮播图
     */
    private func renderBanner() {
        println("┌────────────────────────────────────────────────────┐")
        println("│                                                    │")
        println("│            📸 轮播图展示区                          │")
        println("│                                                    │")
        println("└────────────────────────────────────────────────────┘\n")
    }

    /**
     * 渲染本地生活列表
     */
    private func renderLocalLifeList() {
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        println("  本地生活 (${localLifeList.size} 项)")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")

        for ((index, item) in localLifeList.enumerated()) {
            if (index >= 5) {
                break // 只显示前5项
            }

            println("  ${index + 1}. ${item.name}")
            println("     ${item.category}  |  ${item.getRatingStars()} ${item.rating}  |  📍${item.distance}")
            println("     ${item.tags.join(" · ")}\n")
        }

        if (localLifeList.size > 5) {
            println("  ... 还有 ${localLifeList.size - 5} 项\n")
        }
    }
}

/**
 * 首页演示主函数
 */
public func demoHomePage() {
    println("\n🚀 启动首页演示\n")

    // 创建首页实例
    let home = Home()

    // 渲染首页
    home.render()

    // 模拟用户交互
    println("\n▶️ 模拟用户交互:\n")

    // 1. 点击城市
    home.onCityClick()

    // 2. 搜索
    home.onSearch(keyword: "美食")

    // 3. 点击本地生活项目
    if (home.localLifeList.size > 0) {
        home.onLocalLifeItemClick(home.localLifeList[0])
    }

    // 4. 扫码
    home.onScan()

    // 5. 定位
    home.onLocation()

    // 6. 点击功能图标
    home.onHeadIconClick(index: 0)

    println("\n✅ 首页演示完成\n")
}
