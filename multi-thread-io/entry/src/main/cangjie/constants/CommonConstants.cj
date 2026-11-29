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

package ohos_app_cangjie_entry.constants

public class CommonConstants {
  /**
   * Toast duration time.
   */
  public static const DURATION_TIME: UInt32 = 2000
  /**
   * File name.
   */
  public static const FILE_NAME: String = 'test.txt'
  /**
   * Encoding.
   */
  public static const ENCODING: String = 'utf-8'
  /**
   * Create SQL.
   */
  public static const SQL_CREATE: String =
    'CREATE TABLE IF NOT EXISTS EMPLOYEE (ID INTEGER PRIMARY KEY AUTOINCREMENT, NAME TEXT NOT NULL, AGE INTEGER, ' +
      'SALARY REAL)'
  /**
   * File suffix.
   */
  public static const FILE_SUFFIX: String = '.txt'
  /**
   * File prefix.
   */
  public static const FILE_PREFIX: String = '/file'
}