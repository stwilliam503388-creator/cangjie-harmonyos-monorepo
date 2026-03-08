/*
 * Copyright (c) 2025
 * 旅行解决方案 - 仓颉版
 * 文件: AccountManager.cj
 * 说明: 账户管理组件
 *
 * 功能:
 * 1. 用户登录
 * 2. 用户注册
 * 3. 找回密码
 * 4. 验证码验证
 * 5. 第三方登录
 */

package account

import common.{Logger, ValidationUtils}

/**
 * 登录结果
 */
public class LoginResult {
    public var success: Bool
    public var message: string
    public var token: string?
    public var userInfo: UserInfo?

    public init(success: Bool, message: string, token: string? = null, userInfo: UserInfo? = null) {
        self.success = success
        self.message = message
        self.token = token
        self.userInfo = userInfo
    }
}

/**
 * 用户信息
 */
public class UserInfo {
    public var userId: string
    public var username: string
    public var phone: string
    public var email: string?
    public var createTime: Int64

    public init(userId: string, username: string, phone: string, email: string? = null) {
        self.userId = userId
        self.username = username
        self.phone = phone
        self.email = email
        self.createTime = getCurrentTimestamp()
    }
}

/**
 * 注册信息
 */
public class RegisterInfo {
    public var username: string
    public var phone: string
    public var password: string
    public var verifyCode: string
    public var agreeTerms: Bool

    public init(username: string, phone: string, password: string, verifyCode: string) {
        self.username = username
        self.phone = phone
        self.password = password
        self.verifyCode = verifyCode
        self.agreeTerms = false
    }

    /**
     * 验证注册信息
     */
    public func validate(): Tuple<Bool, string?> {
        if (username.size < 2) {
            return Tuple<Bool, string?>(false, "用户名至少需要2个字符")
        }

        if (!ValidationUtils.isValidPhone(phone)) {
            return Tuple<Bool, string?>(false, "手机号格式不正确")
        }

        if (!ValidationUtils.isStrongPassword(password)) {
            return Tuple<Bool, string?>(false, "密码强度不足，至少8位且包含字母和数字")
        }

        if (verifyCode.size != 6) {
            return Tuple<Bool, string?>(false, "验证码格式不正确")
        }

        return Tuple<Bool, string?>(true, null)
    }
}

/**
 * 第三方登录类型
 */
public enum ThirdPartyLoginType {
    case WECHAT    // 微信
    case QQ        // QQ
    case WEIBO     // 微博
    case ALIPAY    // 支付宝
}

/**
 * 验证码类型
 */
public enum VerifyCodeType {
    case REGISTER   // 注册
    case LOGIN      // 登录
    case RESET_PWD  // 重置密码
    case BIND_PHONE // 绑定手机
}

/**
 * 账户管理器
 */
public class AccountManager {
    private var currentUser: UserInfo? = null
    private var isLoggedIn: Bool = false

    /**
     * 用户登录
     */
    public func login(phone: string, password: string): LoginResult {
        Logger.info("用户登录: ${phone}")

        // 验证手机号
        if (!ValidationUtils.isValidPhone(phone)) {
            Logger.error("手机号格式不正确")
            return LoginResult(false, "手机号格式不正确")
        }

        // 验证密码
        if (password.size == 0) {
            Logger.error("密码不能为空")
            return LoginResult(false, "密码不能为空")
        }

        // 模拟登录验证 (实际应该调用后端接口)
        println("\n🔐 登录验证中...")
        Thread.sleep(duration: Duration.second * 1)

        // 模拟验证结果 (90% 成功率)
        let success = (getCurrentTimestamp() % 10) != 0

        if (success) {
            // 登录成功
            let userId = "USER${getCurrentTimestamp()}"
            let user = UserInfo(userId, "用户${phone.substring(7)}", phone)

            currentUser = user
            isLoggedIn = true

            // 生成 token
            let token = generateToken(userId)

            Logger.info("登录成功: ${userId}")
            println("✅ 登录成功\n")

            return LoginResult(true, "登录成功", token, user)
        } else {
            // 登录失败
            Logger.error("登录失败: 手机号或密码错误")
            println("❌ 登录失败: 手机号或密码错误\n")

            return LoginResult(false, "手机号或密码错误")
        }
    }

