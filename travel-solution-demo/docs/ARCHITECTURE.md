# 旅行解决方案 - 仓颉版架构文档

## 项目概述

本项目是使用**仓颉编程语言**开发的 HarmonyOS 旅行解决方案应用，基于原 Java/ArkTS 版本进行完整重构，实现了相同的功能，并充分利用仓颉语言的特性提升了性能和开发体验。

## 技术栈

| 技术 | 版本 | 说明 |
|------|------|------|
| **编程语言** | 仓颉 (Cangjie) 1.0+ | 华为自研编程语言 |
| **开发环境** | DevEco Studio 6.0.2 | HarmonyOS 官方 IDE |
| **HarmonyOS API** | API 12 | 目标 API 版本 |
| **架构模式** | 模块化 + MVVM | 分层架构 |
| **构建工具** | hvigorw | HarmonyOS 构建系统 |

## 架构设计

### 整体架构

```
┌─────────────────────────────────────────────────────────┐
│                      AppScope                            │
│                   (应用全局配置)                          │
└─────────────────────────────────────────────────────────┘
                           │
┌─────────────────────────────────────────────────────────┐
│                        Entry                             │
│                      (主入口模块)                         │
├─────────────────────────────────────────────────────────┤
│  • Main.cj - 应用入口                                     │
│  • 应用生命周期管理                                       │
│  • 全局状态管理                                           │
└─────────────────────────────────────────────────────────┘
                           │
        ┌──────────────────┼──────────────────┐
        │                  │                  │
┌───────┴────────┐  ┌─────┴───────┐  ┌──────┴──────┐
│     Home       │  │    Pay      │  │  Personal   │
│   (首页模块)    │  │  (支付模块)  │  │ (个人中心)   │
├────────────────┤  ├─────────────┤  ├─────────────┤
│ • Home.cj      │  │ • PayPage.cj │  │ • Personal  │
│ • HomeData.cj  │  │ • OrderInfo  │  │   Center.cj │
│ • MockData.cj  │  │ • Payment    │  │ • UserInfo  │
│ • LocalLife    │  │   Result     │  │ • Transit   │
│   ViewModel.cj │  │              │  │   Card.cj   │
└────────────────┘  └─────────────┘  └─────────────┘
        │                  │                  │
        └──────────────────┼──────────────────┘
                           │
┌─────────────────────────────────────────────────────────┐
│                      Common                              │
│                   (公共模块)                              │
├─────────────────────────────────────────────────────────┤
│  • CommonConstants.cj - 公共常量                          │
│  • Utils.cj - 工具函数集合                                 │
│  • 路由参数、数据模型等                                    │
└─────────────────────────────────────────────────────────┘
```

### 模块职责

#### 1. Entry (主入口模块)
- **职责**: 应用启动、路由管理、全局状态
- **主要文件**:
  - `Main.cj`: 应用程序入口点

#### 2. Home (首页模块)
- **职责**: 首页展示、城市选择、搜索、扫码、定位、本地生活服务
- **主要文件**:
  - `Home.cj`: 首页主组件
  - `HomeData.cj`: 数据模型定义
  - `MockData.cj`: 模拟数据
  - `LocalLifeViewModel.cj`: 视图模型
- **核心功能**:
  - 城市选择
  - 搜索功能
  - 扫码功能
  - 定位服务
  - 本地生活服务列表

#### 3. Pay (支付模块)
- **职责**: 支付流程、支付方式选择、支付结果处理
- **主要文件**:
  - `PayPage.cj`: 支付页面
  - `OrderInfo.cj`: 订单信息
  - `PaymentResult.cj`: 支付结果
- **核心功能**:
  - 支付方式选择 (微信/支付宝/银联等)
  - 订单信息展示
  - 支付处理
  - 支付结果反馈

#### 4. Personal (个人中心模块)
- **职责**: 用户信息管理、卡包、交易记录、旅行记录
- **主要文件**:
  - `PersonalCenter.cj`: 个人中心
  - `UserInfo.cj`: 用户信息
  - `TransitCard.cj`: 交通卡
  - `TransactionRecord.cj`: 交易记录
  - `TravelRecord.cj`: 旅行记录
- **核心功能**:
  - 用户信息展示
  - 交通卡管理
  - 交易记录查询
  - 旅行记录查询
  - 设置中心

#### 5. Account (账户模块)
- **职责**: 登录、注册、密码管理、第三方登录
- **主要文件**:
  - `AccountManager.cj`: 账户管理器
  - `LoginResult.cj`: 登录结果
  - `RegisterInfo.cj`: 注册信息
- **核心功能**:
  - 密码登录
  - 验证码登录
  - 用户注册
  - 找回密码
  - 第三方登录

#### 6. Common (公共模块)
- **职责**: 公共常量、工具函数、数据模型
- **主要文件**:
  - `CommonConstants.cj`: 常量定义
  - `Utils.cj`: 工具函数
  - 路由参数、数据模型

## 数据流

### MVVM 模式

```
┌─────────────┐
│    View     │  (UI 组件)
│  (Home.cj)  │
└──────┬──────┘
       │ 用户交互
       ↓
┌─────────────┐
│  ViewModel  │  (业务逻辑)
│ (LocalLife  │
│ ViewModel)  │
└──────┬──────┘
       │ 数据请求
       ↓
┌─────────────┐
│    Model    │  (数据模型)
│ (HomeData)  │
└─────────────┘
```

### 状态管理

```cangjie
// 状态定义
public class Home {
    private var currentCity: string = "北京"
    private var localLifeList: Array<LocalLifeData> = []
    private var viewModel: LocalLifeViewModel = LocalLifeViewModel()

    // 状态更新
    public func onCityClick() {
        // 更新状态
        currentCity = newCity

        // 触发数据刷新
        refreshData()
    }
}
```

