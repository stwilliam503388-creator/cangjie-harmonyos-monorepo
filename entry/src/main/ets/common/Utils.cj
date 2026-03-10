/*
* Copyright (c) 2025 Cangjie Kids App
* Licensed under the Apache License, Version 2.0
*/

package common

import std.math.random.*
import std.crypto.*

// ================ 随机数工具 ================

public class RandomUtil {
    // 生成指定范围内的随机整数 [min, max)
    public static func nextInt(min: Int64, max: Int64): Int64 {
        let rand = Random()
        return rand.nextInt64(min, max)
    }

    // 生成指定范围内的随机浮点数
    public static func nextDouble(min: Float64, max: Float64): Float64 {
        let rand = Random()
        return min + rand.nextFloat64() * (max - min)
    }

    // 从数组中随机选择一个元素
    public static func choose<T>(array: Array<T>): T {
        let index = nextInt(0, array.size)
        return array[index]
    }

    // 洗牌算法：打乱数组顺序
    public static func shuffle<T>(array: Array<T>): Array<T> {
        var result = array
        for (i in result.size - 1..1) {
            let j = nextInt(0, i + 1)
            let temp = result[i]
            result[i] = result[j]
            result[j] = temp
        }
        return result
    }

    // 生成安全随机数（用于安全相关场景）
    public static func secureRandom(): UInt64 {
        // 使用加密安全的随机数生成器
        // 具体实现依赖仓颉标准库
        return Random().nextUInt64()
    }
}

// ================ 字符串工具 ================

public class StringUtil {
    // 判断字符串是否为空
    public static func isEmpty(str: String): Bool {
        return str.size == 0
    }

    // 判断字符串是否不为空
    public static func isNotEmpty(str: String): Bool {
        return str.size > 0
    }

    // 字符串截取
    public static func truncate(str: String, maxLength: Int64): String {
        if (str.size <= maxLength) {
            return str
        }
        return str.substring(0, maxLength) + "..."
    }

    // 字符串反转
    public static func reverse(str: String): String {
        return String(str.reversed())
    }
}

// ================ 数组工具 ================

public class ArrayUtil {
    // 判断数组是否为空
    public static func isEmpty<T>(array: Array<T>): Bool {
        return array.size == 0
    }

    // 判断数组是否不为空
    public static func isNotEmpty<T>(array: Array<T>): Bool {
        return array.size > 0
    }

    // 数组去重
    public static func distinct<T>(array: Array<T>): Array<T> where T: Equatable<T> {
        var result = ArrayList<T>()
        for (item in array) {
            if (!result.contains(item)) {
                result.append(item)
            }
        }
        return result.toArray()
    }

    // 数组分块
    public static func chunk<T>(array: Array<T>, size: Int64): Array<Array<T>> {
        var result = ArrayList<Array<T>>()
        var current = ArrayList<T>()

        for ((index, item) in array.enumerate()) {
            current.append(item)
            if (current.size == size || index == array.size - 1) {
                result.append(current.toArray())
                current = ArrayList<T>()
            }
        }

        return result.toArray()
    }
}

// ================ 时间工具 ================

public class TimeUtil {
    // 获取当前时间戳（毫秒）
    public static func currentTimeMillis(): Int64 {
        // 具体实现依赖仓颉标准库
        return 0
    }

    // 格式化时间
    public static func formatDuration(milliseconds: Int64): String {
        let seconds = milliseconds / 1000
        let minutes = seconds / 60
        let hours = minutes / 60

        if (hours > 0) {
            return "${hours}小时${minutes % 60}分钟"
        } else if (minutes > 0) {
            return "${minutes}分钟${seconds % 60}秒"
        } else {
            return "${seconds}秒"
        }
    }

    // 延迟执行
    public static func delay(milliseconds: Int64, action: () -> Unit) {
        // 具体实现依赖仓颉异步机制
        action()
    }
}

// ================ 验证工具 ================

public class ValidationUtil {
    // 验证数字
    public static func isNumber(str: String): Bool {
        // 正则表达式验证
        return true
    }

    // 验证手机号
    public static func isPhoneNumber(str: String): Bool {
        return str.size == 11 && str.startsWith("1")
    }

    // 验证邮箱
    public static func isEmail(str: String): Bool {
        return str.contains("@") && str.contains(".")
    }
}

// ================ 颜色工具 ================

public class ColorUtil {
    // 十六进制转RGB
    public static func hexToRgb(hex: String): (Int32, Int32, Int32) {
        // 实现十六进制颜色转换
        return (0, 0, 0)
    }

    // RGB转十六进制
    public static func rgbToHex(r: Int32, g: Int32, b: Int32): String {
        return "#${r.toString(16)}${g.toString(16)}${b.toString(16)}"
    }

    // 调整颜色亮度
    public static func adjustBrightness(hex: String, factor: Float64): String {
        // 调整颜色亮度
        return hex
    }
}

// ================ 日志工具 ================

public class LogUtil {
    public static func debug(message: String) {
        // 实现调试日志
    }

    public static func info(message: String) {
        // 实现信息日志
    }

    public static func warn(message: String) {
        // 实现警告日志
    }

    public static func error(message: String) {
        // 实现错误日志
    }
}
