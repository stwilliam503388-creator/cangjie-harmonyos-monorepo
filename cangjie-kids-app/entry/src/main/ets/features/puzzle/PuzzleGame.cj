/*
* Copyright (c) 2025 Cangjie Kids App
* 七巧板拼图模块 - 拖拽旋转拼图
*/

package puzzle

import ohos.base.*
import ohos.component.*
import ohos.state.*
import common.*
import models.*

// ================ 七巧板数据模型 ================

public class TangramPiece {
    public var id: Int32 = 0
    public var name: String = ""
    public var color: String = ""
    public var x: Float64 = 0.0
    public var y: Float64 = 0.0
    public var rotation: Float64 = 0.0  // 角度
    public var scale: Float64 = 1.0

    public init() {}
}

// ================ 七巧板主组件 ================

@Component
public class PuzzleGame {
    @State public var pieces: Array<TangramPiece> = []
    @State public var selectedPiece: TangramPiece? = None
    @State public var completedCount: Int32 = 0

    // 初始化
    public func initPuzzle() {
        this.pieces = this.createPieces()
    }

    // 创建七巧板
    private func createPieces(): Array<TangramPiece> {
        return [
            this.createPiece(1, "大三角形1", "#FF6B6B", 50, 50),
            this.createPiece(2, "大三角形2", "#4CAF50", 150, 50),
            this.createPiece(3, "中三角形", "#2196F3", 250, 50),
            this.createPiece(4, "小三角形1", "#FFC107", 50, 150),
            this.createPiece(5, "小三角形2", "#9C27B0", 150, 150),
            this.createPiece(6, "正方形", "#FF5722", 250, 150),
            this.createPiece(7, "平行四边形", "#00BCD4", 100, 250)
        ]
    }

    // 创建拼图块
    private func createPiece(id: Int32, name: String, color: String, x: Float64, y: Float64): TangramPiece {
        var piece = TangramPiece()
        piece.id = id
        piece.name = name
        piece.color = color
        piece.x = x
        piece.y = y
        piece.rotation = 0.0
        piece.scale = 1.0
        return piece
    }

    // 选择拼图块
    public func selectPiece(piece: TangramPiece) {
        this.selectedPiece = piece
    }

    // 旋转拼图块
    public func rotatePiece() {
        if (this.selectedPiece != None) {
            this.selectedPiece!.rotation = (this.selectedPiece!.rotation + 45) % 360
        }
    }

    // 标记完成
    public func markCompleted() {
        this.completedCount++
        this.saveProgress()
    }

    // 保存进度
    private func saveProgress() {
        let progress = DataManager.getInstance().getProgress(MODULE_PUZZLE)
        progress.playCount = this.completedCount
        DataManager.getInstance().updateProgress(MODULE_PUZZLE, progress)
    }

    // 构建拼图区域
    @Builder
    public func buildPuzzleArea() {
        Column() {
            Text("七巧板拼图")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            // 拼图板
            Stack() {
                // 背景
                Column() {
                    Blank()
                        .width("100%")
                        .height("100%")
                        .backgroundColor("#F5F5F5")
                }
                .width("100%")
                .height(400)
                .cornerRadius(RADIUS_MD)

                // 拼图块
                ForEach(this.pieces) { piece =>
                    this.buildPiece(piece)
                }
            }
            .width("100%")
            .height(400)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }

    // 构建拼图块
    @Builder
    public func buildPiece(piece: TangramPiece) {
        let isSelected = this.selectedPiece?.id == piece.id

        Column() {
            // 简化实现，使用文本符号表示拼图块
            Text("▲")
                .fontSize(60)
                .fontColor(piece.color)
                .rotation(piece.rotation)
        }
        .position("absolute")
        .left("${piece.x}%")
        .top("${piece.y}%")
        .scale(if (isSelected) { 1.1 } else { 1.0 })
        .opacity(if (isSelected) { 1.0 } else { 0.8 })
        .onClick {
            this.selectPiece(piece)
        }
    }

    // 构建控制面板
    @Builder
    public func buildControls() {
        Column() {
            Text("操作控制")
                .fontSize(FONT_SIZE_MD)
                .fontColor("#666666")
                .margin(bottom: 12)

            if (this.selectedPiece != None) {
                Text("选中：${this.selectedPiece!.name}")
                    .fontSize(FONT_SIZE_SM)
                    .fontColor("#FF6B6B")
                    .margin(bottom: 12)
            }

            Row() {
                CommonButton(
                    text = "旋转",
                    type = ButtonType.Outline,
                    size = ButtonSize.Medium
                ) {
                    this.rotatePiece()
                }

                CommonButton(
                    text = "完成",
                    type = ButtonType.Primary,
                    size = ButtonSize.Medium
                ) {
                    this.markCompleted()
                }
            }
            .justifyContent(FlexAlign.SpaceEvenly)
            .width("100%")
        }
        .padding(16)
        .backgroundColor(Color.White)
        .cornerRadius(RADIUS_LG)
    }
}

// ================ 七巧板完整页面 ================

@Component
public class PuzzleModulePage {
    private var game: PuzzleGame = PuzzleGame()

    public func aboutToAppear() {
        this.game.initPuzzle()
    }

    @Builder
    public func build() {
        Column() {
            // 顶部导航栏
            Row() {
                Image("icon_back")
                    .width(24)
                    .height(24)
                    .onClick {
                        Router.back()
                    }

                Text("七巧板拼图")
                    .fontSize(FONT_SIZE_XL)
                    .fontWeight(FontWeight.Bold)
                    .margin(left: 16)

                Blank()

                Image("icon_help")
                    .width(24)
                    .height(24)
            }
            .width("100%")
            .padding(16)
            .backgroundColor(Color.White)

            // 拼图内容
            Scroll() {
                Column() {
                    // 说明文字
                    Text("拖拽和旋转拼图块，完成图案")
                        .fontSize(FONT_SIZE_MD)
                        .fontColor("#666666")
                        .margin(bottom: 16)

                    // 拼图区域
                    this.game.buildPuzzleArea()
                        .margin(bottom: 16)

                    // 控制面板
                    this.game.buildControls()
                }
                .padding(16)
            }
            .layoutWeight(1)
        }
        .width("100%")
        .height("100%")
        .backgroundColor("#FAFAFA")
    }
}