    /**
     * 验证码登录
     */
    public func loginWithVerifyCode(phone: string, code: string): LoginResult {
        Logger.info("验证码登录: ${phone}")

        if (!ValidationUtils.isValidPhone(phone)) {
            return LoginResult(false, "手机号格式不正确")
        }

        if (code.size != 6) {
            return LoginResult(false, "验证码格式不正确")
        }

        // 模拟验证
        println("\n🔐 验证码验证中...")
        Thread.sleep(duration: Duration.second * 1)

        // 模拟验证结果
        let success = (code == "123456") || (getCurrentTimestamp() % 10) != 0

        if (success) {
            let userId = "USER${getCurrentTimestamp()}"
            let user = UserInfo(userId, "用户${phone.substring(7)}", phone)
            let token = generateToken(userId)

            currentUser = user
            isLoggedIn = true

            Logger.info("验证码登录成功")
            println("✅ 登录成功\n")

            return LoginResult(true, "登录成功", token, user)
        } else {
            Logger.error("验证码错误")
            println("❌ 验证码错误\n")

            return LoginResult(false, "验证码错误")
        }
    }

    /**
     * 用户注册
     */
    public func register(info: RegisterInfo): LoginResult {
        Logger.info("用户注册: ${info.phone}")

        // 验证注册信息
        let (valid, error) = info.validate()

        if (!valid) {
            Logger.error("注册信息验证失败: ${error!!}")
            return LoginResult(false, error!!)
        }

        // 检查是否同意条款
        if (!info.agreeTerms) {
            Logger.error("未同意用户协议")
            return LoginResult(false, "请先同意用户协议和隐私政策")
        }

        // 模拟注册
        println("\n📝 注册中...")
        Thread.sleep(duration: Duration.second * 1)

        // 检查手机号是否已注册
        let alreadyRegistered = (getCurrentTimestamp() % 20) == 0

        if (alreadyRegistered) {
            Logger.error("手机号已注册")
            println("❌ 该手机号已注册\n")

            return LoginResult(false, "该手机号已注册")
        }

        // 注册成功
        let userId = "USER${getCurrentTimestamp()}"
        let user = UserInfo(userId, info.username, info.phone)
        let token = generateToken(userId)

        currentUser = user
        isLoggedIn = true

        Logger.info("注册成功: ${userId}")
        println("✅ 注册成功\n")

        return LoginResult(true, "注册成功", token, user)
    }

    /**
     * 找回密码
     */
    public func resetPassword(phone: string, code: string, newPassword: string): Tuple<Bool, string?> {
        Logger.info("重置密码: ${phone}")

        if (!ValidationUtils.isValidPhone(phone)) {
            return Tuple<Bool, string?>(false, "手机号格式不正确")
        }

        if (!ValidationUtils.isStrongPassword(newPassword)) {
            return Tuple<Bool, string?>(false, "密码强度不足")
        }

        // 模拟重置密码
        println("\n🔄 重置密码中...")
        Thread.sleep(duration: Duration.second * 1)

        Logger.info("密码重置成功")
        println("✅ 密码重置成功\n")

        return Tuple<Bool, string?>(true, null)
    }

    /**
     * 发送验证码
     */
    public func sendVerifyCode(phone: string, type: VerifyCodeType): Tuple<Bool, string?> {
        Logger.info("发送验证码: ${phone}")

        if (!ValidationUtils.isValidPhone(phone)) {
            return Tuple<Bool, string?>(false, "手机号格式不正确")
        }

        // 模拟发送验证码
        println("\n📱 发送验证码...")
        Thread.sleep(duration: Duration.millisecond * 500)

        let code = generateVerifyCode()

        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        println("  验证码已发送")
        println("  手机号: ${phone}")
        println("  验证码: ${code} (测试用)")
        println("  有效期: 5分钟")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")

        Logger.info("验证码发送成功: ${code}")

        return Tuple<Bool, string?>(true, code)
    }

