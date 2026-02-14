# TodoApp - iPhoneアプリ

SwiftUIで作ったシンプルなToDoリストアプリです。

## 機能

- タスクの追加（テキスト入力 + エンターキー or +ボタン）
- タスクの完了/未完了の切り替え（チェックマーク）
- タスクの削除（スワイプ or 編集モード）
- データの永続化（UserDefaults）

## プロジェクト構成

```
TodoApp/
├── TodoApp.xcodeproj/
│   └── project.pbxproj
└── TodoApp/
    ├── TodoApp.swift          # エントリーポイント
    ├── Assets.xcassets/
    ├── Models/
    │   └── TodoItem.swift     # データモデル
    ├── ViewModels/
    │   └── TodoViewModel.swift # ビジネスロジック
    └── Views/
        ├── ContentView.swift  # メイン画面
        └── TodoRowView.swift  # リスト行コンポーネント
```

## アーキテクチャ

**MVVM (Model-View-ViewModel)**
- `Model`: `TodoItem` - タスクデータの構造体
- `ViewModel`: `TodoViewModel` - 状態管理とビジネスロジック
- `View`: `ContentView`, `TodoRowView` - UI表示

## 必要環境

- macOS 13.0以降
- Xcode 15.0以降
- iOS 17.0以降（実機 or シミュレーター）

## 起動方法

1. `TodoApp.xcodeproj` をXcodeで開く
2. シミュレーターまたは実機を選択
3. `Cmd+R` でビルド&実行
