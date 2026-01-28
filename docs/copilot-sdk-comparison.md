# GitHub Copilot SDK と multi-agent-shogun の比較

> **作成日**: 2026-01-28
> **調査者**: 家老（Karo）
> **調査対象**: https://github.com/github/copilot-sdk.git

---

## 概要

GitHub Copilot SDK は、Copilot CLI のエージェントランタイムをプログラマティックに操作するSDK。
対応言語は Python、TypeScript/Node.js、Go、.NET。

我々 multi-agent-shogun との比較を行い、改善点を抽出した。

---

## アーキテクチャ比較

| 項目 | Copilot SDK | multi-agent-shogun (v3.0) |
|------|-------------|---------------------------|
| **エージェント起動** | `CopilotClient` → `createSession()` → `CustomAgent` | Copilot CLI → task ツール → サブエージェント |
| **通信方式** | JSON-RPC (type-safe) | YAML + task ツール |
| **マルチエージェント** | 単一セッション内に複数 CustomAgent | 動的召喚（1タスク1エージェント） |
| **ツール定義** | `defineTool()` with Zod validation | タスクプロンプト（型検証なし） |
| **セッション管理** | resumeSession() で永続化 | なし（毎回新規） |
| **エラーハンドリング** | try-catch-finally + timeout | 最小限（ログ記録のみ） |
| **結果構造** | `ToolResultObject` (typed) | YAML フリーフォーマット |
| **MCP統合** | 各エージェントに個別MCP指定可 | グローバル設定のみ |

---

## 類似点

### ✅ 我々も採用済み

1. **動的エージェント召喚**: task ツールで必要に応じて起動 ≒ `createSession()`
2. **専門化エージェント**: explore / task / general-purpose ≒ CustomAgent
3. **ツールシステム**: タスクプロンプト ≒ `tools` プロパティ
4. **ログ記録**: logs/karo_activity.log ≒ sessionLog
5. **進捗可視化**: dashboard.md ≒ event streaming

---

## 相違点

### 🔴 我々に不足している点

| 項目 | Copilot SDK | 我々の現状 | 改善必要性 |
|------|-------------|-----------|----------|
| **型安全性** | Zod + TypeScript 型推論 | YAML（検証なし） | 🔴 HIGH |
| **エラー処理** | 構造化 + timeout | 最小限 | 🔴 HIGH |
| **セッション永続化** | resumeSession() | なし | 🟡 MEDIUM |
| **結果型定義** | ToolResultObject | 自由形式 | 🔴 HIGH |
| **通信方式** | JSON-RPC (同期) | YAML + polling | 🟡 MEDIUM |

### 🟢 我々の独自性

| 項目 | 説明 | 価値 |
|------|------|------|
| **戦国風UI** | dashboard.md + 戦国用語 | 高いUX、視覚化 |
| **動的召喚判断** | タスク複雑度による人数決定 | 柔軟性、API効率 |
| **リアルタイム進捗** | 📡 セクションで監視可能 | 透明性 |
| **人間が理解しやすい** | YAML + Markdown | SDK不要で運用可 |

---

## 改善提案（優先度順）

### 🔴 Phase 1: エラーハンドリング強化（即座実施可能）

#### 実装内容

**instructions/karo.md に追加**:
```yaml
error_handling:
  pattern: try-catch-finally
  timeout: 300  # 5分でタイムアウト
  on_error:
    - log_to: dashboard.md (🚨要対応)
    - save_to: logs/karo_error.log
    - notify: shogun (YAML 更新)
```

**実装例**:
```bash
# 足軽召喚時
timeout 300 task(...) || {
  echo "[ERROR] Ashigaru timeout" >> logs/karo_error.log
  dashboard.md に 🚨 追加
}
```

---

### 🔴 Phase 2: 結果構造化（1-2日）

#### 実装内容

