# GitHub Copilot CLI - MCP設定ガイド

> **Version**: 1.0.0  
> **Last Updated**: 2026-01-28  
> **対応状況**: ✅ GitHub Copilot CLI は MCP に完全対応

## 概要

GitHub Copilot CLI は **Model Context Protocol (MCP)** に完全対応しており、以下の機能を提供：

- **ビルトイン GitHub MCP サーバー**: GitHub 操作を標準装備
- **カスタム MCP サーバー**: Notion、Playwright、Memory等を追加可能
- **遅延ロード**: 必要なときだけ起動（パフォーマンス最適化）
- **並列実行**: 複数のMCPサーバーを同時利用可能

---

## ✅ 対応状況まとめ

| MCP サーバー | パッケージ名 | ステータス | 備考 |
|-------------|-------------|----------|------|
| **GitHub** | Built-in | ✅ 標準搭載 | `--disable-builtin-mcps` で無効化可能 |
| **Notion** | `@notionhq/notion-mcp-server` | ✅ 対応 | Notion公式パッケージ |
| **Playwright** | `@playwright/mcp` | ✅ 対応 | Microsoft公式 |
| **Memory** | `@modelcontextprotocol/server-memory` | ✅ 対応 | 知識グラフベース |
| **Sequential Thinking** | `@modelcontextprotocol/server-sequential-thinking` | ✅ 対応 | 問題解決フレームワーク |

---

## 🚀 設定方法

### 1. 設定ファイルの場所

```bash
~/.copilot/mcp-config.json
```

**環境変数でカスタマイズ可能**:
- `XDG_CONFIG_HOME`: 設定ディレクトリを変更（デフォルト: `~/.copilot`）

### 2. 基本設定ファイル例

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
        "NOTION_API_KEY": "YOUR_NOTION_API_KEY"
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

### 3. 環境変数による追加設定

**一時的に追加**（セッション限定）:
```bash
gh copilot --additional-mcp-config @/path/to/extra-mcp.json
```

**JSON文字列で直接指定**:
```bash
gh copilot --additional-mcp-config '{"mcpServers":{"test":{"command":"npx","args":["-y","@example/mcp"]}}}'
```

---

## 🔧 詳細設定

### GitHub MCP サーバー制御

**全てのGitHubツールを有効化**:
```bash
gh copilot --enable-all-github-mcp-tools
```

**特定のツールセットを追加**:
```bash
gh copilot --add-github-mcp-toolset issues --add-github-mcp-toolset pull-requests
```

**特定のツールを個別追加**:
```bash
gh copilot --add-github-mcp-tool create-issue --add-github-mcp-tool list-prs
```

**全てのビルトインMCPを無効化**:
```bash
gh copilot --disable-builtin-mcps
```

**特定のMCPサーバーを無効化**:
```bash
gh copilot --disable-mcp-server notion --disable-mcp-server playwright
```

### ツール権限管理

**特定のMCPツールを許可**:
```bash
gh copilot --allow-tool 'notion(create_page)' --allow-tool 'playwright(navigate)'
```

**特定のMCPツールを拒否**:
```bash
gh copilot --deny-tool 'notion(delete_page)'
```

**パターンマッチング**:
```bash
# Notion の全ツールを許可
gh copilot --allow-tool 'notion(*)'

# 特定ツールを除外
gh copilot --allow-tool 'playwright(*)' --deny-tool 'playwright(screenshot)'
```

---

## 📦 MCPサーバーのインストール

### 前提条件

```bash
# Node.js がインストール済みであること
node --version  # v18 以上推奨
npm --version
```

### 推奨MCPサーバーのインストール

**グローバルインストール（オプション）**:
```bash
npm install -g @notionhq/notion-mcp-server
npm install -g @playwright/mcp
npm install -g @modelcontextprotocol/server-memory
npm install -g @modelcontextprotocol/server-sequential-thinking
```

**npx を使用する場合**:
- インストール不要（設定ファイルで `npx -y` を指定）
- 初回起動時に自動ダウンロード
- 遅延ロード方式で効率的

---

## 🔐 認証設定

### Notion API キー

