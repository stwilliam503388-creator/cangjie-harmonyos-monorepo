package ohos_app_cangjie_entry.pages

import kit.ArkUI.*
import kit.LocalizationKit.*
import ohos.arkui.state_macro_manage.*

@Component
public class HomeTab {
    func build() {
        HomePage()
    }
}

@Component
class HomePage {
    @Consume var stack: NavPathStack

    func build() {
        Stack() {
            Column() {
                Stack() {
                    Image(@r(app.media.img_3))
                        .width(100.percent)
                        .margin(left: 40)
                    // Invisible but addressable click target for UI automation.
                    Text(@r(app.string.mine_personal_data))
                        .width(50)
                        .height(50)
                        .backgroundColor(Color.White)
                        .margin(left: 300)
                        .opacity(0.0)
                        .onClick({ _: ClickEvent =>
                            // Align with ArkTS template: Home -> MyDeviceOne (device list)
                            this.stack.pushPathByName("my_devices", "")
                        })
                }
                .margin(top: 30)

                Row() {
                    Image(@r(app.media.img_16))
                        .height(21)
                }
                .margin(left: -220)

                Scroll() {
                    Column() {
                        Row() {
                            Image(@r(app.media.img_6))
                                .width(166)
                                .height(144)
                                .margin(top: 33)
                            Image(@r(app.media.img_9))
                                .width(36)
                                .margin(left: 31)
                        }
                        .margin(left: 50)

                        Image(@r(app.media.img_10))
                            .width(304)
                            .margin(top: 20.5)
                        Image(@r(app.media.img_17))
                            .width(328)
                            .margin(top: 20.5)
                        Image(@r(app.media.img_13))
                            .width(328)
                            .margin(top: 12)
                        Image(@r(app.media.img_14))
                            .width(328)
                            .margin(top: 6.5)
                    }
                }
                .layoutWeight(1)
                .scrollBar(BarState.Off)
            }
            .backgroundColor(@r(app.color.primaryBgColor))
        }
    }
}
