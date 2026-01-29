# Contributing to multi-agent-shogun

multi-agent-shogun へのコントリビュートをご検討いただきありがとうございます。

## 📋 コーディング規約

### シェルスクリプト

#### 必須事項

1. **エラーハンドリング**
   ```bash
   #!/bin/bash
   set -euo pipefail
   ```
   - `-e`: コマンド失敗時に即座に終了
   - `-u`: 未定義変数使用時にエラー
   - `-o pipefail`: パイプライン内の失敗を検知

2. **引用符の使用**
   ```bash
   # 良い例
   echo "$variable"
   if [ "$var" = "value" ]; then
   
   # 悪い例
   echo $variable  # グロビングやワード分割のリスク
   ```

3. **定数の宣言**
   ```bash
   # 変更されない値は readonly を使用
   readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
   readonly DEFAULT_TIMEOUT=30
   ```

4. **関数の戻り値**
   ```bash
   # 0 = 成功, 1 = 失敗
   check_something() {
       if [ condition ]; then
           return 0  # 成功
       else
           return 1  # 失敗
       fi
   }
   ```

#### 命名規則

- **変数名**: `snake_case`
  ```bash
  user_name="shogun"
  max_retry_count=3
  ```

- **関数名**: `snake_case`
  ```bash
  check_tmux_session_exists() {
      # ...
  }
  
  send_message_to_pane() {
      # ...
  }
  ```

- **定数**: `UPPER_SNAKE_CASE`
  ```bash
  readonly MAX_WORKERS=8
  readonly DEFAULT_LANGUAGE="ja"
  ```

- **ファイル名**: `kebab-case.sh`
  ```
  notify-karo.sh
  common-functions.sh
  test-all.sh
  ```

#### ログ関数の使用

```bash
# 共通関数を読み込み
source "$(dirname "$0")/common_functions.sh"

# ログ出力
log_info "情報メッセージ"
log_success "成功メッセージ"
log_error "エラーメッセージ"
log_warning "警告メッセージ"
```

#### shellcheck の準拠

- shellcheck を実行して警告がないことを確認
- 必要に応じて `# shellcheck disable=SC####` でルールを無効化（理由をコメントに記載）

```bash
# shellcheck source=scripts/common_functions.sh
source "$SCRIPT_DIR/common_functions.sh"
```

### ドキュメント

#### コメント

- **ファイルヘッダー**
  ```bash
  #!/bin/bash
  # ============================================================
  # script_name.sh - スクリプトの説明
  # ============================================================
  #
  # 詳細な説明や使用方法
  #
  # 使用例:
  #   bash script_name.sh [引数]
  #
  # ============================================================
  ```

- **関数ドキュメント**
  ```bash
  # tmux ペインが存在するか確認
  # 引数: $1 = ペイン名 (例: "multiagent:1.1")
  # 戻り値: 0 = 存在, 1 = 存在しない
  check_tmux_pane_exists() {
      local pane="$1"
      # 実装
  }
  ```

- **インラインコメント**
  - 複雑なロジックには説明を追加
  - 自明なコードにはコメント不要

## 🧪 テスト

### テストの実行

```bash
# 全テスト実行
bash scripts/test/test_all.sh

# 個別テスト
bash scripts/test/test_common_functions.sh
bash scripts/test/test_notify_scripts.sh
```

### 新しいテストの追加

1. `scripts/test/` ディレクトリに `test_*.sh` を作成
2. 既存テストと同様の形式で実装
3. `test_all.sh` に追加

```bash
#!/bin/bash
set -euo pipefail

TESTS_PASSED=0
TESTS_FAILED=0

test_passed() {
    echo -e "\033[1;32m✓\033[0m $1"
    TESTS_PASSED=$((TESTS_PASSED + 1))
}

test_failed() {
    echo -e "\033[1;31m✗\033[0m $1"
    TESTS_FAILED=$((TESTS_FAILED + 1))
}

# テストケース
if [ condition ]; then
    test_passed "テスト名"
else
    test_failed "テスト名"
fi

# 結果サマリ
if [ "$TESTS_FAILED" -eq 0 ]; then
    exit 0
else
    exit 1
fi
```

## 📁 ディレクトリ構造

```
multi-agent-shogun/
├── config/              # 設定ファイル
├── queue/               # エージェント間通信
│   ├── tasks/          # タスク定義
│   └── reports/        # 実行結果
├── scripts/            # ユーティリティスクリプト
│   ├── test/           # テストスクリプト
│   ├── common_functions.sh
│   ├── notify_karo.sh
│   └── notify_ashigaru.sh
├── instructions/       # エージェント指示書
├── skills/             # スキル定義
├── logs/               # ログファイル
└── status/             # ステータス管理
```

## 🔄 開発フロー

### 1. ブランチ作成

```bash
git checkout -b feature/your-feature-name
```

### 2. 変更の実装

- コーディング規約に従う
- 既存のテストが壊れないことを確認

### 3. テスト追加

- 新機能には必ずテストを追加
- `scripts/test/test_all.sh` で全テスト実行

### 4. 動作確認

```bash
# スクリプトが正しく動作するか確認
bash your_script.sh

# shellcheck でチェック（可能であれば）
shellcheck your_script.sh
```

### 5. コミット

```bash
git add .
git commit -m "feat: 機能の説明"
```

コミットメッセージの形式:
- `feat:` - 新機能
- `fix:` - バグ修正
- `docs:` - ドキュメント変更
- `test:` - テスト追加・修正
- `refactor:` - リファクタリング
- `style:` - コードスタイル修正

## 🐛 バグ報告

以下の情報を含めてください:

1. **環境情報**
   - OS (Ubuntu, WSL, macOS など)
   - Bash バージョン
   - tmux バージョン

2. **再現手順**
   - 実行したコマンド
   - 期待される動作
   - 実際の動作

3. **エラーメッセージ**
   - 完全なエラーメッセージ
   - ログファイル (あれば)

## 💡 機能提案

新機能の提案は歓迎します。Issue を作成して以下を説明してください:

1. **動機**: なぜこの機能が必要か
2. **提案内容**: どのような機能か
3. **実装案**: どのように実装するか（可能であれば）

## 📄 ライセンス

コントリビュートされたコードは、プロジェクトのライセンス（MIT License）に従います。

## 🙏 謝辞

multi-agent-shogun へのコントリビュートに感謝します！

---

質問がある場合は、Issue で質問してください。
