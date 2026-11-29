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

import std.collection.{ArrayList, Map, HashMap}
import kit.ArkData.*
import ohos_app_cangjie_entry.constants.CommonConstants
import ohos_app_cangjie_entry.global.Global
import ohos.business_exception.BusinessException

let STORE_CONFIG = StoreConfig(RelationalStoreSecurityLevel.S1, name: "RDB2.db")

public func writeDatabase(onFinish: () -> Unit) {
    spawn {
        let rdbStore = getRdbStore(Global.abilityContext, STORE_CONFIG)
        rdbStore.executeSql(CommonConstants.SQL_CREATE)
        let valueBucketArray = Array<Map<String, RelationalStoreValueType>>(1000) { index =>
            let map = HashMap<String, RelationalStoreValueType>()
            map.add("NAME", RelationalStoreValueType.StringValue("LISA"))
            map.add("AGE", RelationalStoreValueType.Integer(15))
            map.add("SALARY", RelationalStoreValueType.Double(100.5))
            map
        }
        rdbStore.batchInsert("EMPLOYEE", valueBucketArray)
        onFinish()
    }
}

public func readDatabase(onFinish: (ArrayList<Map<String, RelationalStoreValueType>>) -> Unit) {
    spawn {
        let rdbStore = getRdbStore(Global.abilityContext, STORE_CONFIG)
        rdbStore.executeSql(CommonConstants.SQL_CREATE)
        let resultSet = rdbStore.query(RdbPredicates("EMPLOYEE"))
        if (resultSet.rowCount == 0) {
            onFinish(ArrayList())
            return
        }
        resultSet.goToFirstRow()
        let result = ArrayList<Map<String, RelationalStoreValueType>>()
        var hasNext: Bool = false
        do {
            result.add(resultSet.getRow())
            try {
                resultSet.goToNextRow()
                hasNext = true
            } catch (e: BusinessException) {
                hasNext = false
            }
        } while (hasNext)
        resultSet.close()
        onFinish(result)
        return
    }
}