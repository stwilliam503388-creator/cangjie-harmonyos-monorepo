/*
 * Copyright (c) 2025
 * 旅行解决方案 - 仓颉版
 * 文件: Utils.cj
 * 说明: 工具函数集合
 */

package common

import std.time.LocalTime
import std.time.DateTime

/**
 * 日期时间工具
 */
public class DateUtils {
    /**
     * 获取当前时间戳
     */
    public static func getCurrentTimestamp(): Int64 {
        let now = LocalTime.now()
        return now.toMilliseconds()
    }

    /**
     * 格式化时间
     */
    public static func formatTime(timestamp: Int64): string {
        let dateTime = DateTime.fromMilliseconds(timestamp)
        return dateTime.toString()
    }

    /**
     * 计算时间差（分钟）
     */
    public static func timeDiffMinutes(start: Int64, end: Int64): Int64 {
        let diff = end - start
        return diff / 60000
    }
}

/**
 * 字符串工具
 */
public class StringUtils {
    /**
     * 判断字符串是否为空
     */
    public static func isEmpty(str: string?): Bool {
        return str == null || str.size == 0
    }

    /**
     * 判断字符串是否不为空
     */
    public static func isNotEmpty(str: string?): Bool {
        return !isEmpty(str)
    }

    /**
     * 字符串截取
     */
    public static func truncate(str: string, maxLength: UInt64): string {
        if (str.size <= maxLength) {
            return str
        }
        return str.substring(0, maxLength) + "..."
    }

    /**
     * 拼接字符串数组
     */
    public static func join(parts: Array<string>, separator: string): string {
        var result = ""
        for ((index, part) in parts.enumerated()) {
            if (index > 0) {
                result += separator
            }
            result += part
        }
        return result
    }
}

/**
 * 验证工具
 */
public class ValidationUtils {
    /**
     * 验证手机号
     */
    public static func isValidPhone(phone: string): Bool {
        if (phone.size != 11) {
            return false
        }
        return phone[0] == '1'
    }

    /**
     * 验证密码强度
     * 密码要求：至少8位，包含字母和数字
     */
    public static func isStrongPassword(password: string): Bool {
        if (password.size < 8) {
            return false
        }

        var hasLetter = false
        var hasDigit = false

        for (char in password) {
            if (char >= 'a' && char <= 'z' || char >= 'A' && char <= 'Z') {
                hasLetter = true
            } else if (char >= '0' && char <= '9') {
                hasDigit = true
            }
        }

        return hasLetter && hasDigit
    }

    /**
     * 验证邮箱
     */
    public static func isValidEmail(email: string): Bool {
        return email.contains("@") && email.contains(".")
    }
}

/**
 * 数组工具
 */
public class ArrayUtils {
    /**
     * 数组分组
     */
    public static func groupBy<T, K>(
        items: Array<T>,
        keySelector: (T) -> K
    ): HashMap<K, Array<T>> {
        var result = HashMap<K, Array<T>>()

        for (item in items) {
            let key = keySelector(item)
            if (!result.contains(key)) {
                result[key] = Array<T>()
            }
            result[key]!!.append(item)
        }

        return result
    }

    /**
     * 数组去重
     */
    public static func distinct<T>(items: Array<T>): Array<T> {
        var seen = HashSet<T>()
        var result = Array<T>()

        for (item in items) {
            if (!seen.contains(item)) {
                seen.add(item)
                result.append(item)
            }
        }

        return result
    }
}
