#!/bin/bash
# ============================================================
# common_functions.sh - 共通関数ライブラリ
# ============================================================
#
# multi-agent-shogun で使用する共通関数群
# 各スクリプトで source して使用する
#
# 使用例:
#   source "$(dirname "$0")/common_functions.sh"
#
# ============================================================

# エラーハンドリング設定
set -euo pipefail

# ============================================================
# 色付きログ関数
# ============================================================

log_info() {
    echo -e "\033[1;33m【報】\033[0m $1" >&2
}

log_success() {
    echo -e "\033[1;32m【成】\033[0m $1" >&2
}

log_error() {
    echo -e "\033[1;31m【誤】\033[0m $1" >&2
}

log_warning() {
    echo -e "\033[1;35m【警】\033[0m $1" >&2
}

# ============================================================
# tmux 操作関数
# ============================================================

# tmux ペインが存在するか確認
# 引数: $1 = ペイン名 (例: "multiagent:1.1")
# 戻り値: 0 = 存在, 1 = 存在しない
check_tmux_pane_exists() {
    local pane="$1"
    if tmux list-panes -t "$pane" &>/dev/null; then
        return 0
    else
        return 1
    fi
}

# tmux セッションが存在するか確認
# 引数: $1 = セッション名
# 戻り値: 0 = 存在, 1 = 存在しない
check_tmux_session_exists() {
    local session="$1"
    if tmux has-session -t "$session" 2>/dev/null; then
        return 0
    else
        return 1
    fi
}

# tmux ペインに安全にメッセージを送信（2段階方式）
# 引数:
#   $1 = ペイン名
#   $2 = メッセージ
#   $3 = 待機時間（秒、省略可、デフォルト: 1.0）
send_message_to_pane() {
    local pane="$1"
    local message="$2"
    local wait_time="${3:-1.0}"
    
    # ペイン存在確認
    if ! check_tmux_pane_exists "$pane"; then
        log_error "ペイン $pane が存在しません"
        return 1
    fi
    
    # 1. テキストを入力欄に送る
    tmux send-keys -t "$pane" "$message" C-m
    
    # 2. Copilot CLI の入力処理を待つ
    sleep "$wait_time"
    
    # 3. Enter を送ってメッセージを確定
    tmux send-keys -t "$pane" C-m
    
    log_success "ペイン $pane にメッセージ送信完了"
    return 0
}

# ============================================================
# ファイル操作関数
# ============================================================

# YAMLファイルが存在し、かつ読み取り可能か確認
# 引数: $1 = ファイルパス
# 戻り値: 0 = OK, 1 = NG
check_yaml_file() {
    local file="$1"
    if [ ! -f "$file" ]; then
        log_error "ファイルが存在しません: $file"
        return 1
    fi
    if [ ! -r "$file" ]; then
        log_error "ファイルが読み取れません: $file"
        return 1
    fi
    return 0
}

# ============================================================
# 設定読み込み関数
# ============================================================

# config/settings.yaml から言語設定を読み取る
# 戻り値: 言語コード（ja, en など）、デフォルトは ja
get_language_setting() {
    local config_file="./config/settings.yaml"
    local default_lang="ja"
    
    if [ ! -f "$config_file" ]; then
        echo "$default_lang"
        return
    fi
    
    local lang
    lang=$(grep "^language:" "$config_file" 2>/dev/null | awk '{print $2}' | tr -d '\r' || echo "$default_lang")
    echo "${lang:-$default_lang}"
}

# ============================================================
# バリデーション関数
# ============================================================

# 足軽番号が有効範囲（1-8）か確認
# 引数: $1 = 足軽番号
# 戻り値: 0 = 有効, 1 = 無効
validate_ashigaru_number() {
    local num="$1"
    
    # 数値チェック
    if ! [[ "$num" =~ ^[0-9]+$ ]]; then
        log_error "足軽番号は数値で指定してください: $num"
        return 1
    fi
    
    # 範囲チェック
    if [ "$num" -lt 1 ] || [ "$num" -gt 8 ]; then
        log_error "足軽番号は 1-8 の範囲で指定してください: $num"
        return 1
    fi
    
    return 0
}

# ============================================================
# タイムスタンプ関数
# ============================================================

# ISO 8601 形式のタイムスタンプを取得
get_timestamp() {
    date '+%Y-%m-%d %H:%M:%S'
}

# ファイル名用のタイムスタンプ（YYYYMMDD_HHMMSS）
get_timestamp_for_filename() {
    date '+%Y%m%d_%H%M%S'
}
