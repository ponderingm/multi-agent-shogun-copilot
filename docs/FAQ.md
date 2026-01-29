# FAQ - よくある質問

multi-agent-shogunシステムに関するよくある質問と回答集

---

## 📋 基本概念

### Q1: 将軍・家老・足軽の違いは？

**A:** 階層型マルチエージェントシステムの役割分担です。

| 役割 | tmuxペイン | 主な責務 |
|------|-----------|---------|
| **将軍（Shogun）** | `shogun:0` | プロジェクト統括。人間からの指示を受け、家老に委譲する。自分では作業しない。 |
| **家老（Karo）** | `multiagent:1.1` | タスク管理・実行統括。将軍からの指示を分解し、足軽/浪人に割り当て、進捗を管理。 |
| **足軽（Ashigaru）** | `multiagent:1.2-9` | 常駐実働部隊（8名）。実際のタスクを並列実行。メインの作業部隊。 |
| **浪人（Ronin）** | （task ツール） | 一時傭兵。足軽が無応答の場合や複雑タスクで動的召喚される。 |

**指揮系統**: 人間 → 将軍 → 家老 → 足軽/浪人

---

### Q2: RoninとAshigaruの違いは？

**A:** 常駐vs動的召喚、応答性、API消費の違いがあります。

| 項目 | 足軽（Ashigaru） | 浪人（Ronin） |
|------|------------------|---------------|
| **存在形態** | 常駐（tmux multiagent:1.2-9） | 一時召喚（task ツール） |
| **通信方法** | YAML + send-keys | task ツール（同期） |
| **応答性** | send-keys 依存（不確実） | 確実（同期実行） |
| **API消費** | 常時消費 | 召喚時のみ |
| **並列数** | 最大8人 | 無制限 |
| **視覚性** | tmux で見える | 見えない（内部処理） |
| **優先度** | 高（メイン部隊） | 中（フォールバック） |

**使い分け**:
- 通常のタスク → 足軽（API節約）
- 足軽が無応答（60秒） → 浪人にフォールバック
- 複雑タスク（5+分割） → 浪人並列召喚
- 足軽全員埋まっている → 浪人召喚

---

### Q3: ask_userが使えないのはなぜ？

**A:** 足軽・家老のペインから人間（殿）には直接届かないため禁止されています。

**理由**:
- 足軽・家老は `multiagent` セッション内
- 殿は `shogun` セッションで作業
- 異なるセッション間では `ask_user` が機能しない

**代替方法**:
1. 確認事項を `dashboard.md` の「🚨 要対応」セクションに記載
2. 殿が `dashboard.md` を確認して判断
3. 将軍を通じて指示を出す

**承認不要な作業**（即座実行可）:
- ドキュメント編集（README, docs/, instructions/）
- スクリプト改善（バグ修正、リファクタリング）
- YAMLファイル編集（queue/, status/）
- 検証・テスト

**要確認な作業**（dashboard.md に記載）:
- 破壊的変更（ファイル削除、機能削除）
- システム全体に影響する変更
- 著作権問題のある操作
- 技術選択の判断

---

## 🔧 技術詳細

### Q4: tmuxペイン番号の命名規則は？

**A:** `セッション名:ウィンドウ番号.ペイン番号` の形式です。

**shogunセッション**:
- `shogun:0` - 将軍（唯一のペイン）

**multiagentセッション**:
- `multiagent:1.1` - 家老
- `multiagent:1.2` - 足軽1
- `multiagent:1.3` - 足軽2
- `multiagent:1.4` - 足軽3
- `multiagent:1.5` - 足軽4
- `multiagent:1.6` - 足軽5
- `multiagent:1.7` - 足軽6
- `multiagent:1.8` - 足軽7
- `multiagent:1.9` - 足軽8

**注意**: ペイン番号は0始まりではなく1始まり。

**確認コマンド**:
```bash
# 全ペイン一覧
tmux list-panes -t multiagent

# 特定ペイン確認
tmux list-panes -t multiagent:1.1
```

---

### Q5: YAMLファイルの書き方は？

**A:** システム共通のルールがあります。詳細は `docs/yaml-format-guide.md` を参照。

**基本原則**:
- **フィールド名**: スネークケース（`task_id`, `created_files`）
- **タイムスタンプ**: ISO8601形式（`2026-01-29T15:48:16`）
- **ステータス**: 小文字（`done`, `in_progress`, `failed`）
- **優先度**: 4段階（`critical` | `high` | `normal` | `low`）

