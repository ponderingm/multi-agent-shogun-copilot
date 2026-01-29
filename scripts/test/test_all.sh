#!/bin/bash
# ============================================================
# test_all.sh - 全テストスクリプトを実行
# ============================================================

set -euo pipefail

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly NC='\033[0m'

echo "============================================================"
echo "🧪 multi-agent-shogun 全テスト実行"
echo "============================================================"
echo ""

TOTAL_PASSED=0
TOTAL_FAILED=0

# テストスクリプト一覧
TEST_SCRIPTS=(
    "test_common_functions.sh"
    "test_notify_scripts.sh"
)

for test_script in "${TEST_SCRIPTS[@]}"; do
    echo "-----------------------------------------------------------"
    echo "📋 実行中: $test_script"
    echo "-----------------------------------------------------------"
    
    if bash "$SCRIPT_DIR/$test_script"; then
        echo -e "${GREEN}✓ $test_script: 成功${NC}"
        TOTAL_PASSED=$((TOTAL_PASSED + 1))
    else
        echo -e "${RED}✗ $test_script: 失敗${NC}"
        TOTAL_FAILED=$((TOTAL_FAILED + 1))
    fi
    echo ""
done

echo "============================================================"
echo "📊 全テスト結果サマリ"
echo "============================================================"
echo "成功したテストスクリプト: $TOTAL_PASSED"
echo "失敗したテストスクリプト: $TOTAL_FAILED"
echo ""

if [ "$TOTAL_FAILED" -eq 0 ]; then
    echo -e "${GREEN}✓ 全てのテストが成功しました！${NC}"
    exit 0
else
    echo -e "${RED}✗ $TOTAL_FAILED 個のテストスクリプトが失敗しました${NC}"
    exit 1
fi
