package ohos_app_cangjie_entry.pages

import kit.ArkUI.*
import kit.LocalizationKit.*
import ohos.arkui.state_macro_manage.*
import kit.SensorServiceKit.*
import kit.PerformanceAnalysisKit.Hilog
import ohos.business_exception.BusinessException
import ohos.callback_invoke.*
import kit.AbilityKit.{AbilityAccessCtrl, BundleManager, BundleFlag, GrantStatus, Permissions}

@Component
public class RunTab {
    func build() {
        RunPage()
    }
}

@Component
class RunPage {
    @State var stepNum: Int64 = 0
    @State var pedometerSubscribed: Bool = false
    @State var motionGranted: Bool = true
    @StorageLink["topRectHeightPx"] var topRectHeightPx: Int64 = 0
    @StorageLink["bottomRectHeightPx"] var bottomRectHeightPx: Int64 = 0

    func updateSteps(v: Int64) {
        this.stepNum = v
    }

    func refreshPermissionState(): Unit {
        try {
            let tokenID = BundleManager.getBundleInfoForSelf(BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)
                .appInfo.accessTokenId
            let atManager = AbilityAccessCtrl.createAtManager()
            let p: Permissions = "ohos.permission.ACTIVITY_MOTION"
            this.motionGranted = (atManager.checkAccessToken(tokenID, p) != GrantStatus.PermissionDenied)
        } catch (e: Exception) {
            this.motionGranted = false
        }
    }

    func build() {
        Column() {
            Column() {
                Image(@r(app.media.img_36))
                    .width(328)
                    .height(56)
                    .margin(left: -10, top: getUIContext().px2vp(this.topRectHeightPx.px) ?? 0.vp)

                Stack() {
                    Image(@r(app.media.img_37))
                        .width(100.percent)
                        .margin(left: 0, top: 12)
                        .height(56)
                    Row() {}
                        .width(100)
                        .height(30)
                        .margin(left: -220)
                }

                Stack() {
                    Image(@r(app.media.img_43))
                        .width(100.percent)
                        .margin(left: 0, top: 50)
                        .height(415)

                    Column() {
                        Stack() {
                            Image(@r(app.media.img_39))
                                .width(160)
                                .margin(left: 0, top: 16)
                                .height(102)

                            Row() {}
                                .width(200)
                                .height(40)
                                .margin(left: -5, top: -300)
                                .backgroundColor(0xFFF1F3F5)

                            Text("${this.stepNum}")
                                .fontSize(40)
                                .margin(left: 23, top: -300)
                                .fontWeight(FontWeight.Bold)
                                .width(100)

                            Row() {}
                                .width(120)
                                .height(20)
                                .margin(left: -5, top: -230)
                                .backgroundColor(0xFFEAF4EC)

                            Text("累计步数")
                                .fontSize(15)
                                .margin(left: 38, top: -230)
                                .fontWeight(FontWeight.Bold)
                                .width(100)
                                .fontColor(0xFF999999)
                        }

                        if (!this.motionGranted) {
                            Text("未授予运动与健身权限，步数可能为0")
                                .fontSize(12)
                                .opacity(0.7)
                                .margin(top: 8)
                        }

                        Image(@r(app.media.img_40))
                            .width(216)
                            .margin(left: 0, top: 16)
                            .height(64)
                    }
                }

                Image(@r(app.media.img_41))
                    .width(328)
                    .margin(left: 0, top: 28)
                    .height(329)
            }
        }
        .height(100.percent)
        .width(100.percent)
        .padding(bottom: getUIContext().px2vp(this.bottomRectHeightPx.px) ?? 0.vp)
        .backgroundColor(0xFFF1F3F5)
        .onAppear({ =>
            this.refreshPermissionState()
            if (!this.motionGranted) {
                return
            }
            if (this.pedometerSubscribed) {
                return
            }
            try {
                let callback = PedometerCallback(this)
                let options = Options(interval: IntervalOption.SensorNumber(100000000))
                on(SensorId.Pedometer, callback, option: options)
                this.pedometerSubscribed = true
            } catch (e: BusinessException) {
                Hilog.error(0, "Cangjie", "Pedometer subscribe failed. Code: ${e.code}, message: ${e.message}", "")
            }
        })
    }
}

class PedometerCallback <: Callback1Argument<PedometerResponse> {
    var owner: RunPage
    init(owner: RunPage) {
        this.owner = owner
    }

    public func invoke(err: ?BusinessException, arg: PedometerResponse): Unit {
        match (err) {
            case Some(e) =>
                Hilog.error(0, "Cangjie", "Pedometer callback error. Code: ${e.code}, message: ${e.message}", "")
                return
            case _ => ()
        }
        this.owner.updateSteps(arg.steps)
    }
}
