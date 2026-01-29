# Release Notes: v3.0.0 (サブエージェント方式)

> **リリース日**: 2026-01-29  
> **コードネーム**: "Copilot CLI Migration"  
> **Version**: 3.0.0 → v4.1 (統一表記)

---

## 🎯 概要

multi-agent-shogun システムを **Claude Code v1.1.0** から **GitHub Copilot CLI** へ完全移植。

### 主な変更
- **プラットフォーム移行**: Claude Code CLI → GitHub Copilot CLI
- **アーキテクチャ刷新**: ハイブリッド方式（足軽 + 浪人）の実装
- **バージョン統一**: v3.0.0 → v4.1 表記に統一
- **通信方式改善**: send-keys の信頼性向上（二重送信 + sleep 1.0秒）

### システムの特徴
- **将軍（Shogun）**: プロジェクト統括、殿（人間）からの指示を受領
- **家老（Karo）**: タスク管理・分配、足軽と浪人を統括
- **足軽（Ashigaru）**: tmux 常駐型ワーカー（8並列、API節約）
- **浪人（Ronin）**: task ツール召喚型ワーカー（確実性重視）

---

## 🚀 新機能

### 1. GitHub Copilot CLI 完全対応
- ✅ MCP（Model Context Protocol）完全対応
  - Memory MCP: エージェント記憶保持
  - Notion MCP: タスク管理連携
  - Playwright MCP: ブラウザ自動化
  - GitHub MCP: ビルトイン標準搭載
  - Sequential Thinking MCP: 段階的思考支援
- ✅ `/mcp` コマンドによる統一管理
- ✅ 設定ファイル: `~/.copilot/mcp-config.json`
- ✅ 環境変数での認証（`NOTION_API_KEY` 等）

### 2. ハイブリッドアーキテクチャ（足軽 + 浪人）
```
家老（Karo）
 ├─ 足軽（Ashigaru）優先: 通常タスク
 │   - tmux ペイン常駐（multiagent:1.2-9）
 │   - API代金節約
 │   - 8並列実行
 │
 └─ 浪人（Ronin）召喚: フォールバック
     - task ツール起動
     - 60秒タイムアウト後の確実実行
     - 動的スケーリング
```

**利点**:
- コスト効率: 足軽優先でAPI消費を最小化
- 確実性: 足軽無応答時に浪人が確実実行
- 柔軟性: 負荷に応じて浪人を追加召喚

### 3. 二重send-keys通信方式（v4.1）
従来の1回送信から2回送信方式に変更:

**Before (v1.0)**:
```bash
tmux send-keys -t multiagent:1.2 "Message" C-m
# ↑ 入力欄に残る問題
```

**After (v4.1)**:
```bash
tmux send-keys -t multiagent:1.2 "Message"
sleep 1.0  # ← 延長（0.2秒 → 1.0秒）
tmux send-keys -t multiagent:1.2 Enter
# ↑ 確実に送信完了
```

**改善点**:
- メッセージが入力欄に残る問題を解消
- Copilot CLI の入力処理時間を確保
- 10回連続送信テストで成功率100%達成

### 4. 専用タスクファイル方式
各足軽に専用のタスクファイルを割当:
```
queue/tasks/ashigaru1.yaml  ← 足軽1専用
queue/tasks/ashigaru2.yaml  ← 足軽2専用
...
queue/tasks/ashigaru8.yaml  ← 足軽8専用
```

**利点**:
- タスクの取り違え防止
- 並列実行の安全性向上
- 各足軽の責任範囲が明確

### 5. 割り込み防止設計
**報告フロー**:
```
下 → 上への報告: dashboard.md 更新のみ（send-keys 禁止）
上 → 下への指示: YAML + send-keys で起動
```

**理由**: 殿（人間）の入力中に割り込みが発生するのを防ぐ

---

## 🔧 改善点

### 1. ペイン番号の明確化（cmd_002）
**修正内容**: 実際の tmux 構成とドキュメントの不整合を解消

