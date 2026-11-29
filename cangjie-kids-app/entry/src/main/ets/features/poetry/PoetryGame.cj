/*
* Copyright (c) 2025 Cangjie Kids App
* 古诗文解析模块 - Popup弹窗显示
*/

package poetry

import ohos.base.*
import ohos.component.*
import ohos.state.*
import common.*
import models.*

// ================ 诗词数据模型 ================

public class Poetry {
    public var id: Int32 = 0
    public var title: String = ""
    public var author: String = ""
    public var dynasty: String = ""
    public var content: Array<String> = []
    public var translation: String = ""
    public var appreciation: String = ""
    public var category: String = ""
    public var isLearned: Bool = false

    public init() {}
}

// ================ 古诗文主组件 ================

@Component
public class PoetryGame {
    @State public var poetryList: Array<Poetry> = []
    @State public var currentPoetry: Poetry? = None
    @State public var showPopup: Bool = false
    @State public var learnedCount: Int32 = 0
    @State public var currentCategory: String = "all"

    // 预设诗词数据
    private var poetryData: Array<Poetry> = []

    // 初始化
    public func initGame() {
        this.initPoetryData()
        this.poetryList = this.poetryData
        this.loadProgress()
    }

    // 初始化诗词数据
    private func initPoetryData() {
        this.poetryData = [
            this.createPoetry(
                1,
                "静夜思",
                "李白",
                "唐",
                ["床前明月光", "疑是地上霜", "举头望明月", "低头思故乡"],
                "明亮的月光洒在床前的地上，地上好像铺了一层白霜。抬起头看看天上的明月，不由得低下头思念起故乡的亲人。",
                "这首诗写的是在寂静的月夜思念家乡的感受。诗人用简洁的语言，描绘了一幅月夜思乡图，表达了游子的思乡之情。",
                "思乡"
            ),
            this.createPoetry(
                2,
                "春晓",
                "孟浩然",
                "唐",
                ["春眠不觉晓", "处处闻啼鸟", "夜来风雨声", "花落知多少"],
                "春天睡得正香，不知不觉天已亮。到处都能听到鸟儿的啼叫声。想起昨夜里风雨声不断，不知道花儿被打落了多少。",
                "这首诗描绘了春天早晨的美好景象，表达了诗人对春天的喜爱和对自然的感悟。",
                "春天"
            ),
            this.createPoetry(
                3,
                "登鹳雀楼",
                "王之涣",
                "唐",
                ["白日依山尽", "黄河入海流", "欲穷千里目", "更上一层楼"],
                "太阳依傍山峦渐渐下沉，黄河奔腾着向大海流去。如果想看到更远的地方，那就要再登上一层高楼。",
                "这首诗通过登楼远眺，表达了诗人积极向上、不断进取的精神。",
                "励志"
            ),
            this.createPoetry(
                4,
                "江雪",
                "柳宗元",
                "唐",
                ["千山鸟飞绝", "万径人踪灭", "孤舟蓑笠翁", "独钓寒江雪"],
                "所有的山上鸟儿都飞走了，所有的路上都看不到人的踪迹。只有江面上的一叶小舟，一位披着蓑衣戴着斗笠的老翁，独自在寒冷的江上垂钓。",
                "这首诗描绘了一幅寂静清冷的冬日雪景图，表达了诗人孤傲高洁的品格。",
                "冬天"
            ),
            this.createPoetry(
                5,
                "咏鹅",
                "骆宾王",
                "唐",
                ["鹅鹅鹅", "曲项向天歌", "白毛浮绿水", "红掌拨清波"],
                "鹅啊鹅啊，弯着脖子向天歌唱。洁白的羽毛浮在碧绿的水面上，红色的脚掌拨动着清澈的水波。",
                "这是一首儿童诗，生动地描绘了白鹅的形象，语言活泼可爱，深受儿童喜爱。",
                "动物"
            ),
            this.createPoetry(
                6,
                "悯农",
                "李绅",
                "唐",
                ["锄禾日当午", "汗滴禾下土", "谁知盘中餐", "粒粒皆辛苦"],
                "农民在中午的烈日下锄草，汗水滴到禾苗下的土地上。有谁知道盘子里的饭菜，每一粒都凝聚着农民的辛苦。",
                "这首诗反映了农民劳作的辛苦，教育人们要珍惜粮食，尊重劳动。",
                "劳动"
            ),
            this.createPoetry(
                7,
                "静夜思",
                "李白",
                "唐",
                ["床前明月光", "疑是地上霜", "举头望明月", "低头思故乡"],
                "明亮的月光洒在床前的地上，地上好像铺了一层白霜。抬起头看看天上的明月，不由得低下头思念起故乡的亲人。",
                "这首诗写的是在寂静的月夜思念家乡的感受。诗人用简洁的语言，描绘了一幅月夜思乡图，表达了游子的思乡之情。",
                "思乡"
            ),
            this.createPoetry(
                8,
                "望庐山瀑布",
                "李白",
                "唐",
                ["日照香炉生紫烟", "遥看瀑布挂前川", "飞流直下三千尺", "疑是银河落九天"],
                "阳光照耀下的香炉峰升起紫色的云烟，远看瀑布就像一条白练挂在山前。水流从三千尺的高处飞泻而下，好像是银河从九天之上落下来。",
                "这首诗运用夸张的手法，生动地描绘了庐山瀑布的雄伟壮观，表现了诗人对大自然的热爱。",
                "山水"
            )
        ]
    }

