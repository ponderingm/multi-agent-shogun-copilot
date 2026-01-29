#!/bin/bash
# ============================================================
# restart_multiagent_with_mcp.sh
# multiagentセッション全体を再起動してMCP適用
# ============================================================

set -euo pipefail

# スクリプトのディレクトリを取得
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 共通関数を読み込み
# shellcheck source=scripts/common_functions.sh
source "$SCRIPT_DIR/common_functions.sh"

# 定数定義
readonly SESSION_NAME="multiagent"
readonly PANE_COUNT=9
readonly PROJECT_ROOT="/mnt/c/Users/PC-311/Documents/GitHub/multi-agent-shogun"

# メイン処理
main() {
    log_info "multiagentセッション再起動開始"
    
    # セッション存在確認
    if ! check_tmux_session_exists "$SESSION_NAME"; then
        log_error "セッション $SESSION_NAME が存在しません"
        exit 1
    fi
    
    # 全ペイン停止
    log_info "全ペインのCopilot CLI停止中..."
    for i in $(seq 1 $PANE_COUNT); do
        local pane="${SESSION_NAME}:1.${i}"
        if check_tmux_pane_exists "$pane"; then
            tmux send-keys -t "$pane" C-c
            sleep 1
        else
            log_warning "ペイン $pane が存在しません（スキップ）"
        fi
    done
    
    log_info "停止処理完了。5秒待機..."
    sleep 5
    
    # 全ペイン再起動
    log_info "全ペインでCopilot CLI再起動中..."
    for i in $(seq 1 $PANE_COUNT); do
        local pane="${SESSION_NAME}:1.${i}"
        if check_tmux_pane_exists "$pane"; then
            tmux send-keys -t "$pane" "cd ${PROJECT_ROOT} && copilot" Enter
            sleep 2
        else
            log_warning "ペイン $pane が存在しません（スキップ）"
        fi
    done
    
    log_success "再起動完了！"
}

# スクリプトが直接実行された場合のみ main を呼び出す
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
