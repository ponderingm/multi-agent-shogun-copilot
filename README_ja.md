# multi-agent-shogun

<div align="center">

**GitHub Copilot CLI マルチエージェント基盤**

*ハイブリッド方式：常駐型ワーカー（足軽）+ 一時召喚型傭兵（浪人）*

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub Copilot](https://img.shields.io/badge/GitHub-Copilot-blue)](https://github.com/features/copilot)
[![tmux](https://img.shields.io/badge/tmux-required-green)](https://github.com/tmux/tmux)

[English](README.md) | [日本語](README_ja.md)

</div>

---

## これは何？

**multi-agent-shogun** は、GitHub Copilot CLI ベースのマルチエージェント開発基盤で、戦国時代の軍制をモチーフとした階層構造を持ちます。

**ハイブリッド方式（v4.1）：**
- **足軽（Ashigaru）**: tmux常駐の8体のワーカー - API代金節約、常時待機
- **浪人（Ronin）**: 必要時に召喚される task tool エージェント - 確実性の高いバックアップ

**なぜ使うのか？**
- 1つの命令で、複数のAIエージェントが並列実行
- 待ち時間なし - 即座に委譲、次の命令をすぐ出せる
- AIがセッションを跨いであなたの好みを記憶（Memory MCP）
- ダッシュボードでリアルタイム進捗確認
- コスト効率：常駐ワーカー優先、必要時のみ傭兵を召喚

```
      あなた（上様）
           │
           ▼ 命令を出す
    ┌─────────────┐
    │   SHOGUN    │  ← 命令を受け取り、即座に委譲
    └──────┬──────┘
           │ YAMLファイル + tmux
    ┌──────▼──────┐
    │    KARO     │  ← タスクをワーカーに分配
    └──────┬──────┘
           │
  ┌─┬─┬─┬─┴─┬─┬─┬─┐
  │1│2│3│4│5│6│7│8│  ← 8体のワーカーが並列実行
  └─┴─┴─┴─┴─┴─┴─┴─┘
      ASHIGARU
```

---

## 🚀 クイックスタート

### 🪟 Windowsユーザー（最も一般的）

<table>
<tr>
<td width="60">

**Step 1**

</td>
<td>

📥 **リポジトリをダウンロード**

[ZIPダウンロード](https://github.com/yohey-w/multi-agent-shogun/archive/refs/heads/main.zip) して `C:\tools\multi-agent-shogun` に展開

*または git を使用:* `git clone https://github.com/yohey-w/multi-agent-shogun.git C:\tools\multi-agent-shogun`

</td>
</tr>
<tr>
<td>

**Step 2**

</td>
<td>

🖱️ **`install.bat` をダブルクリック**

これだけ！インストーラーが全て自動で処理します。

</td>
</tr>
<tr>
<td>

**Step 3**

</td>
<td>

✅ **完了！** 10体のAIエージェントが起動しました。

</td>
</tr>
</table>

#### 📅 毎日の起動（初回インストール後）

**Ubuntuターミナル**（WSL）を開いて実行：

```bash
cd /mnt/c/tools/multi-agent-shogun
./shutsujin_departure.sh
```

---

<details>
<summary>🐧 <b>Linux / Mac ユーザー</b>（クリックで展開）</summary>

### 初回セットアップ

```bash
# 1. リポジトリをクローン
git clone https://github.com/yohey-w/multi-agent-shogun.git ~/multi-agent-shogun
cd ~/multi-agent-shogun

# 2. スクリプトに実行権限を付与
chmod +x *.sh

# 3. 初回セットアップを実行
./first_setup.sh
```

### 毎日の起動

```bash
cd ~/multi-agent-shogun
./shutsujin_departure.sh
```

</details>

---

<details>
<summary>❓ <b>WSL2とは？なぜ必要？</b>（クリックで展開）</summary>

### WSL2について

**WSL2（Windows Subsystem for Linux）** は、Windows内でLinuxを実行できる機能です。このシステムは `tmux`（Linuxツール）を使って複数のAIエージェントを管理するため、WindowsではWSL2が必要です。

### WSL2がまだない場合

問題ありません！`install.bat` を実行すると：
1. WSL2がインストールされているかチェック
2. なければ、インストール方法を案内
3. 全プロセスをガイド

**クイックインストールコマンド**（PowerShellを管理者として実行）：
```powershell
wsl --install
```

その後、コンピュータを再起動して `install.bat` を再実行してください。

</details>

---

<details>
<summary>📋 <b>スクリプトリファレンス</b>（クリックで展開）</summary>

| スクリプト | 用途 | 実行タイミング |
|-----------|------|---------------|
| `install.bat` | Windows: 初回セットアップ（WSL経由でinstall_gh.shを実行） | 初回のみ |
| `install_gh.sh` | tmux、GitHub CLI、Copilot CLI拡張 をインストール | 初回のみ |
| `shutsujin_departure.sh` | tmuxセッション作成 + Copilot CLI起動 + 指示書読み込み | 毎日 |

### `install.bat` が自動で行うこと：
- ✅ WSL2がインストールされているかチェック
- ✅ Ubuntuを開いて `install_gh.sh` を実行
- ✅ tmux、GitHub CLI、Copilot CLI拡張 をインストール
- ✅ 必要なディレクトリを作成
- ✅ MCPサーバをCopilot用に設定

### `shutsujin_departure.sh` が行うこと：
- ✅ tmuxセッションを作成（shogun + multiagent）
- ✅ 全10エージェントでGitHub Copilot CLIを起動（v4.1: 二重send-keys方式で信頼性向上）
- ✅ 各エージェントに指示書を自動読み込み
- ✅ キューファイルをリセットして新しい状態に

**実行後、全エージェントが即座にコマンドを受け付ける準備完了！**

</details>

---

<details>
<summary>🔧 <b>必要環境（手動セットアップの場合）</b>（クリックで展開）</summary>

依存関係を手動でインストールする場合：

| 要件 | インストール方法 | 備考 |
|------|-----------------|------|
| WSL2 + Ubuntu | PowerShellで `wsl --install` | Windowsのみ |
| tmux | `sudo apt install tmux` | ターミナルマルチプレクサ |
| GitHub CLI | `sudo apt install gh` | GitHub公式CLI |
| GitHub Copilot CLI | `gh extension install github/gh-copilot` | Copilot CLI拡張 |

</details>

---

### ✅ セットアップ後の状態

どちらのオプションでも、**10体のAIエージェント**が自動起動します：

| エージェント | 役割 | 数 | 種別 |
|-------------|------|-----|------|
| 🏯 将軍（Shogun） | 総大将 - あなたの命令を受ける | 1 | 常駐型（tmux） |
| 📋 家老（Karo） | 管理者 - タスクを分配 | 1 | 常駐型（tmux） |
| ⚔️ 足軽（Ashigaru） | ワーカー - 並列でタスク実行 | 8 | 常駐型（tmux） |
| 🥷 浪人（Ronin） | 一時傭兵 - task tool エージェント | 必要時 | 一時型（サブプロセス） |

tmuxセッションが作成されます：
- `shogun` - ここに接続してコマンドを出す
- `multiagent` - 9ペイン（家老 + 足軽8体）がバックグラウンドで稼働

**v4.1の改善点：**
- 二重send-keys送信方式（2回・遅延付き）で確実なコマンド伝達
- ハイブリッド方式：足軽優先でコスト削減、浪人バックアップで確実性担保

---

## 📖 基本的な使い方

### Step 1: 将軍に接続

`shutsujin_departure.sh` 実行後、全エージェントが自動的に指示書を読み込み、作業準備完了となります。

新しいターミナルを開いて将軍に接続：

```bash
tmux attach-session -t shogun
```

### Step 2: 最初の命令を出す

将軍は既に初期化済み！そのまま命令を出せます：

```
JavaScriptフレームワーク上位5つを調査して比較表を作成せよ
```

将軍は：
1. タスクをYAMLファイルに書き込む
2. 家老（管理者）に通知
3. 即座にあなたに制御を返す（待つ必要なし！）

その間、家老はタスクを足軽ワーカーに分配し、並列実行します。

### Step 3: 進捗を確認

エディタで `dashboard.md` を開いてリアルタイム状況を確認：

```markdown
## 進行中
| ワーカー | タスク | 状態 |
|----------|--------|------|
| 足軽 1 | React調査 | 実行中 |
| 足軽 2 | Vue調査 | 実行中 |
| 足軽 3 | Angular調査 | 完了 |
```

---

## ✨ 主な特徴

### ⚡ 1. ハイブリッド並列実行（v4.1）

**足軽（Ashigaru）** - tmux常駐型ワーカー：
- バックグラウンドで常時稼働（起動コストなし）
- API代金効率的（ルーチンタスク優先）
- 全作業の80-90%を処理

**浪人（Ronin）** - 一時召喚型 task tool エージェント：
- 足軽多忙時や高信頼性が必要な場合に task tool 経由で召喚
- クリーンなコンテキスト、完了保証
- 任務完了後は自動解散

```
あなた: 「5つのMCPサーバを調査せよ」
→ 家老が5体の足軽に割り当て（コスト効率的）
→ 足軽が停滞した場合、浪人をバックアップ召喚（確実性）
→ 数時間ではなく数分で結果が出る
```

### 🔄 2. ノンブロッキングワークフロー

将軍は即座に委譲して、あなたに制御を返します：

```
あなた: 命令 → 将軍: 委譲 → あなた: 次の命令をすぐ出せる
                                    ↓
                    ワーカー: バックグラウンドで実行
                                    ↓
                    ダッシュボード: 結果を表示
```

長いタスクの完了を待つ必要はありません。

### 🧠 3. セッション間記憶（Memory MCP）

AIがあなたの好みを記憶します：

```
セッション1: 「シンプルな方法が好き」と伝える
            → Memory MCPに保存

セッション2: 起動時にAIがメモリを読み込む
            → 複雑な方法を提案しなくなる
```

### 📡 4. イベント駆動（ポーリングなし）

エージェントはYAMLファイルで通信し、tmux send-keysで互いを起こします。
**ポーリングループでAPIコールを浪費しません。**

**v4.1: 二重Send-Keys方式：**
- コマンドを0.5秒間隔で2回送信
- 高負荷シナリオでの起動失敗を防止
- 足軽側で重複コマンドを検知・無視

### 📸 5. スクリーンショット連携

VSCode拡張のGitHub Copilot CLIはスクショを貼り付けて事象を説明できます。このCLIシステムでも同等の機能を実現：

```
# config/settings.yaml でスクショフォルダを設定
screenshot:
  path: "/mnt/c/Users/あなたの名前/Pictures/Screenshots"

# 将軍に伝えるだけ:
あなた: 「最新のスクショを見ろ」
あなた: 「スクショ2枚見ろ」
→ AIが即座にスクリーンショットを読み取って分析
```

**💡 Windowsのコツ:** `Win + Shift + S` でスクショが撮れます。保存先を `settings.yaml` のパスに合わせると、シームレスに連携できます。

こんな時に便利：
- UIのバグを視覚的に説明
- エラーメッセージを見せる
- 変更前後の状態を比較

### 📁 6. コンテキスト管理

効率的な知識共有のため、3層構造のコンテキストを採用：

| レイヤー | 場所 | 用途 |
|---------|------|------|
| Memory MCP | `memory/shogun_memory.jsonl` | セッションを跨ぐ長期記憶 |
| グローバル | `memory/global_context.md` | システム全体の設定、殿の好み |
| プロジェクト | `context/{project}.md` | プロジェクト固有の知見 |

この設計により：
- どの足軽でも任意のプロジェクトを担当可能
- エージェント切り替え時もコンテキスト継続
- 関心の分離が明確

### 汎用コンテキストテンプレート

すべてのプロジェクトで同じ7セクション構成のテンプレートを使用：

| セクション | 目的 |
|-----------|------|
| What | プロジェクトの概要説明 |
| Why | 目的と成功の定義 |
| Who | 関係者と責任者 |
| Constraints | 期限、予算、制約 |
| Current State | 進捗、次のアクション、ブロッカー |
| Decisions | 決定事項と理由の記録 |
| Notes | 自由記述のメモ・気づき |

統一フォーマットにより、どのプロジェクトでも同じ構造で情報を参照可能。

---

### 🧠 モデル設定

| エージェント | デフォルトモデル | 備考 |
|-------------|-----------------|------|
| 将軍 | claude-sonnet-4.5 | 高レベル判断・委譲 |
| 家老 | claude-sonnet-4.5 | タスク分配・調整 |
| 足軽 | claude-haiku-4.5 | ルーチンタスクに最適（コスト効率） |
| 浪人 | 設定可能 | task tool の model パラメータで上書き可 |

**コスト最適化：**
- 足軽はデフォルトでHaikuを使用（コスト効率的）
- 浪人は複雑なタスクにSonnet/Opusを使用可（modelパラメータで上書き）
- 将軍/家老は戦略的判断にSonnetを使用

---

## 🎯 設計思想

### なぜ階層構造（将軍→家老→足軽）なのか

1. **単一責任**: 各役割が明確に分離され、混乱しない
2. **スケーラビリティ**: 足軽を増やしても構造が崩れない
3. **障害分離**: 1体の足軽が失敗しても他に影響しない
4. **人間への報告一元化**: 将軍だけが人間とやり取りするため、情報が整理される

### なぜ YAML + send-keys なのか

1. **ポーリング不要**: イベント駆動でAPIコストを削減
2. **状態の永続化**: YAMLファイルでタスク状態を追跡可能
3. **デバッグ容易**: 人間がYAMLを直接読んで状況把握できる
4. **競合回避**: 各足軽に専用ファイルを割り当て
5. **v4.1 二重送信**: 高負荷時の確実性向上（0.5秒遅延で2回送信）

### なぜ dashboard.md は家老のみが更新するのか

1. **単一更新者**: 競合を防ぐため、更新責任者を1人に限定
2. **情報集約**: 家老は全足軽の報告を受ける立場なので全体像を把握
3. **割り込み防止**: 将軍が更新すると、殿の入力中に割り込む恐れあり

---

## 🛠️ スキル

初期状態ではスキルはありません。
運用中にダッシュボード（dashboard.md）の「スキル化候補」から承認して増やしていきます。

スキルは `/スキル名` で呼び出し可能。将軍に「/スキル名 を実行」と伝えるだけ。

### スキルの思想

**1. スキルはコミット対象外**

`.claude/commands/` 配下のスキルはリポジトリにコミットしない設計。理由：
- 各ユーザの業務・ワークフローは異なる
- 汎用的なスキルを押し付けるのではなく、ユーザが自分に必要なスキルを育てていく

**2. スキル取得の手順**

```
足軽が作業中にパターンを発見
    ↓
dashboard.md の「スキル化候補」に上がる
    ↓
殿（あなた）が内容を確認
    ↓
承認すれば家老に指示してスキルを作成
```

スキルはユーザ主導で増やすもの。自動で増えると管理不能になるため、「これは便利」と判断したものだけを残す。

---

## 🔌 MCPセットアップガイド

MCP（Model Context Protocol）サーバはGitHub Copilot CLIの機能を拡張します。セットアップ方法：

### MCPとは？

MCPサーバはCopilotに外部ツールへのアクセスを提供します：
- **Notion MCP** → Notionページの読み書き
- **GitHub MCP** → PR作成、Issue管理
- **Memory MCP** → セッション間で記憶を保持
- **Playwright MCP** → ブラウザ自動操作
- **Sequential Thinking** → 複雑な問題の段階的推論

### MCPサーバのインストール

GitHub Copilot CLIでは、`~/.copilot/mcp-config.json` でMCP設定を行います。

`install_gh.sh` を実行済みの場合、すでに設定ファイルが作成されています。手動で編集してください：

```json
{
  "mcpServers": {
    "memory": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-memory"],
      "env": {
        "MEMORY_FILE_PATH": "/absolute/path/to/multi-agent-shogun/memory/shogun_memory.jsonl"
      }
    },
    "notion": {
      "command": "npx",
      "args": ["-y", "@notionhq/notion-mcp-server"],
      "env": {
        "NOTION_TOKEN": "your_token_here"
      }
    },
    "github": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-github"],
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "your_pat_here"
      }
    },
    "playwright": {
      "command": "npx",
      "args": ["-y", "@playwright/mcp@latest"]
    },
    "sequential-thinking": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-sequential-thinking"]
    }
  }
}
```

**重要:** `MEMORY_FILE_PATH` 等のパスは必ず**絶対パス**で指定してください。

### インストール確認

設定ファイルを保存した後、Copilot CLIを再起動（`exit` して再度起動）すると、ツールが認識されます。

```bash
# Copilot CLI セッション内で
# MCPツールは遅延ロード方式。ToolSearchで先にロード：
ToolSearch("memory")
```

MCPツールが利用可能になります。

---

## 🌍 実用例

### 例1: 調査タスク

```
あなた: 「AIコーディングアシスタント上位5つを調査して比較せよ」

実行される処理:
1. 将軍が家老に委譲
2. 家老が割り当て:
   - 足軽1: GitHub Copilotを調査
   - 足軽2: Cursorを調査
   - 足軽3: GitHub Copilot CLIを調査
   - 足軽4: Codeiumを調査
   - 足軽5: Amazon CodeWhispererを調査
3. 5体が同時に調査
4. 結果がdashboard.mdに集約
```

### 例2: PoC準備

```
あなた: 「このNotionページのプロジェクトでPoC準備: [URL]」

実行される処理:
1. 家老がMCP経由でNotionコンテンツを取得
2. 足軽2: 確認すべき項目をリスト化
3. 足軽3: 技術的な実現可能性を調査
4. 足軽4: PoC計画書を作成
5. 全結果がdashboard.mdに集約、会議の準備完了
```

---

## ⚙️ 設定

### 言語設定

`config/settings.yaml` を編集：

```yaml
language: ja   # 日本語のみ
language: en   # 日本語 + 英訳併記
```

---

## 🛠️ 上級者向け

<details>
<summary><b>スクリプトアーキテクチャ</b>（クリックで展開）</summary>

```
┌─────────────────────────────────────────────────────────────────────┐
│                      初回セットアップ（1回だけ実行）                   │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  install.bat (Windows)                                              │
│      │                                                              │
│      └──▶ first_setup.sh (WSL経由)                                  │
│                │                                                    │
│                ├── tmuxのチェック/インストール                        │
│                ├── Node.js v20+のチェック/インストール (nvm経由)       │
│                └── GitHub Copilot CLI CLIのチェック/インストール             │
│                                                                     │
├─────────────────────────────────────────────────────────────────────┤
│                      毎日の起動（毎日実行）                           │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  shutsujin_departure.sh                                             │
│      │                                                              │
│      ├──▶ tmuxセッションを作成                                       │
│      │         • "shogun"セッション（1ペイン）                        │
│      │         • "multiagent"セッション（9ペイン、3x3グリッド）        │
│      │                                                              │
│      ├──▶ キューファイルとダッシュボードをリセット                     │
│      │                                                              │
│      └──▶ 全エージェントでGitHub Copilot CLIを起動                          │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

</details>

<details>
<summary><b>shutsujin_departure.sh オプション</b>（クリックで展開）</summary>

```bash
# デフォルト: フル起動（tmuxセッション + GitHub Copilot CLI起動）
./shutsujin_departure.sh

# セッションセットアップのみ（GitHub Copilot CLI起動なし）
./shutsujin_departure.sh -s
./shutsujin_departure.sh --setup-only

# フル起動 + Windows Terminalタブを開く
./shutsujin_departure.sh -t
./shutsujin_departure.sh --terminal

# ヘルプを表示
./shutsujin_departure.sh -h
./shutsujin_departure.sh --help
```

</details>

<details>
<summary><b>よく使うワークフロー</b>（クリックで展開）</summary>

**通常の毎日の使用：**
```bash
./shutsujin_departure.sh          # 全て起動
tmux attach-session -t shogun     # 接続してコマンドを出す
```

**デバッグモード（手動制御）：**
```bash
./shutsujin_departure.sh -s       # セッションのみ作成

# 特定のエージェントでCopilot CLIを手動起動
tmux send-keys -t shogun:0 'gh copilot' Enter
tmux send-keys -t multiagent:1.1 'gh copilot' Enter
```

**クラッシュ後の再起動：**
```bash
# 既存セッションを終了
tmux kill-session -t shogun
tmux kill-session -t multiagent

# 新しく起動
./shutsujin_departure.sh
```

</details>

<details>
<summary><b>便利なエイリアス</b>（クリックで展開）</summary>

`~/.bashrc` に追加：

```bash
alias shogun='cd /mnt/c/tools/multi-agent-shogun && ./shutsujin_departure.sh'
alias css='tmux attach-session -t shogun'
alias csm='tmux attach-session -t multiagent'
```

</details>

---

## 📁 ファイル構成

<details>
<summary><b>クリックでファイル構成を展開</b></summary>

```
multi-agent-shogun/
│
│  ┌─────────────────── セットアップスクリプト ───────────────────┐
├── install.bat               # Windows: 初回セットアップ
├── first_setup.sh            # Ubuntu/Mac: 初回セットアップ
├── shutsujin_departure.sh    # 毎日の起動（指示書自動読み込み）
│  └────────────────────────────────────────────────────────────┘
│
├── instructions/             # エージェント指示書
│   ├── shogun.md             # 将軍の指示書
│   ├── karo.md               # 家老の指示書
│   └── ashigaru.md           # 足軽の指示書
│
├── config/
│   └── settings.yaml         # 言語その他の設定
│
├── queue/                    # 通信ファイル
│   ├── shogun_to_karo.yaml   # 将軍から家老へのコマンド
│   ├── tasks/                # 各ワーカーのタスクファイル
│   └── reports/              # ワーカーレポート
│
├── memory/                   # Memory MCP保存場所
├── dashboard.md              # リアルタイム状況一覧
└── COPILOT.md                 # GitHub Copilot CLI用プロジェクトコンテキスト
```

</details>

---

## 🔧 トラブルシューティング

<details>
<summary><b>MCPツールが動作しない？</b></summary>

GitHub Copilot CLIは遅延ロード方式のため、MCPツールは先にロードが必要です：

```
# 間違い - ツールがロードされていない
mcp__memory__read_graph()  ← エラー！

# 正しい - 先にToolSearchでロード
ToolSearch("select:mcp__memory__read_graph")
mcp__memory__read_graph()  ← 動作！
```

また、`~/.copilot/mcp-config.json` が絶対パスで正しく設定されているか確認してください。

</details>

<details>
<summary><b>エージェントが応答しない？</b></summary>

Copilot CLIが認証されているか確認：

```bash
gh auth status
gh extension list
```

未認証の場合：
```bash
gh auth login
```

</details>

<details>
<summary><b>ワーカーが停止している？</b></summary>

ワーカーのペインを確認：
```bash
tmux attach-session -t multiagent
# Ctrl+B の後に数字でペインを切り替え
```

</details>

---

## 📚 tmux クイックリファレンス

| コマンド | 説明 |
|----------|------|
| `tmux attach -t shogun` | 将軍に接続 |
| `tmux attach -t multiagent` | ワーカーに接続 |
| `Ctrl+B` の後 `0-8` | ペイン間を切り替え |
| `Ctrl+B` の後 `d` | デタッチ（実行継続） |
| `tmux kill-session -t shogun` | 将軍セッションを停止 |
| `tmux kill-session -t multiagent` | ワーカーセッションを停止 |

---

## 🙏 クレジット

[Claude-Code-Communication](https://github.com/Akira-Papa/Claude-Code-Communication) by Akira-Papa をベースに開発。

---

## 📄 ライセンス

MIT License - 詳細は [LICENSE](LICENSE) を参照。

---

<div align="center">

**AIの軍勢を統率せよ。より速く構築せよ。**

</div>