**queue/reports/*.yaml を ToolResultObject 形式に統一**:

```yaml
# 従来
result:
  summary: "完了"
  notes: "詳細"

# 新形式（Copilot SDK 準拠）
result:
  textResultForLlm: "完了。3件の問題を発見。"
  binaryResults:
    - type: image
      path: /path/to/screenshot.png
      description: "エラー画面"
  resultType: success  # success | failure | rejected
  error: null
  sessionLog: "詳細ログ..."
```

**メリット**:
- LLM が読む結果と人間が見る結果を分離
- バイナリ結果（画像・ファイル）の扱いが明確化
- エラー状態の判別が容易

---

### 🟡 Phase 3: 型検証導入（2-3日）

#### 実装内容

**queue/shogun_to_karo.yaml に JSON Schema 追加**:

```yaml
- id: cmd_006
  command: "設定ファイル更新"
  parameters:
    schema:  # ← 新規追加
      type: object
      required: [target_file, new_value]
      properties:
        target_file:
          type: string
          pattern: "^config/.*\\.yaml$"
        new_value:
          type: string
  description: |
    指定された設定ファイルを更新せよ。
```

**検証コード**（家老が実行）:
```bash
# Python jsonschema パッケージで検証
python3 -c "
import yaml, jsonschema
task = yaml.safe_load(open('queue/shogun_to_karo.yaml'))
schema = task['parameters']['schema']
jsonschema.validate(task['parameters'], schema)
"
```

---

### 🟡 Phase 4: セッション永続化（3-5日）

#### 実装内容

**status/master_status.yaml に session_id 追加**:

```yaml
sessions:
  - session_id: "karo_session_20260128"
    created_at: "2026-01-28T17:00:00"
    last_active: "2026-01-28T17:14:30"
    context:
      project: multi-agent-shogun
      current_task: cmd_005
      ashigaru_history:
        - id: demo_ashigaru1
          task: demo_001
          result: success
```

**再起動時の復元**:
```bash
# Karo 起動時
if [ -f status/master_status.yaml ]; then
  SESSION_ID=$(yq '.sessions[0].session_id' status/master_status.yaml)
  LAST_TASK=$(yq '.sessions[0].context.current_task' status/master_status.yaml)
  echo "セッション復元: $SESSION_ID, 最終タスク: $LAST_TASK"
fi
```

---

### 📈 Phase 5: JSON-RPC 通信（長期投資、1週間）

#### 実装内容

**tmux send-keys の代替として JSON-RPC 導入**:

**利点**:
- Type-safe な request/response
- Timeout 制御が容易
- API 呼び出し削減（polling 不要）

**課題**:
- Copilot CLI が JSON-RPC サーバーモードに対応しているか要確認
- 実装コスト高

**判断**: Phase 1-4 完了後に再評価

---

## 実装ロードマップ

| Phase | 内容 | 期間 | 優先度 |
|-------|------|------|--------|
| Phase 1 | エラーハンドリング強化 | 即座 | 🔴 HIGH |
| Phase 2 | 結果構造化（ToolResultObject） | 1-2日 | 🔴 HIGH |
| Phase 3 | 型検証導入（JSON Schema） | 2-3日 | 🟡 MEDIUM |
| Phase 4 | セッション永続化 | 3-5日 | 🟡 MEDIUM |
| Phase 5 | JSON-RPC 通信（検討） | 1週間 | 📈 LOW |

---

## Quick Wins（今すぐ実施可能）

### ✅ 1. Try-Catch パターンの明示化

**instructions/karo.md に追加済み** → さらに強化：

```yaml
# ワークフロー step 5 に追加
- step: 5
  action: launch_subagents_with_error_handling
  pattern: |
    for task in tasks:
      try:
        result = launch_task(task)
      except TimeoutError:
        log_error("Timeout", task)
        continue  # 次のタスクへ
      except Exception as e:
        log_error(str(e), task)
        dashboard.md に 🚨 追加
      finally:
        cleanup()
```

### ✅ 2. ToolResultObject 形式への移行開始

**次回タスクから適用**:
- subtask_004 以降の報告フォーマットを変更
- 既存報告の互換性維持（読み取り時に旧形式も対応）

### ✅ 3. dashboard.md に新セクション追加

```markdown
## ⚠️ エラー・警告 (Errors & Warnings)
なし（正常稼働中）
```

→ エラー発生時に即座反映

---

## 結論

**Copilot SDK から学ぶべき点**:
1. **型安全性**: Zod + JSON Schema による検証
2. **エラー処理**: 構造化された error handling
3. **結果型**: ToolResultObject による standardization

**我々の強み**:
1. **戦国風UI**: 視覚的で親しみやすい
2. **動的召喚**: タスク複雑度判断
3. **人間中心設計**: SDK不要で運用可能

**推奨アクション**:
- Phase 1 (エラーハンドリング) を即座実施
- Phase 2 (結果構造化) を1-2日で完了
- Phase 3-4 は余裕を見て段階的に導入
- Phase 5 は長期投資として検討

---

## 参考リソース

- **Copilot SDK GitHub**: https://github.com/github/copilot-sdk
- **ローカルクローン**: /mnt/c/Users/PC-311/Documents/GitHub/copilot-sdk
- **重要ファイル**:
  - `/docs/getting-started.md`
  - `/docs/mcp.md`
  - `/cookbook/nodejs/` - Node.js 実装例
  - `/nodejs/test/e2e/mcp-and-agents.test.ts` - マルチエージェントテスト
