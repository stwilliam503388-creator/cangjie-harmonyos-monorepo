/*
* Copyright (c) 2025 Cangjie Kids App
* 计算验证模块 - 家长身份验证
*/

package calculator

import ohos.base.*
import ohos.component.*
import ohos.state.*
import common.*
import models.*

// ================ 算术题模型 ================

public class MathProblem {
    public var num1: Int32 = 0
    public var num2: Int32 = 0
    public var operator: String = ""
    public var answer: Int32 = 0
    public var userAnswer: Int32 = 0
    public var isCorrect: Bool = false

    public init() {}

    public func getProblemText(): String {
        return "${this.num1} ${this.operator} ${this.num2} = ?"
    }

    public func checkAnswer(): Bool {
        return this.userAnswer == this.answer
    }
}

// ================ 计算验证主组件 ================

@Component
public class CalculatorGame {
    @State public var problem: MathProblem = MathProblem()
    @State public var inputText: String = ""
    @State public var showResult: Bool = false
    @State public var isCorrect: Bool = false
    @State public var difficulty: Int32 = 1  // 难度等级 1-3
    @State public var correctCount: Int32 = 0
    @State public var totalCount: Int32 = 0

    // 难度设置
    private var difficultySettings: HashMap<Int32, Array<Int32>> = {
        1 => [1, 20],     // 简单：1-20以内的加减法
        2 => [10, 50],    // 中等：10-50以内的加减乘
        3 => [20, 100]    // 困难：20-100以内的四则运算
    }

    // 初始化游戏
    public func initGame() {
        this.loadProgress()
        this.generateProblem()
    }

    // 加载进度
    private func loadProgress() {
        let progress = DataManager.getInstance().getProgress(MODULE_CALCULATOR)
        this.correctCount = progress.bestScore
        this.totalCount = progress.playCount
        this.difficulty = if (this.correctCount > 10) { 3 } else if (this.correctCount > 5) { 2 } else { 1 }
    }

    // 生成算术题
    public func generateProblem() {
        let range = this.difficultySettings[this.difficulty] ?? [1, 20]
        let min = range[0]
        let max = range[1]

        this.problem = MathProblem()
        this.problem.num1 = RandomUtil.nextInt(min, max)
        this.problem.num2 = RandomUtil.nextInt(min, max)

        // 根据难度选择运算符
        if (this.difficulty == 1) {
            // 简单：只有加减法
            this.problem.operator = if (RandomUtil.nextBoolean()) { "+" } else { "-" }
        } else if (this.difficulty == 2) {
            // 中等：加减乘法
            let op = RandomUtil.nextInt(0, 3)
            this.problem.operator = when (op) {
                case 0 => "+"
                case 1 => "-"
                case _ => "×"
            }
        } else {
            // 困难：四则运算
            let op = RandomUtil.nextInt(0, 4)
            this.problem.operator = when (op) {
                case 0 => "+"
                case 1 => "-"
                case 2 => "×"
                case _ => "÷"
            }
        }

        // 计算答案
        this.problem.answer = this.calculateAnswer()

        // 确保答案为正数且在合理范围内
        if (this.problem.answer < 0 || this.problem.answer > 200) {
            this.generateProblem()  // 重新生成
            return
        }

        // 重置状态
        this.inputText = ""
        this.showResult = false
    }

    // 计算答案
    private func calculateAnswer(): Int32 {
        return when (this.problem.operator) {
            case "+" => this.problem.num1 + this.problem.num2
            case "-" => this.problem.num1 - this.problem.num2
            case "×" => this.problem.num1 * this.problem.num2
            case "÷" => {
                if (this.problem.num2 == 0) {
                    this.problem.num2 = 1  // 避免除以0
                }
                this.problem.num1 / this.problem.num2
            }
            case _ => 0
        }
    }

    // 输入数字
    public func inputNumber(num: String) {
        if (this.inputText.size < 5) {  // 限制输入长度
            this.inputText = this.inputText + num
        }
    }

    // 删除最后一个数字
    public func deleteNumber() {
        if (this.inputText.size > 0) {
            this.inputText = this.inputText.substring(0, this.inputText.size - 1)
        }
    }

    // 清空输入
    public func clearInput() {
        this.inputText = ""
    }

    // 提交答案
    public func submitAnswer() {
        if (this.inputText.size > 0) {
            this.problem.userAnswer = Int32.parse(this.inputText)
            this.isCorrect = this.problem.checkAnswer()
            this.showResult = true

            // 更新统计
            this.totalCount++
            if (this.isCorrect) {
                this.correctCount++
            }

            // 保存进度
            this.saveProgress()

            // 自动调整难度
            this.adjustDifficulty()
        }
    }

    // 调整难度
    private func adjustDifficulty() {
        let accuracy = if (this.totalCount > 0) {
            (this.correctCount * 100) / this.totalCount
        } else {
            0
        }

        // 如果正确率超过80%，提升难度
        if (accuracy > 80 && this.totalCount >= 5 && this.difficulty < 3) {
            this.difficulty++
        }
        // 如果正确率低于40%，降低难度
        else if (accuracy < 40 && this.totalCount >= 5 && this.difficulty > 1) {
            this.difficulty--
        }
    }

    // 保存进度
    private func saveProgress() {
        let progress = DataManager.getInstance().getProgress(MODULE_CALCULATOR)
        progress.bestScore = this.correctCount
        progress.playCount = this.totalCount
        DataManager.getInstance().updateProgress(MODULE_CALCULATOR, progress)
    }

    // 下一题
    public func nextProblem() {
        this.generateProblem()
    }

    // 获取正确率
    public func getAccuracy(): Int32 {
        if (this.totalCount == 0) {
            return 0
        }
        return (this.correctCount * 100) / this.totalCount
    }

