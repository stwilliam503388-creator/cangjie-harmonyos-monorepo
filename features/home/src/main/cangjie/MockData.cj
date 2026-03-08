/*
 * Copyright (c) 2025
 * 旅行解决方案 - 仓颉版
 * 文件: MockData.cj
 * 说明: 模拟数据
 */

package home

/**
 * 本地生活模拟数据
 */
public class MockLocalLifeData {
    /**
     * 获取本地生活列表
     */
    public static func getLocalLifeList(): Array<LocalLifeData> {
        return [
            LocalLifeData(
                id: 1,
                name: "故宫博物院",
                category: "景点",
                rating: 4.8,
                distance: "2.3km",
                image: "app.media.forbidden_city",
                tags: ["历史", "文化", "5A景区"],
                address: "北京市东城区景山前街4号"
            ),
            LocalLifeData(
                id: 2,
                name: "王府井步行街",
                category: "购物",
                rating: 4.6,
                distance: "1.5km",
                image: "app.media.wangfujing",
                tags: ["购物", "美食", "步行街"],
                address: "北京市东城区王府井大街"
            ),
            LocalLifeData(
                id: 3,
                name: "全聚德烤鸭店",
                category: "美食",
                rating: 4.7,
                distance: "0.8km",
                image: "app.media.quanjude",
                tags: ["烤鸭", "老字号", "特色菜"],
                address: "北京市东城区前门大街30号"
            ),
            LocalLifeData(
                id: 4,
                name: "国家大剧院",
                category: "文化",
                rating: 4.9,
                distance: "3.2km",
                image: "app.media.theater",
                tags: ["演出", "展览", "建筑"],
                address: "北京市西城区西长安街2号"
            ),
            LocalLifeData(
                id: 5,
                name: "天坛公园",
                category: "景点",
                rating: 4.8,
                distance: "4.1km",
                image: "app.media.tiantan",
                tags: ["历史", "建筑", "5A景区"],
                address: "北京市东城区天坛东里甲1号"
            ),
            LocalLifeData(
                id: 6,
                name: "三里屯太古里",
                category: "购物",
                rating: 4.5,
                distance: "5.6km",
                image: "app.media.sanlitun",
                tags: ["购物", "时尚", "夜生活"],
                address: "北京市朝阳区三里屯路19号"
            ),
            LocalLifeData(
                id: 7,
                name: "老北京炸酱面",
                category: "美食",
                rating: 4.4,
                distance: "0.5km",
                image: "app.media.noodles",
                tags: ["面食", "老北京", "实惠"],
                address: "北京市东城区南锣鼓巷"
            ),
            LocalLifeData(
                id: 8,
                name: "798艺术区",
                category: "文化",
                rating: 4.6,
                distance: "8.2km",
                image: "app.media.art798",
                tags: ["艺术", "展览", "文创"],
                address: "北京市朝阳区酒仙桥路4号"
            )
        ]
    }

    /**
     * 根据分类筛选
     */
    public static func filterByCategory(list: Array<LocalLifeData>, category: string): Array<LocalLifeData> {
        var result = Array<LocalLifeData>()

        for (item in list) {
            if (item.category == category) {
                result.append(item)
            }
        }

        return result
    }

    /**
     * 根据评分排序
     */
    public static func sortByRating(list: Array<LocalLifeData>, descending: Bool): Array<LocalLifeData> {
        var sorted = list
        sorted.sort { (a, b) =>
            if (descending) {
                a.rating > b.rating
            } else {
                a.rating < b.rating
            }
        }
        return sorted
    }

    /**
     * 根据距离排序
     */
    public static func sortByDistance(list: Array<LocalLifeData>): Array<LocalLifeData> {
        var sorted = list
        sorted.sort { (a, b) =>
            // 提取数字并比较
            let distA = extractDistanceNumber(a.distance)
            let distB = extractDistanceNumber(b.distance)
            distA < distB
        }
        return sorted
    }

    /**
     * 从距离字符串中提取数字
     */
    private static func extractDistanceNumber(distance: string): Float64 {
        var numberStr = ""
        for (char in distance) {
            if (char >= '0' && char <= '9' || char == '.') {
                numberStr += char
            } else if (char == 'k' && numberStr.size > 0) {
                break
            }
        }

        if (numberStr.size == 0) {
            return 99999.0
        }

        return Float64.parse(numberStr) ?? 99999.0
    }
}
