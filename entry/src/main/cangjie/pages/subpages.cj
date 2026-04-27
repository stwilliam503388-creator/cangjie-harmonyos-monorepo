package ohos_app_cangjie_entry.pages

import kit.ArkUI.*
import kit.LocalizationKit.*
import ohos.arkui.state_macro_manage.*
import ohos.web.webview.*
import kit.AbilityKit.{AbilityAccessCtrl, BundleManager, BundleFlag, GrantStatus, Permissions}
import std.sync.*

@Component
public class SettingsPage {
    @Consume var stack: NavPathStack

    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    func build() {
        NavDestination() {
            Column() {
                Scroll() {
                    List() {
                        ForEach(
                            [
                                @r(app.string.set_count_danger),
                                @r(app.string.count_style),
                                @r(app.string.lanyan_style),
                                @r(app.string.third_about),
                                @r(app.string.user_personal_style),
                                @r(app.string.back_count_style)
                            ],
                            itemGeneratorFunc: { title: AppResource, idx: Int64 =>
                                ListItem() {
                                    Column() {
                                        Flex(justifyContent: FlexAlign.SpaceBetween, alignItems: ItemAlign.Center) {
                                            Text(title)
                                                .fontSize(16)
                                                .height(40)
                                            Image(@r(app.media.ic_right_grey))
                                                .objectFit(ImageFit.Contain)
                                                .height(12)
                                                .width(7)
                                        }
                                        .height(48)
                                        .onClick({ _: ClickEvent =>
                                            if (idx.position() == 3) {
                                                this.stack.pushPathByName("common_new", "")
                                            } else if (idx.position() == 4) {
                                                this.stack.pushPathByName("secret", "")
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
                            },
                            keyGeneratorFunc: { title: AppResource, idx: Int64 => return "${idx}" }
                        )
                    }
                    .backgroundColor(Color.White)
                    .clip(true)
                }
                .scrollBar(BarState.Off)
            }
            .width(100.percent)
            .height(100.percent)
        }
        .title("设置")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .backgroundColor(@r(app.color.mineBgColor))
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class AddDevicePage {
    @Consume var stack: NavPathStack

    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    // Align with ArkTS template AddDeviceDemoOne: show connecting state
    @State var connectingIdx: Int64 = -1

    // Align with ArkTS template AddDeviceDemoOne behavior: a list of discovered devices
    // (Cangjie demo: mock list; keep UI & click behavior consistent)
    @State var foundDeviceNames: Array<String> = []
    private var deviceBgs: Array<AppResource> = [
        @r(app.media.img_26),
        @r(app.media.img_27),
        @r(app.media.img_28),
        @r(app.media.img_29),
        @r(app.media.img_30)
    ]

    @State var connectedIdx: Int64 = -1

    @State var bluetoothGranted: Bool = true

    func refreshBluetoothPermissionState(): Unit {
        try {
            let tokenID = BundleManager.getBundleInfoForSelf(BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)
                .appInfo.accessTokenId
            let atManager = AbilityAccessCtrl.createAtManager()
            let p: Permissions = "ohos.permission.ACCESS_BLUETOOTH"
            this.bluetoothGranted = (atManager.checkAccessToken(tokenID, p) != GrantStatus.PermissionDenied)
        } catch (e: Exception) {
            this.bluetoothGranted = false
        }
    }

    func ensureMockScanList() {
        if (this.foundDeviceNames.size > 0) {
            return
        }
        this.foundDeviceNames = [
            "BLE Device A",
            "BLE Device B",
            "BLE Device C",
            "BLE Device D",
            "BLE Device E"
        ]
    }

    func build() {
        NavDestination() {
            Column() {
                Image(@r(app.media.img_25))
                    .width(140)
                    .height(48)
                    .margin(top: 16, left: -220)

                if (!this.bluetoothGranted) {
                    Text("未授予蓝牙权限，无法连接设备")
                        .fontSize(12)
                        .opacity(0.7)
                        .margin(top: 8, left: 24)
                }

                Scroll() {
                    Column() {
                        ForEach(
                            this.foundDeviceNames,
                            itemGeneratorFunc: { name: String, idx: Int64 =>
                                Stack(alignContent: Alignment.TopStart) {
                                    Image(this.deviceBgs[(idx.position() % Int64(this.deviceBgs.size)).position()])
                                        .width(340)
                                        .height(64)
                                        .margin(top: 12, left: 10)

                                    Row() {}
                                        .width(200)
                                        .height(40)
                                        .backgroundColor(Color.White)
                                        .margin(top: 30, left: 60)

                                    Text(name)
                                        .fontSize(16)
                                        .fontWeight(FontWeight.Bold)
                                        .margin(top: 35, left: 65)

                                    Row() {}
                                        .backgroundColor(0xFFF3F3F3)
                                        .width(80)
                                        .height(31)
                                        .margin(top: 30, left: 260)
                                        .borderRadius(20)

                                    if (this.connectedIdx == idx.position()) {
                                        Text("已连接")
                                            .fontSize(14)
                                            .fontWeight(FontWeight.Bold)
                                            .fontColor(0xFFFB6522)
                                            .margin(top: 37, left: 278)
                                            .onClick({ _: ClickEvent =>
                                                this.connectedIdx = -1
                                            })
                                    } else {
                                        if (this.connectingIdx == idx.position()) {
                                            // Cangjie demo: no BLE API; keep a manual connecting state.
                                            LoadingProgress()
                                                .height(40)
                                                .width(50)
                                                .margin(top: 27, left: 275)

                                            Row() {}
                                                .width(100)
                                                .height(50)
                                                .backgroundColor(Color.White)
                                                .margin(top: 20, left: 260)
                                                .opacity(0.0)
                                                .onClick({ _: ClickEvent =>
                                                    this.connectingIdx = -1
                                                    this.connectedIdx = idx.position()
                                                })
                                        } else {
                                            Text("连接")
                                                .fontSize(14)
                                                .fontWeight(FontWeight.Bold)
                                                .fontColor(0xFFFB6522)
                                                .margin(top: 37, left: 285)
                                                .onClick({ _: ClickEvent =>
                                                    if (!this.bluetoothGranted) {
                                                        return
                                                    }
                                                    this.connectingIdx = idx.position()
                                                })
                                        }
                                    }
                                }
                                .margin(left: -30)
                            },
                            keyGeneratorFunc: { name: String, idx: Int64 => return "${idx}_${name}" }
                        )

                        Stack() {
                            Image(@r(app.media.img_33))
                                .width(340)
                                .height(40)
                                .margin(top: 64, left: 10)
                            Row() {}
                                .width(100)
                                .height(50)
                                .backgroundColor(Color.White)
                                .margin(top: 32, left: 240)
                                .opacity(0.0)
                        }
                    }
                }
                .scrollBar(BarState.Off)
            }
            .width(100.percent)
            .height(100.percent)
        }
        .title("添加设备")
        // Align with ArkTS template: fixed top padding.
        .padding(top: 30)
        .backgroundColor(0xFFF1F3F5)
        .onAppear({ =>
            this.refreshBluetoothPermissionState()
            this.ensureMockScanList()
        })
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class MyDevicesPage {
    @Consume var stack: NavPathStack

    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    func build() {
        NavDestination() {
            Column() {
                Stack() {
                    Image(@r(app.media.img_19))
                        .width(350)
                        .margin(left: 0)
                    Row() {}
                        .width(50)
                        .height(50)
                        .backgroundColor(Color.White)
                        .margin(left: -300)
                        .opacity(0.0)
                        .onClick({ _: ClickEvent =>
                            this.stack.pop()
                        })
                }
                .margin(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)

                Row() {
                    Image(@r(app.media.img_20))
                        .width(200)
                }
                .margin(top: 39)

                Image(@r(app.media.img_21))
                    .width(219.66)
                    .height(260)
                    .margin(top: 52)

                Stack() {
                    Image(@r(app.media.img_22))
                        .width(192)
                        .height(40)

                    // Invisible but addressable click target for UI automation.
                    Text("添加设备")
                        .width(192)
                        .height(40)
                        .opacity(0.0)
                        .onClick({ _: ClickEvent =>
                            this.stack.pushPathByName("device_add", "")
                        })
                }
                .margin(top: 48)

                Image(@r(app.media.img_23))
                    .width(328)
                    .height(56)
                    .margin(top: 24)
            }
            .height(100.percent)
            .width(100.percent)
            .backgroundColor(0xFFF1F3F5)
        }
        .hideTitleBar(true)
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class DeviceListPage {
    @Consume var stack: NavPathStack

    func build() {
        NavDestination() {
            Column() {
                Column() {
                    Stack() {
                        Image(@r(app.media.img_19))
                            .width(328)
                            .height(56)
                            .margin(left: 0)
                        Row() {}
                            .width(50)
                            .height(50)
                            .backgroundColor(Color.White)
                            .margin(left: -300)
                            .opacity(0.0)
                            .onClick({ _: ClickEvent =>
                                this.stack.pop()
                            })
                    }
                    .margin(top: 30)

                    Image(@r(app.media.img_25))
                        .width(140)
                        .height(48)
                        .margin(top: 16, left: -1)

                    Stack() {
                        Image(@r(app.media.img_26))
                            .width(340)
                            .height(64)
                            .margin(top: 12, left: 10)
                        Row() {}
                            .width(100)
                            .height(50)
                            .backgroundColor(Color.White)
                            .margin(top: 28, left: 240)
                            .opacity(0.0)
                            .onClick({ _: ClickEvent =>
                                this.stack.pushPathByName("device_add", "")
                            })
                    }

                    Stack() {
                        Image(@r(app.media.img_27))
                            .width(340)
                            .height(64)
                            .margin(top: 12, left: 10)
                        Row() {}
                            .width(100)
                            .height(50)
                            .backgroundColor(Color.White)
                            .margin(top: 28, left: 240)
                            .opacity(0.0)
                            .onClick({ _: ClickEvent =>
                                this.stack.pushPathByName("device_add", "")
                            })
                    }

                    Stack() {
                        Image(@r(app.media.img_28))
                            .width(340)
                            .height(64)
                            .margin(top: 12, left: 10)
                        Row() {}
                            .width(100)
                            .height(50)
                            .backgroundColor(Color.White)
                            .margin(top: 28, left: 240)
                            .opacity(0.0)
                            .onClick({ _: ClickEvent =>
                                this.stack.pushPathByName("device_add", "")
                            })
                    }

                    Stack() {
                        Image(@r(app.media.img_29))
                            .width(340)
                            .height(64)
                            .margin(top: 12, left: 10)
                        Row() {}
                            .width(100)
                            .height(50)
                            .backgroundColor(Color.White)
                            .margin(top: 28, left: 240)
                            .opacity(0.0)
                            .onClick({ _: ClickEvent =>
                                this.stack.pushPathByName("device_add", "")
                            })
                    }

                    Stack() {
                        Image(@r(app.media.img_30))
                            .width(340)
                            .height(64)
                            .margin(top: 12, left: 10)
                        Row() {}
                            .width(100)
                            .height(50)
                            .backgroundColor(Color.White)
                            .margin(top: 28, left: 240)
                            .opacity(0.0)
                            .onClick({ _: ClickEvent =>
                                this.stack.pushPathByName("device_add", "")
                            })
                    }

                    Stack() {
                        Image(@r(app.media.img_31))
                            .width(340)
                            .height(64)
                            .margin(top: 12, left: 10)
                        Row() {}
                            .width(100)
                            .height(50)
                            .backgroundColor(Color.White)
                            .margin(top: 28, left: 240)
                            .opacity(0.0)
                            .onClick({ _: ClickEvent =>
                                this.stack.pushPathByName("device_add", "")
                            })
                    }

                    Stack() {
                        Image(@r(app.media.img_33))
                            .width(340)
                            .height(40)
                            .margin(top: 84, left: 10)
                    }
                }
                .alignItems(HorizontalAlign.Start)
                .width(90.percent)
            }
            .height(100.percent)
            .width(100.percent)
            .backgroundColor(0xFFF1F3F5)
        }
        .hideTitleBar(true)
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class MyselfPage {
    @Consume var stack: NavPathStack

    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    func build() {
        NavDestination() {
            Scroll() {
                List() {
                    ForEach(
                        [
                            @r(app.string.third_about),
                            @r(app.string.user_personal_style)
                        ],
                        itemGeneratorFunc: { title: AppResource, idx: Int64 =>
                            ListItem() {
                                Column() {
                                    Flex(justifyContent: FlexAlign.SpaceBetween, alignItems: ItemAlign.Center) {
                                        Text(title)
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
                                            this.stack.pushPathByName("common_new", "")
                                        } else if (idx.position() == 1) {
                                            this.stack.pushPathByName("secret", "")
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
                        },
                        keyGeneratorFunc: { title: AppResource, idx: Int64 => return "${idx}" }
                    )
                }
                .backgroundColor(Color.White)
                .clip(true)
            }
            .scrollBar(BarState.Off)
            .width(100.percent)
            .height(100.percent)
        }
        .title("隐私政策")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .backgroundColor(@r(app.color.mineBgColor))
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class MessagePage {
    @Consume var stack: NavPathStack

    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    @State var currentIndex: Int32 = 0

    var titles: Array<String> = ["个人消息", "客服消息"]

    func build() {
        NavDestination() {
            Column() {
                Tabs(barPosition: BarPosition.Start, index: this.currentIndex) {
                    TabContent() {
                        List(space: 5) {
                            ListItem() {
                                Row() {
                                    Row(space: 10) {
                                        Image(@r(app.media.app_icon))
                                            .width(40)
                                        Column(space: 5) {
                                            Flex(justifyContent: FlexAlign.SpaceBetween) {
                                                Text("健康运动通知")
                                                Text("2021-06-08")
                                                    .fontSize(12)
                                            }
                                            .width(80.percent)
                                            Text("欢迎来到健康运动")
                                                .fontSize(12)
                                        }
                                        .alignItems(HorizontalAlign.Start)
                                    }
                                    .margin(left: 20)
                                }
                                .width(100.percent)
                            }
                            .backgroundColor(Color.White)
                            .width(100.percent)
                            .height(70)

                            ListItem() {
                                Row() {
                                    Row(space: 10) {
                                        Image(@r(app.media.app_icon))
                                            .width(40)
                                        Column(space: 5) {
                                            Flex(justifyContent: FlexAlign.SpaceBetween) {
                                                Text("监控通知")
                                                Text("2021-06-08")
                                                    .fontSize(12)
                                            }
                                            .width(80.percent)
                                            Text("欢迎来到健康运动")
                                                .fontSize(12)
                                        }
                                        .alignItems(HorizontalAlign.Start)
                                    }
                                    .margin(left: 20)
                                }
                                .width(100.percent)
                            }
                            .backgroundColor(Color.White)
                            .width(100.percent)
                            .height(70)

                            ListItem() {
                                Row() {
                                    Row(space: 10) {
                                        Image(@r(app.media.app_icon))
                                            .width(40)
                                        Column(space: 5) {
                                            Flex(justifyContent: FlexAlign.SpaceBetween) {
                                                Text("健康通知")
                                                Text("2021-06-08")
                                                    .fontSize(12)
                                            }
                                            .width(80.percent)
                                            Text("欢迎来到健康运动")
                                                .fontSize(12)
                                        }
                                        .alignItems(HorizontalAlign.Start)
                                    }
                                    .margin(left: 20)
                                }
                                .width(100.percent)
                            }
                            .backgroundColor(Color.White)
                            .width(100.percent)
                            .height(70)
                        }
                        .width(100.percent)
                        .height(98.percent)
                    }
                    .tabBar({=>
                        Column() {
                            Text(this.titles[0])
                                .fontColor(if (this.currentIndex == 0) { 0xFF1698CE } else { 0xFF6B6B6B })
                        }
                    })
                    .backgroundColor(@r(app.color.primaryBgColor))

                    TabContent() {
                        List() {
                            ListItem() {
                                Row() {
                                    Row(space: 10) {
                                        Image(@r(app.media.app_icon))
                                            .width(40)
                                        Column(space: 5) {
                                            Flex(justifyContent: FlexAlign.SpaceBetween) {
                                                Text("健康通知")
                                                Text("2021-06-08")
                                                    .fontSize(12)
                                            }
                                            .width(80.percent)
                                            Text("欢迎来到健康运动")
                                                .fontSize(12)
                                        }
                                        .alignItems(HorizontalAlign.Start)
                                    }
                                    .margin(left: 20)
                                }
                                .width(100.percent)
                            }
                            .backgroundColor(Color.White)
                            .width(100.percent)
                            .height(70)
                        }
                        .width(100.percent)
                        .height(100.percent)
                        .margin(top: 10)
                    }
                    .tabBar({=>
                        Column() {
                            Text(this.titles[1])
                                .fontColor(if (this.currentIndex == 1) { 0xFF1698CE } else { 0xFF6B6B6B })
                        }
                    })
                    .backgroundColor(@r(app.color.primaryBgColor))
                }
                .animationDuration(Some(0.0))
                .backgroundColor(Color.White)
                .onChange({ index: Int32 =>
                    this.currentIndex = index
                })
            }
            .width(100.percent)
            .height(100.percent)
            .backgroundColor(0xFFF3F2F7)
        }
        .title("消息中心")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class CheckUpdatesPage {
    @Consume var stack: NavPathStack
    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    func build() {
        NavDestination() {
            Column() {
                Text("当前已是最新版本")
                    .fontSize(16)
                    .fontColor(0xFF333333)
                Text("无可用更新")
                    .fontSize(12)
                    .opacity(0.6)
                    .margin(top: 8)
            }
            .width(100.percent)
            .height(100.percent)
            .justifyContent(FlexAlign.Center)
        }
        .title("检查更新")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .backgroundColor(@r(app.color.mineBgColor))
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class UserPolicyPage {
    @Consume var stack: NavPathStack
    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    func build() {
        NavDestination() {
            Scroll() {
                Column(space: 12) {
                    Text("用户协议")
                        .fontSize(18)
                        .fontWeight(FontWeight.W600)
                    Text("本页面为示例占位，用于保证路由完整与运行不崩溃。")
                        .fontSize(14)
                        .opacity(0.7)
                    Text("后续可替换为真实协议内容或加载 Web 页面。")
                        .fontSize(14)
                        .opacity(0.7)
                }
                .padding(24)
                .width(100.percent)
            }
            .scrollBar(BarState.Off)
        }
        .title("用户协议")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .backgroundColor(@r(app.color.mineBgColor))
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class PrivacyPolicyPage {
    @Consume var stack: NavPathStack
    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    func build() {
        NavDestination() {
            Scroll() {
                Column(space: 12) {
                    Text("隐私政策")
                        .fontSize(18)
                        .fontWeight(FontWeight.W600)
                    Text("本页面为示例占位，用于保证路由完整与运行不崩溃。")
                        .fontSize(14)
                        .opacity(0.7)
                    Text("后续可替换为真实隐私政策内容或加载 Web 页面。")
                        .fontSize(14)
                        .opacity(0.7)
                }
                .padding(24)
                .width(100.percent)
            }
            .scrollBar(BarState.Off)
        }
        .title("隐私政策")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .backgroundColor(@r(app.color.mineBgColor))
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class AboutPage {
    @Consume var stack: NavPathStack
    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    func build() {
        NavDestination() {
            Column(space: 10) {
                Image(@r(app.media.app_icon))
                    .width(64)
                    .height(64)
                    .borderRadius(14)
                Text("SportsHealth")
                    .fontSize(18)
                    .fontWeight(FontWeight.W600)
                Text("版本 1.0.0")
                    .fontSize(12)
                    .opacity(0.6)
            }
            .width(100.percent)
            .height(100.percent)
            .justifyContent(FlexAlign.Center)
        }
        .title("关于")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .backgroundColor(@r(app.color.mineBgColor))
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class PermissionSettingsPage {
    @Consume var stack: NavPathStack
    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    func build() {
        NavDestination() {
            Column(space: 12) {
                Text("如需修改权限，请前往系统设置中手动开启。")
                    .fontSize(14)
                    .opacity(0.7)
                Text("提示：若曾拒绝且不再询问，应用将无法再次弹窗申请。")
                    .fontSize(12)
                    .opacity(0.6)
            }
            .padding(24)
            .width(100.percent)
            .height(100.percent)
        }
        .title("权限设置")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .backgroundColor(@r(app.color.mineBgColor))
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class PushSettingsPage {
    @Consume var stack: NavPathStack
    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    @State var enablePush: Bool = true

    func build() {
        NavDestination() {
            Column() {
                Row() {
                    Text("推送消息")
                        .fontSize(16)
                    Toggle(ToggleType.Switch, isOn: this.enablePush)
                        .onChange({ v: Bool =>
                            this.enablePush = v
                        })
                }
                .width(100.percent)
                .justifyContent(FlexAlign.SpaceBetween)
                .padding(24)
            }
            .width(100.percent)
            .height(100.percent)
        }
        .title("推送消息设置")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .backgroundColor(@r(app.color.mineBgColor))
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class CacheClearPage {
    @Consume var stack: NavPathStack
    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    @State var cleared: Bool = false

    func build() {
        NavDestination() {
            Column(space: 16) {
                Text(if (this.cleared) { "已清理缓存" } else { "缓存大小：--" })
                    .fontSize(14)
                    .opacity(0.7)
                Button("清理")
                    .width(120)
                    .height(40)
                    .backgroundColor(0xFFFB6522)
                    .fontColor(Color.White)
                    .onClick({ _: ClickEvent =>
                        this.cleared = true
                    })
            }
            .padding(24)
            .width(100.percent)
            .height(100.percent)
        }
        .title("缓存清除")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .backgroundColor(@r(app.color.mineBgColor))
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class FeedbackPage {
    @Consume var stack: NavPathStack
    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    @State var text: String = ""
    @State var submitted: Bool = false

    func build() {
        NavDestination() {
            Column(space: 12) {
                if (this.submitted) {
                    Text("已提交，感谢反馈")
                        .fontSize(16)
                } else {
                    TextArea(text: this.text)
                        .height(160)
                        .onChange({ v: String =>
                            this.text = v
                        })
                    Button("提交")
                        .width(120)
                        .height(40)
                        .backgroundColor(0xFFFB6522)
                        .fontColor(Color.White)
                        .onClick({ _: ClickEvent =>
                            this.submitted = true
                        })
                }
            }
            .padding(24)
            .width(100.percent)
            .height(100.percent)
        }
        .title("意见反馈")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .backgroundColor(@r(app.color.mineBgColor))
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class HealthReportPage {
    @Consume var stack: NavPathStack

    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    func build() {
        NavDestination() {
            Column() {
                List(space: 5) {
                    ListItem() {
                        Row() {
                            Row(space: 10) {
                                Image(@r(app.media.app_icon))
                                    .width(40)
                                Column(space: 5) {
                                    Flex(justifyContent: FlexAlign.SpaceBetween) {
                                        Text("健康周报")
                                        Text("2021-06-08")
                                            .fontSize(12)
                                    }
                                    .width(80.percent)
                                }
                                .alignItems(HorizontalAlign.Start)
                            }
                            .margin(left: 20)
                        }
                        .width(100.percent)
                    }
                    .backgroundColor(Color.White)
                    .width(100.percent)
                    .height(70)

                    ListItem() {
                        Row() {
                            Row(space: 10) {
                                Image(@r(app.media.app_icon))
                                    .width(40)
                                Column(space: 5) {
                                    Flex(justifyContent: FlexAlign.SpaceBetween) {
                                        Text("健康周报")
                                        Text("2021-06-08")
                                            .fontSize(12)
                                    }
                                    .width(80.percent)
                                }
                                .alignItems(HorizontalAlign.Start)
                            }
                            .margin(left: 20)
                        }
                        .width(100.percent)
                    }
                    .backgroundColor(Color.White)
                    .width(100.percent)
                    .height(70)

                    ListItem() {
                        Row() {
                            Row(space: 10) {
                                Image(@r(app.media.app_icon))
                                    .width(40)
                                Column(space: 5) {
                                    Flex(justifyContent: FlexAlign.SpaceBetween) {
                                        Text("健康周报")
                                        Text("2021-06-08")
                                            .fontSize(12)
                                    }
                                    .width(80.percent)
                                }
                                .alignItems(HorizontalAlign.Start)
                            }
                            .margin(left: 20)
                        }
                        .width(100.percent)
                    }
                    .backgroundColor(Color.White)
                    .width(100.percent)
                    .height(70)
                }
                .width(100.percent)
                .height(98.percent)
                .margin(top: 10)
            }
            .width(100.percent)
            .height(100.percent)
            .backgroundColor(0xFFF3F2F7)
        }
        .title("健康报告")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class HeartMonitoringPage {
    @Consume var stack: NavPathStack

    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    @State var check: Int64 = 2
    var time: Array<String> = ["时", "日", "周", "月", "年"]

    func build() {
        NavDestination() {
            Column() {
                Column() {
                    Row() {
                        ForEach(
                            this.time,
                            itemGeneratorFunc: { item: String, idx: Int64 =>
                                Text(item)
                                    .borderRadius(5)
                                    .width(20.percent)
                                    .height(100.percent)
                                    .textAlign(TextAlign.Center)
                                    .backgroundColor(if (idx.position() == this.check) { Color.White } else { Color.Transparent })
                                    .onClick({ _: ClickEvent =>
                                        this.check = idx.position()
                                    })
                            },
                            keyGeneratorFunc: { item: String, idx: Int64 => return "${idx}" }
                        )
                    }
                    .width(100.percent)
                    .height(30)
                    .justifyContent(FlexAlign.SpaceBetween)
                    .backgroundColor(0xFFE6E6E7)
                    .margin(top: 10)
                    .padding(2)
                    .borderRadius(5)

                    Text("今天")
                        .width(100.percent)
                        .margin(top: 20, bottom: 30)
                        .fontWeight(FontWeight.W500)
                        .fontSize(16)

                    Row() {}
                        .height(25.percent)

                    Flex(justifyContent: FlexAlign.SpaceBetween) {
                        Text("最新")
                            .fontSize(13)
                        Text("75次/分")
                            .fontSize(13)
                    }
                    .width(100.percent)
                    .height(30)
                    .backgroundColor(0xFFE6E6E7)
                    .padding(left: 10, right: 10)
                    .borderRadius(10)
                    .margin(top: 30, bottom: 20)

                    Text("显示更多心率数据")
                        .fontColor(0xFF007DFF)
                        .fontSize(14)
                        .margin(bottom: 30)
                }
                .backgroundColor(Color.White)
                .padding(left: 15, right: 15)

                Column() {
                    Text("关于心率")
                        .width(100.percent)
                        .fontSize(18)
                        .fontWeight(FontWeight.W600)
                    Text("心率是指正常人安静状态下每分钟心跳的次数，也叫安静心率，一般为60～100次/分，可因年龄、性别或其他生理因素产生个体差异。 一般来说，年龄越小，心率越快，老年人心跳比年轻人慢，女性的心率比同龄男性快，这些都是正常的生理现象。")
                        .backgroundColor(Color.White)
                        .width(100.percent)
                        .padding(10)
                        .borderRadius(10)
                        .margin(top: 10)
                }
                .padding(20)
            }
            .width(100.percent)
            .height(100.percent)
            .backgroundColor(0xFFE6E6E7)
        }
        .title("心率")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .onBackPressed({ =>
            this.stack.pop()
            return true
        })
    }
}

@Component
public class SecretPage {
    @Consume var stack: NavPathStack
    private let controller: WebviewController = WebviewController()

    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    @State var loading: Bool = true
    @State var showFallback: Bool = false

    private var loadTimeoutTimer: Option<Timer> = None

    func cancelLoadTimer(): Unit {
        match (this.loadTimeoutTimer) {
            case Some(t) => t.cancel()
            case _ => ()
        }
        this.loadTimeoutTimer = None
    }

    func armLoadTimer(): Unit {
        this.cancelLoadTimer()
        this.loadTimeoutTimer = Some(Timer.once(10000 * Duration.millisecond) {
            => launch {
                if (this.loading && !this.showFallback) {
                    try {
                        this.controller.stop()
                    } catch (e: Exception) {
                        ()
                    }
                    this.loading = false
                    this.showFallback = true
                }
            }
        })
    }

    func build() {
        NavDestination() {
            Column() {
                if (this.loading && !this.showFallback) {
                    Row(space: 8) {
                        LoadingProgress()
                            .width(16)
                            .height(16)
                        Text("正在加载...")
                            .fontSize(12)
                            .opacity(0.6)
                        Button("停止")
                            .height(28)
                            .backgroundColor(0xFFF3F2F7)
                            .onClick({ _: ClickEvent =>
                                this.cancelLoadTimer()
                                this.controller.stop()
                                this.loading = false
                                this.showFallback = true
                            })
                    }
                    .padding(left: 16, right: 16, top: 8, bottom: 8)
                    .width(100.percent)
                    .backgroundColor(0xFFFFFFFF)
                }

                if (this.showFallback) {
                    Column(space: 12) {
                        Text("页面未加载完成")
                            .fontSize(16)
                        Text("你可以刷新重试，或返回")
                            .fontSize(12)
                            .opacity(0.6)
                        Row(space: 12) {
                            Button("刷新")
                                .width(120)
                                .height(40)
                                .backgroundColor(0xFFFB6522)
                                .fontColor(Color.White)
                                .onClick({ _: ClickEvent =>
                                    this.showFallback = false
                                    this.loading = true
                                    this.armLoadTimer()
                                    this.controller.reload()
                                })
                            Button("返回")
                                .width(120)
                                .height(40)
                                .backgroundColor(0xFFF3F2F7)
                                .onClick({ _: ClickEvent =>
                                    this.stack.pop()
                                })
                        }
                    }
                    .padding(24)
                    .width(100.percent)
                    .height(100.percent)
                    .justifyContent(FlexAlign.Center)
                    .backgroundColor(0xFFFFFFFF)
                } else {
                    Web(src: @rawfile("index.html"), controller: this.controller)
                        .width(100.percent)
                        .height(100.percent)
                        .onPageBegin({ evt =>
                            this.loading = true
                            this.showFallback = false
                            this.armLoadTimer()
                        })
                        .onPageEnd({ evt =>
                            this.loading = false
                            this.showFallback = false
                            this.cancelLoadTimer()
                        })
                }
            }
            .width(100.percent)
            .height(100.percent)
        }
        .title("用户隐私数据清单")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .onAppear({ =>
            this.loading = true
            this.showFallback = false
            this.armLoadTimer()
        })
        .onBackPressed({ =>
            this.cancelLoadTimer()
            this.stack.pop()
            return true
        })
    }
}

@Component
public class CommonNewPage {
    @Consume var stack: NavPathStack
    private let controller: WebviewController = WebviewController()

    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0

    @State var loading: Bool = true
    @State var showFallback: Bool = false

    private var loadTimeoutTimer: Option<Timer> = None

    func cancelLoadTimer(): Unit {
        match (this.loadTimeoutTimer) {
            case Some(t) => t.cancel()
            case _ => ()
        }
        this.loadTimeoutTimer = None
    }

    func armLoadTimer(): Unit {
        this.cancelLoadTimer()
        this.loadTimeoutTimer = Some(Timer.once(10000 * Duration.millisecond) {
            => launch {
                if (this.loading && !this.showFallback) {
                    try {
                        this.controller.stop()
                    } catch (e: Exception) {
                        ()
                    }
                    this.loading = false
                    this.showFallback = true
                }
            }
        })
    }

    func build() {
        NavDestination() {
            Column() {
                if (this.loading && !this.showFallback) {
                    Row(space: 8) {
                        LoadingProgress()
                            .width(16)
                            .height(16)
                        Text("正在加载...")
                            .fontSize(12)
                            .opacity(0.6)
                        Button("停止")
                            .height(28)
                            .backgroundColor(0xFFF3F2F7)
                            .onClick({ _: ClickEvent =>
                                this.cancelLoadTimer()
                                this.controller.stop()
                                this.loading = false
                                this.showFallback = true
                            })
                    }
                    .padding(left: 16, right: 16, top: 8, bottom: 8)
                    .width(100.percent)
                    .backgroundColor(0xFFFFFFFF)
                }

                if (this.showFallback) {
                    Column(space: 12) {
                        Text("页面未加载完成")
                            .fontSize(16)
                        Text("你可以刷新重试，或返回")
                            .fontSize(12)
                            .opacity(0.6)
                        Row(space: 12) {
                            Button("刷新")
                                .width(120)
                                .height(40)
                                .backgroundColor(0xFFFB6522)
                                .fontColor(Color.White)
                                .onClick({ _: ClickEvent =>
                                    this.showFallback = false
                                    this.loading = true
                                    this.armLoadTimer()
                                    this.controller.reload()
                                })
                            Button("返回")
                                .width(120)
                                .height(40)
                                .backgroundColor(0xFFF3F2F7)
                                .onClick({ _: ClickEvent =>
                                    this.stack.pop()
                                })
                        }
                    }
                    .padding(24)
                    .width(100.percent)
                    .height(100.percent)
                    .justifyContent(FlexAlign.Center)
                    .backgroundColor(0xFFFFFFFF)
                } else {
                    Web(src: @rawfile("index.html"), controller: this.controller)
                        .width(100.percent)
                        .height(100.percent)
                        .onPageBegin({ evt =>
                            this.loading = true
                            this.showFallback = false
                            this.armLoadTimer()
                        })
                        .onPageEnd({ evt =>
                            this.loading = false
                            this.showFallback = false
                            this.cancelLoadTimer()
                        })
                }
            }
            .width(100.percent)
            .height(100.percent)
        }
        .title("第三方共享信息清单")
        .padding(top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)
        .onAppear({ =>
            this.loading = true
            this.showFallback = false
            this.armLoadTimer()
        })
        .onBackPressed({ =>
            this.cancelLoadTimer()
            this.stack.pop()
            return true
        })
    }
}
