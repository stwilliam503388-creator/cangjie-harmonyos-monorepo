package ohos_app_cangjie_entry

import kit.PerformanceAnalysisKit.Hilog
import kit.AbilityKit.Want
import kit.AbilityKit.UIAbility
import kit.AbilityKit.LaunchParam
import kit.AbilityKit.LaunchReason
import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos.business_exception.BusinessException
import kit.AbilityKit.{AbilityAccessCtrl, BundleManager, BundleFlag, GrantStatus, Permissions, UIAbilityContext}
import ohos.security.permission_request_result.PermissionRequestResult

class MainAbility <: UIAbility {
    public init() {
        super()
        registerSelf()
    }

    public override func onCreate(want: Want, launchParam: LaunchParam): Unit {
        Hilog.info(1, "Cangjie", "MainAbility OnCreated.${want.abilityName}")
        match (launchParam.launchReason) {
            case LaunchReason.StartAbility => Hilog.info(1, "Cangjie", "START_ABILITY")
            case _ => ()
        }
    }

    public override func onWindowStageCreate(windowStage: WindowStage): Unit {
        Hilog.info(1, "Cangjie", "MainAbility onWindowStageCreate.")

        // Align with ArkTS template: compute safe-area avoid heights and store in AppStorage.
        AppStorage.setOrCreate("windowStage", windowStage)
        AppStorage.setOrCreate<Int64>("topRectHeightPx", 0)
        AppStorage.setOrCreate<Int64>("bottomRectHeightPx", 0)

        try {
            let mainWindow: Window = windowStage.getMainWindow()
            mainWindow.setWindowLayoutFullScreen(true)

            let systemAvoidArea = mainWindow.getWindowAvoidArea(AvoidAreaType.TypeSystem)
            AppStorage.setOrCreate<Int64>(
                "topRectHeightPx",
                Int64(systemAvoidArea.topRect.height)
            )

            let navAvoidArea = mainWindow.getWindowAvoidArea(AvoidAreaType.TypeNavigationIndicator)
            AppStorage.setOrCreate<Int64>(
                "bottomRectHeightPx",
                Int64(navAvoidArea.bottomRect.height)
            )
        } catch (e: BusinessException) {
            Hilog.error(1, "Cangjie", "Compute avoid area failed. Code: ${e.code}, message: ${e.message}", "")
        }

        windowStage.loadContent("EntryView")

        // Request runtime permissions for in-app features (pedometer / bluetooth / background)
        // Note: per docs, requestPermissionsFromUser should be called after loadContent.
        this.requestInUsePermissions()
    }

    func requestInUsePermissions(): Unit {
        try {
            // Check current grant state first to avoid unnecessary prompts.
            let tokenID = BundleManager.getBundleInfoForSelf(BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)
                .appInfo.accessTokenId
            let atManager = AbilityAccessCtrl.createAtManager()

            let permissionList: Array<Permissions> = [
                "ohos.permission.ACTIVITY_MOTION",
                "ohos.permission.ACCESS_BLUETOOTH",
                "ohos.permission.KEEP_BACKGROUND_RUNNING"
            ]

            var needRequest: Bool = false
            for (p in permissionList) {
                if (atManager.checkAccessToken(tokenID, p) == GrantStatus.PermissionDenied) {
                    needRequest = true
                    break
                }
            }
            if (!needRequest) {
                return
            }

            var resultCallback = {
                errorCode: Option<BusinessException>, data: Option<PermissionRequestResult> => match (errorCode) {
                    case Some(e) => Hilog.error(1, "Cangjie", "requestPermissionsFromUser failed, errcode: ${e.code}", "")
                    case _ =>
                        match (data) {
                            case Some(value) =>
                                // Avoid out-of-bounds when the array is empty.
                                if (value.permissions.size > 0) {
                                    for (i in (0..(value.permissions.size - 1))) {
                                        if (value.authResults[i] == 0) {
                                            Hilog.info(1, "Cangjie", "permission granted: ${value.permissions[i]}")
                                        } else {
                                            Hilog.info(1, "Cangjie", "permission denied: ${value.permissions[i]}")
                                        }
                                    }
                                }
                            case _ => Hilog.error(1, "Cangjie", "requestPermissionsFromUser error: data is null", "")
                        }
                }
            }

            atManager.requestPermissionsFromUser(this.context, permissionList, resultCallback)
        } catch (e: BusinessException) {
            Hilog.error(1, "Cangjie", "requestInUsePermissions BusinessException: ${e.code}, ${e.message}", "")
        } catch (e: Exception) {
            Hilog.error(1, "Cangjie", "requestInUsePermissions Exception: ${e}", "")
        }
    }
}
