# GitHub Copilot CLI - 完全リファレンス経典

> **Version**: 1.0.0  
> **Last Updated**: 2026-01-29  
> **警告**: この経典を読まずにCopilot CLIに関する報告をするべからず！

---

## 📋 目次

1. [基本情報](#基本情報)
2. [MCP対応【最重要】](#mcp対応最重要)
3. [利用可能なツール](#利用可能なツール)
4. [tmux統合](#tmux統合)
5. [設定ファイル](#設定ファイル)
6. [よくある問題と解決策](#よくある問題と解決策)
7. [ベストプラクティス](#ベストプラクティス)
8. [よくある誤解と真実](#よくある誤解と真実)

---

## 基本情報

### GitHub Copilot CLI とは

GitHub Copilot CLI は、GitHub公式のターミナル向けAIコーディングアシスタントである。

**主要機能**:
- ターミナル内で自然言語による対話型コーディング
- ファイルの読み取り、編集、実行
- GitHub統合（Issues、Pull Requests等）
- MCP（Model Context Protocol）による拡張性
- カスタムエージェント・スキル機能

**バージョン情報**:
- Current: v0.0.396+
- Status: Public Preview with Data Protection
- Update Frequency: 頻繁（週次〜隔週）

### Claude Code との違い

| 項目 | GitHub Copilot CLI | Claude Code |
|------|-------------------|-------------|
| **提供元** | GitHub（Microsoft） | Anthropic |
| **主要モデル** | Claude Sonnet 4.5, GPT-5 | Claude |
| **GitHub統合** | ✅ ビルトイン | ❌ 手動設定必要 |
| **MCP対応** | ✅ 完全対応 | ✅ 完全対応 |
| **インストール** | npm, brew, winget | VS Code拡張 |
| **利用形態** | スタンドアロンCLI | エディタ統合 |
| **価格** | Copilot サブスク必須 | Anthropic API課金 |

### 公式ドキュメント

- **メイン**: https://docs.github.com/en/copilot/concepts/agents/about-copilot-cli
- **使い方**: https://docs.github.com/en/copilot/how-tos/use-copilot-agents/use-copilot-cli
- **インストール**: https://docs.github.com/en/copilot/how-tos/set-up/install-copilot-cli
- **リポジトリ**: https://github.com/github/copilot-cli（非公開）
- **サポート**: https://support.github.com/

---

## MCP対応【最重要】

### ✅ 対応状況（これを強調！）

```
██████████████████████████████████████████████████
█  GitHub Copilot CLI は MCP に完全対応！      █
██████████████████████████████████████████████████
```

**公式ドキュメントからの引用**:
> "MCP-powered extensibility: Take advantage of the fact that the coding agent ships with GitHub's MCP server by default and supports custom MCP servers to extend capabilities."

**重要な事実**:
- ✅ Copilot CLI v0.0.300+ は完全にMCPに対応
- ✅ GitHub MCP サーバーが標準搭載
- ✅ カスタム MCP サーバーを追加可能
- ✅ 設定ファイル: `~/.copilot/mcp-config.json`
- ✅ `/mcp` コマンドで管理

### MCP の正しい理解

**MCPとは**:
- Model Context Protocol = サーバーベースの拡張プロトコル
- 個別のツール関数ではなく、**サーバー単位**で機能を提供
- 各MCPサーバーが複数のツールを提供
- 遅延ロード方式（必要なときだけ起動）

**MCPサーバーの例**:
```
MCPサーバー: memory
  ├── mcp__memory__create_entities
  ├── mcp__memory__read_graph
  ├── mcp__memory__search_nodes
  └── mcp__memory__delete_entities

MCPサーバー: notion
  ├── mcp__notion__create_page
  ├── mcp__notion__search
  ├── mcp__notion__update_page
  └── mcp__notion__delete_page
```

### 設定ファイル: ~/.copilot/mcp-config.json

**基本構造**:
```json
{
  "mcpServers": {
    "memory": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-memory"]
    },
    "notion": {
      "command": "npx",
      "args": ["-y", "@notionhq/notion-mcp-server"],
      "env": {
        "NOTION_API_KEY": "secret_xxxxxxxxxxxxx"
      }
    },
    "playwright": {
      "command": "npx",
      "args": ["-y", "@playwright/mcp"]
    },
    "sequential-thinking": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-sequential-thinking"]
    }
  }
}
```

**設定ファイルの場所**:
- デフォルト: `~/.copilot/mcp-config.json`
- 環境変数 `XDG_CONFIG_HOME` でカスタマイズ可能

### /mcp コマンドの使い方

Copilot CLI 内で使用可能なスラッシュコマンド:

```bash
/mcp show              # 設定されているMCPサーバー一覧を表示
/mcp add               # 新しいMCPサーバーを追加（対話式）
/mcp edit [server]     # MCPサーバーの設定を編集
/mcp delete [server]   # MCPサーバーを削除
/mcp disable [server]  # MCPサーバーを一時的に無効化
/mcp enable [server]   # MCPサーバーを有効化
```

**追加方法の例**:
```bash
# 1. Copilot CLI 内で /mcp add を実行
/mcp add

# 2. 対話式フォームに入力
Server name: my-custom-mcp
Command: npx
Args: -y @my-org/my-mcp-server
Env (optional): MY_API_KEY=xxx

# 3. Ctrl+S で保存
```

### 利用可能なMCPサーバー

**ビルトイン**:
- `github` - GitHub操作（Issues, PRs, Repos等）
  - 追加設定不要
  - `--disable-builtin-mcps` で無効化可能

**推奨カスタムMCP**:
- `memory` - 知識グラフベースの記憶システム
- `notion` - Notion API統合
- `playwright` - ブラウザ自動化
- `sequential-thinking` - 段階的思考フレームワーク

**MCPレジストリ**:
- https://registry.modelcontextprotocol.io/
- 200+ のMCPサーバーが登録済み
- Slack, Trello, Linear, Figma等

### MCP ツールの起動フロー

```
1. Copilot CLI 起動
   ↓
2. mcp-config.json を読み込み
   ↓
3. ユーザーがMCP機能を使うプロンプトを送信
   ↓
4. 必要なMCPサーバーを遅延起動（初回のみ）
   ↓
5. MCPサーバーがツール一覧を返す
   ↓
6. Copilot がツールを使用
   ↓
7. ユーザーに承認を求める（必要に応じて）
```

**重要**: MCPツールは事前に読み込まれず、使用時に動的にロードされる。

### よくある誤解と真実

#### ❌ 誤解 1: "ToolSearch ツールでMCPを検索する"
**✅ 真実**: `ToolSearch` という名前のツールは存在しない。
- MCPサーバーは `/mcp` コマンドで管理する
- 個別ツール検索の必要なし（自動で利用可能になる）

#### ❌ 誤解 2: "mcp__xxx__xxx という関数を直接呼ぶ"
**✅ 真実**: エージェントはMCPツールを直接呼ぶが、人間は `/mcp` コマンドで管理するのみ。
- MCP ツールはプログラマティックに使用される
- 設定・管理は `/mcp` コマンド

#### ❌ 誤解 3: "Copilot CLI はMCPに対応していない"
**✅ 真実**: 完全に対応している（公式ドキュメント確認済み）。
- GitHub MCP サーバーは標準搭載
- カスタム MCP サーバーも追加可能
- 設定ファイルも存在

#### ❌ 誤解 4: "MCPサーバーを追加したら即座に使える"
**✅ 真実**: セッションの再起動が必要な場合がある。
- mcp-config.json 編集後は `/exit` → 再起動推奨
- 遅延ロードなので初回呼び出し時に起動

---

## 利用可能なツール

### ビルトインツール

Copilot CLI に標準装備されているツール:

| ツール名 | 用途 | パラメータ |
|---------|------|-----------|
| `bash` | シェルコマンド実行 | command, mode, initial_wait |
| `edit` | ファイル編集 | path, old_str, new_str |
| `create` | ファイル作成 | path, file_text |
| `view` | ファイル/ディレクトリ閲覧 | path, view_range |
| `grep` | コンテンツ検索（ripgrep） | pattern, path, glob, output_mode |
| `glob` | ファイル名パターン検索 | pattern, path |
| `task` | サブエージェント起動 | agent_type, prompt, description |
| `web_fetch` | Web ページ取得 | url, raw, max_length |
| `report_intent` | 意図の報告 | intent |
| `ask_user` | ユーザーへ質問 | question, choices |
| `update_todo` | TODO管理 | todos |
| `list_bash` | Bashセッション一覧 | - |
| `read_bash` | Bash出力読取 | sessionId, delay |
| `write_bash` | Bash入力送信 | sessionId, input, delay |
| `stop_bash` | Bashセッション停止 | sessionId |

**注意**: この一覧は固定ではなく、Copilot CLI のバージョンによって変動する。

### MCPツール（動的ロード）

MCPサーバーによって提供されるツール:

**memory MCP**:
- `mcp__memory__create_entities` - エンティティ作成
- `mcp__memory__read_graph` - グラフ読取
- `mcp__memory__search_nodes` - ノード検索
- `mcp__memory__delete_entities` - エンティティ削除

**notion MCP**:
- `mcp__notion__create_page` - ページ作成
- `mcp__notion__search` - 検索
- `mcp__notion__update_page` - ページ更新
- `mcp__notion__delete_page` - ページ削除

**playwright MCP**:
- `mcp__playwright__navigate` - ページ遷移
- `mcp__playwright__screenshot` - スクリーンショット
- `mcp__playwright__click` - クリック
- `mcp__playwright__type` - テキスト入力

**github MCP（ビルトイン）**:
- `mcp__github__create_issue` - Issue作成
- `mcp__github__list_prs` - PR一覧
- `mcp__github__merge_pr` - PR マージ
- `mcp__github__comment` - コメント投稿

**ツール一覧の確認方法**:
```bash
# Copilot CLI 内で実行
/tools
```

### カスタムツール

Copilot CLI では直接カスタムツールを追加できないが、以下の方法で拡張可能:
1. **カスタムスキル** - スクリプト + Markdown指示書
2. **カスタムエージェント** - 専用の振る舞い定義
3. **カスタムMCPサーバー** - 独自のツールセット

---

## tmux統合

### send-keys の正しい使い方

**重要**: tmux send-keys は**2回に分ける**こと！

```bash
# ❌ 間違い: C-m（改行）を直接埋め込む
tmux send-keys -t multiagent:1.1 "copilot -p 'タスク実行'" C-m

# ✅ 正しい: 2回に分ける
tmux send-keys -t multiagent:1.1 "copilot -p 'タスク実行'"
tmux send-keys -t multiagent:1.1 Enter
```

**理由**:
- 1回で送ると、改行が正しく処理されない場合がある
- 2回に分けることで、確実にコマンドが実行される
- `Enter` キーワードを使うこと（`C-m` は非推奨）

### tmux capture-pane の使い方

**家老が足軽の状態を確認する**:
```bash
# 足軽1の画面を確認
tmux capture-pane -t multiagent:1.2 -p | tail -20

# 足軽1が処理中か確認
tmux capture-pane -t multiagent:1.2 -p | grep -E "thinking|Effecting"
```

**将軍が家老の状態を確認する**:
```bash
# 家老の画面を確認
tmux capture-pane -t multiagent:1.1 -p | tail -20

# 家老が処理中か確認
tmux capture-pane -t multiagent:1.1 -p | grep -E "thinking|Effecting"
```

### セッション管理

**multi-agent-shogun の構成**:
```
shogunセッション:
  - Pane 0: SHOGUN（将軍）

multiagentセッション:
  - Pane 0: (未使用 - ウィンドウ内の最初のペイン)
  - Pane 1: karo（家老）
  - Pane 2: ashigaru1（足軽1）
  - Pane 3: ashigaru2（足軽2）
  - Pane 4: ashigaru3（足軽3）
  - Pane 5: ashigaru4（足軽4）
  - Pane 6: ashigaru5（足軽5）
  - Pane 7: ashigaru6（足軽6）
  - Pane 8: ashigaru7（足軽7）
  - Pane 9: ashigaru8（足軽8）
```

**Pane ID の形式**:
- `multiagent:1.1` - 家老
- `multiagent:1.2` - 足軽1
- `multiagent:1.3` - 足軽2
- ...
- `multiagent:1.9` - 足軽8

---

## 設定ファイル

### ~/.copilot/config.json

**メイン設定ファイル**:
```json
{
  "model": "claude-sonnet-4.5",
  "experimental": true,
  "theme": "auto"
}
```

**設定可能な項目**:
- `model` - 使用するAIモデル
- `experimental` - 実験的機能の有効化
- `theme` - テーマ設定（auto/dark/light）

### ~/.copilot/mcp-config.json

前述の「MCP対応」セクションを参照。

### ~/.copilot/skills/

スキル定義を保存するディレクトリ。

**スキル構造**:
```
~/.copilot/skills/
  ├── my-skill/
  │   ├── skill.md          # スキル指示書
  │   ├── script.sh         # 実行スクリプト
  │   └── resources/        # リソースファイル
  └── another-skill/
      └── skill.md
```

**スキル管理コマンド**:
```bash
/skills list              # スキル一覧
/skills info [name]       # スキル詳細
/skills add [name]        # スキル追加
/skills remove [name]     # スキル削除
/skills reload            # スキル再読込
```

### .github/copilot-instructions.md

リポジトリ固有のカスタム指示書。

**例**:
```markdown
# このプロジェクトについて

このリポジトリは multi-agent-shogun という、
tmuxベースのマルチエージェント開発基盤です。

## コーディング規約
- シェルスクリプトは bash を使用
- YAMLファイルはインデント2スペース
- 戦国風の命名規則（shogun, karo, ashigaru等）
```

**読み込まれるファイル**（優先度順）:
1. `COPILOT.md`（リポジトリルート）
2. `GEMINI.md`（リポジトリルート）
3. `AGENTS.md`（リポジトリルート & cwd）
4. `.github/instructions/**/*.instructions.md`
5. `.github/copilot-instructions.md`
6. `~/.copilot/copilot-instructions.md`
7. `$COPILOT_CUSTOM_INSTRUCTIONS_DIRS`

---

## よくある問題と解決策

### 問題 1: MCPツールが認識されない

**症状**:
- `/mcp show` で設定は見えるが、ツールが使えない
- "Tool not found" エラーが出る

**原因**:
- MCPサーバーが起動していない
- 遅延ロード未完了

**解決策**:
```bash
# 1. セッションを再起動
/exit
copilot

# 2. MCPサーバーを明示的に有効化
/mcp enable memory
/mcp enable notion

# 3. ログを確認
tail -f ~/.copilot/logs/copilot-*.log

# 4. MCPサーバーを手動起動してテスト
npx -y @modelcontextprotocol/server-memory
```

### 問題 2: send-keys が動かない

**症状**:
- tmux send-keys でコマンドを送っても反応しない
- コマンドが途中で切れる

**原因**:
- 1回でメッセージと改行を送っている
- ペインIDが間違っている

**解決策**:
```bash
# ✅ 正しい書き方（2回に分ける）
tmux send-keys -t multiagent:1.1 "copilot -p 'タスク実行'"
tmux send-keys -t multiagent:1.1 Enter

# ペインIDの確認
tmux list-panes -t multiagent -F "#{pane_index} #{pane_current_command}"
```

### 問題 3: 「ToolSearch」が使えない

**症状**:
- "ToolSearch ツールが見つかりません" というエラー

**原因**:
- `ToolSearch` という名前のツールは存在しない
- 古いドキュメントや別の環境の情報を参照している

**解決策**:
```bash
# ❌ ToolSearch は存在しない

# ✅ MCPサーバーの管理は /mcp コマンド
/mcp show

# ✅ ツール一覧の確認は /tools
/tools

# ✅ ドキュメント確認は fetch_copilot_cli_documentation ツール
（エージェント内で使用）
```

### 問題 4: GitHub MCP が動作しない

**症状**:
- GitHub Issue作成などのツールが使えない

**原因**:
- GitHub CLI の認証が切れている
- ビルトインMCPが無効化されている

**解決策**:
```bash
# GitHub CLI の認証状態確認
gh auth status

# 再認証
gh auth login

# ビルトインMCPを明示的に有効化
gh copilot --enable-all-github-mcp-tools
```

### 問題 5: Notion APIが動作しない

**症状**:
- Notion MCP ツールがエラーを返す

**原因**:
- API キーが設定されていない
- API キーの形式が間違っている
- インテグレーションに権限がない

**解決策**:
```bash
# 環境変数の確認
echo $NOTION_API_KEY

# API キーの形式確認
# 正: secret_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
# 誤: ntn_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx

# インテグレーションの確認
# 1. https://www.notion.so/my-integrations
# 2. 適切な権限を付与
# 3. 対象ページを共有設定でインテグレーションに追加
```

### 問題 6: コンテキストウィンドウがいっぱいになる

**症状**:
- "Context window is full" エラー

**原因**:
- 長い会話履歴
- 大量のファイル読み込み

**解決策**:
```bash
# 会話履歴を圧縮
/compact

# コンテキスト使用状況を確認
/context

# 新しいセッションを開始
/clear
# または
/new

# セッションを保存して再開
/share file /tmp/session-backup.md
/clear
# 必要に応じて /resume
```

---

## ベストプラクティス

### 1. エージェント設計のコツ

**役割を明確にする**:
```yaml
role: ashigaru
purpose: コード実装とテスト実行
constraints:
  - dashboard.md は更新しない
  - 他の足軽のタスクを実行しない
```

**禁止事項を明示する**:
```markdown
## 禁止事項

以下は絶対に実行してはならない：
1. dashboard.md の編集
2. queue/tasks/ashigaru{他の番号}.yaml の読み取り
3. send-keys で上位エージェントを起こす
```

**検証ステップを組み込む**:
```bash
# 作業前
1. 自分のペイン名を確認: tmux display-message -p '#W'
2. 対応するタスクファイルを確認
3. 禁止事項を再確認

# 作業後
4. 成果物を検証
5. 報告YAMLを作成
6. dashboard.md を確認（読み取りのみ）
```

### 2. エラーハンドリング

**bash コマンドの実行**:
```bash
# ❌ 悪い例
bash -c "npm install"

# ✅ 良い例
bash -c "npm install || echo 'ERROR: npm install failed'"
```

**ファイル操作**:
```bash
# ❌ 悪い例
view /path/to/file.txt

# ✅ 良い例
if [ -f /path/to/file.txt ]; then
  view /path/to/file.txt
else
  echo "File not found"
fi
```

**YAML編集**:
```yaml
# ✅ 良い例: 必ずバックアップを取る
cp queue/tasks/ashigaru1.yaml queue/tasks/ashigaru1.yaml.bak
# 編集作業
# 検証
diff queue/tasks/ashigaru1.yaml.bak queue/tasks/ashigaru1.yaml
```

### 3. ログ記録

**重要な作業は必ずログに残す**:
```yaml
# 報告YAMLの例
worker_id: ashigaru1
task_id: cmd_001
timestamp: "2026-01-29T10:00:00Z"
status: completed
actions_taken:
  - "queue/tasks/ashigaru1.yaml を確認"
  - "npm test を実行"
  - "テスト結果を確認"
files_modified:
  - src/app.js
verification:
  test_result: "All tests passed"
  file_changes: "3 files changed, 25 insertions(+), 10 deletions(-)"
```

**ログの場所**:
- Copilot CLI: `~/.copilot/logs/copilot-*.log`
- multi-agent-shogun: `logs/`
- 報告YAML: `queue/reports/`

### 4. 検証の重要性

**情報の出典を確認**:
1. 公式ドキュメント（最優先）
2. 実際の動作確認（検証）
3. コードリーディング
4. コミュニティ情報（最後の手段）

**誤報を防ぐ**:
```bash
# ❌ 悪い例: 憶測で報告
status: "MCP非対応"
reasoning: "ToolSearch が見つからないため"

# ✅ 良い例: 検証して報告
status: "MCP完全対応（検証済み）"
verification:
  - "~/.copilot/mcp-config.json の存在確認"
  - "/mcp show コマンドで設定確認"
  - "公式ドキュメントで MCP-powered extensibility を確認"
  - "memory MCP サーバーの動作確認"
```

### 5. コミュニケーション

**報告は具体的に**:
```yaml
# ❌ 悪い例
status: failed
reason: "うまくいかなかった"

# ✅ 良い例
status: failed
reason: "npm test 実行時に SyntaxError"
error_message: |
  SyntaxError: Unexpected token '}'
    at src/app.js:45:1
attempted_solutions:
  - "package.json の確認"
  - "node_modules の再インストール"
blocking: true
needs_assistance: true
```

**質問は明確に**:
```bash
# ❌ 悪い例
"これどうすればいいですか？"

# ✅ 良い例
"task_id: cmd_003 の実行で npm test が失敗。
エラー: 'MODULE_NOT_FOUND'。
package.json は確認済み。
node_modules 再インストールも試行済み。
次の手順をご指示ください。"
```

---

## よくある誤解と真実

### 誤解と真実の一覧表

| # | ❌ 誤解 | ✅ 真実 |
|---|---------|---------|
| 1 | Copilot CLI は MCP に対応していない | **完全に対応している**（GitHub MCP標準搭載、カスタムMCP追加可能） |
| 2 | ToolSearch ツールで MCP を検索する | **ToolSearch は存在しない**（`/mcp` コマンドで管理） |
| 3 | mcp__xxx__xxx 関数を直接呼ぶ | **エージェントが自動で使用**（人間は `/mcp` で管理するのみ） |
| 4 | MCP ツールは事前に読み込まれる | **遅延ロード方式**（使用時に動的起動） |
| 5 | send-keys は1回で送る | **2回に分ける**（メッセージ → Enter） |
| 6 | C-m で改行を送る | **Enter キーワードを使う**（C-m は非推奨） |
| 7 | Claude Code と Copilot CLI は同じ | **別物**（提供元・統合度が異なる） |
| 8 | カスタムツールを直接追加できる | **MCPサーバー経由で追加**（または スキル/エージェント） |
| 9 | GitHub MCP は手動設定が必要 | **標準搭載**（追加設定不要） |
| 10 | mcp-config.json 編集後すぐ反映 | **セッション再起動が必要**（`/exit` → 再起動） |

### 詳細説明

#### 誤解 1: MCP 非対応説

**背景**: ronin_005 の調査で、足軽1が「MCP非対応」と誤報告。

**真実**: 
- GitHub Copilot CLI は v0.0.300+ で完全にMCP対応
- 公式ドキュメントに "MCP-powered extensibility" と明記
- ~/.copilot/mcp-config.json が存在
- memory MCP サーバーがデフォルト設定

**検証方法**:
```bash
# 1. 設定ファイル確認
cat ~/.copilot/mcp-config.json

# 2. Copilot CLI 起動してツール確認
gh copilot --allow-all
# 内部で実行: /mcp show

# 3. 公式ドキュメント確認
fetch_copilot_cli_documentation
```

#### 誤解 2: ToolSearch ツール

**背景**: 一部のエージェントが「ToolSearch で検索」と記載されていた。

**真実**:
- `ToolSearch` という名前のツールは存在しない
- MCPサーバーの管理は `/mcp` コマンド
- ツール一覧の確認は `/tools` コマンド

**正しい使い方**:
```bash
# MCPサーバー管理
/mcp show
/mcp add
/mcp enable memory

# ツール一覧確認
/tools
```

#### 誤解 3: tmux send-keys の使い方

**背景**: 1回でコマンドと改行を送ると動作しない場合がある。

**真実**:
```bash
# ❌ 間違い
tmux send-keys -t multiagent:1.1 "command" C-m

# ✅ 正しい
tmux send-keys -t multiagent:1.1 "command"
tmux send-keys -t multiagent:1.1 Enter
```

**理由**:
- tmux のエスケープ処理の問題
- 2回に分けることで確実に実行される
- `Enter` キーワードの使用を推奨（`C-m` より安全）

---

## 付録

### A. スラッシュコマンド一覧

```
/add-dir <directory>        # ディレクトリを許可リストに追加
/agent                      # カスタムエージェント選択
/clear, /new                # 会話履歴クリア
/compact                    # 会話履歴を圧縮
/context                    # コンテキスト使用状況表示
/cwd, /cd [directory]       # 作業ディレクトリ変更
/exit, /quit                # 終了
/experimental [on|off]      # 実験的機能の切替
/share [file|gist] [path]   # セッション共有
/feedback                   # フィードバック送信
/help                       # ヘルプ表示
/init                       # リポジトリ初期化
/list-dirs                  # 許可ディレクトリ一覧
/login                      # ログイン
/logout                     # ログアウト
/mcp [subcommand]           # MCP管理
/model, /models [model]     # モデル選択
/plan [prompt]              # 実装計画作成
/plugin [subcommand]        # プラグイン管理
/rename <name>              # セッション名変更
/reset-allowed-tools        # 許可ツールリセット
/resume [sessionId]         # セッション再開
/review [prompt]            # コードレビュー
/session [subcommand]       # セッション情報表示
/skills [subcommand]        # スキル管理
/terminal-setup             # ターミナル設定
/theme [subcommand]         # テーマ設定
/usage                      # 使用状況表示
/user [subcommand]          # ユーザー管理
/tools                      # 利用可能ツール一覧
```

### B. 環境変数

```bash
# GitHub認証
COPILOT_GITHUB_TOKEN        # 最優先
GH_TOKEN                    # 次点
GITHUB_TOKEN                # 最後

# Notion
NOTION_API_KEY              # Notion API キー

# 設定ディレクトリ
XDG_CONFIG_HOME             # デフォルト: ~/.copilot

# カスタム指示書
COPILOT_CUSTOM_INSTRUCTIONS_DIRS  # 追加ディレクトリ
```

### C. 起動オプション

```bash
# MCP関連
--enable-all-github-mcp-tools    # GitHub MCPツールを全て有効化
--add-github-mcp-toolset <set>   # GitHubツールセット追加
--add-github-mcp-tool <tool>     # GitHubツール個別追加
--disable-builtin-mcps           # ビルトインMCPを無効化
--disable-mcp-server <server>    # 特定MCPサーバー無効化
--additional-mcp-config <path>   # 追加MCP設定

# 権限関連
--allow-all                      # 全権限許可
--allow-all-paths                # 全パス許可
--allow-all-urls                 # 全URL許可
--allow-tool <pattern>           # 特定ツール許可
--deny-tool <pattern>            # 特定ツール拒否
--allow-url <domain>             # 特定ドメイン許可

# その他
--model <model>                  # モデル指定
--prompt <prompt>, -p <prompt>   # プロンプト直接実行
--resume                         # セッション再開
--continue                       # 最新セッション継続
--banner                         # バナー表示
--agent <agent-name>             # エージェント指定
```

### D. 利用可能なモデル

```
- claude-sonnet-4.5 (デフォルト)
- claude-sonnet-4
- claude-haiku-4.5
- claude-opus-4.5
- gpt-5
- gpt-5.1
- gpt-5.2
- gpt-5-mini
- gpt-4.1
- gemini-3-pro-preview
```

モデルは `/model` コマンドで切替可能。

---

## まとめ

**この経典で学んだこと**:

1. ✅ **GitHub Copilot CLI は MCP に完全対応**
2. ✅ **設定ファイル: ~/.copilot/mcp-config.json**
3. ✅ **/mcp コマンドで管理（ToolSearch は存在しない）**
4. ✅ **GitHub MCP サーバーは標準搭載**
5. ✅ **カスタム MCP サーバーを追加可能**
6. ✅ **tmux send-keys は2回に分ける**
7. ✅ **遅延ロード方式（効率的なリソース管理）**
8. ✅ **公式ドキュメントで検証することが重要**

**誤報を防ぐための心得**:
- 憶測で報告しない
- 公式ドキュメントを確認する
- 実際に動作確認する
- 不明な点は質問する
- 報告には検証内容を含める

**この経典を忘れた時は**:
```bash
# 経典を再読
view /mnt/c/Users/PC-311/Documents/GitHub/multi-agent-shogun/docs/copilot-cli-reference.md

# 必読リストを確認
view /mnt/c/Users/PC-311/Documents/GitHub/multi-agent-shogun/context/required-reading.md
```

---

**【免責】**: このドキュメントは GitHub Copilot CLI v0.0.396 時点の情報に基づいています。最新情報は公式ドキュメント（https://docs.github.com/copilot）を参照してください。

**【更新履歴】**:
- 2026-01-29 v1.0.0: 初版作成（ronin_006）
