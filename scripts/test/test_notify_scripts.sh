#!/bin/bash
# ============================================================
# test_notify_scripts.sh - notify_*.sh のテストスクリプト
# ============================================================

set -euo pipefail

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
echo "notify スクリプトテスト開始"
echo "============================================================"
echo ""

# ============================================================
# notify_karo.sh の構文チェック
# ============================================================
echo "【notify_karo.sh 構文チェック】"

if bash -n "$SCRIPT_DIR/../notify_karo.sh" 2>/dev/null; then
    test_passed "notify_karo.sh: 構文OK"
else
    test_failed "notify_karo.sh: 構文エラー"
fi

# source可能かチェック（関数定義のみ、実行しない）
if bash -c "source '$SCRIPT_DIR/../notify_karo.sh' 2>/dev/null && declare -F main >/dev/null"; then
    test_passed "notify_karo.sh: 関数定義OK"
else
    test_failed "notify_karo.sh: 関数定義エラー"
fi

echo ""

# ============================================================
# notify_ashigaru.sh の構文チェック
# ============================================================
echo "【notify_ashigaru.sh 構文チェック】"

if bash -n "$SCRIPT_DIR/../notify_ashigaru.sh" 2>/dev/null; then
    test_passed "notify_ashigaru.sh: 構文OK"
else
    test_failed "notify_ashigaru.sh: 構文エラー"
fi

# source可能かチェック（関数定義のみ、実行しない）
if bash -c "source '$SCRIPT_DIR/../notify_ashigaru.sh' 2>/dev/null && declare -F main >/dev/null"; then
    test_passed "notify_ashigaru.sh: 関数定義OK"
else
    test_failed "notify_ashigaru.sh: 関数定義エラー"
fi

# 引数なしで実行してusageが表示されるか
OUTPUT=$(bash "$SCRIPT_DIR/../notify_ashigaru.sh" 2>&1 || true)
if echo "$OUTPUT" | grep -q "使用法"; then
    test_passed "notify_ashigaru.sh: usage表示"
else
    test_failed "notify_ashigaru.sh: usage表示なし"
fi

# 不正な引数でエラーになるか
if ! bash "$SCRIPT_DIR/../notify_ashigaru.sh" 99 2>/dev/null; then
    test_passed "notify_ashigaru.sh: 不正な引数でエラー（期待通り）"
else
    test_failed "notify_ashigaru.sh: 不正な引数でエラーにならない"
fi

echo ""

# ============================================================
# restart_multiagent_with_mcp.sh の構文チェック
# ============================================================
echo "【restart_multiagent_with_mcp.sh 構文チェック】"

if bash -n "$SCRIPT_DIR/../restart_multiagent_with_mcp.sh" 2>/dev/null; then
    test_passed "restart_multiagent_with_mcp.sh: 構文OK"
else
    test_failed "restart_multiagent_with_mcp.sh: 構文エラー"
fi

if bash -c "source '$SCRIPT_DIR/../restart_multiagent_with_mcp.sh' 2>/dev/null && declare -F main >/dev/null"; then
    test_passed "restart_multiagent_with_mcp.sh: 関数定義OK"
else
    test_failed "restart_multiagent_with_mcp.sh: 関数定義エラー"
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