| 対象 | 旧表記 | 新表記 | 修正数 |
|-----|-------|-------|-------|
| 家老 | multiagent:0.0 | multiagent:1.1 | 14ファイル |
| 足軽1 | multiagent:0.1 | multiagent:1.2 | 14ファイル |
| 足軽2-8 | multiagent:0.2-8 | multiagent:1.3-9 | 14ファイル |

**修正ファイル** (14ファイル):
- README.md, README_ja.md
- COPILOT.md, context/required-reading.md
- instructions/shogun.md, karo.md, ashigaru.md
- scripts/notify_karo.sh, notify_ashigaru.sh, restart_multiagent_with_mcp.sh
- docs/architecture_v2.md, communication-debug-report.md, copilot-cli-reference.md
- queue/shogun_to_karo.yaml

**動的計算式の修正**:
```bash
# scripts/notify_ashigaru.sh
# 旧: multiagent:0.$ASHIGARU_NUM
# 新: multiagent:1.$((ASHIGARU_NUM + 1))
```

### 2. send-keys スクリプトの信頼性向上（cmd_006）
**対象ファイル**:
- scripts/notify_karo.sh
- scripts/notify_ashigaru.sh

**修正内容**:
```bash
# 待機時間を延長
sleep 0.2  →  sleep 1.0
```

**検証結果**:
- 10回連続送信テストで成功率100%
- 殿からも全メッセージ受信を確認

**バージョン表記**:
```bash
# コメント更新
# 仕様（v2.0: 2回の C-m 送信方式）
#   ↓
# 仕様（v4.1: 2回の C-m 送信方式 + 延長待機）
```

### 3. dashboard.md の責任明確化
**新ルール**:
- ✅ dashboard.md の更新は **家老のみ**
- ✅ 将軍は dashboard.md を読んで状況を把握
- ✅ 足軽・浪人は報告YAMLを書くのみ（dashboard.md 禁止）

**理由**: 複数エージェントによる同時書き込み競合を防止

### 4. バージョン表記の統一（v4.1）
**統一内容**:
- システム全体: v3.0.0 → v4.1
- 通信方式: v2.0 → v4.1
- ハイブリッド方式の明記

