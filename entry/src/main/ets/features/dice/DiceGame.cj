/*
* Copyright (c) 2025 Cangjie Kids App
* 投掷骰子功能模块 - 3D动画效果
*/

package dice

import ohos.base.*
import ohos.component.*
import ohos.state.*
import common.*
import models.*

// ================ 骰子类定义 ================

public class Dice {
    public var value: Int32 = 1
    public var isRolling: Bool = false
    public var rotationX: Float64 = 0.0
    public var rotationY: Float64 = 0.0
    public var rotationZ: Float64 = 0.0

    public init() {}

    public func roll() {
        this.isRolling = true
        // 使用安全随机数生成1-6
        this.value = RandomUtil.nextInt(1, 7)

        // 生成随机旋转角度（模拟3D旋转效果）
        this.rotationX = RandomUtil.nextDouble(0, 720) - 360
        this.rotationY = RandomUtil.nextDouble(0, 720) - 360
        this.rotationZ = RandomUtil.nextDouble(0, 720) - 360
    }

    public func stop() {
        this.isRolling = false
        // 重置旋转角度到0
        this.rotationX = 0.0
        this.rotationY = 0.0
        this.rotationZ = 0.0
    }

    public func getValue(): Int32 {
        return this.value
    }
}

// ================ 骰子游戏主组件 ================

@Component
public class DiceGame {
    @State public var dice: Dice = Dice()
    @State public var isRolling: Bool = false
    @State public var rollCount: Int32 = 0
    @State public var history: Array<Int32> = []

    // 投掷骰子
    public func rollDice() {
        this.isRolling = true
        this.dice.roll()

        // 模拟投掷动画时间（2秒）
        TimeUtil.delay(2000) {
            this.dice.stop()
            this.isRolling = false
            this.rollCount++
            this.history.append(this.dice.getValue())
            this.saveHistory()
        }
    }

    // 保存历史记录
    private func saveHistory() {
        let progress = DataManager.getInstance().getProgress(MODULE_DICE)
        progress.playCount++
        DataManager.getInstance().updateProgress(MODULE_DICE, progress)
    }

    // 获取骰子点数对应的中文
    public func getDicePointText(value: Int32): String {
        return when (value) {
            case 1 => "一"
            case 2 => "二"
            case 3 => "三"
            case 4 => "四"
            case 5 => "五"
            case 6 => "六"
            case _ => "未知"
        }
    }

    // 获取骰子点数对应的emoji
    public func getDiceEmoji(value: Int32): String {
        return when (value) {
            case 1 => "⚀"
            case 2 => "⚫"
            case 3 => "⚒"
            case 4 => "☁"
            case 5 => "⚔"
            case 6 => "⚓"
            case _ => "❓"
        }
    }

    // 构建骰子图形（使用文本和旋转模拟3D效果）
    @Builder
    public func buildDice3D() {
        Column() {
            // 骰子主体
            Text(this.getDiceEmoji(this.dice.getValue()))
                .fontSize(120)
                .rotation(this.dice.rotationX)
                .animation(
                    duration = if (this.isRolling) { 100 } else { 300 },
                    curve = Curve.EaseInOut
                )
        }
        .width(150)
        .height(150)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .backgroundColor("#FFFFFF")
        .cornerRadius(16)
        .shadow(radius = ELEVATION_LG)
        .border(4, "#E0E0E0")
        .rotation(this.dice.rotationY)
    }

    // 构建投掷按钮
    @Builder
    public func buildRollButton() {
        CommonButton(
            text = if (this.isRolling) { "投掷中..." } else { "投掷骰子" },
            type = if (this.isRolling) { ButtonType.Secondary } else { ButtonType.Primary },
            size = ButtonSize.Large,
            disabled = this.isRolling
        ) {
            if (!this.isRolling) {
                this.rollDice()
            }
        }
    }

    // 构建结果显示
    @Builder
    public func buildResult() {
        Column() {
            Text("结果")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#999999")
                .margin(bottom: 8)

            Text(this.getDicePointText(this.dice.getValue()))
                .fontSize(FONT_SIZE_XXXL)
                .fontWeight(FontWeight.Bold)
                .fontColor("#FF6B6B")
        }
        .padding(24)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建历史记录
    @Builder
    public func buildHistory() {
        Column() {
            Text("投掷历史")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#999999")
                .margin(bottom: 12)

            if (this.history.size > 0) {
                Text(this.history.map { n => this.getDicePointText(n) }.join(" → "))
                    .fontSize(FONT_SIZE_SM)
                    .fontColor("#666666")
                    .lineLimit(1)
            } else {
                Text("暂无记录")
                    .fontSize(FONT_SIZE_SM)
                    .fontColor("#CCCCCC")
            }
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_MD)
    }

    // 构建统计信息
    @Builder
    public func buildStatistics() {
        Column() {
            Text("投掷次数：${this.rollCount}")
                .fontSize(FONT_SIZE_MD)
                .margin(bottom: 8)

            Text("当前点数：${this.getDicePointText(this.dice.getValue())}")
                .fontSize(FONT_SIZE_MD)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_MD)
    }
}

// ================ 骰子游戏完整页面 ================

@Component
public class DiceModulePage {
    private var game: DiceGame = DiceGame()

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

                Text("投掷骰子")
                    .fontSize(FONT_SIZE_XL)
                    .fontWeight(FontWeight.Bold)
                    .margin(left: 16)

                Blank()

                Image("icon_info")
                    .width(24)
                    .height(24)
            }
            .width("100%")
            .padding(16)
            .backgroundColor(Color.White)

            // 游戏内容
            Column() {
                // 说明文字
                Text("点击按钮投掷骰子，体验3D动画效果")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#666666")
                    .margin(bottom: 32)

                // 骰子主体
                this.game.buildDice3D()
                    .margin(bottom: 32)

                // 结果显示
                if (!this.game.isRolling && this.game.dice.value > 0) {
                    this.game.buildResult()
                        .margin(bottom: 24)
                }

                // 投掷按钮
                this.game.buildRollButton()
                    .margin(bottom: 24)

                // 统计信息
                this.game.buildStatistics()
                    .margin(bottom: 16)

                // 历史记录
                this.game.buildHistory()
            }
            .layoutWeight(1)
            .padding(24)
            .justifyContent(FlexAlign.Center)
        }
        .width("100%")
        .height("100%")
        .backgroundColor("#FAFAFA")
    }
}
