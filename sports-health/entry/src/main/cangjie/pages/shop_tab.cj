package ohos_app_cangjie_entry.pages

import kit.ArkUI.*
import kit.LocalizationKit.*
import ohos.arkui.state_macro_manage.*

@Component
public class ShopTab {
    func build() {
        ShopPage()
    }
}

@Component
class ShopPage {
    var swiperController: SwiperController = SwiperController()

    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0
    @StorageLink["bottomRectHeightPx"] var bottomRectHeightPx: Int64 = 0

    var categoryTitles: Array<String> = [
        "方便代餐",
        "控卡主食",
        "助燃嗨吃",
        "体脂秤",
        "运动装备",
        "低卡零食",
        "高蛋白",
        "咖啡冲调",
        "营养早餐",
        "更多"
    ]
    var categoryChars: Array<String> = ["烫", "滚", "减", "脂", "季", "领", "劵", "更", "优", "惠"]

    var recommendImages: Array<ResourceStr> = [
        @r(app.media.recommendation1),
        @r(app.media.recommendation2),
        @r(app.media.recommendation3),
        @r(app.media.recommendation4),
        @r(app.media.recommendation5),
        @r(app.media.recommendation2),
        @r(app.media.recommendation2)
    ]
    var recommendTitles: Array<String> = [
        "21天控卡减脂餐",
        "控卡代餐",
        "低脂零食",
        "体脂测量",
        "快乐燃脂",
        "21天控卡减脂餐",
        "21天控卡减脂餐"
    ]
    var recommendTags: Array<String> = [
        "[ 热辣 ] 推荐",
        "控卡代餐",
        "低脂零食",
        "体脂测量",
        "快乐燃脂",
        "[热辣]推荐",
        "[热辣]推荐"
    ]
    var recommendBadges: Array<String> = [
        "21天控卡减脂餐",
        "2件9折",
        "3件85折",
        "领劵立减5元",
        "领劵立减10元",
        "",
        ""
    ]

    @Builder
    func recommendCard(idx: Int64) {
        Stack(alignContent: if (idx.position() == 0) { Alignment.TopStart } else { Alignment.Start }) {
            Image(this.recommendImages[idx.position()])
                .width(100.percent)
                .height(if (idx.position() == 0) { 200 } else { 100 })
                .borderRadius(10)

            if (this.recommendBadges[idx.position()] != "") {
                Column(space: 10) {
                    Text(this.recommendTags[idx.position()])
                        .fontSize(16)
                        .fontColor(0xFF000000)

                    Flex(justifyContent: FlexAlign.Center, alignItems: ItemAlign.Center) {
                        Text(this.recommendBadges[idx.position()])
                            .fontSize(13)
                            .fontColor(Color.White)
                            .textAlign(TextAlign.Center)
                            .maxLines(1)
                            .textOverflow(TextOverflow.Ellipsis)
                    }
                    .constraintSize(maxWidth: if (idx.position() == 0) { 112 } else { 88 })
                    .borderRadius(if (idx.position() == 0) { 14 } else { 13 })
                    .height(if (idx.position() == 0) { 28 } else { 26 })
                    .backgroundColor(0xFF206DF5)
                    .padding(left: 12, right: 12)
                }
                .alignItems(HorizontalAlign.Start)
                .margin(left: if (idx.position() == 0) { 10 } else { 0 }, top: if (idx.position() == 0) { 10 } else { 0 })
                .padding(left: if (idx.position() == 0) { 0 } else { 5 }, top: if (idx.position() == 0) { 0 } else { 5 })
            } else {
                Column() {
                    Text(this.recommendTags[idx.position()])
                        .fontSize(16)
                        .fontColor(0xFF000000)
                    Text(this.recommendTitles[idx.position()])
                        .fontSize(16)
                        .fontColor(0xFF000000)
                }
                .alignItems(HorizontalAlign.Start)
                .padding(left: 5, top: 5)
            }
        }
    }

    func build() {
        Column(space: 5) {
            Flex(justifyContent: FlexAlign.SpaceBetween, alignItems: ItemAlign.Center) {
                Text(@r(app.string.shop_title))
                    .fontSize(30)
                    .fontWeight(FontWeight.Bold)
                    .margin(left: 15)

                Row() {
                    Image(@r(app.media.input_search))
                        .width(20)
                        .height(20)
                    Image(@r(app.media.startIcon))
                        .width(20)
                        .height(20)
                }
                .margin(right: 15)
            }
            .margin(bottom: 10)

            // 对齐 ArkTS 模板：顶部安全区
            .expandSafeArea(types: [SafeAreaType.System], edges: [SafeAreaEdge.Top])

            Swiper(controller: this.swiperController) {
                Stack(alignContent: Alignment.Center) {
                    Image(@r(app.media.bread))
                        .width(100.percent)
                        .height(100.percent)
                    Text("持久饱腹满足感")
                        .fontSize(30)
                        .fontWeight(FontWeight.W500)
                        .fontColor(Color.White)
                }

                Text("0")
                    .width(90.percent)
                    .height(100.percent)
                    .backgroundColor(Color.Gray)
                    .textAlign(TextAlign.Center)
                    .fontSize(30)

                Text("1")
                    .width(90.percent)
                    .height(100.percent)
                    .backgroundColor(Color.Green)
                    .textAlign(TextAlign.Center)
                    .fontSize(30)

                Text("2")
                    .width(90.percent)
                    .height(100.percent)
                    .backgroundColor(0xFFFFC0CB)
                    .textAlign(TextAlign.Center)
                    .fontSize(30)
            }
            .loop(true)
            .width(95.percent)
            .height(20.percent)
            .borderRadius(10)

            List(space: 5) {
                ForEach(
                    this.categoryTitles,
                    itemGeneratorFunc: { item: String, idx: Int64 =>
                        ListItem() {
                            Column(space: 5) {
                                Stack() {
                                    Image(@r(app.media.tang1))
                                        .width(50)
                                        .height(50)
                                        .borderRadius(10)
                                    Text(this.categoryChars[idx.position()])
                                        .fontSize(40)
                                        .fontColor(Color.White)
                                }
                                Text(item)
                                    .fontSize(14)
                            }
                            .alignItems(HorizontalAlign.Center)
                        }
                    },
                    keyGeneratorFunc: { item: String, idx: Int64 => return "${idx}_${item}" }
                )
            }
            .width(90.percent)
            .lanes(5)

            // Replace Grid with scrollable 2-column masonry-like layout to match ArkTS WaterFlow placement & scrolling
            Scroll() {
                Row(space: 10) {
                    Column(space: 5) {
                        this.recommendCard(0)
                        this.recommendCard(3)
                        this.recommendCard(5)
                    }
                    .width(0)
                    .layoutWeight(1)

                    Column(space: 5) {
                        this.recommendCard(1)
                        this.recommendCard(2)
                        this.recommendCard(4)
                        this.recommendCard(6)
                    }
                    .width(0)
                    .layoutWeight(1)
                }
                .width(100.percent)
            }
            .width(95.percent)
            .scrollBar(BarState.Off)
            .layoutWeight(1)
        }
        .width(100.percent)
        .height(100.percent)
        .padding(bottom: getUIContext().px2vp(this.bottomRectHeightPx.px) ?? 0.vp)
        .margin(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
    }
}
