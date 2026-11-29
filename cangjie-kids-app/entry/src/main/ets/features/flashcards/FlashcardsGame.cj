/*
* Copyright (c) 2025 Cangjie Kids App
* 词语卡片学习模块 - 翻转动画效果
*/

package flashcards

import ohos.base.*
import ohos.component.*
import ohos.state.*
import common.*
import models.*

// ================ 卡片数据模型 ================

public class Flashcard {
    public var id: Int32 = 0
    public var word: String = ""
    public var pinyin: String = ""
    public var explanation: String = ""
    public var example: String = ""
    public var category: String = ""
    public var isFlipped: Bool = false
    public var isLearned: Bool = false

    public init(id: Int32, word: String, pinyin: String, explanation: String, example: String, category: String) {
        this.id = id
        this.word = word
        this.pinyin = pinyin
        this.explanation = explanation
        this.example = example
        this.category = category
    }
}

// ================ 词语卡片主组件 ================

@Component
public class FlashcardsGame {
    @State public var cards: Array<Flashcard> = []
    @State public var currentIndex: Int32 = 0
    @State public var rotation: Float64 = 0.0
    @State public var isFlipped: Bool = false
    @State public var learnedCount: Int32 = 0
    @State public var totalCount: Int32 = 0
    @State public var currentCategory: String = "all"

    // 预设词语数据
    private var wordData: Array<Flashcard> = [
        Flashcard(1, "春天", "chūn tiān", "一年中的第一个季节", "春天来了，小草绿了。", "自然"),
        Flashcard(2, "夏天", "xià tiān", "一年中的第二个季节", "夏天很热，我喜欢吃冰淇淋。", "自然"),
        Flashcard(3, "秋天", "qiū tiān", "一年中的第三个季节", "秋天到了，树叶黄了。", "自然"),
        Flashcard(4, "冬天", "dōng tiān", "一年中的第四个季节", "冬天很冷，会下雪。", "自然"),
        Flashcard(5, "太阳", "tài yáng", "太阳系的中心天体", "太阳从东方升起。", "自然"),
        Flashcard(6, "月亮", "yuè liang", "地球的卫星", "月亮圆圆的，像玉盘。", "自然"),
        Flashcard(7, "星星", "xīng xing", "夜空中的发光体", "天上的星星一闪一闪。", "自然"),
        Flashcard(8, "彩虹", "cǎi hóng", "雨后天空中的彩色弧形", "雨后出现了美丽的彩虹。", "自然"),
        Flashcard(9, "学校", "xué xiào", "学习的地方", "我在学校里学习知识。", "生活"),
        Flashcard(10, "老师", "lǎo shī", "教学生的人", "老师教我们读书写字。", "生活"),
        Flashcard(11, "同学", "tóng xué", "一起学习的人", "我和同学一起玩游戏。", "生活"),
        Flashcard(12, "朋友", "péng you", "友好的人", "他是我的好朋友。", "生活"),
        Flashcard(13, "爸爸妈妈", "bà ba mā ma", "父亲和母亲", "我爱我的爸爸妈妈。", "家庭"),
        Flashcard(14, "爷爷奶奶", "yé ye nǎi nai", "祖父和祖母", "爷爷奶奶很爱我。", "家庭"),
        Flashcard(15, "哥哥姐姐", "gē ge jiě jie", "哥哥和姐姐", "哥哥姐姐帮助我学习。", "家庭"),
        Flashcard(16, "弟弟妹妹", "dì di mèi mei", "弟弟和妹妹", "我照顾弟弟妹妹。", "家庭"),
        Flashcard(17, "苹果", "píng guǒ", "一种红色或绿色的水果", "苹果又甜又脆。", "食物"),
        Flashcard(18, "香蕉", "xiāng jiāo", "一种黄色的水果", "香蕉弯弯的，像月亮。", "食物"),
        Flashcard(19, "西瓜", "xī guā", "一种大型水果", "夏天吃西瓜很解渴。", "食物"),
        Flashcard(20, "葡萄", "pú táo", "一种紫色的小水果", "葡萄一串串的，很甜。", "食物")
    ]

