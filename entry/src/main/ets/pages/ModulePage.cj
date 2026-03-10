/*
* Copyright (c) 2025 Cangjie Kids App
* 功能模块详情页面
*/

package pages

import ohos.base.*
import ohos.component.*
import ohos.state.*
import common.*
import models.*
import schulte.*
import dice.*
import flashcards.*
import datamonitor.*
import shapes.*
import poetry.*
import calculator.*
import sliding.*
import location.*
import screentime.*
import gochess.*
import drawing.*
import canvas.*
import puzzle.*
import distance.*

@Component
public class ModulePage {
    @State public var moduleId: String = ""
    @State public var moduleInfo: ModuleInfo? = None
    @State public var gameProgress: GameProgress? = None

    public func aboutToAppear() {
        // 从路由参数获取moduleId
        let params = PageParams()
        this.moduleId = params.get("moduleId")

        // 查找模块信息
        for (module in MODULE_LIST) {
            if (module.id == this.moduleId) {
                this.moduleInfo = module
                break
            }
        }

        // 加载游戏进度
        if (this.moduleId != None) {
            this.gameProgress = DataManager.getInstance().getProgress(this.moduleId)
        }
    }

    // 获取模块页面
    @Builder
    public func getModuleContent() {
        return when (this.moduleId) {
            case MODULE_CALCULATOR => this.buildCalculatorModule()
            case MODULE_CANVAS => this.buildCanvasModule()
            case MODULE_SCREENTIME => this.buildScreentimeModule()
            case MODULE_GOCHESS => this.buildGochessModule()
            case MODULE_PUZZLE => this.buildPuzzleModule()
            case MODULE_DRAWING => this.buildDrawingModule()
            case MODULE_POETRY => this.buildPoetryModule()
            case MODULE_SHAPES => this.buildShapesModule()
            case MODULE_SLIDING => this.buildSlidingModule()
            case MODULE_DATAMONITOR => this.buildDatamonitorModule()
            case MODULE_LOCATION => this.buildLocationModule()
            case MODULE_FLASHCARDS => this.buildFlashcardsModule()
            case MODULE_DISTANCE => this.buildDistanceModule()
            case MODULE_SCHULTE => this.buildSchulteModule()
            case MODULE_DICE => this.buildDiceModule()
            case _ => this.buildNotFound()
        }
    }

    // ========== 各模块的具体实现 ==========

    @Builder
    public func buildCalculatorModule() {
        CalculatorModulePage().build()
    }

    @Builder
    public func buildCanvasModule() {
        CanvasModulePage().build()
    }

    @Builder
    public func buildScreentimeModule() {
        ScreentimeModulePage().build()
    }

    @Builder
    public func buildGochessModule() {
        GochessModulePage().build()
    }

    @Builder
    public func buildPuzzleModule() {
        PuzzleModulePage().build()
    }

    @Builder
    public func buildDrawingModule() {
        DrawingModulePage().build()
    }

    @Builder
    public func buildPoetryModule() {
        PoetryModulePage().build()
    }

    @Builder
    public func buildShapesModule() {
        ShapesModulePage().build()
    }

    @Builder
    public func buildSlidingModule() {
        SlidingModulePage().build()
    }

    @Builder
    public func buildDatamonitorModule() {
        DataMonitorModulePage().build()
    }

    @Builder
    public func buildLocationModule() {
        LocationModulePage().build()
    }

    @Builder
    public func buildFlashcardsModule() {
        FlashcardsModulePage().build()
    }

    @Builder
    public func buildDistanceModule() {
        DistanceModulePage().build()
    }

    @Builder
    public func buildSchulteModule() {
        SchulteGridModulePage().build()
    }

    @Builder
    public func buildDiceModule() {
        DiceModulePage().build()
    }

    @Builder
    public func buildNotFound() {
        Column() {
            Text("模块未找到")
                .fontSize(FONT_SIZE_XL)
                .fontWeight(FontWeight.Bold)
                .margin(bottom: 16)

            Text("该功能模块正在开发中...")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#999999")
                .margin(bottom: 24)

            CommonButton(
                text = "返回首页",
                type = ButtonType.Primary,
                size = ButtonSize.Medium
            ) {
                Router.backToRoot()
            }
        }
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
    }

    // ========== 通用组件 ==========

    @Builder
    public func buildCalculatorUI() {
        // 计算器UI实现
        Column() {
            Text("随机算式")
                .fontSize(FONT_SIZE_LG)
                .margin(bottom: 16)

            Text("3 + 5 × 2 = ?")
                .fontSize(FONT_SIZE_XXL)
                .fontWeight(FontWeight.Bold)
                .margin(bottom: 24)

            // 数字键盘
            Grid() {
                ForEach(["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]) { num =>
                    GridItem() {
                        Text(num)
                            .fontSize(FONT_SIZE_XL)
                            .padding(16)
                            .backgroundColor("#FF6B6B")
                            .cornerRadius(RADIUS_MD)
                            .fontColor(Color.White)
                    }
                }
            }
            .columnsTemplate("1fr 1fr 1fr 1fr 1fr")
            .rowsGap(12)
            .columnsGap(12)
        }
    }

    // ========== 页面构建 ==========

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

                Text(this.moduleInfo?.name ?? "功能模块")
                    .fontSize(FONT_SIZE_XL)
                    .fontWeight(FontWeight.Bold)
                    .margin(left: 16)

                Blank()
            }
            .width("100%")
            .padding(16)
            .backgroundColor(Color.White)

            // 模块内容
            this.getModuleContent()
                .layoutWeight(1)
                .padding(16)
        }
        .width("100%")
        .height("100%")
        .backgroundColor("#FAFAFA")
    }
}
