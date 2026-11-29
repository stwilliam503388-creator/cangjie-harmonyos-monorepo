/*
* Copyright (c) 2025 Cangjie Kids App
* 几何图形绘制模块 - Canvas绘图
*/

package shapes

import ohos.base.*
import ohos.component.*
import ohos.state.*
import ohos.graphics.*
import common.*
import models.*

// ================ 图形类型定义 ================

public enum ShapeType {
    Circle = "圆形"
    Square = "正方形"
    Rectangle = "长方形"
    Triangle = "三角形"
    Star = "星形"
    Heart = "心形"
    Oval = "椭圆"
    Pentagon = "五边形"
    Hexagon = "六边形"
    Diamond = "菱形"
}

// ================ 几何图形主组件 ================

@Component
public class ShapesGame {
    @State public var selectedShape: ShapeType = ShapeType.Circle
    @State public var fillColor: String = "#FF6B6B"
    @State public var strokeColor: String = "#333333"
    @State public var strokeWidth: Int32 = 2
    @State public var isFilled: Bool = true
    @State public var shapeCount: Int32 = 0

    // 可用颜色列表
    private var colors: Array<String> = [
        "#FF6B6B",  // 红色
        "#4CAF50",  // 绿色
        "#2196F3",  // 蓝色
        "#FFC107",  // 黄色
        "#9C27B0",  // 紫色
        "#FF5722",  // 橙色
        "#00BCD4",  // 青色
        "#795548"   // 棕色
    ]

    // 图形列表
    private var shapes: Array<ShapeType> = [
        ShapeType.Circle,
        ShapeType.Square,
        ShapeType.Rectangle,
        ShapeType.Triangle,
        ShapeType.Star,
        ShapeType.Heart,
        ShapeType.Oval,
        ShapeType.Pentagon,
        ShapeType.Hexagon,
        ShapeType.Diamond
    ]

    // 选择图形
    public func selectShape(shape: ShapeType) {
        this.selectedShape = shape
        this.shapeCount++
        this.saveProgress()
    }

    // 选择颜色
    public func selectColor(color: String) {
        this.fillColor = color
    }

    // 切换填充模式
    public func toggleFill() {
        this.isFilled = !this.isFilled
    }

    // 保存进度
    private func saveProgress() {
        let progress = DataManager.getInstance().getProgress(MODULE_SHAPES)
        progress.playCount = this.shapeCount
        DataManager.getInstance().updateProgress(MODULE_SHAPES, progress)
    }

    // 获取图形中文名称
    public func getShapeName(shape: ShapeType): String {
        return when (shape) {
            case ShapeType.Circle => "圆形"
            case ShapeType.Square => "正方形"
            case ShapeType.Rectangle => "长方形"
            case ShapeType.Triangle => "三角形"
            case ShapeType.Star => "星形"
            case ShapeType.Heart => "心形"
            case ShapeType.Oval => "椭圆"
            case ShapeType.Pentagon => "五边形"
            case ShapeType.Hexagon => "六边形"
            case ShapeType.Diamond => "菱形"
            case _ => "未知"
        }
    }