**対象箇所**:
- 全ての指示書（instructions/*.md）
- 全てのドキュメント（docs/*.md）
- スクリプトのコメント（scripts/*.sh）

---

## 📋 破壊的変更

### 1. Claude Code 専用設定の削除
**削除内容**:
```bash
# 削除されたコマンド
claude mcp add memory
claude --dangerously-skip-permissions
```

**新方式**:
```bash
# GitHub Copilot CLI 方式
# 1. mcp-config.json を手動編集
vi ~/.copilot/mcp-config.json

# 2. Copilot CLI 起動
gh copilot --allow-all
```

### 2. MCP サーバー設定の変更
**設定ファイルの場所**:
```
# Claude Code
~/.config/claude/mcp-config.json

# GitHub Copilot CLI
~/.copilot/mcp-config.json
```

**設定フォーマット**: 互換性あり（同じJSON構造）

### 3. tmux セッション構成の変更
**v1.0 → v3.0**:
```
# v1.0: 足軽が自動起動
tmux send-keys -t multiagent:0.1 "タスク実行" C-m
# ↑ Copilot CLI では動作しない

# v3.0: 足軽は手動起動（監視モード）+ 浪人召喚
tmux send-keys -t multiagent:1.2 "タスクYAMLを確認"
# ↑ 監視・通知用途
# + task ツールで浪人召喚（確実実行）
```

### 4. 依存関係の変更
**Before**:
```json
{
  "dependencies": {
    "node": ">=18.0.0",
    "claude-code-cli": "^1.1.0"
  }
}
```

**After**:
```json
{
  "dependencies": {
    "gh": ">=2.40.0",
    "gh-copilot-extension": ">=1.0.0"
  }
}
```

---

## 🐛 修正されたバグ

### 1. tmux ペイン番号不整合（cmd_002）
**症状**:
- ドキュメント記載: `multiagent:0.0`（家老）
- 実際の構成: `multiagent:1.1`（家老）
- スクリプトが間違ったペインを指定

**修正**: 14ファイル一括修正で完全解消

**検証**:
```bash
grep -r "multiagent:0\." --include="*.md" --include="*.yaml" --include="*.sh"
# 結果: 0件（完全除去確認）
```

### 2. send-keys でメッセージが送信されない（cmd_006）
**症状**:
- メッセージが入力欄に残る
- Enterが押されない
- 0.2秒の待機では不足

**修正**:
- sleep 0.2 → sleep 1.0 に延長
- Copilot CLI の入力処理時間を確保

**検証**: 10回連続送信で成功率100%

### 3. MCP非対応の誤報（cmd_016）
**誤報内容**:
- 足軽1が「Copilot CLI は MCP 非対応」と報告
- ToolSearch ツールが見つからない

**原因**:
- ToolSearch という名前のツールは存在しない
- MCP は `/mcp` コマンドで管理（ツール関数ではない）
- サーバーベースモデルと個別ツールの概念混同

**真実**:
- ✅ Copilot CLI は MCP 完全対応
- ✅ `/mcp show` で設定確認
- ✅ `~/.copilot/mcp-config.json` が存在

**対策**: 経典（copilot-cli-reference.md）作成で再発防止

### 4. dashboard.md の同時書き込み競合
**症状**:
- 複数エージェントが同時に dashboard.md を更新
- 内容が上書きされる

**修正**:
- dashboard.md 更新は家老のみに制限
- 足軽・浪人は報告YAMLに書くのみ

---

## 📚 ドキュメント更新

### 1. 指示書の統一（instructions/*.md）
**更新内容**:
- ✅ バージョン表記を v4.1 に統一
- ✅ 禁止事項の明確化
- ✅ 必読資料リスト追加（required_reading）
- ✅ コンパクション後の復帰手順明記

**更新ファイル**:
- instructions/shogun.md
- instructions/karo.md
- instructions/ashigaru.md

### 2. アーキテクチャドキュメント（docs/architecture_v3.0.md）
**新規作成**:
- v1.0 → v2.0 → v3.0 の変遷
- ハイブリッド方式の詳細
- 足軽と浪人の使い分け
- フォールバック機構の説明

### 3. README.md / README_ja.md の全面改訂（cmd_010）
**主な変更**:
- タイトル: "Multi-Agent Orchestration System for Claude Code"  
  → "GitHub Copilot CLI Multi-Agent Framework"
- 依存関係: Node.js + Claude Code → GitHub CLI + Copilot
- ハイブリッド方式（足軽 + 浪人）の説明追加
- v4.1 改善点（二重send-keys）の記載
- MCPセットアップ手順を Copilot CLI 仕様に更新
- バッジ更新（Claude Code → GitHub Copilot）

**修正箇所**: 英語版13箇所、日本語版13箇所

### 4. 経典（copilot-cli-reference.md）の作成（cmd_017）
**新規作成**: 28KB、約2800語の詳細リファレンス

**主要セクション**:
1. 基本情報
2. MCP対応状況
3. 利用可能なツール
4. tmux統合
5. 設定ファイル
6. 問題解決
7. ベストプラクティス
8. よくある誤解と真実（10項目）
9. 付録（コマンド一覧、環境変数、モデル一覧）
10. まとめ

**よくある誤解の例**:
- ❌ 誤: ToolSearch ツールで検索  
  ✅ 正: `/mcp` コマンドで管理
- ❌ 誤: MCP非対応  
  ✅ 正: 完全対応（公式ドキュメント確認済み）
- ❌ 誤: send-keys 1回で送信  
  ✅ 正: 2回に分ける（メッセージ + Enter）
- ❌ 誤: C-m で改行  
  ✅ 正: Enter キーワード使用

### 5. 必読資料リスト（context/required-reading.md）
**新規作成**: 11KB、全エージェント向け

**コンパクション後の復帰手順**:
1. 役割確認（shogun / karo / ashigaru / ronin）
2. COPILOT.md を読む
3. 自分の指示書を読む（instructions/*.md）
4. 経典を参照（copilot-cli-reference.md）
5. dashboard.md で現状把握
6. タスクYAML確認

**よくある失敗パターン**:
- コンパクション後に役割を忘れる
- 禁止事項を忘れて誤動作
- send-keys の誤用
- MCP対応状況の誤解

### 6. MCP セットアップガイド（docs/mcp-setup-guide.md）
**既存ドキュメント**: ronin_003 による作成済み

**内容**:
- MCP対応状況の詳細
- 設定ファイルのフォーマット
- 各MCPサーバーの説明
- トラブルシューティング
- 推奨設定（multi-agent-shogun用）

---

## 🔄 マイグレーション手順

### 前提条件
```bash
# 1. GitHub CLI インストール
# Ubuntu/Debian
sudo apt install gh

# macOS
brew install gh

# 2. GitHub CLI 認証
gh auth login

# 3. Copilot CLI 拡張インストール
gh extension install github/gh-copilot

# 4. 動作確認
gh copilot --version
```

### Claude Code からの移行

#### Step 1: MCP 設定の移行
```bash
# 1. Claude Code の設定を確認
cat ~/.config/claude/mcp-config.json

# 2. Copilot CLI 用にコピー
mkdir -p ~/.copilot
cp ~/.config/claude/mcp-config.json ~/.copilot/mcp-config.json

# 3. 環境変数設定（必要に応じて）
export NOTION_API_KEY="secret_xxxxx"
echo 'export NOTION_API_KEY="secret_xxxxx"' >> ~/.bashrc
```

#### Step 2: tmux セッションの再作成
```bash
# 1. 既存セッションの確認
tmux ls

# 2. 旧セッションの削除（任意）
tmux kill-session -t shogun
tmux kill-session -t multiagent

# 3. 新セッションの作成
./shutsujin_departure.sh
```

#### Step 3: 動作確認
```bash
# 1. tmux セッションに接続
tmux attach -t shogun

# 2. 将軍ペインでコマンド実行
gh copilot

# 3. MCP 設定確認
# Copilot CLI 内で:
/mcp show

# 4. 家老ペインに移動
tmux select-pane -t multiagent:1.1

# 5. タスク実行テスト
# （詳細は README.md を参照）
```

### 既存プロジェクトの対応

#### config/projects.yaml の更新
変更不要（YAMLフォーマットは互換性あり）

#### スキルの動作確認
```bash
# 各スキルが Copilot CLI で動作するか確認
ls skills/*/README.md

