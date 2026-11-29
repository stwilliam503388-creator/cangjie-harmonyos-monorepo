/*
* Copyright (c) 2025 Cangjie Kids App
* Licensed under the Apache License, Version 2.0
*/

package common

// ================ 应用常量 ================
public const APP_NAME: String = "仓颉儿童教育应用"
public const APP_VERSION: String = "1.0.0"

// ================ 日志标签 ================
public const DOMAIN: UInt32 = 0x0000
public const TAG: String = "CangjieKids"

// ================ UI 常量 ================

// 字体大小
public const FONT_SIZE_XXS: Int32 = 10
public const FONT_SIZE_XS: Int32 = 12
public const FONT_SIZE_SM: Int32 = 14
public const FONT_SIZE_MD: Int32 = 16
public const FONT_SIZE_LG: Int32 = 18
public const FONT_SIZE_XL: Int32 = 20
public const FONT_SIZE_XXL: Int32 = 24
public const FONT_SIZE_XXXL: Int32 = 32

// 间距
public const SPACING_XS: Int32 = 4
public const SPACING_SM: Int32 = 8
public const SPACING_MD: Int32 = 16
public const SPACING_LG: Int32 = 24
public const SPACING_XL: Int32 = 32

// 圆角
public const RADIUS_SM: Int32 = 4
public const RADIUS_MD: Int32 = 8
public const RADIUS_LG: Int32 = 16
public const RADIUS_XL: Int32 = 24

// 阴影
public const ELEVATION_SM: Int32 = 2
public const ELEVATION_MD: Int32 = 4
public const ELEVATION_LG: Int32 = 8

// ================ 动画常量 ================
public const ANIMATION_DURATION_FAST: Int32 = 200
public const ANIMATION_DURATION_NORMAL: Int32 = 300
public const ANIMATION_DURATION_SLOW: Int32 = 500

// ================ 存储键名 ================
public const KEY_SETTINGS: String = "settings"
public const KEY_PROGRESS: String = "progress"
public const KEY_USAGE_TIME: String = "usage_time"
public const KEY_PARENT_LOCK: String = "parent_lock"

// ================ 功能模块ID ================
public const MODULE_CALCULATOR: String = "calculator"
public const MODULE_CANVAS: String = "canvas"
public const MODULE_SCREENTIME: String = "screentime"
public const MODULE_GOCHESS: String = "gochess"
public const MODULE_PUZZLE: String = "puzzle"
public const MODULE_DRAWING: String = "drawing"
public const MODULE_POETRY: String = "poetry"
public const MODULE_SHAPES: String = "shapes"
public const MODULE_SLIDING: String = "sliding"
public const MODULE_DATAMONITOR: String = "datamonitor"
public const MODULE_LOCATION: String = "location"
public const MODULE_FLASHCARDS: String = "flashcards"
public const MODULE_DISTANCE: String = "distance"
public const MODULE_SCHULTE: String = "schulte"
public const MODULE_DICE: String = "dice"

// ================ 分类常量 ================
public const CATEGORY_GAMES: String = "games"      // 益智游戏
public const CATEGORY_CREATIVITY: String = "creativity"  // 创意工具
public const CATEGORY_SAFETY: String = "safety"    // 安全防护

// ================ 15个模块信息 ================
public class ModuleInfo {
    public var id: String
    public var name: String
    public var description: String
    public var icon: String
    public var category: String

    public init(id: String, name: String, description: String, icon: String, category: String) {
        this.id = id
        this.name = name
        this.description = description
        this.icon = icon
        this.category = category
    }
}

public val MODULE_LIST: Array<ModuleInfo> = [
    // 益智游戏类
    ModuleInfo(MODULE_GOCHESS, "围棋棋子", "绘制围棋棋盘和棋子", "icon_go", CATEGORY_GAMES),
    ModuleInfo(MODULE_PUZZLE, "七巧板", "传统七巧板拼图游戏", "icon_puzzle", CATEGORY_GAMES),
    ModuleInfo(MODULE_SLIDING, "华容道", "经典华容道游戏", "icon_sliding", CATEGORY_GAMES),
    ModuleInfo(MODULE_SCHULTE, "舒尔特方格", "专注力训练游戏", "icon_schulte", CATEGORY_GAMES),
    ModuleInfo(MODULE_DICE, "投掷骰子", "3D骰子投掷模拟", "icon_dice", CATEGORY_GAMES),
    ModuleInfo(MODULE_FLASHCARDS, "词语卡片", "翻转卡片学习词语", "icon_cards", CATEGORY_GAMES),
    ModuleInfo(MODULE_POETRY, "古诗文", "古诗文解析模板", "icon_poetry", CATEGORY_GAMES),

    // 创意工具类
    ModuleInfo(MODULE_CANVAS, "练字板", "Canvas练字板", "icon_canvas", CATEGORY_CREATIVITY),
    ModuleInfo(MODULE_DRAWING, "绘画板", "自由绘画画板", "icon_drawing", CATEGORY_CREATIVITY),
    ModuleInfo(MODULE_SHAPES, "几何图形", "Canvas绘制图形", "icon_shapes", CATEGORY_CREATIVITY),
    ModuleInfo(MODULE_CALCULATOR, "计算验证", "家长权限验证", "icon_calculator", CATEGORY_CREATIVITY),

    // 安全防护类
    ModuleInfo(MODULE_SCREENTIME, "防沉迷", "控制使用时长", "icon_time", CATEGORY_SAFETY),
    ModuleInfo(MODULE_DATAMONITOR, "流量监控", "监控流量使用", "icon_data", CATEGORY_SAFETY),
    ModuleInfo(MODULE_LOCATION, "定位追踪", "儿童位置追踪", "icon_location", CATEGORY_SAFETY),
    ModuleInfo(MODULE_DISTANCE, "距离报警", "距离过远报警", "icon_distance", CATEGORY_SAFETY),
]