**タスク割当の例**:
```yaml
task_id: subtask_003
assigned_to: ashigaru2
timestamp: "2026-01-29T15:30:00"
status: assigned
priority: high
mission: |
  docs/USER_GUIDE.md を作成せよ。
  【作成内容】
  - 初回セットアップ手順
  - 基本的な指示の出し方
target_path: docs/USER_GUIDE.md
```

**報告書の例**:
```yaml
worker_id: ashigaru2
task_id: subtask_003
timestamp: "2026-01-29T16:00:00"
status: done
result:
  summary: "USER_GUIDE.md 作成完了"
  created_files:
    - docs/USER_GUIDE.md
skill_candidate:
  found: false
  reason: "単発タスク、スキル化不要"
```

**必須事項**:
- `skill_candidate` は必ず記入（スキル化候補の有無を判断）
- タイムスタンプは `date "+%Y-%m-%dT%H:%M:%S"` で取得
- 自分で推測しない

---

### Q6: スキル化とは？

**A:** 繰り返し実行するタスクをコマンド化して再利用可能にすることです。

**スキル化のメリット**:
- 同じ作業を何度も説明しなくて済む
- 品質が安定する
- 実行時間が短縮される

**スキル化の流れ**:
1. 足軽がタスク実行中に汎用パターンを発見
2. 報告書の `skill_candidate` に記載
3. 家老が `dashboard.md` に集約
4. 将軍がスキル設計書を作成
5. 殿が承認
6. 家老がスキルファイルを作成

**判断基準**:
| 基準 | 該当したら提案 |
|------|---------------|
| 他プロジェクトでも使えそう | ✅ |
| 同じパターンを2回以上実行 | ✅ |
| 他の足軽にも有用 | ✅ |
| 手順や知識が必要な作業 | ✅ |

**スキルの保存先**:
- グローバルスキル: `~/.copilot/skills/shogun-generated/`（全プロジェクト共有）
- ローカルスキル: `skills/`（このプロジェクト専用）

**例**:
- `readme-improver`: README.mdを初心者向けに改善
- `wbs-auto-filler`: WBSの担当者・期間を自動で埋める
- `test-report-generator`: テスト結果から報告書を自動生成

---

### Q7: MCPツールの使い方は？

**A:** MCP（Model Context Protocol）ツールは遅延ロード方式です。使用前に必ず `ToolSearch` で検索してください。

**導入済みMCPサーバー**:
- **memory**: 知識グラフベースの永続記憶
- **notion**: Notion公式MCPサーバー
- **playwright**: ブラウザ自動化・E2Eテスト
- **sequential-thinking**: 逐次思考フレームワーク

**使用手順**:
```bash
# 1. ツールを検索してロード
ToolSearch("select:mcp__memory__read_graph")

# 2. ツールを使用
mcp__memory__read_graph()

# 3. 他の操作（例：エンティティ作成）
ToolSearch("select:mcp__memory__create_entities")
mcp__memory__create_entities(entities=[
  {"name": "殿", "entityType": "user", "observations": ["シンプル好き"]}
])
```

**注意**:
- **ツール名がない場合は使用不可** - まず `ToolSearch` で検索
- 設定ファイル: `~/.copilot/mcp-config.json`
- 絶対パスを使用（相対パスは不可）

**Memory MCPの使い方**:
- セッション開始時に必ず読み込む（`mcp__memory__read_graph()`）
- 殿の好み・重要な意思決定を記憶
- 一時的なタスク詳細は記憶しない（YAMLに書く）

詳細: `docs/mcp-setup-guide.md`

---

## 🚨 トラブルシューティング

### Q8: トラブルシューティング方法は？

**A:** よくある問題と解決策をまとめています。詳細は `docs/troubleshooting.md` を参照。

#### 🔴 メッセージが送信されない

**原因**: send-keys のタイミング問題

**解決**:
```bash
# ✅ スクリプト使用（推奨）
bash scripts/notify_karo.sh "メッセージ"

# または手動で2回の C-m + 待機
tmux send-keys -t multiagent:1.1 'メッセージ' C-m && sleep 0.2 && tmux send-keys -t multiagent:1.1 C-m
```

**動作の詳細**:
- 1回目の C-m: テキストを入力欄に入れる
- 0.2秒待機: Copilot CLI の入力処理を待つ
- 2回目の C-m: 入力を確定してメッセージを送信

#### 🔴 足軽が応答しない

**原因**: send-keys では自動実行されない（仕様）

**解決**: 60秒のタイムアウト後、家老が浪人（task ツール）にフォールバック