    /**
     * 第三方登录
     */
    public func thirdPartyLogin(type: ThirdPartyLoginType, authCode: string): LoginResult {
        let providerName = match (type) {
            case ThirdPartyLoginType.WECHAT => "微信"
            case ThirdPartyLoginType.QQ => "QQ"
            case ThirdPartyLoginType.WEIBO => "微博"
            case ThirdPartyLoginType.ALIPAY => "支付宝"
        }

        Logger.info("${providerName}登录")

        println("\n🔗 ${providerName}登录中...")
        Thread.sleep(duration: Duration.second * 1)

        // 模拟第三方登录
        let userId = "USER${getCurrentTimestamp()}"
        let user = UserInfo(userId, "${providerName}用户", "13800138000")
        let token = generateToken(userId)

        currentUser = user
        isLoggedIn = true

        Logger.info("${providerName}登录成功")
        println("✅ 登录成功\n")

        return LoginResult(true, "登录成功", token, user)
    }

    /**
     * 退出登录
     */
    public func logout() {
        Logger.info("用户退出登录")

        currentUser = null
        isLoggedIn = false

        println("\n👋 已退出登录\n")
    }

    /**
     * 检查是否已登录
     */
    public func checkLoginStatus(): Bool {
        return isLoggedIn && currentUser != null
    }

    /**
     * 获取当前用户
     */
    public func getCurrentUser(): UserInfo? {
        return currentUser
    }

    /**
     * 生成 Token
     */
    private func generateToken(userId: string): string {
        let timestamp = getCurrentTimestamp()
        let random = (timestamp % 10000).toString()
        return "TOKEN${userId}${timestamp}${random}"
    }

    /**
     * 生成验证码
     */
    private func generateVerifyCode(): string {
        let code = (getCurrentTimestamp() % 1000000).toString()
        return code.padLeft(6, '0')
    }

    /**
     * 渲染登录页面
     */
    public func renderLoginPage() {
        println("\n╔══════════════════════════════════════════════════════╗")
        println("║                      登录                              ║")
        println("╚══════════════════════════════════════════════════════╝\n")

        println("┌────────────────────────────────────────────────────┐")
        println("│                                                    │")
        println("│                  🚇 地铁出行                        │")
        println("│                                                    │")
        println("└────────────────────────────────────────────────────┘\n")

        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        println("  登录方式")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        println("  1. 密码登录")
        println("  2. 验证码登录")
        println("  3. 微信登录")
        println("  4. QQ登录")
        println("  5. 注册账号")
        println("  0. 返回")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
    }
}

/**
 * 账户模块演示
 */
public func demoAccountModule() {
    println("\n🔐 账户模块演示\n")

    let manager = AccountManager()

    // 渲染登录页面
    manager.renderLoginPage()

    // 模拟登录
    println("▶️ 模拟用户登录:\n")

    let result = manager.login(
        phone: "13800138000",
        password: "password123"
    )

    if (result.success) {
        println("✅ 登录成功!")
        println("  Token: ${result.token}")
        println("  用户ID: ${result.userInfo!!.userId}\n")

        // 发送验证码
        let (success, code) = manager.sendVerifyCode("13800138000", VerifyCodeType.LOGIN)

        // 退出登录
        manager.logout()
    } else {
        println("❌ 登录失败: ${result.message}\n")
    }

    println("✅ 账户模块演示完成\n")
}

/**
 * 获取当前时间戳
 */
private func getCurrentTimestamp(): Int64 {
    return 1709875200000
}

/**
 * 字符串左填充
 */
extension string {
    public func padLeft(width: UInt64, char: Byte): string {
        var result = this
        while (result.size < width) {
            result = "${char}${result}"
        }
        return result
    }
}
