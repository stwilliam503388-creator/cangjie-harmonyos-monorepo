/*
* Copyright (c) 2025 Cangjie Kids App
* 数据持久化管理
*/

package manager

import ohos.data.preferences.*
import common.*
import models.*

// ================ 存储管理器 ================

public class StorageManager {
    private var preferences: Preferences
    private var context: Context

    public init(context: Context) {
        this.context = context
        this.preferences = PreferencesHelper.getPreferences(context, "kids_app_store")
    }

    // ================ 用户设置 ================

    public func saveUserSettings(settings: UserSettings) {
        let json = JSON.stringify(settings)
        this.preferences.put(KEY_SETTINGS, json)
        this.preferences.flush()
    }

    public func getUserSettings(): UserSettings {
        let json = this.preferences.get(KEY_SETTINGS, "")
        if (json.size > 0) {
            return JSON.parse<UserSettings>(json)
        }
        return UserSettings()
    }

    // ================ 游戏进度 ================

    public func saveGameProgress(moduleId: String, progress: GameProgress) {
        let key = "progress_${moduleId}"
        let json = JSON.stringify(progress)
        this.preferences.put(key, json)
        this.preferences.flush()
    }

    public func getGameProgress(moduleId: String): GameProgress {
        let key = "progress_${moduleId}"
        let json = this.preferences.get(key, "")
        if (json.size > 0) {
            return JSON.parse<GameProgress>(json)
        }
        return GameProgress(moduleId)
    }

    // ================ 使用记录 ================

    public func saveUsageRecord(record: UsageRecord) {
        let key = "usage_${record.date}"
        let json = JSON.stringify(record)
        this.preferences.put(key, json)
        this.preferences.flush()
    }

    public func getUsageRecord(date: String): UsageRecord {
        let key = "usage_${date}"
        let json = this.preferences.get(key, "")
        if (json.size > 0) {
            return JSON.parse<UsageRecord>(json)
        }
        return UsageRecord(date)
    }

    // ================ 家长验证 ================

    public func saveParentVerification(verification: ParentVerification) {
        let json = JSON.stringify(verification)
        this.preferences.put(KEY_PARENT_LOCK, json)
        this.preferences.flush()
    }

    public func getParentVerification(): ParentVerification {
        let json = this.preferences.get(KEY_PARENT_LOCK, "")
        if (json.size > 0) {
            return JSON.parse<ParentVerification>(json)
        }
        return ParentVerification()
    }

    // ================ 通用存储方法 ================

    public func put(key: String, value: String) {
        this.preferences.put(key, value)
        this.preferences.flush()
    }

    public func get(key: String, defaultValue: String): String {
        return this.preferences.get(key, defaultValue)
    }

    public func putInt(key: String, value: Int64) {
        this.preferences.put(key, value.toString())
        this.preferences.flush()
    }

    public func getInt(key: String, defaultValue: Int64): Int64 {
        let value = this.preferences.get(key, "")
        if (value.size > 0) {
            return Int64.parse(value)
        }
        return defaultValue
    }

    public func putBool(key: String, value: Bool) {
        this.preferences.put(key, value.toString())
        this.preferences.flush()
    }

    public func getBool(key: String, defaultValue: Bool): Bool {
        let value = this.preferences.get(key, "")
        if (value.size > 0) {
            return value == "true"
        }
        return defaultValue
    }

    // ================ 删除数据 ================

    public func remove(key: String) {
        this.preferences.delete(key)
        this.preferences.flush()
    }

    public func clear() {
        this.preferences.clear()
        this.preferences.flush()
    }
}

// ================ 数据管理器单例 ================

public class DataManager {
    private static var instance: DataManager? = None
    private var storage: StorageManager

    private init() {
        // 从Application上下文初始化
    }

    public static func getInstance(): DataManager {
        if (DataManager.instance == None) {
            DataManager.instance = DataManager()
        }
        return DataManager.instance!
    }

    public func initStorage(context: Context) {
        this.storage = StorageManager(context)
    }

    // ================ 用户设置管理 ================

    public func getUserSettings(): UserSettings {
        return this.storage.getUserSettings()
    }

    public func updateUserSettings(settings: UserSettings) {
        this.storage.saveUserSettings(settings)
    }

    // ================ 游戏进度管理 ================

    public func getProgress(moduleId: String): GameProgress {
        return this.storage.getGameProgress(moduleId)
    }

    public func updateProgress(moduleId: String, progress: GameProgress) {
        this.storage.saveGameProgress(moduleId, progress)
    }

    public func incrementPlayCount(moduleId: String) {
        let progress = this.getProgress(moduleId)
        progress.playCount++
        progress.lastPlayTime = TimeUtil.currentTimeMillis()
        this.updateProgress(moduleId, progress)
    }

    public func updateScore(moduleId: String, score: Int64) {
        let progress = this.getProgress(moduleId)
        progress.score = score
        if (score > progress.bestScore) {
            progress.bestScore = score
        }
        this.updateProgress(moduleId, progress)
    }

    // ================ 使用时间管理 ================

    public func recordUsageTime(moduleId: String, milliseconds: Int64) {
        let today = TimeUtil.getCurrentDateString()
        var record = this.storage.getUsageRecord(today)

        let moduleTimes = record.moduleTimes
        let current = moduleTimes[moduleId] ?? 0
        moduleTimes[moduleId] = current + milliseconds

        record.totalTime += milliseconds
        this.storage.saveUsageRecord(record)
    }

    public func getTodayUsageTime(): Int64 {
        let today = TimeUtil.getCurrentDateString()
        let record = this.storage.getUsageRecord(today)
        return record.totalTime
    }

    // ================ 家长验证管理 ================

    public func getParentVerification(): ParentVerification {
        return this.storage.getParentVerification()
    }

    public func verifyParent(password: String): Bool {
        let verification = this.getParentVerification()
        if (password == verification.lastVerifyTime.toString()) {
            // 简化验证逻辑
            return true
        }
        return false
    }

    public func lockParent() {
        let verification = this.getParentVerification()
        verification.isLocked = true
        this.storage.saveParentVerification(verification)
    }

    public func unlockParent() {
        let verification = this.getParentVerification()
        verification.isLocked = false
        this.storage.saveParentVerification(verification)
    }

    // ================ 通用数据操作 ================

    public func save(key: String, value: String) {
        this.storage.put(key, value)
    }

    public func load(key: String): String {
        return this.storage.get(key, "")
    }

    public func delete(key: String) {
        this.storage.remove(key)
    }
}

// ================ 时间工具扩展 ================

public class TimeUtil {
    public static func getCurrentDateString(): String {
        // 获取当前日期，格式：YYYY-MM-DD
        let now = DateTime.now()
        return now.format("yyyy-MM-dd")
    }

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
}
