package ohos_app_cangjie_entry.pages

import kit.ArkUI.*
import kit.LocalizationKit.*
// Avoid name clash with ArkUI List
import ohos.arkui.state_macro_manage.*

@Component
public class FindTab {
    func build() {
        FindPage()
    }
}

@Component
class FindPage {
    @Consume var stack: NavPathStack

    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    @State var focusIndex: Int32 = 0
    var controller: TabsController = TabsController()
    var scrollerForList: Scroller = Scroller()

    var tabArray: Array<AppResource> = [
        @r(app.string.find_follow),
        @r(app.string.find_recommend),
        @r(app.string.find_activity),
        @r(app.string.find_knowledge)
    ]

    @Builder
    func topTab(tabName: AppResource, tabIndex: Int32) {
        Column() {
            Text(tabName)
                .fontSize(if (tabIndex == this.focusIndex) { 22 } else { 16 })
            if (tabIndex == this.focusIndex) {
                Image(@r(app.media.a_lot_personal_run))
                    .width(10)
                    .height(2)
            }
        }
        .width(70)
        .borderRadius(topLeft: 10, topRight: 10)
        .justifyContent(FlexAlign.Center)
        .onClick({ _: ClickEvent =>
            this.controller.changeIndex(tabIndex)
            this.focusIndex = tabIndex
        })
    }

    func build() {
        Column() {
            Row() {
                List(scroller: this.scrollerForList) {
                    ForEach(
                        this.tabArray,
                        itemGeneratorFunc: { item: AppResource, idx: Int64 =>
                            ListItem() {
                                this.topTab(item, Int32(idx.position()))
                            }
                        },
                        keyGeneratorFunc: { item: AppResource, idx: Int64 => return "${idx}" }
                    )
                }
                .listDirection(Axis.Horizontal)
                .scrollBar(BarState.Off)
            }
            .height(50)
            .justifyContent(FlexAlign.Start)
            .width(100.percent)

            Tabs(barPosition: BarPosition.Start, controller: this.controller) {
                TabContent() {
                    Scroll() {
                        Column(space: 10) {
                            Row() {
                                Image(@r(app.media.a_lot_personal_run))
                                    .width(100.percent)
                                    .height(10.percent)
                            }

                            List(space: 10) {
                                ListItem() {
                                    Column(space: 5) {
                                        Row() {
                                            Row(space: 5) {
                                                Image(@r(app.media.touxiang1))
                                                    .width(40)
                                                    .height(40)
                                                    .borderRadius(24)
                                                Text("吃肉不上头")
                                            }

                                            Button(@r(app.string.btn_follow))
                                                .backgroundColor(0xFF50E5E5)
                                                .fontColor(Color.White)
                                                .width(60)
                                                .height(30)
                                        }
                                        .justifyContent(FlexAlign.SpaceBetween)
                                        .width(95.percent)

                                        Row() {
                                            Image(@r(app.media.a_lot_personal_run))
                                                .width(100)
                                                .height(100)
                                                .borderRadius(10)
                                            Image(@r(app.media.bilik))
                                                .width(100)
                                                .height(100)
                                                .borderRadius(10)
                                            Image(@r(app.media.figer))
                                                .width(100)
                                                .height(100)
                                                .borderRadius(10)
                                        }
                                        .width(95.percent)
                                        .justifyContent(FlexAlign.SpaceBetween)
                                    }
                                    .width(100.percent)
                                }
                            }
                            .height(80.percent)
                            .scrollBar(BarState.Off)
                        }
                        .width(100.percent)
                        .height(100.percent)
                    }
                    .scrollBar(BarState.Off)
                    .width(100.percent)
                    .height(100.percent)
                }

                TabContent() {
                    Scroll() {
                        Column() {
                            Row() {
                                Image(@r(app.media.men15))
                                    .height(10.percent)
                                    .width(100.percent)
                            }
                            .width(100.percent)
                        }
                        .width(100.percent)
                        .height(100.percent)
                    }
                }

                TabContent() {
                    Column() {
                        Text("我是页面 活动 的内容")
                            .height(300)
                            .width(100.percent)
                            .fontSize(30)
                    }
                }

                TabContent() {
                    Column() {
                        Text("我是页面 涨知识 的内容")
                            .height(300)
                            .width(100.percent)
                            .fontSize(30)
                    }
                }
            }
            .barMode(BarMode.Scrollable)
            .barHeight(0)
            .animationDuration(Some(100.0))
            .onChange({ index: Int32 =>
                this.focusIndex = index
                this.scrollerForList.scrollToIndex(index, smooth: true)
            })
            .width(100.percent)
            .layoutWeight(1)
        }
        .alignItems(HorizontalAlign.Start)
        .width(100.percent)
        .height(100.percent)
        .margin(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .backgroundColor(@r(app.color.primaryBgColor))
    }
}
