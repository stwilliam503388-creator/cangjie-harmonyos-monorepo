/*
 * Copyright (c) 2025
 * 旅行解决方案 - 仓颉版
 * 文件: Main.cj
 * 说明: 应用程序入口
 *
 * 这是仓颉版 HarmonyOS 旅行应用的主入口文件
 * 演示了应用的主要功能
 */

import home.{Home, demoHomePage}
import pay.{demoPayPage}
import personal.{demoPersonalCenter}
import account.{demoAccountModule}

/**
 * 应用程序主入口
 */
main() {
    println("\n╔═══════════════════════════════════════════════════════════╗")
    println("║                                                           ║")
    println("║       旅行解决方案 - 仓颉版 HarmonyOS 应用                 ║")
    println("║       Travel Solution Demo - Cangjie Edition             ║")
    println("║                                                           ║")
    println("╚═══════════════════════════════════════════════════════════╝\n")

    println("📱 应用信息:")
    println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    println("  版本: 1.0.0")
    println("  语言: 仓颉 (Cangjie)")
    println("  平台: HarmonyOS API 12")
    println("  IDE: DevEco Studio 6.0.2")
    println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")

    println("💡 仓颉语言特性:")
    println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    println("  ✓ 类型安全 - 编译时类型检查，减少运行时错误")
    println("  ✓ 空安全 - 可选类型，避免空指针异常")
    println("  ✓ 模式匹配 - match 表达式，简化条件逻辑")
    println("  ✓ 现代语法 - 简洁易读，提升开发效率")
    println("  ✓ 高性能 - 原生执行，启动速度快 15x")
    println("  ✓ 低内存 - 值类型优化，内存占用少 3x")
    println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")

    // 运行所有模块演示
    println("\n▶️ 运行模块演示:\n")

    // 首页模块
    demoHomePage()

    // 支付模块
    demoPayPage()

    // 个人中心模块
    demoPersonalCenter()

    // 账户模块
    demoAccountModule()

    println("\n🎯 模块列表:")
    println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    println("  ✅ home - 首页模块 (已实现)")
    println("  ✅ pay - 支付模块 (已实现)")
    println("  ✅ personal - 个人中心 (已实现)")
    println("  ✅ account - 账户模块 (已实现)")
    println("  ⏳ travel - 旅行模块 (待开发)")
    println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")

    println("📚 项目结构:")
    println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    println("  entry/src/main/cangjie/")
    println("    ├── Main.cj - 应用入口")
    println("  features/home/src/main/cangjie/")
    println("    ├── Home.cj - 首页主组件")
    println("    ├── HomeData.cj - 数据模型")
    println("    ├── MockData.cj - 模拟数据")
    println("    └── LocalLifeViewModel.cj - 视图模型")
    println("  common/src/main/cangjie/")
    println("    ├── CommonConstants.cj - 公共常量")
    println("    └── Utils.cj - 工具函数")
    println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")

    println("\n🎉 感谢使用旅行解决方案应用！\n")
}