**確認方法**:
```bash
# 足軽のペインを確認
tmux capture-pane -t multiagent:1.2 -p | tail -20

# キューが溜まっているか確認
cat queue/tasks/ashigaru1.yaml
```

#### 🔴 tmuxセッションが見つからない

**確認**:
```bash
tmux list-sessions
```

**再作成**:
```bash
cd ~/multi-agent-shogun
./shutsujin_departure.sh
```

#### 🔴 MCPツールが動かない

**原因**: 遅延ロード方式のため、使用前にロード必要

**解決**:
```bash
# 間違い
mcp__memory__read_graph()  # ← エラー

# 正しい
ToolSearch("select:mcp__memory__read_graph")
mcp__memory__read_graph()  # ← 成功
```

**設定確認**:
```bash
cat ~/.copilot/mcp-config.json
```

---

## 📚 ワークフロー

### Q9: 日常的な使い方は？

**A:** セットアップ後の日常的な使用フローです。

**1. 起動**:
```bash
cd ~/multi-agent-shogun
./shutsujin_departure.sh
```

これで将軍・家老・足軽（全10エージェント）が起動します。

**2. 将軍に接続**:
```bash
tmux attach-session -t shogun
```

**3. 指示を出す**:
```
あなた: 「TypeScriptプロジェクトのWBSを作成せよ」
```

将軍が:
1. YAMLファイルに記録
2. 家老に通知（send-keys）
3. 即座に終了（次の指示を受付可能に）

**4. 進捗確認**:
```bash
# 別のターミナルで
cat dashboard.md
```

または VS Code で `dashboard.md` を開いておく。

**5. 完了報告**:
家老が `dashboard.md` を更新し、将軍が殿に報告します。

**6. 終了**:
```bash
# shogunセッション内で
exit

# または全セッション終了
tmux kill-session -t shogun
tmux kill-session -t multiagent
```

---

### Q10: コンパクション後に何をすべき？

**A:** コンパクション（コンテキスト圧縮）後は、作業前に以下を必ず実行してください。

**1. 自分のペイン名を確認**:
```bash
tmux display-message -p '#W'
```

**2. 対応する instructions を読む**:
- 将軍 → `instructions/shogun.md`
- 家老 → `instructions/karo.md`
- 足軽 → `instructions/ashigaru.md`

**3. 禁止事項を確認**:
各エージェントには `forbidden_actions` があります。

**例（将軍の禁止事項）**:
- 自分でタスクを実行（家老に委譲せよ）
- 家老を通さずに足軽に直接指示
- task ツールの使用（send-keys を使え）
- ポーリング（API代金の無駄）
- コンテキストを読まずに作業開始

**4. 現在のタスクを確認**:
- 将軍: `dashboard.md`
- 家老: `queue/shogun_to_karo.yaml`
- 足軽: `queue/tasks/ashigaru{N}.yaml`

**5. 作業開始**:
summaryの「次のステップ」を見てすぐ作業してはいけません。
まず自分が誰かを確認し、禁止事項を理解してから作業してください。

---

### Q11: dashboard.mdの更新は誰の責任？

**A:** 家老（Karo）の責任です。

**更新禁止者**:
- 将軍（読み取りのみ）
- 足軽（読み取りのみ）
- 浪人（読み取りのみ）

**理由**:
- **単一責任**: 一人が更新することで競合を防ぐ
- **情報ハブ**: 家老が全報告を受け、全体像を把握
- **品質保証**: 全更新が一つのゲートを通る

**家老の更新内容**:
- タスク進捗状況
- 完了報告
- エラー・ブロック事項
- スキル化候補
- 要対応事項（殿の確認が必要なもの）

---

### Q12: スクリーンショットの確認方法は？

**A:** `config/settings.yaml` で設定したパスを参照します。

**設定例**:
```yaml
paths:
  screenshot:
    windows: "C:\\Users\\{{USERNAME}}\\Pictures\\Screenshots"
    wsl: "/mnt/c/Users/{{USERNAME}}/Pictures/Screenshots"
```

**使用方法**:
```bash
# 最新のスクリーンショットを表示
ls -lt /mnt/c/Users/PC-311/Pictures/Screenshots | head -5

# 最新1枚を確認
view /mnt/c/Users/PC-311/Pictures/Screenshots/$(ls -t /mnt/c/Users/PC-311/Pictures/Screenshots | head -1)
```

**将軍への指示例**:
```
あなた: 「最新のスクリーンショットを見て、エラーを解決せよ」
```

