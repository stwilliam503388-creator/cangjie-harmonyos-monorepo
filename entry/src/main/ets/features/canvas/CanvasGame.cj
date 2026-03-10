/*
* Copyright (c) 2025 Cangjie Kids App
* 练字板模块 - Canvas描红练字
*/

package canvas

import ohos.base.*
import ohos.component.*
import ohos.state.*
import common.*
import models.*

// ================ 练字数据模型 ================

public class Character {
    public var text: String = ""
    public var pinyin: String = ""
    public var strokes: Int32 = 0
    public var difficulty: Int32 = 1

    public init() {}
}

// ================ 练字板主组件 ================

@Component
public class CanvasGame {
    @State public var characters: Array<Character> = []
    @State public var currentIndex: Int32 = 0
    @State public var showGrid: Bool = true
    @State public var completedCount: Int32 = 0

    // 预设汉字
    private var characterData: Array<Character> = [
        this.createChar("一", "yī", 1, 1),
        this.createChar("二", "èr", 2, 1),
        this.createChar("三", "sān", 3, 1),
        this.createChar("人", "rén", 2, 2),
        this.createChar("大", "dà", 3, 2),
        this.createChar("天", "tiān", 4, 2),
        this.createChar("水", "shuǐ", 4, 3),
        this.createChar("火", "huǒ", 4, 3)
    ]

    // 初始化
    public func initCanvas() {
        this.characters = this.characterData
    }

    // 创建汉字
    private func createChar(text: String, pinyin: String, strokes: Int32, difficulty: Int32): Character {
        var char = Character()
        char.text = text
        char.pinyin = pinyin
        char.strokes = strokes
        char.difficulty = difficulty
        return char
    }

    // 选择汉字
    public func selectCharacter(index: Int32) {
        this.currentIndex = index
    }

    // 标记完成
    public func markCompleted() {
        this.completedCount++
        this.saveProgress()
    }

    // 保存进度
    private func saveProgress() {
        let progress = DataManager.getInstance().getProgress(MODULE_CANVAS)
        progress.playCount = this.completedCount
        DataManager.getInstance().updateProgress(MODULE_CANVAS, progress)
    }

    // 获取当前汉字
    public func getCurrentCharacter(): Character {
        if (this.currentIndex < this.characters.size) {
            return this.characters[this.currentIndex]
        }
        return this.characters[0]
    }

    // 构建练字区域
    @Builder
    public func buildWritingArea() {
        let char = this.getCurrentCharacter()

        Column() {
            Text("描红练字")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            // 汉字显示
            Column() {
                // 拼音
                Text(char.pinyin)
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#999999")
                    .margin(bottom: 16)

                // 汉字（大字显示）
                Text(char.text)
                    .fontSize(200)
                    .fontWeight(FontWeight.Bold)
                    .fontColor("#CCCCCC")

                // 笔画数
                Text("${char.strokes}画")
                    .fontSize(FONT_SIZE_SM)
                    .fontColor("#999999")
                    .margin(top: 16)
            }
            .width("100%")
            .height(400)
            .backgroundColor("#FAFAFA")
            .cornerRadius(RADIUS_MD)
            .border(2, "#E0E0E0")
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建汉字选择器
    @Builder
    public func buildCharacterSelector() {
        Column() {
            Text("选择汉字")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            Grid() {
                ForEach(this.characters) { char =>
                    GridItem() {
                        Column() {
                            Text(char.text)
                                .fontSize(FONT_SIZE_XL)
                                .fontColor(if (this.characters.indexOf(char) == this.currentIndex) { "#FF6B6B" } else { "#333333" })
                                .padding(12)
                                .backgroundColor(if (this.characters.indexOf(char) == this.currentIndex) { "#FFF5F5" } else { "#FAFAFA" })
                                .cornerRadius(RADIUS_MD)
                                .border(if (this.characters.indexOf(char) == this.currentIndex) { 2 } else { 0 }, "#FF6B6B")
                        }
                        .onClick {
                            this.selectCharacter(this.characters.indexOf(char))
                        }
                    }
                }
            }
            .columnsTemplate("1fr 1fr 1fr 1fr")
            .rowsGap(12)
            .columnsGap(12)
            .width("100%")
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建控制按钮
    @Builder
    public func buildControls() {
        Row() {
            CommonButton(
                text = "完成",
                type = ButtonType.Primary,
                size = ButtonSize.Medium
            ) {
                this.markCompleted()
            }

            CommonButton(
                text = "下一个",
                type = ButtonType.Outline,
                size = ButtonSize.Medium
            ) {
                if (this.currentIndex < this.characters.size - 1) {
                    this.selectCharacter(this.currentIndex + 1)
                }
            }
        }
        .justifyContent(FlexAlign.SpaceEvenly)
        .width("100%")
        .padding(16)
    }
}

// ================ 练字板完整页面 ================

@Component
public class CanvasModulePage {
    private var game: CanvasGame = CanvasGame()

    public func aboutToAppear() {
        this.game.initCanvas()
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

                Text("练字板")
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

            // 练字内容
            Scroll() {
                Column() {
                    // 说明文字
                    Text("描红练字，学习书写")
                        .fontSize(FONT_SIZE_MD)
                        .fontColor("#666666")
                        .margin(bottom: 16)

                    // 练字区域
                    this.game.buildWritingArea()
                        .margin(bottom: 16)

                    // 汉字选择器
                    this.game.buildCharacterSelector()
                        .margin(bottom: 16)

                    // 控制按钮
                    this.game.buildControls()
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