    // 初始化游戏
    public func initGame() {
        this.cards = this.wordData
        this.totalCount = this.cards.size
        this.loadProgress()
    }

    // 加载学习进度
    private func loadProgress() {
        let progress = DataManager.getInstance().getProgress(MODULE_FLASHCARDS)
        this.learnedCount = progress.playCount
    }

    // 翻转卡片
    public func flipCard() {
        this.isFlipped = !this.isFlipped
        this.rotation = if (this.isFlipped) { 180.0 } else { 0.0 }
    }

    // 下一张卡片
    public func nextCard() {
        if (this.currentIndex < this.totalCount - 1) {
            this.currentIndex++
            this.isFlipped = false
            this.rotation = 0.0
        }
    }

    // 上一张卡片
    public func prevCard() {
        if (this.currentIndex > 0) {
            this.currentIndex--
            this.isFlipped = false
            this.rotation = 0.0
        }
    }

    // 标记为已学习
    public func markAsLearned() {
        if (!this.cards[this.currentIndex].isLearned) {
            this.cards[this.currentIndex].isLearned = true
            this.learnedCount++
            this.saveProgress()
        }
    }

    // 保存学习进度
    private func saveProgress() {
        let progress = DataManager.getInstance().getProgress(MODULE_FLASHCARDS)
        progress.playCount = this.learnedCount
        DataManager.getInstance().updateProgress(MODULE_FLASHCARDS, progress)
    }

    // 获取当前卡片
    public func getCurrentCard(): Flashcard {
        return this.cards[this.currentIndex]
    }

    // 获取学习进度百分比
    public func getProgressPercent(): Int32 {
        if (this.totalCount == 0) {
            return 0
        }
        return (this.learnedCount * 100) / this.totalCount
    }

    // 构建卡片正面
    @Builder
    public func buildCardFront(card: Flashcard) {
        Column() {
            // 词语分类标签
            Text(card.category)
                .fontSize(FONT_SIZE_SM)
                .fontColor("#999999")
                .padding(left: 12, right: 12, top: 6, bottom: 6)
                .backgroundColor("#F0F0F0")
                .cornerRadius(RADIUS_SM)
                .margin(bottom: 16)

            // 拼音
            Text(card.pinyin)
                .fontSize(FONT_SIZE_LG)
                .fontColor("#666666")
                .margin(bottom: 12)

            // 词语
            Text(card.word)
                .fontSize(FONT_SIZE_XXXL)
                .fontWeight(FontWeight.Bold)
                .fontColor("#FF6B6B")
                .margin(bottom: 16)

            // 提示文字
            Text("点击卡片查看释义")
                .fontSize(FONT_SIZE_SM)
                .fontColor("#CCCCCC")
        }
        .width("100%")
        .height("100%")
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .padding(24)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
        .shadow(radius = ELEVATION_MD)
    }