    // 创建诗词对象
    private func createPoetry(
        id: Int32,
        title: String,
        author: String,
        dynasty: String,
        content: Array<String>,
        translation: String,
        appreciation: String,
        category: String
    ): Poetry {
        var poetry = Poetry()
        poetry.id = id
        poetry.title = title
        poetry.author = author
        poetry.dynasty = dynasty
        poetry.content = content
        poetry.translation = translation
        poetry.appreciation = appreciation
        poetry.category = category
        return poetry
    }

    // 加载学习进度
    private func loadProgress() {
        let progress = DataManager.getInstance().getProgress(MODULE_POETRY)
        this.learnedCount = progress.playCount

        // 标记已学习的诗词
        for (i in 0..this.poetryList.size) {
            if (i < this.learnedCount) {
                this.poetryList[i].isLearned = true
            }
        }
    }

    // 显示诗词详情
    public func showPoetryDetail(poetry: Poetry) {
        this.currentPoetry = poetry
        this.showPopup = true
    }

    // 关闭弹窗
    public func closePopup() {
        this.showPopup = false
    }

    // 标记为已学习
    public func markAsLearned() {
        if (this.currentPoetry != None && !this.currentPoetry!.isLearned) {
            this.currentPoetry!.isLearned = true
            this.learnedCount++
            this.saveProgress()
        }
        this.closePopup()
    }

    // 保存进度
    private func saveProgress() {
        let progress = DataManager.getInstance().getProgress(MODULE_POETRY)
        progress.playCount = this.learnedCount
        DataManager.getInstance().updateProgress(MODULE_POETRY, progress)
    }

    // 筛选分类
    public func filterByCategory(category: String) {
        this.currentCategory = category

        if (category == "all") {
            this.poetryList = this.poetryData
        } else {
            var filtered: Array<Poetry> = []
            for (poetry in this.poetryData) {
                if (poetry.category == category) {
                    filtered.append(poetry)
                }
            }
            this.poetryList = filtered
        }
    }

    // 获取学习进度
    public func getProgressPercent(): Int32 {
        if (this.poetryData.size == 0) {
            return 0
        }
        return (this.learnedCount * 100) / this.poetryData.size
    }

