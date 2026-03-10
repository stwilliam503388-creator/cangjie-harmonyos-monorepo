/*
* Copyright (c) 2025 Cangjie Kids App
* 路由导航系统
*/

package common

import ohos.router.*
import pages.*

// ================ 路由管理器 ================

public class Router {
    private static var currentPage: String = "HomePage"

    // 导航到指定页面
    public static func navigateTo(page: String, params: HashMap<String, String>? = None) {
        let url = if (params != None) {
            var query = params.mapValues { "${it.key}=${it.value}" }.join("&")
            "${page}?${query}"
        } else {
            page
        }

        Router.pushUrl(url)
        Router.currentPage = page
    }

    // 推入页面
    public static func pushUrl(url: String) {
        // 使用仓颉路由API
        // router.pushUrl(url)
        LogUtil.info("Navigate to: ${url}")
    }

    // 替换当前页面
    public static func replaceUrl(url: String) {
        // router.replaceUrl(url)
        Router.currentPage = url
        LogUtil.info("Replace to: ${url}")
    }

    // 返回上一页
    public static func back() {
        // router.back()
        LogUtil.info("Navigate back")
    }

    // 返回根页面
    public static func backToRoot() {
        Router.navigateTo("HomePage")
    }

    // 获取当前页面
    public static func getCurrentPage(): String {
        return Router.currentPage
    }
}

// ================ 页面参数管理 ================

public class PageParams {
    private var params: HashMap<String, String> = HashMap<String, String>()

    public func set(key: String, value: String) {
        this.params[key] = value
    }

    public func get(key: String): String {
        return this.params[key] ?? ""
    }

    public func getInt(key: String): Int32 {
        let value = this.get(key)
        return Int32.parse(value)
    }

    public func getBool(key: String): Bool {
        let value = this.get(key)
        return value == "true"
    }

    public func clear() {
        this.params.clear()
    }
}

// ================ 页面栈管理 ================

public class PageStack {
    private var stack: ArrayList<String> = ArrayList<String>()

    public func push(page: String) {
        this.stack.append(page)
    }

    public func pop(): String {
        if (this.stack.size > 0) {
            return this.stack.removeLast()
        }
        return "HomePage"
    }

    public func peek(): String {
        if (this.stack.size > 0) {
            return this.stack[this.stack.size - 1]
        }
        return "HomePage"
    }

    public func size(): Int64 {
        return this.stack.size
    }

    public func clear() {
        this.stack.clear()
    }
}

// ================ 路由配置 ================

public class RouteConfig {
    public var page: String
    public var path: String
    public var title: String
    public var requireAuth: Bool = false

    public init(page: String, path: String, title: String, requireAuth: Bool = false) {
        this.page = page
        this.path = path
        this.title = title
        this.requireAuth = requireAuth
    }
}

// 路由表配置
public val ROUTES: HashMap<String, RouteConfig> = HashMap<String, RouteConfig>()

{
    // 主页
    ROUTES["home"] = RouteConfig(
        "HomePage",
        "/home",
        "首页"
    )

    // 功能模块路由
    ROUTES["calculator"] = RouteConfig(
        "ModulePage",
        "/module/calculator",
        "计算验证"
    )

    ROUTES["canvas"] = RouteConfig(
        "ModulePage",
        "/module/canvas",
        "练字板"
    )

    ROUTES["screentime"] = RouteConfig(
        "ModulePage",
        "/module/screentime",
        "防沉迷"
    )

    ROUTES["gochess"] = RouteConfig(
        "ModulePage",
        "/module/gochess",
        "围棋"
    )

    ROUTES["puzzle"] = RouteConfig(
        "ModulePage",
        "/module/puzzle",
        "七巧板"
    )

    ROUTES["drawing"] = RouteConfig(
        "ModulePage",
        "/module/drawing",
        "绘画板"
    )

    ROUTES["poetry"] = RouteConfig(
        "ModulePage",
        "/module/poetry",
        "古诗文"
    )

    ROUTES["shapes"] = RouteConfig(
        "ModulePage",
        "/module/shapes",
        "几何图形"
    )

    ROUTES["sliding"] = RouteConfig(
        "ModulePage",
        "/module/sliding",
        "华容道"
    )

    ROUTES["datamonitor"] = RouteConfig(
        "ModulePage",
        "/module/datamonitor",
        "流量监控"
    )

    ROUTES["location"] = RouteConfig(
        "ModulePage",
        "/module/location",
        "定位追踪"
    )

    ROUTES["flashcards"] = RouteConfig(
        "ModulePage",
        "/module/flashcards",
        "词语卡片"
    )

    ROUTES["distance"] = RouteConfig(
        "ModulePage",
        "/module/distance",
        "距离报警"
    )

    ROUTES["schulte"] = RouteConfig(
        "ModulePage",
        "/module/schulte",
        "舒尔特方格"
    )

    ROUTES["dice"] = RouteConfig(
        "ModulePage",
        "/module/dice",
        "投掷骰子"
    )

    // 设置页
    ROUTES["settings"] = RouteConfig(
        "SettingsPage",
        "/settings",
        "设置"
    )
}

// ================ 导航辅助函数 ================

public func navigateToModule(moduleId: String) {
    let params = HashMap<String, String>()
    params["moduleId"] = moduleId
    Router.navigateTo("ModulePage", params)
}

public func navigateToSettings() {
    Router.navigateTo("SettingsPage")
}

public func navigateBack() {
    Router.back()
}

public func navigateHome() {
    Router.backToRoot()
}
