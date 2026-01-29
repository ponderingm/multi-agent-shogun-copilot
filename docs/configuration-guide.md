# multi-agent-shogun 設定ガイド

> **Version**: 3.0.0  
> **Last Updated**: 2026-01-28

## 目次

1. [概要](#概要)
2. [設定ファイル一覧](#設定ファイル一覧)
3. [settings.yaml 詳細](#settingsyaml-詳細)
4. [projects.yaml 詳細](#projectsyaml-詳細)
5. [mcp-config.json 詳細](#mcp-configjson-詳細)
6. [設定例](#設定例)
7. [トラブルシューティング](#トラブルシューティング)

---

## 概要

multi-agent-shogunは、設定ファイルによって動作をカスタマイズできる。  
全ての設定ファイルは `config/` ディレクトリに配置される。

### 設定の優先順位

1. 環境変数（最優先）
2. settings.yaml（グローバル設定）
3. プロジェクト固有設定（projects.yaml）
4. デフォルト値（最低優先度）

---

## 設定ファイル一覧

| ファイル名 | 用途 | 形式 | 必須 |
|----------|------|------|------|
| `settings.yaml` | システム全体設定 | YAML | ✅ |
| `projects.yaml` | プロジェクト管理 | YAML | ✅ |
| `mcp-config.json` | MCP統合設定 | JSON | ❌ |

---

## settings.yaml 詳細

### エージェント設定

```yaml
agent:
  tool: "copilot"  # copilot | claude
  hierarchy:
    shogun: "tmux shogun:0"
    karo: "tmux multiagent:0.0"
    ashigaru_count: 8
```

**説明**:
- `tool`: 使用するAIツール（GitHub Copilot CLI推奨）
- `hierarchy`: エージェント階層構成
  - `shogun`: 将軍のtmuxペイン
  - `karo`: 家老のtmuxペイン
  - `ashigaru_count`: 足軽の数（1-8を推奨）

**推奨値**:
- 一般用途: `ashigaru_count: 4`
- 高負荷: `ashigaru_count: 8`
- 軽量: `ashigaru_count: 2`

---

### 言語設定

```yaml
language: ja  # ja | en | es | zh | ko | fr | de
```

**説明**:
- `ja`: 戦国風日本語のみ（併記なし）
- `ja以外`: 戦国風日本語 + 指定言語の翻訳を併記

**例**:
```yaml
language: en  # 「はっ！ (Ha!)」のように併記
language: zh  # 「はっ！ (是！)」のように併記
language: ko  # 「はっ！ (네!)」のように併記
```

---

### スキル設定

```yaml
skill:
  global_path: "~/.copilot/skills/shogun-generated/"
  local_path: "skills/"
  auto_load: true
  suggestion_threshold: 2
```

**説明**:
- `global_path`: 全プロジェクト共有スキル保存先
- `local_path`: プロジェクト専用スキル保存先
- `auto_load`: 起動時に自動読み込み
- `suggestion_threshold`: スキル化提案の閾値（繰り返し回数）

**注意**:
- グローバルスキルは全プロジェクトで使える
- ローカルスキルはそのプロジェクトのみ
- `~` はホームディレクトリを表す

---

### パス設定

```yaml
paths:
  screenshot:
    windows: "C:\\Users\\{{USERNAME}}\\Pictures\\Screenshots"
    wsl: "/mnt/c/Users/{{USERNAME}}/Pictures/Screenshots"
  logs: "logs/"
  queue:
    root: "queue/"
    tasks: "queue/tasks/"
    reports: "queue/reports/"
  status: "status/"
  context: "context/"
  memory: "memory/"
```

**説明**:
- `screenshot`: スクリーンショット保存先
  - `{{USERNAME}}` は実際のユーザー名に置換される
- `logs`: ログファイル保存先
- `queue`: 指示・報告ファイル保存先
- `status`: ステータスファイル保存先
- `context`: 会話履歴保存先
- `memory`: 永続化データ保存先

**カスタマイズ例**:
```yaml
paths:
  logs: "/var/log/shogun/"  # システムログに統合
  screenshot:
    wsl: "/mnt/d/Screenshots"  # Dドライブに変更
```

---

### ログ設定

```yaml
logging:
  level: info  # debug | info | warn | error
  path: "logs/"
  rotation:
    enabled: true
    max_size_mb: 10
    max_files: 30
  per_agent: true
```

**説明**:
- `level`: ログレベル
  - `debug`: デバッグ情報（最も詳細）
  - `info`: 一般情報（推奨）
  - `warn`: 警告のみ
  - `error`: エラーのみ
- `rotation`: ログローテーション
  - `max_size_mb`: ログファイルの最大サイズ
  - `max_files`: 保持する最大ファイル数
- `per_agent`: エージェント別にログを分割

**デバッグ時**:
```yaml
logging:
  level: debug
  per_agent: true  # エージェントごとにログを分ける
```

---

### 通信設定

```yaml
communication:
  polling_enabled: false
  notification:
    method: "tmux_send_keys"
    use_enter: true
  report_update_interval: 5
```

**説明**:
- `polling_enabled`: ポーリング禁止（API代金節約のため）
- `notification.method`: 通知方法（tmux send-keysのみ）
- `notification.use_enter`: Enterキー使用（C-m禁止）
- `report_update_interval`: 報告ファイル更新間隔（秒）

**注意**:
- ポーリングは禁止（API代金がかさむため）
- 通知は必ず `Enter` を使用（`C-m` は不可）

---

### ダッシュボード設定

```yaml
dashboard:
  path: "dashboard.md"
  auto_update: true
  update_interval: 10
```

**説明**:
- `path`: ダッシュボードファイルのパス
- `auto_update`: 自動更新（家老の責任）
- `update_interval`: 更新間隔（秒）

---

### MCP設定

```yaml
mcp:
  config_path: "config/mcp-config.json"
  lazy_load: true
  servers:
    - memory
    - notion
    - playwright
    - sequential-thinking
```

**説明**:
- `config_path`: MCP設定ファイルのパス
- `lazy_load`: 遅延ロード（使用前にToolSearchで検索）
- `servers`: 導入済みMCPサーバー一覧

**使用例**:
```bash
# Notion MCPを使う場合
1. ToolSearch で "notion" を検索
2. mcp__notion__xxx ツールを使用
```

---

### セキュリティ設定

```yaml
security:
  prevent_secret_commit: true
  allowed_patterns:
    - "*.md"
    - "*.yaml"
    - "*.json"
  forbidden_patterns:
    - "*.key"
    - "*.pem"
    - "*secret*"
    - ".env"
```

**説明**:
- `prevent_secret_commit`: 機密情報のコミット禁止
- `allowed_patterns`: 許可されたファイルパターン
- `forbidden_patterns`: 禁止パターン

**カスタマイズ例**:
```yaml
security:
  forbidden_patterns:
    - "*password*"
    - "*token*"
    - "*.private"
```

---

### 実験的機能

```yaml
experimental:
  parallel_tasks: true
  auto_skill_generation: false
  ai_code_review: false
```

**説明**:
- `parallel_tasks`: 並列タスク実行（推奨：有効）
- `auto_skill_generation`: 自動スキル生成（実験的）
- `ai_code_review`: AIコードレビュー（実験的）

**注意**:
- 実験的機能は予告なく変更される可能性がある

---

## projects.yaml 詳細

### プロジェクト構造

```yaml
projects:
  - id: project_id          # 必須：一意の識別子
    name: "Project Name"    # 必須：プロジェクト名
    path: "/path/to/project" # 必須：プロジェクトパス
    priority: high          # 任意：high | medium | low
    status: active          # 任意：active | paused | completed | archived
    notion_url: "https://..." # 任意：Notion連携URL
    tags:                   # 任意：タグ（配列）
      - tag1
      - tag2
    description: |          # 任意：説明（複数行可）
      プロジェクトの詳細説明
    tech_stack:             # 任意：技術スタック
      - TypeScript
      - React
    created_at: "2026-01-28T00:00:00Z"  # 任意：作成日時
    updated_at: "2026-01-28T00:00:00Z"  # 任意：更新日時
```

### 必須フィールド

| フィールド | 説明 | 例 |
|----------|------|-----|
| `id` | 一意の識別子 | `my_project` |
| `name` | プロジェクト名 | `My Project` |
| `path` | プロジェクトパス | `/mnt/c/Projects/MyProject` |

### 任意フィールド

| フィールド | 説明 | デフォルト値 |
|----------|------|------------|
| `priority` | 優先度 | `medium` |
| `status` | ステータス | `active` |
| `notion_url` | Notion URL | なし |
| `tags` | タグ | `[]` |
| `description` | 説明 | なし |
| `tech_stack` | 技術スタック | `[]` |
| `created_at` | 作成日時 | なし |
| `updated_at` | 更新日時 | なし |

### ステータス一覧

| ステータス | 説明 | 用途 |
|----------|------|------|
| `active` | 現在進行中 | 現在作業中のプロジェクト |
| `paused` | 一時停止中 | 一時的に作業を止めているプロジェクト |
| `completed` | 完了 | 作業が完了したプロジェクト |
| `archived` | アーカイブ済み | 参照のみ、変更不可 |

### 優先度一覧

| 優先度 | 説明 | 用途 |
|-------|------|------|
| `high` | 最優先 | 殿の命令、緊急対応 |
| `medium` | 通常 | 通常業務 |
| `low` | 後回し可 | 余裕があれば実施 |

### プロジェクト追加例

```yaml
projects:
  - id: new_project
    name: "新規プロジェクト"
    path: "/mnt/c/Projects/NewProject"
    priority: high
    status: active
    tags:
      - web
      - api
    description: |
      新しいWebアプリケーションの開発プロジェクト。
      REST APIとフロントエンドを同時開発する。
    tech_stack:
      - Python
      - FastAPI
      - React
      - PostgreSQL
    created_at: "2026-01-28T10:00:00Z"
```

---

## mcp-config.json 詳細

### 構造

```json
{
  "mcpServers": {
    "server_name": {
      "command": "コマンド",
      "args": ["引数1", "引数2"],
      "env": {
        "ENV_VAR": "${ENV_VAR}"
      },
      "description": "説明"
    }
  }
}
```

### 導入済みMCPサーバー

#### Memory（永続メモリ）

```json
{
  "memory": {
    "command": "npx",
    "args": ["-y", "@modelcontextprotocol/server-memory"],
    "description": "Knowledge graph-based persistent memory system"
  }
}
```

**用途**: 重要情報の永続化、グラフベースの知識管理

**使用例**:
```bash
# 情報を保存
mcp__memory__create_entities

# 情報を検索
mcp__memory__search_nodes

# グラフを読み込み
mcp__memory__read_graph
```

#### Notion（プロジェクト管理）

```json
{
  "notion": {
    "command": "npx",
    "args": ["-y", "@notionhq/notion-mcp-server"],
    "env": {
      "NOTION_API_KEY": "${NOTION_API_KEY}"
    },
    "description": "Official Notion MCP server"
  }
}
```

**用途**: Notionとの連携、プロジェクト管理

**環境変数**:
```bash
export NOTION_API_KEY="your_api_key"
```

**使用例**:
```bash
# ページを読み込み
mcp__notion__read_page

# データベースを検索
mcp__notion__query_database
```

#### Playwright（ブラウザ自動化）

```json
{
  "playwright": {
    "command": "npx",
    "args": ["-y", "@playwright/mcp"],
    "description": "Browser automation and E2E testing"
  }
}
```

**用途**: ブラウザ自動化、E2Eテスト

**使用例**:
```bash
# ページを開く
mcp__playwright__navigate

# スクリーンショット
mcp__playwright__screenshot
```

#### Sequential Thinking（段階的思考）

```json
{
  "sequential-thinking": {
    "command": "npx",
    "args": ["-y", "@modelcontextprotocol/server-sequential-thinking"],
    "description": "Sequential thinking framework"
  }
}
```

**用途**: 複雑な問題の段階的解決

---

## 設定例

### 小規模プロジェクト

```yaml
# settings.yaml
agent:
  hierarchy:
    ashigaru_count: 2  # 足軽2名

logging:
  level: info
  rotation:
    max_size_mb: 5
    max_files: 10

experimental:
  parallel_tasks: false  # 並列無効
```

### 大規模プロジェクト

```yaml
# settings.yaml
agent:
  hierarchy:
    ashigaru_count: 8  # 足軽8名

logging:
  level: debug
  rotation:
    max_size_mb: 50
    max_files: 100

experimental:
  parallel_tasks: true  # 並列有効
```

### 開発環境

```yaml
# settings.yaml
logging:
  level: debug  # デバッグログ
  per_agent: true  # エージェント別ログ

experimental:
  auto_skill_generation: true  # 自動スキル生成有効
  ai_code_review: true  # AIレビュー有効
```

### 本番環境

```yaml
# settings.yaml
logging:
  level: warn  # 警告以上のみ
  rotation:
    max_size_mb: 100
    max_files: 365  # 1年分保持

security:
  prevent_secret_commit: true  # 機密情報コミット禁止

experimental:
  parallel_tasks: true
  auto_skill_generation: false
  ai_code_review: false
```

---

## トラブルシューティング

### 設定が反映されない

**原因**: 設定ファイルのフォーマットエラー

**解決策**:
```bash
# YAMLの検証
yamllint config/settings.yaml
yamllint config/projects.yaml

# JSONの検証
jq . config/mcp-config.json
```

### 足軽が起動しない

**原因**: `ashigaru_count` が不正

**解決策**:
```yaml
agent:
  hierarchy:
    ashigaru_count: 4  # 1-8の範囲で設定
```

### MCPツールが見つからない

**原因**: 遅延ロードが有効

**解決策**:
```bash
# まずToolSearchで検索
ToolSearch で "notion" を検索

# 返ってきたツール名を使用
mcp__notion__read_page
```

### パスが解決されない

**原因**: `{{USERNAME}}` が置換されていない

**解決策**:
```yaml
paths:
  screenshot:
    wsl: "/mnt/c/Users/YourUsername/Pictures/Screenshots"  # 実際のユーザー名に置換
```

### ログが記録されない

**原因**: ログレベルが高すぎる

**解決策**:
```yaml
logging:
  level: info  # warn や error ではなく info に設定
```

---

## 変更履歴

| バージョン | 日付 | 変更内容 |
|----------|------|---------|
| 3.0.0 | 2026-01-28 | サブエージェント方式に移行 |
| 2.0.0 | 2026-01-20 | Copilot CLI対応 |
| 1.0.0 | 2026-01-15 | 初版リリース |

---

## 関連ドキュメント

- [COPILOT.md](../COPILOT.md) - システム全体の説明
- [README.md](../README.md) - セットアップガイド
- [instructions/shogun.md](../instructions/shogun.md) - 将軍の指示書
- [instructions/karo.md](../instructions/karo.md) - 家老の指示書
- [instructions/ashigaru.md](../instructions/ashigaru.md) - 足軽の指示書

---

## 問い合わせ

設定に関する質問は、将軍（shogun）に報告せよ。