    // 构建诗词列表
    @Builder
    public func buildPoetryList() {
        Column() {
            Text("古诗词选 (${this.poetryList.size})")
                .fontSize(FONT_SIZE_LG)
                .fontWeight(FontWeight.Bold)
                .margin(bottom: 16)

            ForEach(this.poetryList) { poetry =>
                this.buildPoetryItem(poetry)
            }
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建诗词项
    @Builder
    public func buildPoetryItem(poetry: Poetry) {
        Row() {
            // 左侧信息
            Column() {
                // 标题
                Text(poetry.title)
                    .fontSize(FONT_SIZE_MD)
                    .fontWeight(FontWeight.Bold)
                    .fontColor("#333333")
                    .margin(bottom: 4)

                // 作者朝代
                Text("${poetry.dynasty} · ${poetry.author}")
                    .fontSize(FONT_SIZE_SM)
                    .fontColor("#999999")
                    .margin(bottom: 8)

                // 内容预览
                Text(poetry.content[0] + "，" + poetry.content[1])
                    .fontSize(FONT_SIZE_SM)
                    .fontColor("#666666")
                    .lineLimit(1)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            // 右侧箭头
            Column() {
                if (poetry.isLearned) {
                    Text("✓")
                        .fontSize(20)
                        .fontColor("#4CAF50")
                } else {
                    Text(">")
                        .fontSize(20)
                        .fontColor("#CCCCCC")
                }
            }
        }
        .width("100%")
        .padding(16)
        .backgroundColor("#F5F5F5")
        .cornerRadius(RADIUS_MD)
        .margin(bottom: 12)
        .onClick {
            this.showPoetryDetail(poetry)
        }
    }

    // 构建分类筛选器
    @Builder
    public func buildCategoryFilter() {
        Column() {
            Text("诗词分类")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            Row() {
                this.buildCategoryChip("all", "全部")
                this.buildCategoryChip("思乡", "思乡")
                this.buildCategoryChip("春天", "春天")
                this.buildCategoryChip("励志", "励志")
                this.buildCategoryChip("山水", "山水")
            }
            .wrap(Arithmetic.Wrap)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建分类标签
    @Builder
    public func buildCategoryChip(category: String, name: String) {
        Text(name)
            .fontSize(FONT_SIZE_SM)
            .fontColor(if (this.currentCategory == category) { "#FFFFFF" } else { "#666666" })
            .padding(left: 12, right: 12, top: 6, bottom: 6)
            .backgroundColor(if (this.currentCategory == category) { "#FF6B6B" } else { "#F0F0F0" })
            .cornerRadius(RADIUS_MD)
            .margin(right: 8)
            .margin(bottom: 8)
            .onClick {
                this.filterByCategory(category)
            }
    }

    // 构建进度卡片
    @Builder
    public func buildProgressCard() {
        Column() {
            Row() {
                Text("学习进度")
                    .fontSize(FONT_SIZE_MD)
                    .fontColor("#666666")

                Blank()

                Text("${this.learnedCount}/${this.poetryData.size}")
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
        .cornerRadius(RADIUS_LG)
    }

    // 构建诗词详情弹窗
    @Builder
    public func buildPoetryPopup() {
        if (this.showPopup && this.currentPoetry != None) {
            let poetry = this.currentPoetry!

            // 弹窗遮罩
            Column() {
                Blank()
                    .width("100%")
                    .height("100%")
                    .backgroundColor("rgba(0, 0, 0, 0.5)")
                    .onClick {
                        this.closePopup()
                    }

                // 弹窗内容
                Column() {
                    Scroll() {
                        Column() {
                            // 标题
                            Text(poetry.title)
                                .fontSize(FONT_SIZE_XL)
                                .fontWeight(FontWeight.Bold)
                                .fontColor("#333333")
                                .margin(bottom: 8)

                            // 作者朝代
                            Text("${poetry.dynasty} · ${poetry.author}")
                                .fontSize(FONT_SIZE_MD)
                                .fontColor("#999999")
                                .margin(bottom: 16)

                            // 分隔线
                            DividerLine()
                                .margin(bottom: 16)

                            // 诗词内容
                            ForEach(poetry.content) { line =>
                                Text(line)
                                    .fontSize(FONT_SIZE_LG)
                                    .fontColor("#333333")
                                    .margin(bottom: 8)
                            }
                            .margin(bottom: 16)

                            // 分隔线
                            DividerLine()
                                .margin(bottom: 16)

                            // 译文
                            Text("译文")
                                .fontSize(FONT_SIZE_MD)
                                .fontWeight(FontWeight.Bold)
                                .fontColor("#666666")
                                .margin(bottom: 8)

                            Text(poetry.translation)
                                .fontSize(FONT_SIZE_MD)
                                .fontColor("#333333")
                                .lineHeight(24)
                                .margin(bottom: 16)

                            // 赏析
                            Text("赏析")
                                .fontSize(FONT_SIZE_MD)
                                .fontWeight(FontWeight.Bold)
                                .fontColor("#666666")
                                .margin(bottom: 8)

                            Text(poetry.appreciation)
                                .fontSize(FONT_SIZE_MD)
                                .fontColor("#333333")
                                .lineHeight(24)
                                .margin(bottom: 24)
                        }
                        .padding(24)
                    }
                    .layoutWeight(1)

                    // 底部按钮
                    Row() {
                        CommonButton(
                            text = "关闭",
                            type = ButtonType.Outline,
                            size = ButtonSize.Medium
                        ) {
                            this.closePopup()
                        }

                        if (!poetry.isLearned) {
                            CommonButton(
                                text = "标记已学",
                                type = ButtonType.Primary,
                                size = ButtonSize.Medium
                            ) {
                                this.markAsLearned()
                            }
                        }
                    }
                    .justifyContent(FlexAlign.SpaceEvenly)
                    .width("100%")
                    .padding(16)
                }
                .width("85%")
                .height("80%")
                .backgroundColor(Color.White)
                .cornerRadius(RADIUS_LG)
            }
            .width("100%")
            .height("100%")
            .position("absolute")
        }
    }
}

// ================ 古诗文完整页面 ================

@Component
public class PoetryModulePage {
    private var game: PoetryGame = PoetryGame()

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

                Text("古诗文解析")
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
                    Text("学习经典古诗文，传承中华文化")
                        .fontSize(FONT_SIZE_MD)
                        .fontColor("#666666")
                        .margin(bottom: 16)

                    // 进度卡片
                    this.game.buildProgressCard()
                        .margin(bottom: 16)

                    // 分类筛选
                    this.game.buildCategoryFilter()
                        .margin(bottom: 16)

                    // 诗词列表
                    this.game.buildPoetryList()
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
