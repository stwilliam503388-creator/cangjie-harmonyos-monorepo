/*
 * Copyright (c) 2025
 * 旅行解决方案 - 仓颉版
 * 文件: HomeData.cj
 * 说明: 首页数据模型
 */

package home

/**
 * 首页头部文本
 */
public let HOME_HEAD_TEXT: Array<string> = [
    "路线",
    "预订",
    "生活",
    "卡包"
]

/**
 * 首页头部图标
 */
public let HOME_HEAD_IMAGE: Array<string> = [
    "app.media.ic_route",
    "app.media.ic_booking",
    "app.media.ic_life",
    "app.media.ic_card"
]

/**
 * 轮播图图片
 */
public let SWIPER_IMAGE: Array<string> = [
    "app.media.banner1",
    "app.media.banner2",
    "app.media.banner3",
    "app.media.banner4"
]

/**
 * 中部轮播图图片
 */
public let MIDDLE_SWIPER_IMAGE: Array<string> = [
    "app.media.middle_banner1",
    "app.media.middle_banner2",
    "app.media.middle_banner3"
]

/**
 * 广告列表
 */
public let ADS_LIST: Array<string> = [
    "app.media.ad1",
    "app.media.ad2",
    "app.media.ad3",
    "app.media.ad4"
]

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

/**
 * 活动标题列表
 */
public let ACTIVITY_TITLE: Array<ActivityTitleModel> = [
    ActivityTitleModel("景点门票", "app.media.ic_ticket"),
    ActivityTitleModel("酒店预订", "app.media.ic_hotel"),
    ActivityTitleModel("美食推荐", "app.media.ic_food"),
    ActivityTitleModel("特产购物", "app.media.ic_shopping"),
    ActivityTitleModel("出行攻略", "app.media.ic_guide"),
    ActivityTitleModel("更多服务", "app.media.ic_more")
]

/**
 * 本地生活数据模型
 */
public class LocalLifeData {
    public var id: Int64
    public var name: string
    public var category: string
    public var rating: Float64
    public var distance: string
    public var image: string
    public var tags: Array<string>
    public var address: string

    public init(
        id: Int64,
        name: string,
        category: string,
        rating: Float64,
        distance: string,
        image: string,
        tags: Array<string>,
        address: string
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.rating = rating
        self.distance = distance
        self.image = image
        self.tags = tags
        self.address = address
    }

    /**
     * 获取星级评分字符串
     */
    public func getRatingStars(): string {
        let fullStars = Int64(rating)
        var result = ""

        for (i in 0..fullStars) {
            result += "★"
        }

        if (rating - fullStars >= 0.5) {
            result += "☆"
        }

        return result
    }
}

/**
 * 通知信息
 */
public let NOTICE_INFO: string = "地铁部分车站已上线自主票务终端，可办理充值、更新等业务，欢迎使用！"
