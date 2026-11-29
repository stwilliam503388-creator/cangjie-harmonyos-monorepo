/*
 * Copyright (c) 2025 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

package ohos_app_cangjie_entry

import kit.ArkUI.*
import ohos.arkui.state_management.*
import ohos.base.*
import ohos.arkui.state_macro_manage.*
import ohos.resource.AppResource
import ohos.arkui.ui_context.*
import ohos_app_cangjie_entry.utils.*
import std.sync.Mutex
import ohos_app_cangjie_entry.constants.*
import ohos_app_cangjie_entry.global.Global
import ohos.resource.__GenerateResource__

let mtx = Mutex()

@Entry
@Component
class EntryView {
    @State var disabled: Bool = false
    @State var content: String = ''
    @State var progress: Float64 = 0.0

    func showToast(content: String) {
        getUIContext()
            .getPromptAction()
            .showToast(ShowToastOptions(message: content, duration: CommonConstants.DURATION_TIME))
    }

    func showToast(resource: AppResource) {
        getUIContext()
            .getPromptAction()
            .showToast(
                ShowToastOptions(message: Global.resourceManager.getString(resource.id), duration: CommonConstants.DURATION_TIME))
    }

    public func aboutToAppear() {
        let value = Global.resourceManager.getRawFileContent(CommonConstants.FILE_NAME)
        this.content = String.fromUtf8(value)
    }

    @Builder
    func MyButtonBuilder(title: AppResource, onClick: (ClickEvent) -> Unit) {
        Button(title)
            .width(100.percent)
            .margin(top: 12)
            .onClick ({ ctx =>
                if (this.disabled) {
                    this.showToast(@r(app.string.remind))
                    return
                }
                this.showToast(@r(app.string.start_remind))
                onClick(ctx)
            })
    }

    func build() {
        Flex(direction: FlexDirection.Column, justifyContent: FlexAlign.SpaceBetween) {
            Text(@r(app.string.title))
                .fontSize(30)
                .textAlign(TextAlign.Start)
                .width(100.percent)
                .fontWeight(FontWeight.Bold)
                .padding(
                    top: 56,
                    left: 16,
                    right: 16
                )

            Progress(value: this.progress, progressType: ProgressType.Linear)
                .width(100.percent)
                .padding(
                    left: 16,
                    right: 16
                )

          Column() {
                MyButtonBuilder(@r(app.string.button_name_1), { ctx =>
                    this.disabled = true
                    this.progress = 0.0
                    writeFile(this.content, { progress =>
                        synchronized(mtx) {
                            this.progress += progress
                        }
                    }) {
                        this.disabled = false
                        launch { this.showToast(@r(app.string.success_remind)) }
                    }
                })

                MyButtonBuilder(@r(app.string.button_name_2), { ctx =>
                    this.disabled = true
                    this.progress = 0.0
                    readFile({ progress =>
                        synchronized(mtx) {
                            this.progress += progress
                        }
                    }) { result =>
                        this.disabled = false
                        if (result.size == 0) {
                            launch { this.showToast(@r(app.string.empty_remind)) }
                            return
                        }
                        launch { this.showToast(@r(app.string.success_remind)) }
                    }
                })

                MyButtonBuilder(@r(app.string.button_name_3), { ctx =>
                    this.disabled = true
                    writeDatabase { =>
                        this.disabled = false
                        launch { this.showToast(@r(app.string.success_remind)) }
                    }
                })

                MyButtonBuilder(@r(app.string.button_name_4), { ctx =>
                    this.disabled = true
                    readDatabase { result =>
                        this.disabled = false
                        if (result.size == 0) {
                            launch { this.showToast(@r(app.string.empty_remind)) }
                            return
                        }
                        launch { this.showToast(@r(app.string.success_remind)) }
                    }
                })
          }
          .width(100.percent)
          .padding(
              left: 16,
              right: 16
          )
          .alignSelf(ItemAlign.End)
        }
        .width(100.percent)
        .height(100.percent)
    }
}
