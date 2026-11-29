/*
* Copyright (c) 2025 Cangjie Kids App
* 主页面 - 展示所有功能模块
*/

package pages

import ohos.base.*
import ohos.component.*
import ohos.state.*
import common.*
import models.*

@Component
public class HomePage {
    @State public var selectedCategory: String = "all"
    @State public var searchQuery: String = ""
    @State public var moduleList: Array<ModuleInfo> = MODULE_LIST

    // 获取过滤后的模块列表
    public func getFilteredModules(): Array<ModuleInfo> {
        var filtered = this.moduleList

        // 按分类过滤
        if (this.selectedCategory != "all") {
            filtered = filtered.filter { it.category == this.selectedCategory }
        }

        // 按搜索关键词过滤
        if (this.searchQuery.size > 0) {
            let query = this.searchQuery.toLowerCase()
            filtered = filtered.filter {
                it.name.toLowerCase().contains(query) ||
                it.description.toLowerCase().contains(query)
            }
        }

        return filtered
    }

    // 构建分类标签
    @Builder
    public func buildCategoryTab(name: String, icon: String, categoryId: String) {
        Column() {
            Image(icon)
                .width(24)
                .height(24)
            Text(name)
                .fontSize(FONT_SIZE_XS)
                .margin(top: 4)
        }
        .padding(12)
        .backgroundColor(this.selectedCategory == categoryId ? "#FF6B6B" : "#F5F5F5")
        .cornerRadius(RADIUS_MD)
        .onClick {
            this.selectedCategory = categoryId
        }
    }

    // 构建模块卡片
    @Builder
    public func buildModuleCard(module: ModuleInfo) {
        Column() {
            // 图标
            Image(module.icon)
                .width(60)
                .height(60)
                .cornerRadius(RADIUS_LG)

            Blank()

            // 标题
            Text(module.name)
                .fontSize(FONT_SIZE_MD)
                .fontWeight(FontWeight.Bold)
                .margin(bottom: 4)

            // 描述
            Text(module.description)
                .fontSize(FONT_SIZE_XS)
                .fontColor("#999999")
                .lineLimit(2)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
        .width("100%")
        .aspectRatio(1.0)
        .shadow(radius: ELEVATION_SM)
        .onClick {
            this.navigateToModule(module.id)
        }
    }

    // 导航到模块页面
    public func navigateToModule(moduleId: String) {
        // 根据模块ID导航到对应的功能页面
        Router.pushUrl("pages/ModulePage?moduleId=${moduleId}")
    }

    // 构建页面
    public func build() {
        Column() {
            // 顶部标题栏
            Row() {
                Text("仓颉儿童教育")
                    .fontSize(FONT_SIZE_XL)
                    .fontWeight(FontWeight.Bold)

                Blank()

                // 设置按钮
                Image("icon_settings")
                    .width(24)
                    .height(24)
                    .onClick {
                        Router.pushUrl("pages/SettingsPage")
                    }
            }
            .width("100%")
            .padding(16)

            // 搜索框
            Row() {
                Image("icon_search")
                    .width(20)
                    .height(20)
                    .margin(right: 8)

                TextInput(this.searchQuery)
                    .placeholder("搜索功能模块...")
                    .onChange { value =>
                        this.searchQuery = value
                    }
            }
            .width("100%")
            .padding(12)
            .backgroundColor("#F5F5F5")
            .cornerRadius(RADIUS_MD)
            .margin(bottom: 16)

            // 分类标签
            Row() {
                this.buildCategoryTab("全部", "icon_all", "all")
                this.buildCategoryTab("益智游戏", "icon_games", CATEGORY_GAMES)
                this.buildCategoryTab("创意工具", "icon_creativity", CATEGORY_CREATIVITY)
                this.buildCategoryTab("安全防护", "icon_safety", CATEGORY_SAFETY)
            }
            .width("100%")
            .margin(bottom: 16)

            // 模块网格
            Grid() {
                ForEach(this.getFilteredModules()) { module =>
                    GridItem() {
                        this.buildModuleCard(module)
                    }
                }
            }
            .columnsTemplate("1fr 1fr 1fr 1fr")  // 4列
            .rowsGap(16)
            .columnsGap(16)
            .padding(16)

            Blank()
        }
        .width("100%")
        .height("100%")
        .backgroundColor("#FAFAFA")
    }
}