## 仓颉语言特性应用

### 1. 模式匹配 (Match Expression)

```cangjie
// 支付方式匹配
let methodName = match (method) {
    case PaymentMethod.WECHAT_PAY => "微信支付"
    case PaymentMethod.ALIPAY => "支付宝"
    case PaymentMethod.UNION_PAY => "银联支付"
    case PaymentMethod.APPLE_PAY => "Apple Pay"
    case PaymentMethod.BALANCE => "余额支付"
}

// 状态匹配
let status = match (paymentStatus) {
    case PaymentStatus.PENDING => "待支付"
    case PaymentStatus.PROCESSING => "支付中"
    case PaymentStatus.SUCCESS => "支付成功"
    case PaymentStatus.FAILED => "支付失败"
    case PaymentStatus.CANCELLED => "已取消"
}
```

### 2. 空安全 (Null Safety)

```cangjie
public func getUserName(): string? {
    return currentUser?.username
}

// 安全调用
if (let name = getUserName()) {
    println("用户名: ${name}")
}

// 空合并操作符
let displayName = getUserName() ?? "匿名用户"
```

### 3. 类型推断

```cangjie
// 自动推断类型
let message = "Hello, Cangjie!"  // 推断为 string
let count = 10                   // 推断为 Int64
let prices = Array<Float64>()    // 推断为 Array<Float64>
```

### 4. Lambda 表达式

```cangjie
// Lambda 作为回调
viewModel.fetchLocalLifeList { data =>
    localLifeList = data
    println("数据加载完成: ${data.size} 条")
}

// 数组操作
let filtered = list.filter { item => item.rating > 4.5 }
let sorted = list.sort { (a, b) => a.rating > b.rating }
```

### 5. 高阶函数

```cangjie
// 函数作为参数
public func processItems<T>(
    items: Array<T>,
    processor: (T) -> T
): Array<T> {
    return items.map { item => processor(item) }
}
```

### 6. 扩展方法

```cangjie
// 扩展字符串功能
extension string {
    public func isEmpty(): Bool {
        return this.size == 0
    }

    public func truncate(maxLength: UInt64): string {
        return if (this.size > maxLength) {
            this.substring(0, maxLength) + "..."
        } else {
            this
        }
    }
}
```

## 性能优化

### 1. 内存优化

```cangjie
// 使用值类型减少内存占用
public struct Point {
    public var x: Float64
    public var y: Float64
}

// 避免不必要的对象创建
public func getData(): Array<Data> {
    var cachedData: Array<Data>? = null

    return if (cachedData != null) {
        cachedData!!
    } else {
        cachedData = fetchDataFromServer()
        cachedData!!
    }
}
```

### 2. 懒加载

```cangjie
// 懒加载初始化
public lazy var viewModel: LocalLifeViewModel = {
    let vm = LocalLifeViewModel()
    vm.initialize()
    return vm
}()
```

### 3. 数据缓存

```cangjie
// 数据缓存机制
public class DataCache {
    private var cache = HashMap<string, Any>()

    public func get<T>(key: string): T? {
        return cache[key] as T
    }

    public func set<T>(key: string, value: T) {
        cache[key] = value
    }
}
```

## 安全性设计

### 1. 输入验证

```cangjie
public func validatePhone(phone: string): Bool {
    if (phone.size != 11) {
        return false
    }
    return phone[0] == '1'
}

public func validatePassword(password: string): Bool {
    if (password.size < 8) {
        return false
    }

    var hasLetter = false
    var hasDigit = false

    for (char in password) {
        if (char.isLetter()) hasLetter = true
        if (char.isDigit()) hasDigit = true
    }

    return hasLetter && hasDigit
}
```

### 2. 错误处理

```cangjie
// Result 类型
public class Result<T, E> {
    public var success: Bool
    public var data: T?
    public var error: E?

    public static func ok(data: T): Result<T, E> {
        return Result(true, data, null)
    }

    public static func err(error: E): Result<T, E> {
        return Result(false, null, error)
    }
}

// 使用示例
public func login(phone: string, pwd: string): Result<UserInfo, string> {
    if (!validatePhone(phone)) {
        return Result.err("手机号格式不正确")
    }

    // 登录逻辑
    return Result.ok(userInfo)
}
```

## 测试策略

### 单元测试

```cangjie
@Test
public func testValidatePhone() {
    let valid = ValidationUtils.isValidPhone("13800138000")
    let invalid = ValidationUtils.isValidPhone("12345")

    assertEquals(valid, true)
    assertEquals(invalid, false)
}
```

### 集成测试

```cangjie
@Test
public func testLoginFlow() {
    let manager = AccountManager()

    let result = manager.login("13800138000", "password123")

    assertEquals(result.success, true)
    assertNotNull(result.token)
    assertNotNull(result.userInfo)
}
```

## 部署说明

### 构建步骤

```bash
# 1. 清理构建产物
./hvigorw clean

# 2. 编译项目
./hvigorw assembleHap

# 3. 安装到设备
./hvigorw installHap
```

### 配置要求

- **最低 HarmonyOS 版本**: API 12
- **设备要求**: ARM64 架构
- **内存要求**: 至少 2GB RAM
- **存储空间**: 至少 50MB 可用空间

## 总结

本架构充分利用了仓颉语言的特性，实现了：

1. ✅ **类型安全**: 编译时检查，减少运行时错误
2. ✅ **空安全**: 避免空指针异常
3. ✅ **模式匹配**: 简化条件逻辑
4. ✅ **现代语法**: 提升开发效率
5. ✅ **高性能**: 原生执行，启动速度快
6. ✅ **低内存**: 值类型优化，内存占用少

通过模块化设计和 MVVM 模式，代码结构清晰、易于维护和扩展。
