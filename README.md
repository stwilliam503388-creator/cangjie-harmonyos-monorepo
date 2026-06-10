# SportsHealthCangjieProject

> 仓颉（Cangjie）语言实现的 HarmonyOS 运动健康应用 Demo，基于 ArkUI 声明式 UI 框架。

[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

---

## 功能概览

一个功能完整的运动健康 App 示例，包含 **5 个主 Tab** + **10 个详情子页面**：

| Tab | 页面 | 功能说明 |
|-----|------|------|
| 🏠 首页 | HomeTab | 健康数据概览，运动/睡眠/心率等指标卡片展示 |
| 🏃 跑步 | RunTab | 跑步记录、运动轨迹追踪 |
| 🛒 商城 | ShopTab | 运动装备商品浏览 |
| 🔍 发现 | FindTab | 内容发现/推荐 |
| 👤 我的 | MineTab | 个人中心入口 |

**子页面详情**（subpages.cj）：

| 页面 | 说明 |
|------|------|
| SettingsPage | 系统设置 |
| AddDevicePage | 添加蓝牙穿戴设备 |
| MyDevicesPage | 已绑定设备管理 |
| DeviceListPage | 设备扫描列表 |
| MyselfPage | 个人信息编辑 |
| MessagePage | 消息通知中心 |
| CheckUpdatesPage | 版本更新检查 |
| UserPolicyPage | 用户协议 |
| PrivacyPolicyPage | 隐私政策 |
| AboutPage | 关于应用 |

---

## 技术栈

| 技术 | 说明 |
|------|------|
| 语言 | 仓颉（Cangjie） |
| UI 框架 | HarmonyOS ArkUI (声明式) |
| 架构 | Tab 导航 + NavPathStack 路由 |
| 状态管理 | @State / @Consume |
| 设备集成 | 蓝牙穿戴设备连接 |
| 测试 | 仓颉标准库 unittest 框架 |

---

## 项目结构

```
SportsHealthCangjieProject/
├── AppScope/                    # 应用全局配置
│   ├── app.json5                # 应用包名/版本
│   └── resources/               # 全局资源(图标/字符串)
├── entry/                       # 主模块
│   ├── build-profile.json5      # 构建配置
│   ├── cjpm.toml                # 仓颉包管理配置
│   ├── hvigorfile.ts            # hvigor 构建脚本
│   └── src/
│       ├── main/
│       │   ├── cangjie/
│       │   │   ├── index.cj                     # 应用入口 + Tab 容器
│       │   │   ├── ability_stage.cj              # AbilityStage
│       │   │   ├── ability_mainability_entry.cj  # UIAbility 入口
│       │   │   └── pages/
│       │   │       ├── home_tab.cj               # 首页 Tab
│       │   │       ├── run_tab.cj                # 跑步 Tab
│       │   │       ├── shop_tab.cj               # 商城 Tab
│       │   │       ├── find_tab.cj               # 发现 Tab
│       │   │       ├── mine_tab.cj               # 我的 Tab
│       │   │       └── subpages.cj               # 所有详情子页面
│       │   └── resources/        # 主模块资源
│       ├── test/                 # 单元测试
│       │   └── cangjie/
│       │       └── example.cj
│       └── ohosTest/             # 集成测试
│           └── cangjie/
│               ├── list_test.cj
│               ├── example_test.cj
│               └── unittest_support/
│                   └── unittest_engine.cj
├── build-profile.json5           # 项目级构建配置
├── hvigorfile.ts                 # 项目级构建脚本
└── .gitignore
```

---

## 代码量统计

| 类别 | 文件数 | 行数 |
|------|:-----:|:----:|
| 主入口 | 3 | 190 |
| Tab 页面 | 5 | 820 |
| 子页面 | 1 | 1,421 |
| 测试代码 | 4 | 272 |
| **仓颉代码合计** | **13** | **2,703** |
| 构建配置 (.ts/.toml/.json5) | ~8 | ~50 |
| 文档 | 1 | ~50 |
| **项目总计** | | **~2,800** |

---

## 快速开始

### 环境要求

- DevEco Studio 5.0+
- HarmonyOS SDK (API 12+)
- 仓颉语言插件（DevEco Studio 内安装）

### 构建运行

1. 用 DevEco Studio 打开本项目
2. 等待仓颉依赖解析完成
3. 选择模拟器或真机设备
4. 点击 Run 运行

### 命令行构建

```bash
# 在项目根目录执行
hvigorw assembleHap
```

---

## 关键实现亮点

1. **Tab 容器架构** — index.cj 通过 TabContent + currentIndex 实现 5 Tab 切换
2. **NavPathStack 路由** — subpages 使用 NavPathStack 统一管理子页面导航栈
3. **状态管理** — @State / @Link / @Consume 实现跨组件数据流
4. **设备发现** — DeviceListPage 实现蓝牙设备扫描与配对的完整 UI 流程
5. **测试覆盖** — 自带 unittest 引擎，支持单元测试和集成测试

---

## License

MIT
