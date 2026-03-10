/*
* Copyright (c) 2025 Cangjie Kids App
* 应用入口
*/

package entryability

import ohos.base.*
import ohos.window.*
import pages.*

@Entry
public class EntryAbility {
    @Override
    public func onCreate() {
        LogUtil.info("${TAG}: Application onCreate")

        // 初始化应用
        this.initApp()

        // 设置主页面
        Window.setUIContent("pages/HomePage")
    }

    @Override
    public func onDestroy() {
        LogUtil.info("${TAG}: Application onDestroy")
    }

    @Override
    public func onForeground() {
        LogUtil.info("${TAG}: Application onForeground")
    }

    @Override
    public func onBackground() {
        LogUtil.info("${TAG}: Application onBackground")
    }

    // 初始化应用
    private func initApp() {
        // 初始化存储
        // 初始化设置
        // 加载用户数据
        LogUtil.info("${TAG}: App initialized")
    }
}