    // 构建卡片背面
    @Builder
    public func buildCardBack(card: Flashcard) {
        Column() {
            // 词语
            Text(card.word)
                .fontSize(FONT_SIZE_XL)
                .fontWeight(FontWeight.Bold)
                .fontColor("#FF6B6B")
                .margin(bottom: 12)

            // 拼音
            Text(card.pinyin)
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 16)

            // 分隔线
            DividerLine()
                .margin(bottom: 16)

            // 解释
            Text("释义")
                .fontSize(FONT_SIZE_SM)
                .fontColor("#999999")
                .margin(bottom: 8)

            Text(card.explanation)
                .fontSize(FONT_SIZE_MD)
                .fontColor("#333333")
                .margin(bottom: 16)

            // 例句
            Text("例句")
                .fontSize(FONT_SIZE_SM)
                .fontColor("#999999")
                .margin(bottom: 8)

            Text(card.example)
                .fontSize(FONT_SIZE_MD)
                .fontColor("#333333")
                .lineHeight(24)
        }
        .width("100%")
        .height("100%")
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Center)
        .padding(24)
        .backgroundColor("#FFF9E6")
        .cornerRadius(RADIUS_LG)
        .shadow(radius = ELEVATION_MD)
    }

    // 构建翻转卡片
    @Builder
    public func buildFlipCard() {
        let card = this.getCurrentCard()

        Stack() {
            // 正面
            this.buildCardFront(card)
                .rotationY(this.rotation)
                .opacity(if (this.isFlipped) { 0.0 } else { 1.0 })
                .animation(duration = 600, curve = Curve.EaseInOut)

            // 背面
            this.buildCardBack(card)
                .rotationY(this.rotation - 180.0)
                .opacity(if (this.isFlipped) { 1.0 } else { 0.0 })
                .animation(duration = 600, curve = Curve.EaseInOut)
        }
        .width("100%")
        .aspectRatio(1.0)
        .onClick {
            this.flipCard()
        }
    }

    // 构建进度显示
    @Builder
    public func buildProgress() {
        Column() {
            Row() {
                Text("学习进度")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#666666")

                Blank()

                Text("${this.learnedCount}/${this.totalCount}")
                    .fontSize(FONT_SIZE_MD)
                    .fontWeight(FontWeight.Bold)
                    .fontColor("#FF6B6B")
            }
            .width("100%")
            .margin(bottom: 8)

            // 进度条
            Column() {
                Blank()
                    .width("100%")
                    .height(8)
                    .backgroundColor("#E0E0E0")
                    .cornerRadius(4)

                Column() {
                    Blank()
                }
                .width("${this.getProgressPercent()}%")
                .height(8)
                .backgroundColor("#FF6B6B")
                .cornerRadius(4)
            }
            .clip(true)
            .width("100%")
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_MD)
    }

    // 构建控制按钮
    @Builder
    public func buildControls() {
        Row() {
            // 上一张
            CommonButton(
                text = "上一张",
                type = ButtonType.Outline,
                size = ButtonSize.Medium,
                disabled = this.currentIndex == 0
            ) {
                this.prevCard()
            }

            Blank()

            // 标记已学习
            if (!this.getCurrentCard().isLearned) {
                CommonButton(
                    text = "学会了",
                    type = ButtonType.Primary,
                    size = ButtonSize.Medium
                ) {
                    this.markAsLearned()
                }
            } else {
                Text("✓ 已学会")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#4CAF50")
                    .fontWeight(FontWeight.Bold)
                    .padding(16)
                    .backgroundColor("#E8F5E9")
                    .cornerRadius(RADIUS_MD)
            }

            Blank()

            // 下一张
            CommonButton(
                text = "下一张",
                type = ButtonType.Outline,
                size = ButtonSize.Medium,
                disabled = this.currentIndex == this.totalCount - 1
            ) {
                this.nextCard()
            }
        }
        .width("100%")
        .justifyContent(FlexAlign.SpaceBetween)
        .padding(16)
    }

    // 构建卡片指示器
    @Builder
    public func buildIndicator() {
        Row() {
            ForEach(this.cards) { card =>
                Column() {
                    Blank()
                        .width(8)
                        .height(8)
                        .backgroundColor(if (card.isLearned) { "#4CAF50" } else if (this.cards.indexOf(card) == this.currentIndex) { "#FF6B6B" } else { "#E0E0E0" })
                        .cornerRadius(4)
                }
                .margin(right: 8)
            }
        }
        .justifyContent(FlexAlign.Center)
        .padding(16)
    }
}

// ================ 词语卡片完整页面 ================

@Component
public class FlashcardsModulePage {
    private var game: FlashcardsGame = FlashcardsGame()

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

                Text("词语卡片")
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
                Text("点击卡片学习词语，翻转查看释义")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#666666")
                    .margin(bottom: 16)

                // 进度显示
                this.game.buildProgress()
                    .margin(bottom: 16)

                // 卡片主体
                this.game.buildFlipCard()
                    .layoutWeight(1)
                    .margin(left: 16, right: 16)

                // 卡片指示器
                this.game.buildIndicator()
                    .margin(bottom: 16)

                // 控制按钮
                this.game.buildControls()
            }
            .layoutWeight(1)
            .padding(16)
        }
        .width("100%")
        .height("100%")
        .backgroundColor("#FAFAFA")
    }
}
