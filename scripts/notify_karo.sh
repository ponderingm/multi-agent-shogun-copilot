#!/bin/bash
# ============================================================
# notify_karo.sh - 将軍から家老への確実な通知スクリプト
# ============================================================
# 
# 用途:
#   queue/shogun_to_karo.yaml に指示を書いた後、
#   家老（multiagent:1.1）に確実にメッセージを送って起こす
#
# 使用例:
#   bash scripts/notify_karo.sh
#   または
#   bash scripts/notify_karo.sh "カスタムメッセージ"
#
# 仕様（v4.1: 2回の C-m 送信方式 + 延長待機）:
#   - Copilot CLI は専用の入力インターフェース
#   - 1回目の C-m: 入力欄にテキストを入れる
#   - 1.0秒待機: 入力処理を待つ（v4.1: 0.2→1.0秒に延長）
#   - 2回目の C-m: 入力を確定してメッセージを送信（キューに追加）
# ============================================================

set -euo pipefail

# スクリプトのディレクトリを取得
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 共通関数を読み込み
# shellcheck source=scripts/common_functions.sh
source "$SCRIPT_DIR/common_functions.sh"

# 定数定義
readonly TARGET_PANE="multiagent:1.1"
readonly DEFAULT_MESSAGE="queue/shogun_to_karo.yaml に新しい指示がある。確認して実行せよ。"

# メイン処理
main() {
    local message="${1:-$DEFAULT_MESSAGE}"
    
    # メッセージ送信
    if send_message_to_pane "$TARGET_PANE" "$message"; then
        log_info "家老に通知完了: $message"
        exit 0
    else
        log_error "家老への通知に失敗しました"
        exit 1
    fi
}

# スクリプトが直接実行された場合のみ main を呼び出す
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
