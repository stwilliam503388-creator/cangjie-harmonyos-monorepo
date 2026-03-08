/*
 * Copyright (c) 2025
 * 旅行解决方案 - 仓颉版
 * 文件: PersonalCenter.cj
 * 说明: 个人中心组件
 *
 * 功能:
 * 1. 显示用户信息
 * 2. 我的卡包
 * 3. 交易记录
 * 4. 旅行记录
 * 5. 设置中心
 */

package personal

import common.Logger

/**
 * 用户信息
 */
public class UserInfo {
    public var userId: string
    public var username: string
    public var phone: string
    public var email: string?
    public var avatar: string
    public var memberLevel: MemberLevel
    public var balance: Float64
    public var points: Int64

    public init(
        userId: string,
        username: string,
        phone: string,
        avatar: string,
        memberLevel: MemberLevel
    ) {
        self.userId = userId
        self.username = username
        self.phone = phone
        self.avatar = avatar
        self.memberLevel = memberLevel
        self.balance = 100.0 // 初始余额
        self.points = 0      // 初始积分
    }

    /**
     * 获取会员等级名称
     */
    public func getMemberLevelName(): string {
        return match (memberLevel) {
            case MemberLevel.NORMAL => "普通会员"
            case MemberLevel.SILVER => "银卡会员"
            case MemberLevel.GOLD => "金卡会员"
            case MemberLevel.PLATINUM => "铂金会员"
            case MemberLevel.DIAMOND => "钻石会员"
        }
    }
}

/**
 * 会员等级枚举
 */
public enum MemberLevel {
    case NORMAL    // 普通会员
    case SILVER    // 银卡
    case GOLD      // 金卡
    case PLATINUM  // 铂金
    case DIAMOND   // 钻石
}

/**
 * 交通卡信息
 */
public class TransitCard {
    public var cardId: string
    public var cardName: string
    public var balance: Float64
    public var cardType: string
    public var isActive: Bool

    public init(cardId: string, cardName: string, balance: Float64, cardType: string) {
        self.cardId = cardId
        self.cardName = cardName
        self.balance = balance
        self.cardType = cardType
        self.isActive = true
    }

    /**
     * 充值
     */
    public func recharge(amount: Float64): Bool {
        if (amount <= 0) {
            Logger.error("充值金额必须大于0")
            return false
        }

        balance += amount
        Logger.info("充值成功: ¥${amount.toFixed(2)}")
        return true
    }

    /**
     * 消费
     */
    public func consume(amount: Float64): Bool {
        if (amount <= 0) {
            Logger.error("消费金额必须大于0")
            return false
        }

        if (balance < amount) {
            Logger.error("余额不足")
            return false
        }

        balance -= amount
        Logger.info("消费成功: ¥${amount.toFixed(2)}")
        return true
    }

    /**
     * 获取余额字符串
     */
    public func getBalanceString(): string {
        return "¥${balance.toFixed(2)}"
    }
}

/**
 * 交易记录
 */
public class TransactionRecord {
    public var recordId: string
    public var type: TransactionType
    public var amount: Float64
    public var description: string
    public var timestamp: Int64
    public var status: string

    public init(
        recordId: string,
        type: TransactionType,
        amount: Float64,
        description: string
    ) {
        self.recordId = recordId
        self.type = type
        self.amount = amount
        self.description = description
        self.timestamp = getCurrentTimestamp()
        self.status = "已完成"
    }

    /**
     * 获取类型名称
     */
    public func getTypeName(): string {
        return match (type) {
            case TransactionType.RECHARGE => "充值"
            case TransactionType.CONSUME => "消费"
            case TransactionType.REFUND => "退款"
            case TransactionType.TRANSFER => "转账"
        }
    }

    /**
     * 获取金额符号
     */
    public func getAmountSign(): string {
        return match (type) {
            case TransactionType.RECHARGE, TransactionType.REFUND => "+"
            case TransactionType.CONSUME, TransactionType.TRANSFER => "-"
        }
    }
}

/**
 * 交易类型枚举
 */
public enum TransactionType {
    case RECHARGE   // 充值
    case CONSUME    // 消费
    case REFUND     // 退款
    case TRANSFER   // 转账
}

/**
 * 旅行记录
 */
public class TravelRecord {
    public var recordId: string
    public var startPoint: string
    public var endPoint: string
    public var distance: Float64
    public var fare: Float64
    public var timestamp: Int64

    public init(
        recordId: string,
        startPoint: string,
        endPoint: string,
        distance: Float64,
        fare: Float64
    ) {
        self.recordId = recordId
        self.startPoint = startPoint
        self.endPoint = endPoint
        self.distance = distance
        self.fare = fare
        self.timestamp = getCurrentTimestamp()
    }

    /**
     * 获取行程描述
     */
    public func getDescription(): string {
        return "${startPoint} → ${endPoint}"
    }

    /**
     * 获取格式化日期
     */
    public func getFormattedDate(): string {
        // 简化实现
        return "2024-03-08"
    }
}

/**
 * 个人中心
 */
public class PersonalCenter {
    private var userInfo: UserInfo
    private var cards: Array<TransitCard> = []
    private var transactions: Array<TransactionRecord> = []
    private var travelRecords: Array<TravelRecord> = []

    public init(userInfo: UserInfo) {
        self.userInfo = userInfo
        Logger.info("个人中心初始化，用户: ${userInfo.username}")

        // 初始化模拟数据
        initializeMockData()
    }

