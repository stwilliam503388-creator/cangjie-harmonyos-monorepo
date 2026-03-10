/*
* Copyright (c) 2025 Cangjie Kids App
* 华容道模块 - 经典滑块拼图游戏
*/

package sliding

import ohos.base.*
import ohos.component.*
import ohos.state.*
import common.*
import models.*

// ================ 滑块数据模型 ================

public class Block {
    public var id: Int32 = 0
    public var name: String = ""
    public var width: Int32 = 1  // 占几列
    public var height: Int32 = 1  // 占几行
    public var x: Int32 = 0  // 列位置（0-3）
    public var y: Int32 = 0  // 行位置（0-4）
    public var color: String = ""
    public var type: String = ""  // "caocao", "guanyu", "zhangfei", "zhaoyun", "machao", "huangzhong", "soldier"

    public init() {}

    public func getArea(): Int32 {
        return this.width * this.height
    }
}

// ================ 华容道主组件 ================

@Component
public class SlidingGame {
    @State public var blocks: Array<Block> = []
    @State public var selectedBlock: Block? = None
    @State public var moveCount: Int32 = 0
    @State public var startTime: Int64 = 0
    @State public var endTime: Int64 = 0
    @State public var isCompleted: Bool = false
    @State public var bestMoves: Int32 = 0
    @State public var bestTime: Int64 = 0

    // 棋盘尺寸：4列 x 5行
    private var cols: Int32 = 4
    private var rows: Int32 = 5

    // 初始化游戏
    public func initGame() {
        this.loadProgress()
        this.resetGame()
    }

    // 加载进度
    private func loadProgress() {
        let progress = DataManager.getInstance().getProgress(MODULE_SLIDING)
        this.bestMoves = progress.bestScore
        this.bestTime = progress.playCount
    }

    // 重置游戏
    public func resetGame() {
        this.blocks = this.createInitialBlocks()
        this.moveCount = 0
        this.startTime = TimeUtil.currentTimeMillis()
        this.endTime = 0
        this.isCompleted = false
        this.selectedBlock = None
    }

    // 创建初始滑块布局（横刀立马布局）
    private func createInitialBlocks(): Array<Block> {
        return [
            // 曹操（2x2）
            this.createBlock(1, "曹操", 2, 2, 1, 0, "#FF6B6B", "caocao"),
            // 五虎上将（1x2竖直）
            this.createBlock(2, "张飞", 1, 2, 0, 0, "#4CAF50", "zhangfei"),
            this.createBlock(3, "赵云", 1, 2, 3, 0, "#2196F3", "zhaoyun"),
            this.createBlock(4, "马超", 1, 2, 0, 2, "#FFC107", "machao"),
            this.createBlock(5, "黄忠", 1, 2, 3, 2, "#9C27B0", "huangzhong"),
            // 关羽（2x1横向）
            this.createBlock(6, "关羽", 2, 1, 1, 2, "#FF5722", "guanyu"),
            // 小兵（1x1）
            this.createBlock(7, "兵", 1, 1, 0, 4, "#795548", "soldier"),
            this.createBlock(8, "兵", 1, 1, 1, 3, "#795548", "soldier"),
            this.createBlock(9, "兵", 1, 1, 2, 3, "#795548", "soldier"),
            this.createBlock(10, "兵", 1, 1, 3, 4, "#795548", "soldier")
        ]
    }

    // 创建滑块
    private func createBlock(
        id: Int32,
        name: String,
        width: Int32,
        height: Int32,
        x: Int32,
        y: Int32,
        color: String,
        type: String
    ): Block {
        var block = Block()
        block.id = id
        block.name = name
        block.width = width
        block.height = height
        block.x = x
        block.y = y
        block.color = color
        block.type = type
        return block
    }

    // 选择滑块
    public func selectBlock(block: Block) {
        if (this.isCompleted) {
            return
        }
        this.selectedBlock = block
    }

    // 移动滑块
    public func moveBlock(direction: String): Bool {
        if (this.selectedBlock == None || this.isCompleted) {
            return false
        }

        let block = this.selectedBlock!
        let newX = block.x
        let newY = block.y

        // 根据方向计算新位置
        if (direction == "up") {
            newY = block.y - 1
        } else if (direction == "down") {
            newY = block.y + 1
        } else if (direction == "left") {
            newX = block.x - 1
        } else if (direction == "right") {
            newX = block.x + 1
        } else {
            return false
        }

        // 检查是否可以移动
        if (this.canMoveTo(block, newX, newY)) {
            block.x = newX
            block.y = newY
            this.moveCount++
            this.checkCompletion()
            return true
        }

        return false
    }

