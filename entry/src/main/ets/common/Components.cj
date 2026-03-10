/*
* Copyright (c) 2025 Cangjie Kids App
* 通用UI组件库
*/

package common

import ohos.component.*
import ohos.state.*

// ================ 按钮组件 ================

@Component
public class CommonButton {
    @Prop public var text: String = ""
    @Prop public var type: ButtonType = ButtonType.Primary
    @Prop public var size: ButtonSize = ButtonSize.Medium
    @Prop public var disabled: Bool = false
    @Prop public var onClick: () -> Unit = {}

    @Builder
    public func build() {
        Button(this.text)
            .fontSize(this.getFontSize())
            .fontColor(this.getFontColor())
            .backgroundColor(this.getBackgroundColor())
            .borderRadius(this.getBorderRadius())
            .padding(this.getPadding())
            .enabled(!this.disabled)
            .onClick {
                if (!this.disabled) {
                    this.onClick()
                }
            }
    }

    private func getFontSize(): Int32 {
        return when (this.size) {
            case ButtonSize.Small => FONT_SIZE_SM
            case ButtonSize.Medium => FONT_SIZE_MD
            case ButtonSize.Large => FONT_SIZE_LG
        }
    }

    private func getFontColor(): String {
        return when (this.type) {
            case ButtonType.Primary => "#FFFFFF"
            case ButtonType.Secondary => "#FF6B6B"
            case ButtonType.Outline => "#FF6B6B"
            case ButtonType.Text => "#FF6B6B"
        }
    }

    private func getBackgroundColor(): String {
        return when (this.type) {
            case ButtonType.Primary => "#FF6B6B"
            case ButtonType.Secondary => "#F5F5F5"
            case ButtonType.Outline => "#FFFFFF"
            case ButtonType.Text => "#FFFFFF"
        }
    }

    private func getBorderRadius(): Int32 {
        return when (this.size) {
            case ButtonSize.Small => RADIUS_SM
            case ButtonSize.Medium => RADIUS_MD
            case ButtonSize.Large => RADIUS_LG
        }
    }

    private func getPadding(): (Int32, Int32, Int32, Int32) {
        let padding = when (this.size) {
            case ButtonSize.Small => SPACING_SM
            case ButtonSize.Medium => SPACING_MD
            case ButtonSize.Large => SPACING_LG
        }
        return (padding, padding * 2, padding, padding * 2)
    }
}

public enum ButtonType {
    case Primary      // 主要按钮
    case Secondary    // 次要按钮
    case Outline      // 轮廓按钮
    case Text         // 文本按钮
}

public enum ButtonSize {
    case Small
    case Medium
    case Large
}

// ================ 卡片组件 ================

@Component
public class CommonCard {
    @Prop public var title: String = ""
    @Prop public var description: String = ""
    @Prop public var icon: String = ""
    @Prop public var onClick: () -> Unit = {}
    @State public var isPressed: Bool = false

    @Builder
    public func build() {
        Column() {
            // 图标
            if (this.icon.size > 0) {
                Image(this.icon)
                    .width(60)
                    .height(60)
                    .cornerRadius(RADIUS_LG)
                    .margin(bottom: 12)
            }

            // 标题
            if (this.title.size > 0) {
                Text(this.title)
                    .fontSize(FONT_SIZE_MD)
                    .fontWeight(FontWeight.Bold)
                    .margin(bottom: 8)
            }

            // 描述
            if (this.description.size > 0) {
                Text(this.description)
                    .fontSize(FONT_SIZE_SM)
                    .fontColor("#999999")
                    .lineLimit(2)
            }
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
        .shadow(radius: this.isPressed ? ELEVATION_MD : ELEVATION_SM)
        .onClick {
            this.isPressed = true
            this.onClick()
        }
    }
}

// ================ 输入框组件 ================

@Component
public class CommonInput {
    @Prop public var placeholder: String = ""
    @Prop public var type: InputType = InputType.Text
    @Link public var value: String
    @Prop public var onChange: (String) -> Unit = { _ => }

    @Builder
    public func build() {
        Column() {
            TextInput(this.value)
                .placeholder(this.placeholder)
                .type(this.getInputType())
                .fontSize(FONT_SIZE_MD)
                .padding(12)
                .backgroundColor("#F5F5F5")
                .cornerRadius(RADIUS_MD)
                .onChange { value =>
                    this.value = value
                    this.onChange(value)
                }

            // 分隔线
            Divider()
                .color("#E0E0E0")
                .margin(top: 8)
        }
    }

    private func getInputType(): InputType {
        return this.type
    }
}

public enum InputType {
    case Text
    case Number
    case Password
    case Email
}

// ================ 对话框组件 ================

@Component
public class CommonDialog {
    @Prop public var title: String = ""
    @Prop public var message: String = ""
    @Prop public var confirmText: String = "确定"
    @Prop public var cancelText: String = "取消"
    @Prop public var onConfirm: () -> Unit = {}
    @Prop public var onCancel: () -> Unit = {}
    @State public var show: Bool = false

