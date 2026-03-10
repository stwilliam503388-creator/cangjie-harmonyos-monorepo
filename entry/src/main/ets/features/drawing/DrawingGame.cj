/*
* Copyright (c) 2025 Cangjie Kids App
* 绘画板模块 - 自由绘画
*/

package drawing

import ohos.base.*
import ohos.component.*
import ohos.state.*
import ohos.graphics.*
import common.*
import models.*

// ================ 绘画数据模型 ================

public class Stroke {
    public var points: Array<Array<Float64>> = []
    public var color: String = "#000000"
    public var width: Float64 = 2.0

    public init() {}
}

public class DrawingCanvas {
    public var strokes: Array<Stroke> = []
    public var currentColor: String = "#000000"
    public var currentWidth: Float64 = 2.0
    public var isDrawing: Bool = false

    public init() {}

    public func startStroke() {
        var stroke = Stroke()
        stroke.color = this.currentColor
        stroke.width = this.currentWidth
        this.strokes.append(stroke)
        this.isDrawing = true
    }

    public func addPoint(x: Float64, y: Float64) {
        if (this.isDrawing && this.strokes.size > 0) {
            let currentStroke = this.strokes[this.strokes.size - 1]
            currentStroke.points.append([x, y])
        }
    }

    public func endStroke() {
        this.isDrawing = false
    }

    public func clearCanvas() {
        this.strokes = []
    }

    public func undo() {
        if (this.strokes.size > 0) {
            this.strokes.removeAt(this.strokes.size - 1)
        }
    }
}

// ================ 绘画板主组件 ================

@Component
public class DrawingGame {
    @State public var canvas: DrawingCanvas = DrawingCanvas()

    // 颜色列表
    private var colors: Array<String> = [
        "#000000",  // 黑色
        "#FF0000",  // 红色
        "#FFA500",  // 橙色
        "#FFFF00",  // 黄色
        "#00FF00",  // 绿色
        "#00FFFF",  // 青色
        "#0000FF",  // 蓝色
        "#8B00FF",  // 紫色
        "#FFFFFF"   // 白色（橡皮擦）
    ]

    // 初始化
    public func initDrawing() {
        this.canvas = DrawingCanvas()
    }

    // 选择颜色
    public func selectColor(color: String) {
        this.canvas.currentColor = color
        if (color == "#FFFFFF") {
            this.canvas.currentWidth = 10.0  // 橡皮擦更粗
        } else {
            this.canvas.currentWidth = 2.0
        }
    }

    // 清空画布
    public func clearCanvas() {
        this.canvas.clearCanvas()
    }

    // 撤销
    public func undo() {
        this.canvas.undo()
    }

    // 保存画作
    public func saveDrawing() {
        let progress = DataManager.getInstance().getProgress(MODULE_DRAWING)
        progress.playCount++
        DataManager.getInstance().updateProgress(MODULE_DRAWING, progress)
    }

    // 构建画布区域
    @Builder
    public func buildCanvas() {
        Column() {
            Text("绘画区域")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            // 画布（简化实现）
            Column() {
                if (this.canvas.strokes.size > 0) {
                    Text("已绘制${this.canvas.strokes.size}笔")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                } else {
                    Text("在此处绘画")
                        .fontSize(FONT_SIZE_MD)
                        .fontColor("#CCCCCC")
                }
            }
            .width("100%")
            .height(400)
            .backgroundColor("#FFFFFF")
            .cornerRadius(RADIUS_MD)
            .border(2, "#E0E0E0")
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建颜色选择器
    @Builder
    public func buildColorPicker() {
        Column() {
            Text("颜色选择")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            Row() {
                ForEach(this.colors) { color =>
                    this.buildColorButton(color)
                }
            }
            .wrap(Arithmetic.Wrap)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建颜色按钮
    @Builder
    public func buildColorButton(color: String) {
        Column() {
            Blank()
                .width(36)
                .height(36)
                .backgroundColor(color)
                .cornerRadius(18)
                .border(if (this.canvas.currentColor == color) { 3 } else { 1 }, "#333333")
        }
        .margin(right: 8)
        .margin(bottom: 8)
        .onClick {
            this.selectColor(color)
        }
    }

    // 构建工具栏
    @Builder
    public func buildToolbar() {
        Column() {
            Text("工具栏")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            Row() {
                CommonButton(
                    text = "撤销",
                    type = ButtonType.Outline,
                    size = ButtonSize.Small
                ) {
                    this.undo()
                }

                CommonButton(
                    text = "清空",
                    type = ButtonType.Outline,
                    size = ButtonSize.Small
                ) {
                    this.clearCanvas()
                }

                CommonButton(
                    text = "保存",
                    type = ButtonType.Primary,
                    size = ButtonSize.Small
                ) {
                    this.saveDrawing()
                }
            }
            .justifyContent(FlexAlign.SpaceEvenly)
            .width("100%")
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }
}

// ================ 绘画板完整页面 ================

@Component
public class DrawingModulePage {
    private var game: DrawingGame = DrawingGame()

    public func aboutToAppear() {
        this.game.initDrawing()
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

                Text("绘画板")
                    .fontSize(FONT_SIZE_XL)
                    .fontWeight(FontWeight.Bold)
                    .margin(left: 16)

                Blank()

                Image("icon_save")
                    .width(24)
                    .height(24)
            }
            .width("100%")
            .padding(16)
            .backgroundColor(Color.White)

            // 绘画内容
            Scroll() {
                Column() {
                    // 说明文字
                    Text("自由绘画，释放创意")
                        .fontSize(FONT_SIZE_MD)
                        .fontColor("#666666")
                        .margin(bottom: 16)

                    // 画布
                    this.game.buildCanvas()
                        .margin(bottom: 16)

                    // 颜色选择器
                    this.game.buildColorPicker()
                        .margin(bottom: 16)

                    // 工具栏
                    this.game.buildToolbar()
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
