#!/bin/bash
# ============================================================
# notify_ashigaru.sh - 家老から足軽への確実な通知スクリプト
# ============================================================
# 
# 用途:
#   queue/tasks/ashigaru{N}.yaml に指示を書いた後、
#   指定した足軽ペインに確実にメッセージを送って起こす
#
# 使用例:
#   bash scripts/notify_ashigaru.sh 1
#   bash scripts/notify_ashigaru.sh 2 "カスタムメッセージ"
#
# 引数:
#   $1: 足軽番号（1-8）【必須】
#   $2: カスタムメッセージ（省略可）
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

# 使用法表示
usage() {
    echo "使用法: $0 <足軽番号(1-8)> [メッセージ]" >&2
    exit 1
}

# メイン処理
main() {
    # 引数チェック
    if [ $# -lt 1 ]; then
        usage
    fi
    
    local ashigaru_num="$1"
    local custom_message="${2:-}"
    
    # 足軽番号の妥当性チェック
    if ! validate_ashigaru_number "$ashigaru_num"; then
        exit 1
    fi
    
    # ペイン名とメッセージを構築
    local target_pane="multiagent:1.$((ashigaru_num + 1))"
    local default_message="queue/tasks/ashigaru${ashigaru_num}.yaml に新しい指示がある。確認して実行せよ。"
    local message="${custom_message:-$default_message}"
    
    # メッセージ送信
    if send_message_to_pane "$target_pane" "$message"; then
        log_info "足軽${ashigaru_num} に通知完了: $message"
        exit 0
    else
        log_error "足軽${ashigaru_num} への通知に失敗しました"
        exit 1
    fi
}

# スクリプトが直接実行された場合のみ main を呼び出す
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