    // 构建图形选择器
    @Builder
    public func buildShapeSelector() {
        Column() {
            Text("选择图形")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            // 图形网格
            Grid() {
                ForEach(this.shapes) { shape =>
                    GridItem() {
                        Column() {
                            // 简化的图形图标（使用文本符号）
                            Text(this.getShapeIcon(shape))
                                .fontSize(40)
                                .fontColor(if (this.selectedShape == shape) { this.fillColor } else { "#CCCCCC" })
                                .padding(12)
                                .backgroundColor(if (this.selectedShape == shape) { "#FFF5F5" } else { "#FAFAFA" })
                                .cornerRadius(RADIUS_MD)
                                .border(if (this.selectedShape == shape) { 2 } else { 0 }, this.fillColor)

                            Text(this.getShapeName(shape))
                                .fontSize(FONT_SIZE_XS)
                                .fontColor("#666666")
                                .margin(top: 4)
                        }
                        .alignItems(HorizontalAlign.Center)
                        .onClick {
                            this.selectShape(shape)
                        }
                    }
                }
            }
            .columnsTemplate("1fr 1fr 1fr 1fr 1fr")
            .rowsGap(12)
            .columnsGap(12)
            .width("100%")
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 获取图形图标
    private func getShapeIcon(shape: ShapeType): String {
        return when (shape) {
            case ShapeType.Circle => "●"
            case ShapeType.Square => "■"
            case ShapeType.Rectangle => "▬"
            case ShapeType.Triangle => "▲"
            case ShapeType.Star => "★"
            case ShapeType.Heart => "♥"
            case ShapeType.Oval => "⬬"
            case ShapeType.Pentagon => "⬠"
            case ShapeType.Hexagon => "⬡"
            case ShapeType.Diamond => "◆"
            case _ => "?"
        }
    }

    // 构建颜色选择器
    @Builder
    public func buildColorSelector() {
        Column() {
            Text("选择颜色")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            Row() {
                ForEach(this.colors) { color =>
                    Column() {
                        Blank()
                            .width(36)
                            .height(36)
                            .backgroundColor(color)
                            .cornerRadius(18)
                            .border(if (this.fillColor == color) { 3 } else { 0 }, "#333333")
                    }
                    .onClick {
                        this.selectColor(color)
                    }
                    .margin(right: 8)
                }
            }
            .justifyContent(FlexAlign.Start)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建画布区域
    @Builder
    public func buildCanvas() {
        Column() {
            Text("图形预览")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            // 画布容器
            Column() {
                // 绘制图形
                this.drawShape()
            }
            .width("100%")
            .height(300)
            .backgroundColor("#FAFAFA")
            .cornerRadius(RADIUS_MD)
            .border(2, "#E0E0E0")
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)

            // 图形信息
            Text(this.getShapeName(this.selectedShape))
                .fontSize(FONT_SIZE_LG)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.fillColor)
                .margin(top: 16)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 绘制图形
    @Builder
    public func drawShape() {
        // 简化实现，使用文本和样式模拟图形
        // 实际项目中应使用Canvas API绘制
        let size = 150
        let icon = this.getShapeIcon(this.selectedShape)

        Column() {
            Text(icon)
                .fontSize(size)
                .fontColor(this.fillColor)
                .opacity(if (this.isFilled) { 1.0 } else { 0.3 })
                .rotation(0)
                .animation(duration = 300, curve = Curve.EaseInOut)
        }
        .width(size)
        .height(size)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
    }

    // 构建控制面板
    @Builder
    public func buildControls() {
        Column() {
            // 填充模式切换
            Row() {
                Text("填充模式")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#666666")

                Blank()

                Row() {
                    Text(if (this.isFilled) { "开启" } else { "关闭" })
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#FFFFFF")
                        .padding(left: 12, right: 12, top: 6, bottom: 6)
                        .backgroundColor(if (this.isFilled) { "#4CAF50" } else { "#9E9E9E" })
                        .cornerRadius(RADIUS_SM)
                }
                .onClick {
                    this.toggleFill()
                }
            }
            .width("100%")
            .padding(12)
            .backgroundColor("#F5F5F5")
            .cornerRadius(RADIUS_MD)

            // 统计信息
            Text("已绘制 ${this.shapeCount} 个图形")
                .fontSize(FONT_SIZE_SM)
                .fontColor("#999999")
                .margin(top: 12)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建图形说明
    @Builder
    public func buildShapeInfo() {
        let description = this.getShapeDescription()

        Column() {
            Text("图形介绍")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 8)

            Text(description)
                .fontSize(FONT_SIZE_SM)
                .fontColor("#333333")
                .lineHeight(20)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 获取图形描述
    private func getShapeDescription(): String {
        return when (this.selectedShape) {
            case ShapeType.Circle => "圆形：所有点到圆心的距离都相等。自然界中有很多圆形的东西，比如太阳、月亮、车轮等。"
            case ShapeType.Square => "正方形：四条边长度相等，四个角都是直角。正方形是很常见的图形，比如窗户、地板砖等。"
            case ShapeType.Rectangle => "长方形：对边平行且相等，四个角都是直角。门、书本、手机屏幕都是长方形的。"
            case ShapeType.Triangle => "三角形：有三条边和三个角。三角形很稳定，所以很多桥和屋顶都使用三角形结构。"
            case ShapeType.Star => "星形：像天上的星星一样，有多个尖角。星星在夜空中闪闪发光，非常美丽。"
            case ShapeType.Heart => "心形：象征爱和温暖的形状。我们用爱心表达对他人的关心和喜爱。"
            case ShapeType.Oval => "椭圆：像压扁的圆形，有两个焦点。鸡蛋、橄榄球的形状都是椭圆。"
            case ShapeType.Pentagon => "五边形：有五条边和五个角。五边形在自然界和建筑中都很常见。"
            case ShapeType.Hexagon => "六边形：有六条边和六个角。蜂巢就是由很多六边形组成的，结构非常稳固。"
            case ShapeType.Diamond => "菱形：四条边长度相等，对角线互相垂直。扑克牌中的方块就是菱形。"
            case _ => ""
        }
    }
}

// ================ 几何图形完整页面 ================

@Component
public class ShapesModulePage {
    private var game: ShapesGame = ShapesGame()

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

                Text("几何图形")
                    .fontSize(FONT_SIZE_XL)
                    .fontWeight(FontWeight.Bold)
                    .margin(left: 16)

                Blank()

                Image("icon_help")
                    .width(24)
                    .height(24)
            }
            .width("100%")
            .padding(16)
            .backgroundColor(Color.White)

            // 游戏内容
            Scroll() {
                Column() {
                    // 说明文字
                    Text("选择图形和颜色，学习几何知识")
                        .fontSize(FONT_SIZE_MD)
                        .fontColor("#666666")
                        .margin(bottom: 16)

                    // 图形选择器
                    this.game.buildShapeSelector()
                        .margin(bottom: 16)

                    // 颜色选择器
                    this.game.buildColorSelector()
                        .margin(bottom: 16)

                    // 画布区域
                    this.game.buildCanvas()
                        .margin(bottom: 16)

                    // 控制面板
                    this.game.buildControls()
                        .margin(bottom: 16)

                    // 图形说明
                    this.game.buildShapeInfo()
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
