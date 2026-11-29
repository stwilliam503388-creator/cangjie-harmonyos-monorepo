package ohos_app_cangjie_entry

import kit.ArkUI.*
import kit.LocalizationKit.*
import ohos.arkui.state_macro_manage.*

import ohos_app_cangjie_entry.pages.HomeTab
import ohos_app_cangjie_entry.pages.RunTab
import ohos_app_cangjie_entry.pages.FindTab
import ohos_app_cangjie_entry.pages.ShopTab
import ohos_app_cangjie_entry.pages.MineTab
import ohos_app_cangjie_entry.pages.SettingsPage
import ohos_app_cangjie_entry.pages.AddDevicePage
import ohos_app_cangjie_entry.pages.MyDevicesPage
import ohos_app_cangjie_entry.pages.DeviceListPage
import ohos_app_cangjie_entry.pages.MyselfPage
import ohos_app_cangjie_entry.pages.MessagePage
import ohos_app_cangjie_entry.pages.HealthReportPage
import ohos_app_cangjie_entry.pages.HeartMonitoringPage
import ohos_app_cangjie_entry.pages.SecretPage
import ohos_app_cangjie_entry.pages.CommonNewPage
import ohos_app_cangjie_entry.pages.CheckUpdatesPage
import ohos_app_cangjie_entry.pages.UserPolicyPage
import ohos_app_cangjie_entry.pages.PrivacyPolicyPage
import ohos_app_cangjie_entry.pages.AboutPage
import ohos_app_cangjie_entry.pages.PermissionSettingsPage
import ohos_app_cangjie_entry.pages.PushSettingsPage
import ohos_app_cangjie_entry.pages.CacheClearPage
import ohos_app_cangjie_entry.pages.FeedbackPage

@Builder
func appPageMap(name: String, param: Any) {
    if (name == "settings") {
        SettingsPage()
    } else if (name == "device_add") {
        AddDevicePage()
    } else if (name == "my_devices") {
        MyDevicesPage()
    } else if (name == "device_list") {
        DeviceListPage()
    } else if (name == "myself") {
        MyselfPage()
    } else if (name == "message") {
        MessagePage()
    } else if (name == "health_report") {
        HealthReportPage()
    } else if (name == "heart_monitoring") {
        HeartMonitoringPage()
    } else if (name == "secret") {
        SecretPage()
    } else if (name == "common_new") {
        CommonNewPage()
    } else if (name == "check_updates") {
        CheckUpdatesPage()
    } else if (name == "user_policy") {
        UserPolicyPage()
    } else if (name == "privacy_policy") {
        PrivacyPolicyPage()
    } else if (name == "about") {
        AboutPage()
    } else if (name == "permission_settings") {
        PermissionSettingsPage()
    } else if (name == "push_settings") {
        PushSettingsPage()
    } else if (name == "cache_clear") {
        CacheClearPage()
    } else if (name == "feedback") {
        FeedbackPage()
    } else {
        Column() {
            Text("Not Found")
                .fontSize(18)
                .fontWeight(FontWeight.W600)
            Text(name)
                .fontSize(14)
                .opacity(0.6)
                .margin(top: 4)
        }
        .padding(24)
        .width(100.percent)
        .height(100.percent)
    }
}

@Entry
@Component
class EntryView {
    @State var currentIndex: Int32 = 0
    var tabsController: TabsController = TabsController()
    @Provide var stack: NavPathStack = NavPathStack()

    func tabIcon(index: Int32): ResourceStr {
        if (index == 0) {
            return @r(app.media.ic_public_home)
        } else if (index == 1) {
            return @r(app.media.ic_public_run)
        } else if (index == 2) {
            return @r(app.media.ic_public_find)
        } else if (index == 3) {
            return @r(app.media.ic_public_cart)
        }
        return @r(app.media.ic_public_person)
    }

    func tabIconSelected(index: Int32): ResourceStr {
        if (index == 0) {
            return @r(app.media.ic_public_home_sel)
        } else if (index == 1) {
            return @r(app.media.ic_public_run_sel)
        } else if (index == 2) {
            return @r(app.media.ic_public_find_sel)
        } else if (index == 3) {
            return @r(app.media.ic_public_cart_sel)
        }
        return @r(app.media.ic_public_person_sel)
    }

    @Builder
    func tabBuilder(index: Int32, title: AppResource) {
        Column() {
            Image(if (this.currentIndex == index) { this.tabIconSelected(index) } else { this.tabIcon(index) })
                .width(24)
                .height(24)
                .objectFit(ImageFit.Contain)
            Text(title)
                .fontSize(10)
                .margin(top: 4)
                .fontColor(if (this.currentIndex == index) { 0xFFFB6522 } else { @r(app.color.tabTitleColor) })
        }
        .justifyContent(FlexAlign.Center)
        .width(100.percent)
        .height(100.percent)
    }

    func build() {
        Navigation(this.stack) {
            Tabs(barPosition: BarPosition.End, controller: this.tabsController, index: this.currentIndex) {
                TabContent() {
                    HomeTab()
                }
                .tabBar({=> bind(this.tabBuilder, this)(0, @r(app.string.tab_home)) })

                TabContent() {
                    RunTab()
                }
                .tabBar({=> bind(this.tabBuilder, this)(1, @r(app.string.tab_run)) })

                TabContent() {
                    FindTab()
                }
                .tabBar({=> bind(this.tabBuilder, this)(2, @r(app.string.tab_find)) })

                TabContent() {
                    ShopTab()
                }
                .tabBar({=> bind(this.tabBuilder, this)(3, @r(app.string.tab_shop)) })

                TabContent() {
                    MineTab()
                }
                .tabBar({=> bind(this.tabBuilder, this)(4, @r(app.string.tab_mine)) })
            }
            .barHeight(56)
            .barMode(BarMode.Fixed)
            .scrollable(false)
            .onChange({ index: Int32 =>
                this.currentIndex = index
            })
            .width(100.percent)
            .height(100.percent)
        }
        .hideTitleBar(true)
        .navDestination(bind(appPageMap, this))
    }
}