    /**
     * 初始化模拟数据
     */
    private func initializeMockData() {
        // 添加交通卡
        cards.append(TransitCard("CARD001", "北京市政交通卡", 50.0, "普通卡"))
        cards.append(TransitCard("CARD002", "地铁计次卡", 100.0, "计次卡"))

        // 添加交易记录
        transactions.append(TransactionRecord("TXN001", TransactionType.RECHARGE, 100.0, "交通卡充值"))
        transactions.append(TransactionRecord("TXN002", TransactionType.CONSUME, 4.0, "地铁出行"))
        transactions.append(TransactionRecord("TXN003", TransactionType.CONSUME, 3.0, "地铁出行"))

        // 添加旅行记录
        travelRecords.append(TravelRecord("TRV001", "天安门东", "西单", 5.2, 3.0))
        travelRecords.append(TravelRecord("TRV002", "西单", "复兴门", 3.8, 2.0))
        travelRecords.append(TravelRecord("TRV003", "复兴门", "公主坟", 6.5, 3.0))
    }

    /**
     * 获取用户信息
     */
    public func getUserInfo(): UserInfo {
        return userInfo
    }

    /**
     * 获取交通卡列表
     */
    public func getCards(): Array<TransitCard> {
        return cards
    }

    /**
     * 获取交易记录
     */
    public func getTransactions(): Array<TransactionRecord> {
        return transactions
    }

    /**
     * 获取旅行记录
     */
    public func getTravelRecords(): Array<TravelRecord> {
        return travelRecords
    }

    /**
     * 添加交易记录
     */
    public func addTransaction(record: TransactionRecord) {
        transactions.insert(0, record)
        Logger.info("添加交易记录: ${record.description}")
    }

    /**
     * 添加旅行记录
     */
    public func addTravelRecord(record: TravelRecord) {
        travelRecords.insert(0, record)
        Logger.info("添加旅行记录: ${record.getDescription()}")
    }

    /**
     * 修改密码
     */
    public func changePassword(oldPassword: string, newPassword: string): Bool {
        // 简化实现
        if (oldPassword.size == 0 || newPassword.size == 0) {
            Logger.error("密码不能为空")
            return false
        }

        if (oldPassword == newPassword) {
            Logger.error("新密码不能与旧密码相同")
            return false
        }

        Logger.info("密码修改成功")
        return true
    }

    /**
     * 修改手机号
     */
    public func changePhone(newPhone: string): Bool {
        if (newPhone.size != 11) {
            Logger.error("手机号格式不正确")
            return false
        }

        userInfo.phone = newPhone
        Logger.info("手机号修改成功: ${newPhone}")
        return true
    }

    /**
     * 退出登录
     */
    public func logout() {
        Logger.info("用户退出登录")
        println("\n👋 已退出登录\n")
    }

    /**
     * 渲染个人中心
     */
    public func render() {
        println("\n╔══════════════════════════════════════════════════════╗")
        println("║                   个人中心                            ║")
        println("╚══════════════════════════════════════════════════════╝\n")

        // 用户信息
        renderUserInfo()

        // 我的卡包
        renderCards()

        // 交易记录
        renderTransactions()

        // 旅行记录
        renderTravelRecords()
    }

    /**
     * 渲染用户信息
     */
    private func renderUserInfo() {
        println("👤 用户信息:")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        println("  用户名: ${userInfo.username}")
        println("  手机号: ${userInfo.phone}")
        println("  会员等级: ${userInfo.getMemberLevelName()}")
        println("  账户余额: ¥${userInfo.balance.toFixed(2)}")
        println("  积分: ${userInfo.points}")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
    }

    /**
     * 渲染交通卡
     */
    private func renderCards() {
        println("💳 我的卡包 (${cards.size} 张):")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

        for ((index, card) in cards.enumerated()) {
            println("  ${index + 1}. ${card.cardName}")
            println("     卡号: ${card.cardId}")
            println("     余额: ${card.getBalanceString()}")
            println("     类型: ${card.cardType}")
            println()
        }

        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
    }

    /**
     * 渲染交易记录
     */
    private func renderTransactions() {
        println("💰 交易记录 (最近 ${transactions.size} 笔):")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

        for ((index, txn) in transactions.enumerated()) {
            println("  ${index + 1}. ${txn.getTypeName()}")
            println("     金额: ${txn.getAmountSign()}¥${txn.amount.toFixed(2)}")
            println("     说明: ${txn.description}")
            println("     状态: ${txn.status}")
            println()
        }

        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
    }

    /**
     * 渲染旅行记录
     */
    private func renderTravelRecords() {
        println("🚇 旅行记录 (最近 ${travelRecords.size} 次):")
        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

        for ((index, record) in travelRecords.enumerated()) {
            println("  ${index + 1}. ${record.getDescription()}")
            println("     距离: ${record.distance}km")
            println("     票价: ¥${record.fare.toFixed(2)}")
            println("     日期: ${record.getFormattedDate()}")
            println()
        }

        println("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
    }
}

/**
 * 个人中心演示
 */
public func demoPersonalCenter() {
    println("\n👤 个人中心模块演示\n")

    // 创建用户信息
    let user = UserInfo(
        userId: "USER001",
        username: "张三",
        phone: "13800138000",
        avatar: "app.media.default_avatar",
        memberLevel: MemberLevel.GOLD
    )

    // 创建个人中心
    let center = PersonalCenter(user)

    // 渲染页面
    center.render()

    // 模拟操作
    println("▶️ 模拟用户操作:\n")

    // 1. 添加交易
    let newTxn = TransactionRecord("TXN004", TransactionType.CONSUME, 2.0, "公交出行")
    center.addTransaction(newTxn)

    // 2. 添加旅行记录
    let newTravel = TravelRecord("TRV004", "公主坟", "五棵松", 4.2, 2.0)
    center.addTravelRecord(newTravel)

    println("\n✅ 个人中心演示完成\n")
}

/**
 * 获取当前时间戳
 */
private func getCurrentTimestamp(): Int64 {
    return 1709875200000
}