    // 检查是否可以移动到指定位置
    private func canMoveTo(block: Block, newX: Int32, newY: Int32): Bool {
        // 检查边界
        if (newX < 0 || newY < 0 || newX + block.width > this.cols || newY + block.height > this.rows) {
            return false
        }

        // 检查是否与其他滑块重叠
        for (other in this.blocks) {
            if (other.id != block.id && this.isOverlapping(newX, newY, block.width, block.height, other)) {
                return false
            }
        }

        return true
    }

    // 检查两个滑块是否重叠
    private func isOverlapping(
        x1: Int32,
        y1: Int32,
        w1: Int32,
        h1: Int32,
        block2: Block
    ): Bool {
        let x2 = block2.x
        let y2 = block2.y
        let w2 = block2.width
        let h2 = block2.height

        return !(x1 + w1 <= x2 || x2 + w2 <= x1 || y1 + h1 <= y2 || y2 + h2 <= y1)
    }

    // 检查是否完成（曹操到达底部出口）
    private func checkCompletion() {
        for (block in this.blocks) {
            if (block.type == "caocao" && block.x == 1 && block.y == 3) {
                this.isCompleted = true
                this.endTime = TimeUtil.currentTimeMillis()
                this.saveBestScore()
                break
            }
        }
    }

    // 保存最佳成绩
    private func saveBestScore() {
        let progress = DataManager.getInstance().getProgress(MODULE_SLIDING)

        if (this.bestMoves == 0 || this.moveCount < this.bestMoves) {
            this.bestMoves = this.moveCount
            progress.bestScore = this.bestMoves
        }

        let duration = this.endTime - this.startTime
        if (this.bestTime == 0 || duration < this.bestTime) {
            this.bestTime = duration
            progress.playCount = this.bestTime
        }

        DataManager.getInstance().updateProgress(MODULE_SLIDING, progress)
    }

    // 获取游戏时长
    public func getDuration(): Int64 {
        if (this.isCompleted) {
            return this.endTime - this.startTime
        } else {
            return TimeUtil.currentTimeMillis() - this.startTime
        }
    }

    // 获取选中滑块的可移动方向
    public func getAvailableDirections(): Array<String> {
        if (this.selectedBlock == None) {
            return []
        }

        var directions: Array<String> = []
        let block = this.selectedBlock!

        if (this.canMoveTo(block, block.x, block.y - 1)) {
            directions.append("up")
        }
        if (this.canMoveTo(block, block.x, block.y + 1)) {
            directions.append("down")
        }
        if (this.canMoveTo(block, block.x - 1, block.y)) {
            directions.append("left")
        }
        if (this.canMoveTo(block, block.x + 1, block.y)) {
            directions.append("right")
        }

        return directions
    }