1. [Notion Developers](https://www.notion.so/my-integrations) でインテグレーション作成
2. API キーを取得
3. 環境変数に設定:

```bash
export NOTION_API_KEY="secret_xxxxxxxxxxxxx"
```

または `mcp-config.json` に直接記述:
```json
{
  "mcpServers": {
    "notion": {
      "command": "npx",
      "args": ["-y", "@notionhq/notion-mcp-server"],
      "env": {
        "NOTION_API_KEY": "secret_xxxxxxxxxxxxx"
      }
    }
  }
}
```

### GitHub 認証

**ビルトイン GitHub MCP は自動認証**:
- `gh auth login` で設定済みの認証情報を使用
- 追加設定不要

環境変数での認証（優先順位）:
1. `COPILOT_GITHUB_TOKEN`
2. `GH_TOKEN`
3. `GITHUB_TOKEN`

---

## 🧪 動作確認

### 1. MCP設定ファイルの確認

```bash
cat ~/.copilot/mcp-config.json
```

### 2. Copilot CLI 起動

```bash
gh copilot --allow-all
```

### 3. MCPツールの確認

Copilot CLI内で以下を実行:
```
/tools
```

**期待される出力**:
- `memory__*` - Memory MCPのツール群
- `notion__*` - Notion MCPのツール群
- `playwright__*` - Playwright MCPのツール群
- `github__*` - GitHub MCPのツール群（ビルトイン）

### 4. ツールの動作テスト

```bash
# Memory MCPのテスト
gh copilot -p "Remember: multi-agent-shogun is a tmux-based multi-agent system" --allow-all

# 記憶の確認
gh copilot -p "What do you know about multi-agent-shogun?" --allow-all
```

---

## 🛠️ トラブルシューティング

### 問題: MCPサーバーが起動しない

**確認事項**:
```bash
# Node.js バージョン確認
node --version  # v18 以上必要

# npx が使えるか確認
npx --version

# パッケージを直接実行してみる
npx -y @modelcontextprotocol/server-memory
```

**解決策**:
1. Node.js を最新版に更新
2. npm キャッシュをクリア: `npm cache clean --force`
3. グローバルインストールに切り替え

### 問題: Notion APIが動作しない

**確認事項**:
```bash
# 環境変数が設定されているか
echo $NOTION_API_KEY

# Notion API キーの形式
# 正: secret_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
# 誤: ntn_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx (内部トークン)
```

**解決策**:
1. [Notion Developers](https://www.notion.so/my-integrations) で API キーを再確認
2. インテグレーションに適切な権限を付与
3. 対象のページを共有設定でインテグレーションに追加

### 問題: ツールが見つからない

**確認事項**:
```bash
# MCPサーバーが有効か確認
gh copilot --help | grep -i mcp

# ログを確認
tail -f ~/.copilot/logs/copilot-*.log
```

**解決策**:
```bash
# 特定のMCPサーバーを無効化していないか確認
# --disable-mcp-server オプションを削除

# ツールを明示的に許可
gh copilot --allow-tool 'notion(*)' --allow-tool 'playwright(*)'
```

### 問題: GitHub MCP が動作しない

**確認事項**:
```bash
# GitHub CLI の認証状態
gh auth status

# ビルトインMCPが無効化されていないか
# --disable-builtin-mcps オプションを使っていないか確認
```

**解決策**:
```bash
# GitHub CLI で再認証
gh auth login

# ビルトインMCPを明示的に有効化
gh copilot --enable-all-github-mcp-tools
```

---

## 📚 参考リンク

- [Model Context Protocol 公式サイト](https://modelcontextprotocol.io/)
- [MCP Registry](https://registry.modelcontextprotocol.io/)
- [GitHub Copilot CLI ドキュメント](https://gh.io/copilot-cli)
- [Notion MCP Server](https://github.com/makenotion/notion-mcp-server)
- [Playwright MCP](https://playwright.dev)
- [MCP Servers Repository](https://github.com/modelcontextprotocol/servers)

---

## 🎯 推奨設定（multi-agent-shogun用）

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
        "NOTION_API_KEY": "${NOTION_API_KEY}"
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

**起動スクリプト例**:
```bash
#!/bin/bash
# setup-mcp.sh

# 環境変数の読み込み
export NOTION_API_KEY="your_api_key_here"

# Copilot CLI 起動（全権限付与）
gh copilot --allow-all --enable-all-github-mcp-tools
```

---

## 🔄 次のステップ

1. **設定ファイル作成**: `~/.copilot/mcp-config.json` を編集
2. **認証情報設定**: Notion API キーを環境変数に設定
3. **動作確認**: `gh copilot --allow-all` で起動してツール確認
4. **統合**: multi-agent-shogun のスクリプトに組み込み

---

## 📋 まとめ

✅ **GitHub Copilot CLI は MCP に完全対応**  
✅ **設定ファイル**: `~/.copilot/mcp-config.json`  
✅ **GitHub MCP**: ビルトイン（追加設定不要）  
✅ **カスタムMCP**: Notion、Playwright、Memory等を npx で簡単追加  
✅ **遅延ロード**: 効率的なリソース管理  

**Claude Code からの移行**: スムーズに移行可能。MCP設定の互換性あり。