    // 获取难度名称
    public func getDifficultyName(): String {
        return when (this.difficulty) {
            case 1 => "简单"
            case 2 => "中等"
            case 3 => "困难"
            case _ => "未知"
        }
    }

    // 构建算术题显示
    @Builder
    public func buildProblemDisplay() {
        Column() {
            // 难度标签
            Text("难度：${this.getDifficultyName()}")
                .fontSize(FONT_SIZE_SM)
                .fontColor("#999999")
                .margin(bottom: 16)

            // 算术题
            Text(this.problem.getProblemText())
                .fontSize(FONT_SIZE_XXXL)
                .fontWeight(FontWeight.Bold)
                .fontColor("#333333")
                .margin(bottom: 24)

            // 答案输入框
            if (!this.showResult) {
                Column() {
                    Blank()
                        .width("100%")
                        .height(60)
                        .backgroundColor("#F5F5F5")
                        .cornerRadius(RADIUS_MD)
                        .border(2, "#E0E0E0")

                    Text(this.inputText)
                        .fontSize(FONT_SIZE_XXL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor("#FF6B6B")
                        .position("absolute")
                }
                .width("100%")
                .height(60)
                .margin(bottom: 24)
            } else {
                // 结果显示
                Column() {
                    Text(if (this.isCorrect) { "✓ 回答正确！" } else { "✗ 回答错误" })
                        .fontSize(FONT_SIZE_XL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(if (this.isCorrect) { "#4CAF50" } else { "#F44336" })
                        .margin(bottom: 8)

                    Text("正确答案：${this.problem.answer}")
                        .fontSize(FONT_SIZE_MD)
                        .fontColor("#666666")
                }
                .padding(16)
                .backgroundColor(if (this.isCorrect) { "#E8F5E9" } else { "#FFEBEE" })
                .cornerRadius(RADIUS_MD)
                .margin(bottom: 24)
            }
        }
        .padding(24)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建数字键盘
    @Builder
    public func buildNumberPad() {
        Column() {
            // 第一行：1-2-3
            Row() {
                this.buildNumberButton("1")
                this.buildNumberButton("2")
                this.buildNumberButton("3")
            }
            .margin(bottom: 12)

            // 第二行：4-5-6
            Row() {
                this.buildNumberButton("4")
                this.buildNumberButton("5")
                this.buildNumberButton("6")
            }
            .margin(bottom: 12)

            // 第三行：7-8-9
            Row() {
                this.buildNumberButton("7")
                this.buildNumberButton("8")
                this.buildNumberButton("9")
            }
            .margin(bottom: 12)

            // 第四行：清除-0-删除
            Row() {
                this.buildActionButton("清除", "#FF9800")
                this.buildNumberButton("0")
                this.buildActionButton("删除", "#F44336")
            }
            .margin(bottom: 12)

            // 第五行：提交/下一题
            if (!this.showResult) {
                CommonButton(
                    text = "提交答案",
                    type = ButtonType.Primary,
                    size = ButtonSize.Large,
                    disabled = this.inputText.size == 0
                ) {
                    this.submitAnswer()
                }
            } else {
                CommonButton(
                    text = "下一题",
                    type = ButtonType.Primary,
                    size = ButtonSize.Large
                ) {
                    this.nextProblem()
                }
            }
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建数字按钮
    @Builder
    public func buildNumberButton(num: String) {
        Column() {
            Text(num)
                .fontSize(FONT_SIZE_XL)
                .fontWeight(FontWeight.Bold)
                .fontColor("#333333")
                .padding(16)
        }
        .layoutWeight(1)
        .aspectRatio(1.0)
        .backgroundColor("#F5F5F5")
        .cornerRadius(RADIUS_MD)
        .margin(right: 12)
        .onClick {
            this.inputNumber(num)
        }
    }

    // 构建操作按钮
    @Builder
    public func buildActionButton(text: String, color: String) {
        Column() {
            Text(text)
                .fontSize(FONT_SIZE_MD)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)
                .padding(16)
        }
        .layoutWeight(1)
        .aspectRatio(1.0)
        .backgroundColor(color)
        .cornerRadius(RADIUS_MD)
        .margin(right: 12)
        .onClick {
            if (text == "清除") {
                this.clearInput()
            } else if (text == "删除") {
                this.deleteNumber()
            }
        }
    }

    // 构建统计信息
    @Builder
    public func buildStatistics() {
        Column() {
            Text("学习统计")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            Row() {
                Column() {
                    Text("${this.correctCount}")
                        .fontSize(FONT_SIZE_XL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor("#4CAF50")

                    Text("正确")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                }
                .layoutWeight(1)

                Column() {
                    Text("${this.totalCount - this.correctCount}")
                        .fontSize(FONT_SIZE_XL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor("#F44336")

                    Text("错误")
                        .fontSize(FONT_SIZE_SM)
                        .fontColor("#999999")
                }
                .layoutWeight(1)

                Column() {
                    Text("${this.getAccuracy()}%")
                        .fontSize(FONT_SIZE_XL)
                        .fontWeight(FontWeight.Bold)
                        .fontColor("#FF6B6B")

                    Text("正确率")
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

// ================ 计算验证完整页面 ================

@Component
public class CalculatorModulePage {
    private var game: CalculatorGame = CalculatorGame()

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

                Text("计算验证")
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
                    Text("完成算术题，验证家长身份")
                        .fontSize(FONT_SIZE_MD)
                        .fontColor("#666666")
                        .margin(bottom: 16)

                    // 统计信息
                    this.game.buildStatistics()
                        .margin(bottom: 16)

                    // 算术题显示
                    this.game.buildProblemDisplay()
                        .margin(bottom: 16)

                    // 数字键盘
                    this.game.buildNumberPad()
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
