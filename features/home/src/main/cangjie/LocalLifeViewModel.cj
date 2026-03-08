/*
 * Copyright (c) 2025
 * 旅行解决方案 - 仓颉版
 * 文件: LocalLifeViewModel.cj
 * 说明: 本地生活 ViewModel
 */

package home

import std.concurrent.Mutex

/**
 * 本地生活服务类型
 */
public enum ServiceType {
    case ALL       // 全部
    case SCENIC    // 景点
    case FOOD      // 美食
    case SHOPPING  // 购物
    case CULTURE   // 文化
}

/**
 * 本地生活 ViewModel
 */
public class LocalLifeViewModel {
    private var dataList: Array<LocalLifeData> = []
    private var filteredList: Array<LocalLifeData> = []
    private let mutex = Mutex()
    private var isLoading: Bool = false
    private var currentFilter: ServiceType = ServiceType.ALL

    /**
     * 获取本地生活列表
     */
    public func getlocalLifeList(): Array<LocalLifeData> {
        mutex.lock()

        if (dataList.size == 0) {
            dataList = MockLocalLifeData.getLocalLifeList()
            filteredList = dataList
        }

        mutex.unlock()

        return filteredList
    }

    /**
     * 异步获取本地生活列表
     */
    public func fetchLocalLifeList(callback: (Array<LocalLifeData>) -> Unit) {
        if (isLoading) {
            return
        }

        isLoading = true

        // 模拟网络请求延迟
        Thread.sleep(duration: Duration.millisecond * 500)

        let data = getlocalLifeList()
        callback(data)

        isLoading = false
    }

    /**
     * 根据分类筛选
     */
    public func filterByCategory(category: ServiceType) {
        mutex.lock()

        currentFilter = category

        match (category) {
            case ServiceType.ALL => {
                filteredList = dataList
            }
            case ServiceType.SCENIC => {
                filteredList = MockLocalLifeData.filterByCategory(dataList, "景点")
            }
            case ServiceType.FOOD => {
                filteredList = MockLocalLifeData.filterByCategory(dataList, "美食")
            }
            case ServiceType.SHOPPING => {
                filteredList = MockLocalLifeData.filterByCategory(dataList, "购物")
            }
            case ServiceType.CULTURE => {
                filteredList = MockLocalLifeData.filterByCategory(dataList, "文化")
            }
        }

        mutex.unlock()
    }

    /**
     * 按评分排序
     */
    public func sortByRating(descending: Bool) {
        mutex.lock()
        filteredList = MockLocalLifeData.sortByRating(filteredList, descending)
        mutex.unlock()
    }

    /**
     * 按距离排序
     */
    public func sortByDistance() {
        mutex.lock()
        filteredList = MockLocalLifeData.sortByDistance(filteredList)
        mutex.unlock()
    }

    /**
     * 搜索功能
     */
    public func search(keyword: string) {
        mutex.lock()

        if (keyword.size == 0) {
            filteredList = dataList
        } else {
            var result = Array<LocalLifeData>()
            let lowerKeyword = keyword.lower()

            for (item in dataList) {
                let nameMatch = item.name.lower().contains(lowerKeyword)
                let categoryMatch = item.category.lower().contains(lowerKeyword)
                let tagsMatch = item.tags.some { tag => tag.lower().contains(lowerKeyword) }

                if (nameMatch || categoryMatch || tagsMatch) {
                    result.append(item)
                }
            }

            filteredList = result
        }

        mutex.unlock()
    }

    /**
     * 获取数据统计
     */
    public func getStatistics(): HashMap<string, Int64> {
        mutex.lock()

        var stats = HashMap<string, Int64>()

        for (item in dataList) {
            let count = stats.getOrPut(item.category, 0)
            stats[item.category] = count + 1
        }

        mutex.unlock()

        return stats
    }

    /**
     * 刷新数据
     */
    public func refresh() {
        mutex.lock()
        dataList = MockLocalLifeData.getLocalLifeList()
        filterByCategory(currentFilter)
        mutex.unlock()
    }

    /**
     * 获取当前过滤类型
     */
    public func getCurrentFilter(): ServiceType {
        return currentFilter
    }

    /**
     * 获取加载数据数量
     */
    public func getDataCount(): Int64 {
        mutex.lock()
        let count = filteredList.size
        mutex.unlock()
        return count
    }

    /**
     * 根据ID获取数据项
     */
    public func getItemById(id: Int64): LocalLifeData? {
        mutex.lock()

        for (item in filteredList) {
            if (item.id == id) {
                mutex.unlock()
                return item
            }
        }

        mutex.unlock()
        return null
    }

    /**
     * 清空数据
     */
    public func clear() {
        mutex.lock()
        dataList.clear()
        filteredList.clear()
        mutex.unlock()
    }
}

/**
 * 排序类型
 */
public enum SortType {
    case RATING_DESC  // 评分降序
    case RATING_ASC   // 评分升序
    case DISTANCE     // 距离
}

/**
 * 排序管理器
 */
public class SortManager {
    private var currentSort: SortType = SortType.DISTANCE
    private var viewModel: LocalLifeViewModel

    public init(viewModel: LocalLifeViewModel) {
        self.viewModel = viewModel
    }

    /**
     * 执行排序
     */
    public func sort(sortType: SortType) {
        currentSort = sortType

        match (sortType) {
            case SortType.RATING_DESC => {
                viewModel.sortByRating(descending: true)
            }
            case SortType.RATING_ASC => {
                viewModel.sortByRating(descending: false)
            }
            case SortType.DISTANCE => {
                viewModel.sortByDistance()
            }
        }
    }

    /**
     * 获取当前排序类型
     */
    public func getCurrentSort(): SortType {
        return currentSort
    }
}