# 必要に応じてスキル内のコマンドを更新
# （例: claude → gh copilot）
```

---

## ⚠️ 既知の問題

### 1. send-keys では自動実行されない（仕様）
**現象**:
```bash
tmux send-keys -t multiagent:1.2 "タスク実行コマンド"
# ↑ 入力欄に表示されるが、自動実行されない
```

**理由**: GitHub Copilot CLI は対話型UIのため、自動実行に非対応

**対策**: v3.0 のハイブリッド方式を採用
- 足軽: 監視・通知用途（手動実行前提）
- 浪人: 確実な自動実行（task ツール）

### 2. 足軽ペインは監視・通知用途に限定
**制限**:
- 足軽ペインでの自動タスク実行は不可
- send-keys で起こして、人間が確認する用途

**推奨**:
- 自動実行が必要なタスク → 浪人召喚（task ツール）
- 監視・進捗確認 → 足軽ペイン

### 3. MCP サーバーの起動遅延
**現象**:
- 初回起動時に MCP サーバーの起動に時間がかかる

**対策**:
- 遅延ロード方式（必要なときだけ起動）
- 起動後はキャッシュされる

### 4. Notion API キーの環境変数設定が必須
**エラー例**:
```
Error: NOTION_API_KEY is not set
```

**対策**:
```bash
export NOTION_API_KEY="secret_xxxxx"
echo 'export NOTION_API_KEY="secret_xxxxx"' >> ~/.bashrc
source ~/.bashrc
```

---

## 🎯 次バージョン予定

### v4.2 (予定)
- [ ] 操作マニュアルの充実
  - 初心者向けチュートリアル
  - ビデオガイド
- [ ] スキル管理システムの強化
  - スキル検索機能
  - スキルのバージョン管理
- [ ] MCP 連携の拡張
  - Slack MCP 統合
  - Jira MCP 統合
- [ ] パフォーマンス改善
  - 足軽の応答時間短縮
  - 浪人召喚の最適化

### v5.0 (構想)
- [ ] Web UI の提供
  - リアルタイムダッシュボード
  - タスク管理画面
- [ ] クラウド連携
  - GitHub Actions 統合
  - CI/CD パイプライン
- [ ] マルチユーザー対応
  - チーム共有機能
  - 権限管理

---

## 📊 統計情報

### 開発期間
- 開始: 2026-01-27
- リリース: 2026-01-29
- 期間: 3日間

### 変更統計
| 項目 | 数値 |
|-----|------|
| 修正ファイル数 | 14 |
| 新規ドキュメント | 5 |
| 更新ドキュメント | 8 |
| コードネーム変更 | 10箇所 |
| バージョン統一 | 全ファイル |
| 浪人タスク実行 | 8回 |

### タスク履歴
- cmd_001: システム調査
- cmd_002: ペイン番号修正（14ファイル）
- cmd_003: 動作検証
- cmd_005: ドキュメント整備
- cmd_006: send-keys バグ修正
- cmd_008: デモタスク実行
- cmd_010: README 全面改訂
- cmd_013: MCP 設定調査
- cmd_016: MCP 検証（誤報訂正）
- cmd_017: 経典作成

---

## 🙏 謝辞

### 技術スタック
- **GitHub Copilot CLI**: AIアシスタント基盤
- **tmux**: セッション管理
- **YAML**: 設定・通信フォーマット
- **Bash**: スクリプト実装
- **MCP**: 拡張機能連携

### コミュニティ
- GitHub Copilot CLI 開発チーム
- Model Context Protocol コミュニティ
- tmux 開発チーム

---

## 📝 参考資料

### 公式ドキュメント
- [GitHub Copilot CLI](https://gh.io/copilot-cli)
- [Model Context Protocol](https://modelcontextprotocol.io/)
- [MCP Registry](https://registry.modelcontextprotocol.io/)
- [tmux Documentation](https://github.com/tmux/tmux/wiki)

### プロジェクト内ドキュメント
- [docs/architecture_v3.0.md](architecture_v3.0.md) - アーキテクチャ詳細
- [docs/copilot-cli-reference.md](copilot-cli-reference.md) - Copilot CLI 経典
- [docs/mcp-setup-guide.md](mcp-setup-guide.md) - MCP セットアップ
- [context/required-reading.md](../context/required-reading.md) - 必読資料
- [README.md](../README.md) - システム概要
- [README_ja.md](../README_ja.md) - システム概要（日本語）

### タスク報告
- queue/reports/ronin_001_report.yaml - システム情報確認
- queue/reports/ronin_002_report.yaml - README 改訂
- queue/reports/ronin_003_report.yaml - MCP 調査
- queue/reports/ronin_005_report.yaml - MCP 検証
- queue/reports/ronin_006_report.yaml - 経典作成
- queue/reports/ronin_fix_panes_report.yaml - ペイン番号修正
- queue/reports/cmd_006_bugfix_report.yaml - send-keys 修正

---

## 📄 ライセンス

MIT License - 詳細は [LICENSE](../LICENSE) を参照

---

**任務完了でござる！**

v3.0.0 (v4.1) は、Claude Code から GitHub Copilot CLI への完全移植を達成し、
ハイブリッドアーキテクチャによる効率的かつ確実なマルチエージェント開発基盤を提供します。

---

*Generated by: multi-agent-shogun development team*  
*Release Date: 2026-01-29*
