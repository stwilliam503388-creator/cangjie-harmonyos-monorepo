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

package ohos_app_cangjie_entry.utils

import std.collection.ArrayList
import ohos_app_cangjie_entry.constants.CommonConstants
import ohos.hilog.Hilog
import kit.CoreFileKit.*
import ohos.base.launch
import ohos.business_exception.BusinessException
import ohos_app_cangjie_entry.global.Global

let all = 30

public func writeFile(content: String, onProgress: (Float64) -> Unit, onFinish: () -> Unit) {
    let path = Global.abilityContext.filesDir
    let allTasks = ArrayList<Future<Unit>>()
    for (i in 0..all) {
        let task = spawn {
            let fileName = "${path}${CommonConstants.FILE_PREFIX}${i}${CommonConstants.FILE_SUFFIX}"
            let file = FileIo.open(fileName, mode: OpenMode.READ_WRITE | OpenMode.CREATE)
            FileIo.write(file.fd, content)
            FileIo.close(file)
            launch {
                onProgress(100.0 / Float64(all))
            }
        }
        allTasks.add(task)
    }
    spawn {
        for (task in allTasks) {
            task.get()
        }
        onFinish()
    }
}

public func readFile(onProgress: (Float64) -> Unit, onFinish: (ArrayList<ArrayList<UInt8>>) -> Unit) {
    let path = Global.abilityContext.filesDir
    let result = ArrayList<ArrayList<UInt8>>()
    let allTasks = ArrayList<Future<ArrayList<UInt8>>>()
    for (i in 0..all) {
        let task = spawn {
            let fileName = "${path}${CommonConstants.FILE_PREFIX}${i}${CommonConstants.FILE_SUFFIX}"
            let fileStat = FileIo.stat(fileName)
            let file = FileIo.open(fileName, mode: OpenMode.READ_ONLY)
            let result = ArrayList<UInt8>()
            var bufferSize = 1024
            let buffer = Array<UInt8>(min(bufferSize, fileStat.size)) { _ => 1 }
            var len = try {
                Hilog.debug(0xff00, "MultiThread", "start read ${i}.")
                FileIo.read(file.fd, buffer, options: ReadOptions(length: UIntNative(bufferSize)))
            } catch (e: BusinessException) {
                Hilog.debug(0xff00, "MultiThread", "read ${i} error: ${e.code}, ${e.message}")
                0
            }
            var offset = 0
            while (len > 0) {
                offset += len
                result.add(all: buffer)
                if (fileStat.size - offset < bufferSize) {
                    bufferSize = fileStat.size - offset
                }
                len = try {
                    FileIo.read(file.fd, buffer, options: ReadOptions(offset: offset, length: UIntNative(bufferSize)))
                } catch (e: BusinessException) {
                    Hilog.debug(0xff00, "MultiThread", "read ${i} error: ${e.code}, ${e.message}")
                    0
                }
            }
            FileIo.close(file)
            launch {
                onProgress(100.0 / Float64(all))
            }
            Hilog.debug(0xff00, "MultiThread", "finish read: ${i}")
            result
        }
        allTasks.add(task)
    }
    spawn {
        for (task in allTasks) {
            try {
                result.add(task.get())
                Hilog.debug(0xff00, "MultiThread", "got result")
            } catch (e: Exception) {
                Hilog.error(0xff00, "MultiThread", "error: ${e.message}")
            }
        }
        onFinish(result)
    }
}