    // 构建游戏棋盘
    @Builder
    public func buildGameBoard() {
        Column() {
            // 顶部出口标记
            Text("▼ 出口")
                .fontSize(FONT_SIZE_SM)
                .fontColor("#999999")
                .margin(bottom: 8)

            // 棋盘
            Stack() {
                // 背景网格
                this.buildGridBackground()

                // 滑块
                ForEach(this.blocks) { block =>
                    this.buildBlock(block)
                }
            }
            .width("100%")
            .aspectRatio(0.8)  // 4列 x 5行
            .backgroundColor("#E0E0E0")
            .padding(8)
            .cornerRadius(RADIUS_MD)

            // 底部说明
            Text("点击滑块选中，使用方向按钮移动")
                .fontSize(FONT_SIZE_SM)
                .fontColor("#999999")
                .margin(top: 8)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建网格背景
    @Builder
    public func buildGridBackground() {
        Grid() {
            ForEach(Array<Int32>(range: [0, this.cols * this.rows])) { i =>
                GridItem() {
                    Blank()
                        .width("100%")
                        .height("100%")
                        .backgroundColor("#F5F5F5")
                        .border(1, "#CCCCCC")
                }
            }
        }
        .columnsTemplate("1fr 1fr 1fr 1fr")
        .rowsTemplate("1fr 1fr 1fr 1fr 1fr")
        .rowsGap(4)
        .columnsGap(4)
        .width("100%")
        .height("100%")
    }

    // 构建滑块
    @Builder
    public func buildBlock(block: Block) {
        let unitWidth = 100 / this.cols  // 每列的百分比宽度
        let unitHeight = 100 / this.rows  // 每行的百分比高度

        Column() {
            Text(block.name)
                .fontSize(if (block.width == 2 && block.height == 2) { FONT_SIZE_XL } else if (block.width == 2 || block.height == 2) { FONT_SIZE_MD } else { FONT_SIZE_SM })
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)
        }
        .width("${unitWidth * block.width}%")
        .height("${unitHeight * block.height}%")
        .position("absolute")
        .left("${block.x * unitWidth}%")
        .top("${block.y * unitHeight}%")
        .backgroundColor(block.color)
        .cornerRadius(RADIUS_SM)
        .border(if (this.selectedBlock?.id == block.id) { 3 } else { 0 }, "#333333")
        .margin(2)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .onClick {
            this.selectBlock(block)
        }
    }

    // 构建控制面板
    @Builder
    public func buildControls() {
        Column() {
            // 方向控制
            Text("移动方向")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            // 方向按钮
            Column() {
                // 上
                Row() {
                    Blank()
                    this.buildDirectionButton("up", "↑")
                    Blank()
                }
                .margin(bottom: 8)

                // 左右
                Row() {
                    this.buildDirectionButton("left", "←")
                    Blank()
                    this.buildDirectionButton("right", "→")
                }
                .margin(bottom: 8)

                // 下
                Row() {
                    Blank()
                    this.buildDirectionButton("down", "↓")
                    Blank()
                }
            }
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建方向按钮
    @Builder
    public func buildDirectionButton(direction: String, icon: String) {
        let available = this.getAvailableDirections()
        let enabled = available.contains(direction)

        Column() {
            Text(icon)
                .fontSize(FONT_SIZE_XL)
                .fontWeight(FontWeight.Bold)
                .fontColor(if (enabled) { "#FFFFFF" } else { "#CCCCCC" })
                .padding(12)
        }
        .width(60)
        .height(60)
        .backgroundColor(if (enabled) { "#FF6B6B" } else { "#E0E0E0" })
        .cornerRadius(RADIUS_MD)
        .onClick {
            if (enabled) {
                this.moveBlock(direction: direction)
            }
        }
    }

    // 构建统计信息
    @Builder
    public func buildStatistics() {
        Column() {
            Row() {
                Column() {
                    Text("${this.moveCount}")
                        .fontSize(FONT_SIZE_XL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor("#FF6B6B")

                    Text("移动次数")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                }
                .layoutWeight(1)

                Column() {
                    Text(TimeUtil.formatDuration(this.getDuration()))
                        .fontSize(FONT_SIZE_MD)
                        .fontWeight(FontWeight.Bold)
                        .fontColor("#FF6B6B")

                    Text("用时")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                }
                .layoutWeight(1)
            }
            .width("100%")

            if (this.isCompleted) {
                DividerLine()
                    .margin(top: 12, bottom: 12)

                Text("🎉 恭喜通关！")
                    .fontSize(FONT_SIZE_MD)
                    .fontWeight(FontWeight.Bold)
                    .fontColor("#4CAF50")
            }
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建操作按钮
    @Builder
    public func buildActions() {
        Row() {
            CommonButton(
                text = "重新开始",
                type = ButtonType.Outline,
                size = ButtonSize.Medium
            ) {
                this.resetGame()
            }

            CommonButton(
                text = "返回",
                type = ButtonType.Secondary,
                size = ButtonSize.Medium
            ) {
                Router.back()
            }
        }
        .justifyContent(FlexAlign.SpaceEvenly)
        .width("100%")
        .padding(16)
    }
}

// ================ 华容道完整页面 ================

@Component
public class SlidingModulePage {
    private var game: SlidingGame = SlidingGame()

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

                Text("华容道")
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
                    Text("移动滑块，帮助曹操逃出生天")
                        .fontSize(FONT_SIZE_MD)
                        .fontColor("#666666")
                        .margin(bottom: 16)

                    // 统计信息
                    this.game.buildStatistics()
                        .margin(bottom: 16)

                    // 游戏棋盘
                    this.game.buildGameBoard()
                        .margin(bottom: 16)

                    // 控制面板
                    this.game.buildControls()
                        .margin(bottom: 16)

                    // 操作按钮
                    this.game.buildActions()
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
