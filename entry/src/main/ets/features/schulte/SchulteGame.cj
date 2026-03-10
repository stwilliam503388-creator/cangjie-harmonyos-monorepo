/*
* Copyright (c) 2025 Cangjie Kids App
* 舒尔特方格专注力训练游戏
*/

package schulte

import ohos.base.*
import ohos.component.*
import ohos.state.*
import common.*
import models.*

// ================ 舒尔特方格主组件 ================

@Component
public class SchulteGridGame {
    @State public var gridSize: Int32 = 5  // 默认5x5
    @State public var numbers: Array<Int32> = []
    @State public var currentNumber: Int32 = 1
    @State public var startTime: Int64 = 0
    @State public var endTime: Int64 = 0
    @State public var isGameRunning: Bool = false
    @State public var isCompleted: Bool = false
    @State public var bestTime: Int64 = 0

    private var uiContext = this.getUIContext()

    // 初始化游戏
    public func initGame() {
        this.numbers = this.generateRandomNumbers()
        this.currentNumber = 1
        this.startTime = TimeUtil.currentTimeMillis()
        this.isGameRunning = true
        this.isCompleted = false
    }

    // 生成随机数字数组
    private func generateRandomNumbers(): Array<Int32> {
        var nums = ArrayList<Int32>()
        for (i in 1..(this.gridSize * this.gridSize + 1)) {
            nums.append(i)
        }
        return RandomUtil.shuffle(array: nums.toArray())
    }

    // 处理数字点击
    public func onNumberClick(num: Int32): Bool {
        if (!this.isGameRunning || this.isCompleted) {
            return false
        }

        if (num == this.currentNumber) {
            this.currentNumber++

            // 检查是否完成
            if (this.currentNumber > this.gridSize * this.gridSize) {
                this.completeGame()
            }
            return true
        }

        return false
    }

    // 完成游戏
    private func completeGame() {
        this.endTime = TimeUtil.currentTimeMillis()
        this.isCompleted = true
        this.isGameRunning = false

        let duration = this.endTime - this.startTime
        if (this.bestTime == 0 || duration < this.bestTime) {
            this.bestTime = duration
            // 保存最佳成绩
            this.saveBestTime()
        }
    }

    // 保存最佳成绩
    private func saveBestTime() {
        let progress = DataManager.getInstance().getProgress(MODULE_SCHULTE)
        progress.bestScore = this.bestTime
        DataManager.getInstance().updateProgress(MODULE_SCHULTE, progress)
    }

    // 重置游戏
    public func resetGame() {
        this.initGame()
    }

    // 获取游戏时长（毫秒）
    public func getDuration(): Int64 {
        if (this.isGameRunning) {
            return TimeUtil.currentTimeMillis() - this.startTime
        } else if (this.isCompleted) {
            return this.endTime - this.startTime
        }
        return 0
    }

    // 格式化时长显示
    public func getDurationText(): String {
        let duration = this.getDuration()
        return TimeUtil.formatDuration(duration)
    }

    // 构建游戏网格
    @Builder
    public func buildGameGrid() {
        Grid() {
            ForEach(this.numbers) { num =>
                GridItem() {
                    Text(num.toString())
                        .fontSize(FONT_SIZE_XXL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(this.getNumberColor(num))
                        .textAlign(TextAlign.Center)
                        .width("100%")
                        .height("100%")
                        .padding(12)
                        .backgroundColor(this.getCellBackgroundColor(num))
                        .cornerRadius(RADIUS_MD)
                        .border(this.isSelected(num) ? 2 : 0, Color.Green)
                        .onClick {
                            this.onNumberClick(num)
                        }
                }
            }
        }
        .columnsTemplate("1fr ".repeat(this.gridSize))
        .rowsTemplate("1fr ".repeat(this.gridSize))
        .rowsGap(8)
        .columnsGap(8)
        .width("100%")
        .aspectRatio(1.0)
        .padding(16)
        .backgroundColor("#F5F5F5")
    }

    // 获取数字颜色
    private func getNumberColor(num: Int32): String {
        if (this.isCompleted && num <= this.gridSize * this.gridSize) {
            return "#4CAF50"  // 完成后显示绿色
        } else if (this.isSelected(num)) {
            return "#FFFFFF"  // 当前点击的数字显示白色
        } else if (num < this.currentNumber) {
            return "#CCCCCC"  // 已点击的显示灰色
        } else {
            return "#333333"  // 未点击显示黑色
        }
    }

    // 获取单元格背景色
    private func getCellBackgroundColor(num: Int32): String {
        if (this.isSelected(num)) {
            return "#FF6B6B"  // 当前数字高亮
        } else if (num < this.currentNumber) {
            return "#E0E0E0"  // 已点击的数字
        } else {
            return "#FFFFFF"  // 未点击的数字
        }
    }

    // 判断是否是当前需要点击的数字
    private func isSelected(num: Int32): Bool {
        return num == this.currentNumber && this.currentNumber <= this.gridSize * this.gridSize
    }

    // 构建计时器显示
    @Builder
    public func buildTimer() {
        Column() {
            Text("用时")
                .fontSize(FONT_SIZE_SM)
                .fontColor("#999999")

            Text(this.getDurationText())
                .fontSize(FONT_SIZE_XL)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.isCompleted ? "#4CAF50" : "#FF6B6B")
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_MD)
    }

    // 构建控制按钮
    @Builder
    public func buildControls() {
        Row() {
            CommonButton(
                text = "重新开始",
                type = ButtonType.Primary,
                size = ButtonSize.Medium
            ) {
                this.resetGame()
            }

            if (this.isCompleted) {
                CommonButton(
                    text = "返回",
                    type = ButtonType.Outline,
                    size = ButtonSize.Medium
                ) {
                    Router.back()
                }
            }
        }
        .justifyContent(FlexAlign.SpaceEvenly)
        .width("100%")
        .padding(16)
    }
}

// ================ 舒尔特方格完整页面 ================

@Component
public class SchulteGridModulePage {
    private var game: SchulteGridGame = SchulteGridGame()

    public func aboutToAppear() {
        this.game.initGame()
    }

    @Builder
    public func build() {
        Column() {
            // 顶部标题栏
            Row() {
                Image("icon_back")
                    .width(24)
                    .height(24)
                    .onClick {
                        Router.back()
                    }

                Text("舒尔特方格")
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
            Column() {
                // 说明文字
                Text("按顺序从1点击到25")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#666666")
                    .margin(bottom: 16)

                // 计时器
                this.game.buildTimer()
                    .margin(bottom: 16)

                // 游戏网格
                this.game.buildGameGrid()
                    .layoutWeight(1)

                // 控制按钮
                this.game.buildControls()
                    .margin(top: 16)
            }
            .layoutWeight(1)
            .padding(16)
        }
        .width("100%")
        .height("100%")
        .backgroundColor("#FAFAFA")
    }
}
