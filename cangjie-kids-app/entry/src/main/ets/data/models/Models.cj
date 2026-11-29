/*
* Copyright (c) 2025 Cangjie Kids App
* Licensed under the Apache License, Version 2.0
*/

package models

// ================ 应用数据模型 ================

// 用户设置
public class UserSettings {
    public var usageTimeLimit: Int64 = 30 * 60 * 1000  // 30分钟（毫秒）
    public var enableLocation: Bool = false
    public var enableDistanceAlert: Bool = false
    public var maxDistance: Int64 = 100  // 100米
    public var enableDataMonitor: Bool = false
    public var dataLimit: Int64 = 1024 * 1024 * 1024  // 1GB
    public var parentPassword: String = ""

    public init() {}
}

// 游戏进度
public class GameProgress {
    public var moduleId: String
    public var level: Int64 = 1
    public var score: Int64 = 0
    public var bestScore: Int64 = 0
    public var playTime: Int64 = 0  // 游戏时长（毫秒）
    public var playCount: Int64 = 0
    public var lastPlayTime: Int64 = 0

    public init(moduleId: String) {
        this.moduleId = moduleId
    }
}

// 应用使用记录
public class UsageRecord {
    public var date: String  // 格式: YYYY-MM-DD
    public var totalTime: Int64 = 0  // 总使用时长（毫秒）
    public var moduleTimes: HashMap<String, Int64> = HashMap<String, Int64>()  // 各模块使用时长

    public init(date: String) {
        this.date = date
    }
}

// 家长验证记录
public class ParentVerification {
    public var lastVerifyTime: Int64 = 0
    public var verifyCount: Int64 = 0
    public var isLocked: Bool = false

    public init() {}
}

// ================ 各模块专用数据模型 ================

// 1. 计算验证模块
public class CalculatorProblem {
    public var expression: String
    public var answer: String

    public init(expression: String, answer: String) {
        this.expression = expression
        this.answer = answer
    }
}

// 2. 绘画相关
public class DrawingPoint {
    public var x: Float64
    public var y: Float64
    public var timestamp: Int64

    public init(x: Float64, y: Float64, timestamp: Int64) {
        this.x = x
        this.y = y
        this.timestamp = timestamp
    }
}

public class DrawingStroke {
    public var color: String
    public var width: Int32
    public var points: ArrayList<DrawingPoint> = ArrayList<DrawingPoint>()

    public init(color: String, width: Int32) {
        this.color = color
        this.width = width
    }
}

// 4. 围棋棋子
public class GoStone {
    public var row: Int32
    public var col: Int32
    public var color: StoneColor  // 黑子或白子
    public var timestamp: Int64

    public init(row: Int32, col: Int32, color: StoneColor) {
        this.row = row
        this.col = col
        this.color = color
        this.timestamp = TimeUtil.currentTimeMillis()
    }
}

public enum StoneColor {
    case Black
    case White
}

// 5. 七巧板拼图
public class PuzzlePiece {
    public var id: Int64
    public var shape: PuzzleShape
    public var color: String
    public var x: Float64
    public var y: Float64
    public var rotation: Float64 = 0.0
    public var isPlaced: Bool = false

    public init(id: Int64, shape: PuzzleShape, color: String, x: Float64, y: Float64) {
        this.id = id
        this.shape = shape
        this.color = color
        this.x = x
        this.y = y
    }
}

public enum PuzzleShape {
    case LargeTriangle
    case MediumTriangle
    case SmallTriangle
    case Square
    case Parallelogram
}

// 9. 华容道
public class SlidingBlock {
    public var id: Int64
    public var name: String
    public var width: Int32
    public var height: Int32
    public var x: Int32
    public var y: Int32
    public var type: BlockType

    public init(id: Int64, name: String, width: Int32, height: Int32, x: Int32, y: Int32, type: BlockType) {
        this.id = id
        this.name = name
        this.width = width
        this.height = height
        this.x = x
        this.y = y
        this.type = type
    }
}

public enum BlockType {
    case Main      // 主角块（2x2）
    case Vertical  // 竖直块（1x2）
    case Horizontal  // 水平块（2x1）
    case Small     // 小块（1x1）
}

// 10. 流量监控
public class DataUsage {
    public var packageName: String
    public var uploadBytes: Int64 = 0
    public var downloadBytes: Int64 = 0
    public var totalBytes: Int64 {
        return uploadBytes + downloadBytes
    }

    public init(packageName: String) {
        this.packageName = packageName
    }
}

// 11. 定位追踪
public class LocationPoint {
    public var latitude: Float64
    public var longitude: Float64
    public var timestamp: Int64
    public var accuracy: Float64

    public init(latitude: Float64, longitude: Float64, timestamp: Int64, accuracy: Float64) {
        this.latitude = latitude
        this.longitude = longitude
        this.timestamp = timestamp
        this.accuracy = accuracy
    }
}

public class LocationTrack {
    public var date: String
    public var points: ArrayList<LocationPoint> = ArrayList<LocationPoint>()

    public init(date: String) {
        this.date = date
    }
}

// 12. 词语卡片
public class FlashCard {
    public var id: String
    public var word: String
    public var pronunciation: String
    public var meaning: String
    public var example: String
    public var category: String
    public var isMemorized: Bool = false
    public var reviewCount: Int64 = 0
    public var lastReviewTime: Int64 = 0

    public init(id: String, word: String, pronunciation: String, meaning: String, example: String, category: String) {
        this.id = id
        this.word = word
        this.pronunciation = pronunciation
        this.meaning = meaning
        this.example = example
        this.category = category
    }
}

// 13. 距离报警
public class DistanceRecord {
    public var timestamp: Int64
    public var distance: Float64
    public var isAlertTriggered: Bool

    public init(distance: Float64, isAlertTriggered: Bool) {
        this.timestamp = TimeUtil.currentTimeMillis()
        this.distance = distance
        this.isAlertTriggered = isAlertTriggered
    }
}

// 14. 舒尔特方格
public class SchulteGame {
    public var gridSize: Int32 = 5  // 默认5x5
    public var numbers: Array<Int32> = []
    public var currentNumber: Int32 = 1
    public var startTime: Int64 = 0
    public var endTime: Int64 = 0
    public var isCompleted: Bool = false

    public init(gridSize: Int32) {
        this.gridSize = gridSize
        this.generateNumbers()
    }

    public func generateNumbers() {
        var nums = ArrayList<Int32>()
        for (i in 1..gridSize * gridSize + 1) {
            nums.append(i)
        }
        this.numbers = RandomUtil.shuffle(array: nums.toArray())
    }

    public func getDuration(): Int64 {
        if (this.endTime == 0) {
            return TimeUtil.currentTimeMillis() - this.startTime
        }
        return this.endTime - this.startTime
    }
}

// 15. 骰子
public class Dice {
    public var value: Int32 = 1
    public var isRolling: Bool = false
    public var rotationX: Float64 = 0.0
    public var rotationY: Float64 = 0.0
    public var rotationZ: Float64 = 0.0

    public init() {}

    public func roll() {
        this.isRolling = true
        this.value = RandomUtil.nextInt(1, 7)
    }

    public func stop() {
        this.isRolling = false
    }
}
