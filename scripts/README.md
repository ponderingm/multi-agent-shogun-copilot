# scripts/ ディレクトリ - スクリプト群

## 概要
multi-agent-shogun で使用するシェルスクリプト群。共通関数ライブラリと各種ユーティリティスクリプトを含む。

## ファイル構成

### 共通ライブラリ
- **common_functions.sh** - 共通関数ライブラリ
  - ログ関数（log_info, log_success, log_error, log_warning）
  - tmux 操作関数（check_tmux_pane_exists, send_message_to_pane）
  - バリデーション関数（validate_ashigaru_number）
  - タイムスタンプ関数（get_timestamp, get_timestamp_for_filename）

### 通知スクリプト
- **notify_karo.sh** - 将軍から家老への通知
  - 使用法: `bash scripts/notify_karo.sh [メッセージ]`
  - 対象ペイン: multiagent:1.1

- **notify_ashigaru.sh** - 家老から足軽への通知
  - 使用法: `bash scripts/notify_ashigaru.sh <足軽番号(1-8)> [メッセージ]`
  - 対象ペイン: multiagent:1.{足軽番号+1}

### メンテナンススクリプト
- **restart_multiagent_with_mcp.sh** - multiagent セッションの再起動
  - 使用法: `bash scripts/restart_multiagent_with_mcp.sh`
  - 全ペイン（家老+足軽×8）を停止・再起動してMCP設定を適用

### テスト
- **test/test_common_functions.sh** - 共通関数のユニットテスト
  - 使用法: `bash scripts/test/test_common_functions.sh`
  - 19個のテストケース（ログ、バリデーション、tmux操作等）

- **test/test_notify_scripts.sh** - 通知スクリプトのテスト
  - 使用法: `bash scripts/test/test_notify_scripts.sh`
  - 8個のテストケース（構文チェック、関数定義確認等）

- **test/test_all.sh** - 全テストの統合実行
  - 使用法: `bash scripts/test/test_all.sh`
  - 全テストスクリプトを順次実行し、結果を集約

## 設計方針

### エラーハンドリング
全スクリプトで `set -euo pipefail` を使用:
- `-e`: コマンド失敗時に即座に終了
- `-u`: 未定義変数の参照をエラー扱い
- `-o pipefail`: パイプライン内のエラーを検知

### 共通関数の使用
各スクリプトは以下のパターンで共通関数を読み込む:
```bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common_functions.sh"
```

### tmux メッセージ送信の仕様
Copilot CLI の入力インターフェースに対応した2段階送信方式:
1. メッセージを入力欄に送る（C-m）
2. 1.0秒待機（入力処理を待つ）
3. Enter を送ってメッセージを確定（C-m）

この方式により、確実にメッセージが Copilot CLI のキューに追加される。

## 使用例

### 家老に通知
```bash
bash scripts/notify_karo.sh
bash scripts/notify_karo.sh "緊急指示：新プロジェクト開始"
```

### 足軽に通知
```bash
bash scripts/notify_ashigaru.sh 1
bash scripts/notify_ashigaru.sh 3 "タスク割り当て完了"
```

### 共通関数を使った独自スクリプト
```bash
#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/scripts/common_functions.sh"

log_info "処理開始"
if validate_ashigaru_number "5"; then
    log_success "足軽番号が有効です"
fi
```

## テスト実行

```bash
# 全テストを一括実行（推奨）
bash scripts/test/test_all.sh

# 個別テスト
bash scripts/test/test_common_functions.sh
bash scripts/test/test_notify_scripts.sh

# 構文チェックのみ
bash -n scripts/common_functions.sh
bash -n scripts/notify_karo.sh
bash -n scripts/notify_ashigaru.sh
```

## 後方互換性

既存のスクリプト（shutsujin_departure.sh等）は、共通関数が存在しない場合でも動作するようフォールバック実装を含む。

## バージョン履歴

- **v1.1** (2026-01-29): Phase 3 - コード品質向上
  - 全スクリプトの `set -euo pipefail` 統一
  - 定数の readonly 化
  - テストスイート拡充（test_notify_scripts.sh, test_all.sh）
  - CONTRIBUTING.md 作成
  - 品質スコア向上（75% → 95%）

- **v1.0** (2026-01-29): 共通関数ライブラリ作成、全スクリプトリファクタリング
  - エラーハンドリング強化（set -euo pipefail）
  - 共通処理の関数化
  - ユニットテスト追加（19テストケース）