    @Builder
    public func build() {
        if (this.show) {
            Column() {
                // 标题
                if (this.title.size > 0) {
                    Text(this.title)
                        .fontSize(FONT_SIZE_LG)
                        .fontWeight(FontWeight.Bold)
                        .margin(bottom: 16)
                }

                // 内容
                Text(this.message)
                    .fontSize(FONT_SIZE_MD)
                    .margin(bottom: 24)

                // 按钮
                Row() {
                    CommonButton(
                        text = this.cancelText,
                        type = ButtonType.Outline,
                        size = ButtonSize.Medium
                    ) {
                        this.onCancel()
                        this.show = false
                    }

                    CommonButton(
                        text = this.confirmText,
                        type = ButtonType.Primary,
                        size = ButtonSize.Medium
                    ) {
                        this.onConfirm()
                        this.show = false
                    }
                }
                .justifyContent(FlexAlign.SpaceEvenly)
                .width("100%")
            }
            .padding(24)
            .backgroundColor(Color.White)
            .cornerRadius(RADIUS_LG)
            .shadow(radius: ELEVATION_LG)
        }
    }
}

// ================ 加载组件 ================

@Component
public class LoadingIndicator {
    @Prop public var size: LoadingSize = LoadingSize.Medium
    @Prop public var text: String = "加载中..."

    @Builder
    public func build() {
        Column() {
            // 加载动画
            Progress()
                .color("#FF6B6B")
                .width(this.getSize())
                .height(this.getSize())
                .margin(bottom: 16)

            // 加载文本
            if (this.text.size > 0) {
                Text(this.text)
                    .fontSize(FONT_SIZE_SM)
                    .fontColor("#999999")
            }
        }
        .padding(24)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
    }

    private func getSize(): Int32 {
        return when (this.size) {
            case LoadingSize.Small => 32
            case LoadingSize.Medium => 48
            case LoadingSize.Large => 64
        }
    }
}

public enum LoadingSize {
    case Small
    case Medium
    case Large
}

// ================ 空状态组件 ================

@Component
public class EmptyState {
    @Prop public var icon: String = ""
    @Prop public var text: String = "暂无数据"
    @Prop public var buttonText: String = ""
    @Prop public var onButtonClick: () -> Unit = {}

    @Builder
    public func build() {
        Column() {
            // 图标
            if (this.icon.size > 0) {
                Image(this.icon)
                    .width(80)
                    .height(80)
                    .margin(bottom: 16)
            }

            // 文本
            Text(this.text)
                .fontSize(FONT_SIZE_MD)
                .fontColor("#999999")
                .margin(bottom: 24)

            // 按钮
            if (this.buttonText.size > 0) {
                CommonButton(
                    text = this.buttonText,
                    type = ButtonType.Primary,
                    size = ButtonSize.Medium
                ) {
                    this.onButtonClick()
                }
            }
        }
        .padding(48)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
    }
}

// ================ 网格布局组件 ================

@Component
public class GridLayout {
    @Prop public var columns: Int32 = 2
    @Prop public var spacing: Int32 = SPACING_MD
    @Prop public var items: Array<GridItemData> = []

    @Builder
    public func build() {
        Grid() {
            ForEach(this.items) { item =>
                GridItem() {
                    Column() {
                        if (item.icon.size > 0) {
                            Image(item.icon)
                                .width(48)
                                .height(48)
                                .margin(bottom: 8)
                        }

                        Text(item.title)
                            .fontSize(FONT_SIZE_SM)
                            .fontWeight(FontWeight.Medium)
                    }
                    .padding(16)
                    .backgroundColor(Color.White)
                    .cornerRadius(RADIUS_MD)
                    .shadow(radius: ELEVATION_SM)
                    .onClick {
                        item.onClick()
                    }
                }
            }
        }
        .columnsTemplate("1fr ".repeat(this.columns))
        .rowsGap(this.spacing)
        .columnsGap(this.spacing)
        .padding(this.spacing)
    }
}

public class GridItemData {
    public var icon: String
    public var title: String
    public var onClick: () -> Unit

    public init(icon: String, title: String, onClick: () -> Unit) {
        this.icon = icon
        this.title = title
        this.onClick = onClick
    }
}

// ================ 分隔线组件 ================

@Component
public class DividerLine {
    @Prop public var height: Int32 = 1
    @Prop public var color: String = "#E0E0E0"
    @Prop public var margin: (Int32, Int32, Int32, Int32) = (16, 0, 16, 0)

    @Builder
    public func build() {
        Divider()
            .height(this.height)
            .color(this.color)
            .margin(this.margin)
    }
}
