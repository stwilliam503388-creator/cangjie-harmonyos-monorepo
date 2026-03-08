/*
 * Copyright (c) 2025
 * 旅行解决方案 - 仓颉版
 * 文件: CommonConstants.cj
 * 说明: 公共常量定义
 */

package common

/**
 * 样式常量
 */
public class StyleConstants {
    public const FULL_WIDTH: string = "100%"
    public const FULL_HEIGHT: string = "100%"
    public const IMAGE_ASPECT_RATIO: Float64 = 16.0 / 9.0
}

/**
 * 断点常量
 */
public class BreakpointConstants {
    public const BREAKPOINT_SM: string = "sm"
    public const BREAKPOINT_MD: string = "md"
    public const BREAKPOINT_LG: string = "lg"
}

/**
 * 日志工具
 */
public class Logger {
    private const TAG: string = "TravelApp"

    public static func info(message: string) {
        println("[INFO] [${TAG}] ${message}")
    }

    public static func error(message: string) {
        println("[ERROR] [${TAG}] ${message}")
    }

    public static func debug(message: string) {
        println("[DEBUG] [${TAG}] ${message}")
    }

    public static func warn(message: string) {
        println("[WARN] [${TAG}] ${message}")
    }
}

/**
 * 路由参数 - 经纬度
 */
public class RouterParamsLatLng {
    public var latitude: Float64
    public var longitude: Float64
    public var localArea: string

    public init(latitude: Float64, longitude: Float64, localArea: string) {
        self.latitude = latitude
        self.longitude = longitude
        self.localArea = localArea
    }
}

/**
 * 本地生活数据模型
 */
public class LocalData {
    public var id: Int64
    public var title: string
    public var description: string
    public var image: string
    public var distance: string
    public var rating: Float64

    public init(id: Int64, title: string, description: string, image: string, distance: string, rating: Float64) {
        self.id = id
        self.title = title
        self.description = description
        self.image = image
        self.distance = distance
        self.rating = rating
    }
}

/**
 * 活动标题模型
 */
public class ActivityTitleModel {
    public var title: string
    public var image: string

    public init(title: string, image: string) {
        self.title = title
        self.image = image
    }
}
