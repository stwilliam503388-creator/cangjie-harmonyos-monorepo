package ohos_app_cangjie_entry.pages

import kit.ArkUI.*
import kit.LocalizationKit.*
import ohos.arkui.state_macro_manage.*

@Component
public class MineTab {
    func build() {
        MinePage()
    }
}

@Component
class MinePage {
    @Consume var stack: NavPathStack

    // Use StorageLink (two-way) here to avoid StorageProp accessor restrictions.
    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    var mineItemIds: Array<String> = [
        "1",
        "2",
        "3",
        "4",
        "5",
        "6",
        "7",
        "8",
        "9",
        "10",
        "11",
        "12",
        "13"
    ]

    var mineItemTitles: Array<AppResource> = [
        @r(app.string.mine_personal_data),
        @r(app.string.mine_check_updates),
        @r(app.string.user_policy_about),
        @r(app.string.set_about),
        @r(app.string.personal_policy_about),
        @r(app.string.mine_about),
        @r(app.string.permission_about),
        @r(app.string.new_about),
        @r(app.string.new_ask_about),
        @r(app.string.cache_about),
        @r(app.string.opinion_about),
        @r(app.string.health_report),
        @r(app.string.heart_monitoring)
    ]

    func build() {
        Column() {
            Column() {
                Image(@r(app.media.ic_user))
                    .objectFit(ImageFit.Contain)
                    .height(66)
                    .width(66)
                    .margin(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)

                Column() {
                    Text("LV.7")
                        .fontSize(12)
                        .fontWeight(FontWeight.Bolder)
                        .fontColor(@r(app.color.leveColor))
                }
                .width(44)
                .height(16)
                .margin(top: -8)
                .borderRadius(5)
                .backgroundColor(@r(app.color.leveBgColor))
                .justifyContent(FlexAlign.Center)

                Text("JoIin")
                    .fontSize(20)
                    .margin(bottom: 6)
                    .fontWeight(FontWeight.Normal)
                    .fontColor(@r(app.color.black))
                    .fontFamily(@r(app.string.Helvetica))

                Text("这是一条简短地个人签")
                    .fontSize(16)
                    .fontWeight(FontWeight.Normal)
                    .fontColor(@r(app.color.signatureColor))
                    .fontFamily(@r(app.string.PingFangSC_Regular))
            }
            .width(100.percent)

            Scroll() {
                List() {
                    ForEach(
                        this.mineItemIds,
                        itemGeneratorFunc: { itemId: String, idx: Int64 =>
                            ListItem() {
                                Column() {
                                    Flex(justifyContent: FlexAlign.SpaceBetween, alignItems: ItemAlign.Center) {
                                        Text(this.mineItemTitles[idx.position()])
                                            .fontSize(16)
                                            .height(40)
                                        Image(@r(app.media.ic_right_grey))
                                            .objectFit(ImageFit.Contain)
                                            .height(12)
                                            .width(7)
                                    }
                                    .height(48)
                                    .onClick({ _: ClickEvent =>
                                        if (idx.position() == 0) {
                                            // Align with ArkTS template: Mine -> DeviceListPageOne.
                                            this.stack.pushPathByName("device_list", "")
                                        } else if (idx.position() == 1) {
                                            this.stack.pushPathByName("check_updates", "")
                                        } else if (idx.position() == 2) {
                                            this.stack.pushPathByName("user_policy", "")
                                        } else if (idx.position() == 3) {
                                            this.stack.pushPathByName("settings", "")
                                        } else if (idx.position() == 4) {
                                            this.stack.pushPathByName("privacy_policy", "")
                                        } else if (idx.position() == 5) {
                                            this.stack.pushPathByName("about", "")
                                        } else if (idx.position() == 6) {
                                            this.stack.pushPathByName("permission_settings", "")
                                        } else if (idx.position() == 7) {
                                            this.stack.pushPathByName("push_settings", "")
                                        } else if (idx.position() == 8) {
                                            this.stack.pushPathByName("message", "")
                                        } else if (idx.position() == 9) {
                                            this.stack.pushPathByName("cache_clear", "")
                                        } else if (idx.position() == 10) {
                                            this.stack.pushPathByName("feedback", "")
                                        } else if (idx.position() == 11) {
                                            this.stack.pushPathByName("health_report", "")
                                        } else if (idx.position() == 12) {
                                            this.stack.pushPathByName("heart_monitoring", "")
                                        }
                                    })

                                    Row() {}
                                        .height(1)
                                        .width(100.percent)
                                        .backgroundColor(@r(app.color.borderColor))
                                }
                            }
                            .backgroundColor(Color.White)
                            .margin(left: 24, right: 24)
                            .height(48)
                        },
                        keyGeneratorFunc: { itemId: String, idx: Int64 => return "${idx}_${itemId}" }
                    )
                }
                .borderRadius(topLeft: 24, topRight: 24)
                .backgroundColor(Color.White)
                .clip(true)
            }
            .scrollBar(BarState.Off)
            .layoutWeight(1)
        }
        .height(100.percent)
        .width(100.percent)
        .backgroundColor(@r(app.color.mineBgColor))
    }
}
