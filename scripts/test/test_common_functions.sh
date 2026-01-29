#!/bin/bash
# ============================================================
# test_common_functions.sh - 共通関数のテストスクリプト
# ============================================================

# テスト用カウンター
TESTS_PASSED=0
TESTS_FAILED=0

# 共通関数を読み込み
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../common_functions.sh" || exit 1

# テスト結果表示関数
test_passed() {
    echo -e "\033[1;32m✓\033[0m $1"
    TESTS_PASSED=$((TESTS_PASSED + 1))
}

test_failed() {
    echo -e "\033[1;31m✗\033[0m $1"
    TESTS_FAILED=$((TESTS_FAILED + 1))
}

echo "============================================================"
echo "共通関数テスト開始"
echo "============================================================"
echo ""

# ============================================================
# ログ関数のテスト
# ============================================================
echo "【ログ関数テスト】"

# log_info テスト
OUTPUT=$(log_info "テスト" 2>&1)
if echo "$OUTPUT" | grep -q "【報】"; then
    test_passed "log_info"
else
    test_failed "log_info"
fi

# log_success テスト
OUTPUT=$(log_success "テスト" 2>&1)
if echo "$OUTPUT" | grep -q "【成】"; then
    test_passed "log_success"
else
    test_failed "log_success"
fi

# log_error テスト
OUTPUT=$(log_error "テスト" 2>&1)
if echo "$OUTPUT" | grep -q "【誤】"; then
    test_passed "log_error"
else
    test_failed "log_error"
fi

# log_warning テスト
OUTPUT=$(log_warning "テスト" 2>&1)
if echo "$OUTPUT" | grep -q "【警】"; then
    test_passed "log_warning"
else
    test_failed "log_warning"
fi

echo ""

# ============================================================
# バリデーション関数のテスト
# ============================================================
echo "【バリデーション関数テスト】"

# 足軽番号バリデーション - 正常系
for i in 1 2 3 4 5 6 7 8; do
    if validate_ashigaru_number "$i" 2>/dev/null; then
        test_passed "validate_ashigaru_number: $i (正常)"
    else
        test_failed "validate_ashigaru_number: $i (正常系で失敗)"
    fi
done

# 足軽番号バリデーション - 異常系
if validate_ashigaru_number "0" 2>/dev/null; then
    test_failed "validate_ashigaru_number: 0 (範囲外で成功してしまった)"
else
    test_passed "validate_ashigaru_number: 0 (範囲外)"
fi

if validate_ashigaru_number "9" 2>/dev/null; then
    test_failed "validate_ashigaru_number: 9 (範囲外で成功してしまった)"
else
    test_passed "validate_ashigaru_number: 9 (範囲外)"
fi

if validate_ashigaru_number "abc" 2>/dev/null; then
    test_failed "validate_ashigaru_number: abc (文字列で成功してしまった)"
else
    test_passed "validate_ashigaru_number: abc (文字列)"
fi

echo ""

# ============================================================
# タイムスタンプ関数のテスト
# ============================================================
echo "【タイムスタンプ関数テスト】"

TIMESTAMP=$(get_timestamp)
if echo "$TIMESTAMP" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$'; then
    test_passed "get_timestamp: $TIMESTAMP"
else
    test_failed "get_timestamp: 形式不正 ($TIMESTAMP)"
fi

TIMESTAMP_FILE=$(get_timestamp_for_filename)
if echo "$TIMESTAMP_FILE" | grep -qE '^[0-9]{8}_[0-9]{6}$'; then
    test_passed "get_timestamp_for_filename: $TIMESTAMP_FILE"
else
    test_failed "get_timestamp_for_filename: 形式不正 ($TIMESTAMP_FILE)"
fi

echo ""

# ============================================================
# tmux 関数のテスト（tmux セッションがない場合）
# ============================================================
echo "【tmux 関数テスト】"

# 存在しないセッション
if check_tmux_session_exists "nonexistent_session_12345" 2>/dev/null; then
    test_failed "check_tmux_session_exists: 存在しないセッションで成功してしまった"
else
    test_passed "check_tmux_session_exists: 存在しないセッション"
fi

# 存在しないペイン
if check_tmux_pane_exists "nonexistent:0.0" 2>/dev/null; then
    test_failed "check_tmux_pane_exists: 存在しないペインで成功してしまった"
else
    test_passed "check_tmux_pane_exists: 存在しないペイン"
fi

echo ""

# ============================================================
# テスト結果サマリ
# ============================================================
echo "============================================================"
echo "テスト結果サマリ"
echo "============================================================"
echo "成功: $TESTS_PASSED"
echo "失敗: $TESTS_FAILED"
echo ""

if [ "$TESTS_FAILED" -eq 0 ]; then
    echo -e "\033[1;32m✓ 全てのテストが成功しました！\033[0m"
    exit 0
else
    echo -e "\033[1;31m✗ $TESTS_FAILED 個のテストが失敗しました\033[0m"
    exit 1
fi
