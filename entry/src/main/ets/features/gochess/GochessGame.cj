/*
* Copyright (c) 2025 Cangjie Kids App
* 围棋棋子模块 - Canvas绘制棋盘
*/

package gochess

import ohos.base.*
import ohos.component.*
import ohos.state.*
import ohos.graphics.*
import common.*
import models.*

// ================ 围棋棋子数据模型 ================

public class GoStone {
    public var x: Int32 = 0
    public var y: Int32 = 0
    public var color: String = ""  // "black" or "white"
    public var number: Int32 = 0

    public init() {}
}

public class GoBoard {
    public var size: Int32 = 19  // 19路棋盘
    public var stones: Array<GoStone> = []
    public var currentColor: String = "black"
    public var moveCount: Int32 = 0

    public init() {}

    public func addStone(x: Int32, y: Int32) {
        // 检查位置是否已有棋子
        for (stone in this.stones) {
            if (stone.x == x && stone.y == y) {
                return  // 位置已被占用
            }
        }

        var stone = GoStone()
        stone.x = x
        stone.y = y
        stone.color = this.currentColor
        stone.number = this.moveCount + 1
        this.stones.append(stone)

        this.currentColor = if (this.currentColor == "black") { "white" } else { "black" }
        this.moveCount++
    }

    public func removeStone(x: Int32, y: Int32) {
        var index: Int32 = -1
        for (i in 0..this.stones.size) {
            if (this.stones[i].x == x && this.stones[i].y == y) {
                index = i
                break
            }
        }

        if (index >= 0) {
            this.stones.removeAt(index)
        }
    }

    public func clearBoard() {
        this.stones = []
        this.currentColor = "black"
        this.moveCount = 0
    }
}

// ================ 围棋棋子主组件 ================

@Component
public class GoChessGame {
    @State public var board: GoBoard = GoBoard()
    @State public var selectedX: Int32 = -1
    @State public var selectedY: Int32 = -1
    @State public var showCoordinates: Bool = true
    @State public var boardSize: Int32 = 19

    // 初始化
    public func initGame() {
        this.board = GoBoard()
        this.boardSize = 19
    }

    // 落子
    public func placeStone(x: Int32, y: Int32) {
        this.board.addStone(x, y)
        this.saveProgress()
    }

    // 提子
    public func removeStone() {
        if (this.selectedX >= 0 && this.selectedY >= 0) {
            this.board.removeStone(this.selectedX, this.selectedY)
            this.selectedX = -1
            this.selectedY = -1
        }
    }

    // 清空棋盘
    public func clearBoard() {
        this.board.clearBoard()
        this.selectedX = -1
        this.selectedY = -1
    }

    // 保存进度
    private func saveProgress() {
        let progress = DataManager.getInstance().getProgress(MODULE_GOCHESS)
        progress.playCount = this.board.moveCount
        DataManager.getInstance().updateProgress(MODULE_GOCHESS, progress)
    }

    // 选择棋子
    public func selectStone(x: Int32, y: Int32) {
        if (this.selectedX == x && this.selectedY == y) {
            this.selectedX = -1
            this.selectedY = -1
        } else {
            this.selectedX = x
            this.selectedY = y
        }
    }

    // 检查位置是否有棋子
    public func hasStone(x: Int32, y: Int32): Bool {
        for (stone in this.board.stones) {
            if (stone.x == x && stone.y == y) {
                return true
            }
        }
        return false
    }

    // 获取棋子颜色
    public func getStoneColor(x: Int32, y: Int32): String {
        for (stone in this.board.stones) {
            if (stone.x == x && stone.y == y) {
                return stone.color
            }
        }
        return ""
    }

