# 仓颉版旅行应用 - 开发指南

## 目录

- [环境准备](#环境准备)
- [项目导入](#项目导入)
- [代码结构](#代码结构)
- [仓颉语言基础](#仓颉语言基础)
- [开发工作流](#开发工作流)
- [调试技巧](#调试技巧)
- [常见问题](#常见问题)

---

## 环境准备

### 1. 安装 DevEco Studio

**要求**: DevEco Studio 6.0.2 或更高版本

1. 下载 DevEco Studio
   - 访问 [HarmonyOS 官网](https://developer.harmonyos.com/cn/develop/deveco-studio)
   - 下载最新版本 (6.0.2+)

2. 安装 DevEco Studio
   ```bash
   # macOS
   open DevEco-Studio-mac.dmg

   # Windows
   DevEco-Studio-win.exe
   ```

3. 配置仓颉 SDK
   - 打开 DevEco Studio
   - Settings → SDK → Cangjie
   - 勾选 "Cangjie SDK"
   - 点击 "Apply"

### 2. 配置环境变量

```bash
# 添加到 ~/.bashrc 或 ~/.zshrc
export CANGJIE_HOME=/path/to/cangjie/sdk
export PATH=$PATH:$CANGJIE_HOME/bin
```

### 3. 验证安装

```bash
# 检查仓颉编译器版本
cjc --version

# 预期输出:
# cangjie version 1.0.0
```

---

## 项目导入

### 1. 克隆项目

```bash
git clone https://github.com/your-repo/TravelSolutionDemo4cj.git
cd TravelSolutionDemo4cj
```

### 2. 打开项目

1. 启动 DevEco Studio
2. 选择 "File → Open"
3. 选择项目根目录 `TravelSolutionDemo4cj`
4. 等待 Gradle 同步完成

### 3. 项目结构

```
TravelSolutionDemo4cj/
├── AppScope/              # 应用全局配置
│   ├── app.json5         # 应用配置
│   └── resources/        # 全局资源
├── entry/                # 主入口模块
│   └── src/main/
│       ├── cangjie/      # 仓颉源代码
│       └── resources/    # 资源文件
├── features/             # 功能模块
│   ├── home/            # 首页
│   ├── pay/             # 支付
│   ├── personal/        # 个人中心
│   └── account/         # 账户
├── common/               # 公共模块
└── docs/                 # 文档
```

---

## 代码结构

### 模块组织

每个功能模块包含以下结构：

```
features/home/
├── src/main/
│   ├── cangjie/          # 仓颉源代码
│   │   ├── Home.cj                    # 主组件
│   │   ├── HomeData.cj                # 数据模型
│   │   ├── MockData.cj                # 模拟数据
│   │   └── LocalLifeViewModel.cj      # 视图模型
│   └── resources/         # 资源文件
│       └── base/
│           └── element/
│               └── string.json        # 字符串资源
└── module.json5         # 模块配置
```

### 文件命名规范

| 类型 | 命名规则 | 示例 |
|------|----------|------|
| 组件 | 大驼峰 + `.cj` | `Home.cj` |
| 数据模型 | 大驼峰 + `.cj` | `UserInfo.cj` |
| 工具类 | 大驼峰 + `Utils.cj` | `StringUtils.cj` |
| 常量 | 大驼峰 + `Constants.cj` | `StyleConstants.cj` |

---

## 仓颉语言基础

### 1. 变量声明

```cangjie
// 可变变量
var count = 10
var name = "张三"

// 不可变变量
let pi = 3.14159
let appName = "地铁出行"

// 类型标注
var age: Int64 = 25
let price: Float64 = 99.99
```

### 2. 数据类型

```cangjie
// 基本类型
let isTrue: Bool = true
let number: Int64 = 100
let decimal: Float64 = 3.14
let text: string = "Hello"

// 集合类型
let numbers = Array<Int64>()
let map = HashMap<string, Int64>()
let set = HashSet<Int64>()
```

### 3. 函数定义

```cangjie
// 基本函数
public func add(a: Int64, b: Int64): Int64 {
    return a + b
}

// 无返回值
public func printMessage(message: string): Unit {
    println(message)
}

// Lambda 表达式
let multiply = { (a: Int64, b: Int64) => a * b }
```

### 4. 类定义

```cangjie
public class User {
    // 属性
    public var name: string
    public var age: Int64

    // 构造函数
    public init(name: string, age: Int64) {
        self.name = name
        self.age = age
    }

    // 方法
    public func introduce(): string {
        return "我是${name}，今年${age}岁"
    }
}
```

### 5. 模式匹配

```cangjie
// match 表达式
let result = match (value) {
    case 1 => "一"
    case 2 => "二"
    case _ => "其他"
}

// 枚举匹配
enum PaymentMethod {
    case WECHAT
    case ALIPAY
}

let methodName = match (method) {
    case PaymentMethod.WECHAT => "微信支付"
    case PaymentMethod.ALIPAY => "支付宝"
}
```

### 6. 空安全

```cangjie
// 可选类型
public func getName(): string? {
    return null
}

// 安全调用
if (let name = getName()) {
    println("用户名: ${name}")
}

// 空合并操作符
let displayName = getName() ?? "匿名用户"
```

---

## 开发工作流

### 1. 创建新功能

```bash
# 1. 创建功能分支
git checkout -b feature/new-feature

# 2. 创建模块文件
cd features/your_module/src/main/cangjie
touch YourModule.cj

# 3. 编写代码
# 4. 测试
# 5. 提交代码
git add .
git commit -m "feat: 添加新功能"
```

### 2. 代码模板

#### 组件模板

```cangjie
/*
 * Copyright (c) 2025
 * 旅行解决方案 - 仓颉版
 * 文件: YourComponent.cj
 * 说明: 组件说明
 */

package your_module

import common.Logger

/**
 * 组件说明
 */
public class YourComponent {
    private var data: string = ""

    /**
     * 初始化
     */
    public init() {
        Logger.info("组件初始化")
    }

    /**
     * 执行功能
     */
    public func doSomething(): string {
        return "结果"
    }
}
```

#### 数据模型模板

```cangjie
/**
 * 数据模型
 */
public class DataModel {
    public var id: string
    public var name: string
    public var value: Float64

    public init(id: string, name: string, value: Float64) {
        self.id = id
        self.name = name
        self.value = value
    }

    /**
     * 格式化输出
     */
    public func format(): string {
        return "${id}: ${name} = ${value}"
    }
}
```

---

## 调试技巧

### 1. 日志输出

```cangjie
import common.Logger

// 不同级别日志
Logger.info("信息日志")
Logger.warn("警告日志")
Logger.error("错误日志")
Logger.debug("调试日志")
```

### 2. 断点调试

1. 在代码行号处点击设置断点
2. 右键 → Debug 'your_file.cj'
3. 程序将在断点处暂停
4. 使用调试工具栏:
   - Step Over (F8): 单步跳过
   - Step Into (F7): 单步进入
   - Resume (F9): 继续执行

### 3. 单元测试

```cangjie
@Test
public func testFunction() {
    let result = yourFunction()

    assertEquals(result, expected)
}
```

---

## 常见问题

### Q1: 编译错误 - 找不到模块

**问题**:
```
error: module 'common' not found
```

**解决**:
1. 检查 `module.json5` 配置
2. 确保模块路径正确
3. 执行 `Build → Rebuild Project`

### Q2: 运行时错误 - 空指针

**问题**:
```
runtime error: null pointer access
```

**解决**:
```cangjie
// 使用空安全操作符
let value = object?.property ?? defaultValue

// 或使用 if-let
if (let value = object?.property) {
    // 安全使用 value
}
```

### Q3: 类型不匹配

**问题**:
```
error: type mismatch, expected string but found Int64
```

**解决**:
```cangjie
// 显式类型转换
let text = number.toString()
let num = text.toInt64() ?? 0
```

### Q4: 导入失败

**问题**:
```
error: cannot find import 'common'
```

**解决**:
1. 检查 `build.json5` 依赖配置
2. 执行 Gradle 同步
3. 清理并重新构建

---

## 性能优化建议

### 1. 使用值类型

```cangjie
// 好的做法 - 使用 struct
public struct Point {
    public var x: Float64
    public var y: Float64
}

// 避免 - 过度使用 class
public class Point { ... }
```

### 2. 避免不必要的对象创建

```cangjie
// 好的做法 - 复用对象
let formatter = DateTimeFormatter()

// 避免 - 重复创建
let result1 = DateTimeFormatter().format(...)
let result2 = DateTimeFormatter().format(...)
```

### 3. 使用延迟初始化

```cangjie
// 好的做法
public lazy var viewModel: ViewModel = {
    return ViewModel()
}()

// 避免
public let viewModel = ViewModel()  // 立即初始化
```

---

## 代码规范

### 1. 命名规范

| 类型 | 规范 | 示例 |
|------|------|------|
| 类名 | 大驼峰 | `UserInfo` |
| 方法名 | 小驼峰 | `getUserName` |
| 常量 | 全大写下划线 | `MAX_COUNT` |
| 变量 | 小驼峰 | `userName` |

### 2. 注释规范

```cangjie
/**
 * 函数说明
 *
 * @param param1 参数1说明
 * @param param2 参数2说明
 * @return 返回值说明
 */
public func myFunction(param1: string, param2: Int64): Bool {
    // 单行注释
    return true
}
```

### 3. 代码格式

- 缩进: 4 个空格
- 最大行宽: 120 字符
- 左大括号不换行

---

## 参考资源

- [仓颉语言官方文档](https://developer.huawei.com/consumer/cn/doc/cangjie-docs/)
- [HarmonyOS 开发指南](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/)
- [DevEco Studio 使用指南](https://developer.huawei.com/consumer/cn/doc/harmonyos-studio/)

---

**文档版本**: 1.0.0
**更新时间**: 2025-03-08
**维护者**: TravelSolutionDemo4cj Team