将軍が設定パスを確認し、家老・足軽に指示します。

**Windows Tip**: `Win + Shift + S` でスクリーンショット撮影

---

### Q13: send-keys で Enter が使えないのはなぜ？

**A:** tmux の `send-keys` では `C-m`（Control+M、キャリッジリターン）を使います。

**間違い**:
```bash
# ❌ Enter は動かない
tmux send-keys -t multiagent:1.1 'メッセージ' Enter
```

**正しい**:
```bash
# ✅ C-m を使う
tmux send-keys -t multiagent:1.1 'メッセージ' C-m
```

**GitHub Copilot CLI 用の正しい方法**:
```bash
# スクリプト使用（最推奨）
bash scripts/notify_karo.sh "メッセージ"

# または手動で
tmux send-keys -t multiagent:1.1 'メッセージ' C-m && sleep 0.2 && tmux send-keys -t multiagent:1.1 C-m
```

**理由**:
- Copilot CLI は専用の入力インターフェース
- 1回目の C-m: 入力欄にテキストを入れる
- 0.2秒待機: 入力処理を待つ
- 2回目の C-m: 入力を確定してメッセージを送信

---

## 🎯 上級者向け

### Q14: タイムスタンプはどう取得する？

**A:** 必ず `date` コマンドで取得してください。自分で推測してはいけません。

**YAML用（ISO 8601形式）**:
```bash
date "+%Y-%m-%dT%H:%M:%S"
# 出力例: 2026-01-29T15:48:16
```

**dashboard.md用（時刻のみ）**:
```bash
date "+%Y-%m-%d %H:%M"
# 出力例: 2026-01-29 15:48
```

**理由**: システムのローカルタイムを使用することで、ユーザーのタイムゾーンに依存した正しい時刻が取得できる。

**禁止行為**: 自分で現在時刻を推測する（必ず `date` コマンドを使用）

---

### Q15: Memory MCPで何を記憶すべき？

**A:** プロジェクト横断の知見や殿の好みを記憶します。

**記憶すべきもの**:
- 殿の好み: 「シンプル好き」「過剰機能嫌い」
- 重要な意思決定: 「YAML Front Matter採用の理由」
- プロジェクト横断の知見: 「この手法がうまくいった」
- 解決した問題: 「このバグの原因と解決法」

**記憶しないもの**:
- 一時的なタスク詳細（YAMLに書く）
- ファイルの中身（読めば分かる）
- 進行中タスクの詳細（dashboard.mdに書く）

**記憶のタイミング**:
| タイミング | 例 | アクション |
|------------|-----|-----------|
| 殿が好みを表明 | 「シンプルがいい」「これ嫌い」 | add_observations |
| 重要な意思決定 | 「この方式採用」「この機能不要」 | create_entities |
| 問題が解決 | 「原因はこれだった」 | add_observations |
| 殿が「覚えて」と言った | 明示的な指示 | create_entities |

**使用例**:
```bash
# セッション開始時（必須）
ToolSearch("select:mcp__memory__read_graph")
mcp__memory__read_graph()

# 新規記憶
ToolSearch("select:mcp__memory__create_entities")
mcp__memory__create_entities(entities=[
  {"name": "殿", "entityType": "user", "observations": ["シンプル好き"]}
])

# 既存記憶に追加
ToolSearch("select:mcp__memory__add_observations")
mcp__memory__add_observations(observations=[
  {"entityName": "殿", "contents": ["新しい好み"]}
])
```

---

## 📖 関連ドキュメント

より詳細な情報は以下のドキュメントを参照してください：

- **README.md**: システム概要・クイックスタート
- **COPILOT.md**: プロジェクトコンテキスト
- **instructions/shogun.md**: 将軍の指示書
- **instructions/karo.md**: 家老の指示書
- **instructions/ashigaru.md**: 足軽の指示書
- **docs/architecture_v3.0.md**: システムアーキテクチャ
- **docs/yaml-format-guide.md**: YAML書式ガイド
- **docs/troubleshooting.md**: トラブルシューティング
- **docs/mcp-setup-guide.md**: MCPセットアップガイド
- **docs/operation-manual.md**: 運用マニュアル

---

## 🤝 サポート

質問や問題がある場合：
1. このFAQを確認
2. `docs/troubleshooting.md` を確認
3. 関連ドキュメントを確認
4. GitHub Issuesで質問

---

**Version**: 1.0.0  
**Last Updated**: 2026-01-29  
**Maintained by**: multi-agent-shogun project