    // 构建棋盘
    @Builder
    public func buildBoard() {
        Column() {
            // 棋盘标题
            Row() {
                Text("${this.board.size}路棋盘")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#666666")

                Blank()

                Text("第${this.board.moveCount}手")
                    .fontSize(FONT_SIZE_SM)
                    .fontColor("#999999")
            }
            .width("100%")
            .margin(bottom: 12)

            // 棋盘Canvas区域（简化实现，使用Grid模拟）
            this.buildGridBoard()
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建网格棋盘
    @Builder
    public func buildGridBoard() {
        let cellSize = 100 / this.board.size

        Stack() {
            // 棋盘背景
            Column() {
                Blank()
                    .width("100%")
                    .height("100%")
                    .backgroundColor("#DEB887")  // 木色
            }
            .width("100%")
            .aspectRatio(1.0)
            .cornerRadius(RADIUS_MD)

            // 网格线
            this.buildGridLines()

            // 星位（对于19路棋盘）
            if (this.boardSize == 19) {
                this.buildStarPoints()
            }

            // 棋子
            ForEach(this.board.stones) { stone =>
                this.buildStone(stone)
            }

            // 选中标记
            if (this.selectedX >= 0 && this.selectedY >= 0) {
                this.buildSelectionMarker()
            }
        }
        .width("100%")
        .aspectRatio(1.0)
    }

    // 构建网格线
    @Builder
    public func buildGridLines() {
        // 简化实现，实际应使用Canvas绘制
        Column() {
            // 这里应该绘制横线和竖线
            // 暂时使用空实现
            Blank()
                .width("100%")
                .height("100%")
        }
    }

    // 构建星位
    @Builder
    public func buildStarPoints() {
        // 19路棋盘的星位位置
        let starPoints: Array<Array<Int32>> = [
            [3, 3], [3, 9], [3, 15],
            [9, 3], [9, 9], [9, 15],
            [15, 3], [15, 9], [15, 15]
        ]

        let cellSize = 100 / this.board.size

        ForEach(starPoints) { point =>
            Column() {
                Blank()
                    .width(6)
                    .height(6)
                    .backgroundColor("#000000")
                    .cornerRadius(3)
            }
            .position("absolute")
            .left("${point[0] * cellSize + cellSize / 2 - 3}%")
            .top("${point[1] * cellSize + cellSize / 2 - 3}%")
        }
    }

    // 构建棋子
    @Builder
    public func buildStone(stone: GoStone) {
        let cellSize = 100 / this.board.size
        let stoneSize = cellSize * 0.9

        Column() {
            Blank()
                .width("${stoneSize}%")
                .height("${stoneSize}%")
                .backgroundColor(if (stone.color == "black") { "#000000" } else { "#FFFFFF" })
                .cornerRadius(50)
                .border(if (stone.color == "white") { 1 } else { 0 }, "#CCCCCC")
        }
        .position("absolute")
        .left("${stone.x * cellSize + cellSize / 2 - stoneSize / 2}%")
        .top("${stone.y * cellSize + cellSize / 2 - stoneSize / 2}%")
        .shadow(radius = 2)
    }

    // 构建选中标记
    @Builder
    public func buildSelectionMarker() {
        let cellSize = 100 / this.board.size

        Column() {
            Blank()
                .width("${cellSize}%")
                .height("${cellSize}%")
                .border(2, "#FF6B6B")
                .cornerRadius(RADIUS_SM)
        }
        .position("absolute")
        .left("${this.selectedX * cellSize}%")
        .top("${this.selectedY * cellSize}%")
    }

    // 构建控制面板
    @Builder
    public func buildControls() {
        Column() {
            Text("游戏控制")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            // 当前执子
            Row() {
                Text("当前执子")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#333333")

                Blank()

                Row() {
                    Column() {
                        Blank()
                            .width(24)
                            .height(24)
                            .backgroundColor(if (this.board.currentColor == "black") { "#000000" } else { "#FFFFFF" })
                            .cornerRadius(12)
                            .border(if (this.board.currentColor == "white") { 1 } else { 0 }, "#CCCCCC")
                    }
                }
            }
            .width("100%")
            .padding(12)
            .backgroundColor("#F5F5F5")
            .cornerRadius(RADIUS_MD)
            .margin(bottom: 12)

            // 操作按钮
            Row() {
                CommonButton(
                    text = "提子",
                    type = ButtonType.Outline,
                    size = ButtonSize.Medium
                ) {
                    this.removeStone()
                }

                CommonButton(
                    text = "清空",
                    type = ButtonType.Secondary,
                    size = ButtonSize.Medium
                ) {
                    this.clearBoard()
                }
            }
            .justifyContent(FlexAlign.SpaceEvenly)
            .width("100%")
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建信息面板
    @Builder
    public func buildInfo() {
        Column() {
            Row() {
                Column() {
                    Text("${this.board.moveCount}")
                        .fontSize(FONT_SIZE_XL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor("#FF6B6B")

                    Text("总手数")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                }
                .layoutWeight(1)

                Column() {
                    Text("${this.board.stones.size}")
                        .fontSize(FONT_SIZE_XL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor("#FF6B6B")

                    Text("棋子数")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                }
                .layoutWeight(1)
            }
            .width("100%")
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }
}

// ================ 围棋棋子完整页面 ================

@Component
public class GochessModulePage {
    private var game: GoChessGame = GoChessGame()

    public func aboutToAppear() {
        this.game.initGame()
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

                Text("围棋棋子")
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

            // 围棋内容
            Scroll() {
                Column() {
                    // 说明文字
                    Text("点击棋盘落子，学习围棋")
                        .fontSize(FONT_SIZE_MD)
                        .fontColor("#666666")
                        .margin(bottom: 16)

                    // 棋盘
                    this.game.buildBoard()
                        .margin(bottom: 16)

                    // 控制面板
                    this.game.buildControls()
                        .margin(bottom: 16)

                    // 信息面板
                    this.game.buildInfo()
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
