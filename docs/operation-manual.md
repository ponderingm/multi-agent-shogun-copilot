# multi-agent-shogun 操作マニュアル

実際の運用で使用する手順書

> **Version**: 3.0.0 (サブエージェント方式)  
> **Last Updated**: 2026-01-28

---

## 🎯 基本操作フロー

### 将軍（Shogun）の操作

```bash
# 1. queue/shogun_to_karo.yaml に指示を記載
vim queue/shogun_to_karo.yaml

# 2. 家老に通知
bash scripts/notify_karo.sh

# 3. dashboard.md で進捗確認
tail -f dashboard.md
```

**将軍の責務:**
- 殿からの指示を受け、プロジェクト全体を統括
- queue/shogun_to_karo.yaml に指示を記載し、家老に伝達
- dashboard.md で進捗を確認
- スキル化候補を承認し、スキル設計書を作成
- **重要**: 家老を介さず足軽に直接指示してはならぬ

### 家老（Karo）の操作

**タスク受領:**
1. queue/shogun_to_karo.yaml を確認
2. タスクを分解・優先順位付け
3. 浪人（ronin）を task ツールで召喚

**浪人召喚（サブエージェント起動）:**
```yaml
# task ツールで浪人を起動
agent_type: "general-purpose"
description: "タスク名（4-5語）"
prompt: |
  以下のタスクを実行せよ：
  - タスク詳細
  - 完了報告は queue/reports/roninX_report.yaml に保存
```

**進捗管理:**
- dashboard.md をリアルタイム更新
- 浪人の報告を集約
- スキル化候補を dashboard.md に記載

**家老の責務:**
- タスク分解と浪人召喚
- dashboard.md の更新（将軍の代わりに）
- 報告の集約と整理
- 浪人の作業状況監視

### 足軽（Ashigaru）の操作

**v3.0 では足軽は tmux ペインではなく、家老が task ツールで起動するサブエージェント（浪人）である。**

**タスク実行:**
1. 割り当てられたタスクを実行
2. 作業ログを記録
3. 完了報告を queue/reports/roninX_report.yaml に保存

**報告書作成:**
```yaml
ronin_id: "ronin1"
task_id: "cmd_20260128_001"
status: "completed"  # completed / failed / partial
summary: "タスクの要約"
details: |
  詳細な作業内容
skill_candidate:
  - name: "スキル名"
    description: "スキルの説明"
    rationale: "スキル化すべき理由"
```

---

## 📋 ファイル操作

### 指示ファイル

#### queue/shogun_to_karo.yaml
**用途**: 将軍から家老への指示

```yaml
command_id: "cmd_20260128_001"
timestamp: "2026-01-28T10:00:00+09:00"
priority: "high"  # high / medium / low
instructions: |
  殿からの指示内容
target_project: "project_name"
expected_outcome: "期待する成果"
deadline: "2026-01-28T18:00:00+09:00"
```

**記載ルール:**
- command_id は `cmd_YYYYMMDD_NNN` 形式
- priority は必ず設定
- expected_outcome を明確に記載

#### queue/tasks/ashigaru{N}.yaml
**用途**: 家老から足軽への割当（v3.0 では参考用）

```yaml
task_id: "task_001"
assigned_to: "ashigaru1"
command: "実行するコマンド"
description: "タスクの説明"
priority: "medium"
status: "pending"
```

**注意**: v3.0 では task ツール（サブエージェント）を使用するため、このファイルは参考用。

### 報告ファイル

#### queue/reports/ashigaru{N}_report.yaml
**用途**: 足軽から家老への報告（v3.0 では ronin{N}_report.yaml）

```yaml
ronin_id: "ronin1"
task_id: "cmd_20260128_001"
status: "completed"
summary: "タスク完了。ドキュメント3件作成。"
details: |
  - docs/architecture.md 作成
  - docs/protocol.md 作成
  - docs/operation-manual.md 作成
skill_candidate:
  - name: "ドキュメント自動生成"
    description: "テンプレートから技術文書を自動生成"
    rationale: "同様のタスクが頻繁に発生するため"
execution_time: "5 minutes"
timestamp: "2026-01-28T10:30:00+09:00"
```

**必須フィールド:**
- ronin_id: 浪人の識別子
- task_id: タスクID（command_id と対応）
- status: 完了状態
- summary: 簡潔な要約
- skill_candidate: スキル化候補（必須）

#### dashboard.md
**用途**: 家老から殿への報告

**セクション構成:**
- 🚨 **要対応**: 殿の判断が必要な事項（最重要）
- 🔄 **進行中**: 実行中のタスク
- ✅ **本日の戦果**: 完了タスク
- 🎯 **スキル化候補**: 承認待ち
- 📊 **浪人稼働状況**: サブエージェントの状態

**更新ルール:**
- 家老が更新（将軍は読むのみ）
- リアルタイムで状態を反映
- 殿の判断事項は必ず「🚨 要対応」に記載

---

## 🔧 スクリプト使用方法

### notify_karo.sh

**用途**: 将軍が家老に通知を送る

```bash
# デフォルトメッセージ（「指示あり」）
bash scripts/notify_karo.sh

# カスタムメッセージ
bash scripts/notify_karo.sh "緊急指示あり"
bash scripts/notify_karo.sh "新規プロジェクト追加"
```

**動作:**
1. multiagent:0.0（家老ペイン）に Enter キーを送信
2. 家老が queue/shogun_to_karo.yaml をチェック
3. タスク実行開始

**注意:**
- 送信後、家老が応答するまで待機
- 連続送信は避ける（処理中の家老に負荷）

### notify_ashigaru.sh

**用途**: 家老が足軽に通知を送る（v3.0 では非推奨）

```bash
# 足軽1に通知
bash scripts/notify_ashigaru.sh 1

# 足軽3にカスタムメッセージ
bash scripts/notify_ashigaru.sh 3 "任務完了を報告せよ"
```

**v3.0 の変更:**
- 足軽は tmux ペインではなく、task ツールで起動
- このスクリプトは互換性維持のため残置
- 実際には task ツールの結果を自動取得

### その他のスクリプト

#### scripts/launch_agents.sh
全エージェントを一括起動

```bash
bash scripts/launch_agents.sh
```

#### scripts/cleanup.sh
キューとログをクリーンアップ

```bash
# 確認付き
bash scripts/cleanup.sh

# 強制実行
bash scripts/cleanup.sh --force
```

---

## 🚨 緊急時対応

### 家老が応答しない

**症状:**
- notify_karo.sh を実行しても反応なし
- dashboard.md が更新されない

**対処法:**

1. **tmux ペインの状態確認**
```bash
tmux capture-pane -t multiagent:0.0 -p | tail -20
```
- "thinking", "Effecting…" 表示中 → 処理中のため待機
- エラーメッセージ → ログ確認

2. **ログ確認**
```bash
tail -50 logs/karo_activity.log
```

3. **手動でタスク実行**
```bash
# 家老ペインに接続
tmux attach -t multiagent
tmux select-pane -t 0

# 手動でコマンド入力
```

4. **家老の再起動**
```bash
# 家老ペインを再起動
tmux kill-pane -t multiagent:0.0
bash scripts/launch_agents.sh karo
```

### 足軽が応答しない（v3.0）

**症状:**
- task ツール（サブエージェント）がタイムアウト
- ronin{N}_report.yaml が生成されない

**対処法:**

1. **タイムアウト設定確認**
- デフォルト: 60秒
- 長時間タスクは initial_wait を延長

2. **浪人（ronin）のフォールバック**
```yaml
# 別の浪人を召喚
agent_type: "general-purpose"
description: "タスク再実行"
prompt: |
  前回の浪人が失敗したタスクを実行せよ：
  ...
```

3. **手動実行**
- 家老が直接実行（小規模タスクのみ）

### ログが肥大化

**症状:**
- logs/ ディレクトリが数GB
- パフォーマンス低下

**対処法:**

1. **古いログを削除**
```bash
# 7日以前のログを削除
find logs/ -name "*.log" -mtime +7 -delete
```

2. **ログローテーション設定**
```bash
# config/settings.yaml で設定
log_rotation:
  enabled: true
  max_size: "100MB"
  max_files: 10
```

### キューファイルの競合

**症状:**
- YAML読み込みエラー
- タスクの重複実行

**対処法:**

1. **ファイルロック確認**
```bash
lsof queue/*.yaml
```

2. **競合ファイルを削除**
```bash
rm queue/*.yaml.lock
```

3. **キューをリセット**
```bash
bash scripts/cleanup.sh --force
```

---

## 📊 進捗確認

### dashboard.md の見方

#### 🚨 要対応
**最重要セクション**: 殿の判断が必要な事項

```markdown
## 🚨 要対応

### スキル化候補承認待ち
- [cmd_001] ドキュメント自動生成スキル
- [cmd_002] API自動テストスキル

### 技術選択
- [cmd_003] データベース選定（PostgreSQL vs MySQL）

### 著作権確認
- [cmd_004] ライブラリXの使用可否
```

**対応方法:**
- 殿が判断し、将軍に指示
- 承認 → 将軍がスキル設計書作成
- 却下 → 家老に理由を伝達

#### 🔄 進行中
実行中のタスク一覧

```markdown
## 🔄 進行中

- [ronin1] ドキュメント作成（残り2件）
- [ronin2] APIテスト実装（70%完了）
- [ronin3] データベース設計レビュー
```

#### ✅ 本日の戦果
完了したタスク

```markdown
## ✅ 本日の戦果

- [cmd_001] ✅ アーキテクチャ設計書作成
- [cmd_002] ✅ 通信プロトコル仕様書作成
- [cmd_003] ✅ 操作マニュアル作成
```

#### 🎯 スキル化候補
スキル化を検討すべきタスク

```markdown
## 🎯 スキル化候補

### ドキュメント自動生成
- **提案者**: ronin1
- **理由**: 同様のタスクが頻繁に発生
- **効果**: 作業時間を50%削減

### API自動テスト
- **提案者**: ronin2
- **理由**: 毎回同じパターンをテスト
- **効果**: テストカバレッジ向上
```

#### 📊 浪人稼働状況
サブエージェントの状態（v3.0）

```markdown
## 📊 浪人稼働状況

- ronin1: 完了（5分前）
- ronin2: 実行中（残り10分）
- ronin3: 待機中
```

### ログ確認

#### リアルタイム監視

```bash
# 家老の活動ログ
tail -f logs/karo_activity.log

# 全体ログ
tail -f logs/system.log

# エラーログのみ
tail -f logs/system.log | grep ERROR
```

#### 最新N件を表示

```bash
# 最新10件
tail -10 logs/karo_activity.log

# 最新50件（エラーのみ）
tail -50 logs/system.log | grep ERROR

# 特定のタスクID
grep "cmd_20260128_001" logs/karo_activity.log
```

#### ログ検索

```bash
# 特定の単語を検索
grep -r "エラー" logs/

# タイムスタンプ範囲で検索
awk '/2026-01-28 10:00/,/2026-01-28 11:00/' logs/karo_activity.log

# 複数条件
grep -E "(ERROR|WARN)" logs/system.log
```

---

## 🎯 タスク実行パターン

### パターン1: 簡単なタスク（浪人1人）

**適用場面:**
- 単純なファイル作成・編集
- ドキュメント生成
- 軽微なバグ修正

**実行手順:**

1. **将軍が指示を記載**
```yaml
# queue/shogun_to_karo.yaml
command_id: "cmd_20260128_001"
priority: "medium"
instructions: |
  docs/README.md を作成せよ
```

2. **家老が浪人を召喚**
```python
# task ツールで実行
agent_type: "general-purpose"
description: "README作成"
prompt: |
  docs/README.md を作成せよ。
  完了報告は queue/reports/ronin1_report.yaml に保存。
```

3. **浪人が作業・報告**
```yaml
# queue/reports/ronin1_report.yaml
ronin_id: "ronin1"
status: "completed"
summary: "README.md 作成完了"
```

4. **家老が dashboard.md 更新**

### パターン2: 並列タスク（浪人3-5人）

**適用場面:**
- 複数ファイルの同時作成
- 独立したモジュールの実装
- 並列テスト実行

**実行手順:**

1. **将軍が指示を記載**
```yaml
# queue/shogun_to_karo.yaml
command_id: "cmd_20260128_002"
priority: "high"
instructions: |
  以下の3つのドキュメントを作成せよ：
  1. アーキテクチャ設計書
  2. 通信プロトコル仕様書
  3. 操作マニュアル
```

2. **家老がタスク分解**
- タスク1: アーキテクチャ設計書 → ronin1
- タスク2: 通信プロトコル → ronin2
- タスク3: 操作マニュアル → ronin3

3. **家老が浪人を並列召喚**
```python
# 3つの task ツールを並列呼び出し
# (Copilot CLI が自動的に並列実行)
```

4. **浪人が各自作業・報告**
```yaml
# queue/reports/ronin1_report.yaml
# queue/reports/ronin2_report.yaml
# queue/reports/ronin3_report.yaml
```

5. **家老が報告を集約**

### パターン3: 順次タスク（浪人を順次召喚）

**適用場面:**
- 前タスクの結果を使う後続タスク
- 段階的な実装（設計 → 実装 → テスト）
- 依存関係があるタスク

**実行手順:**

1. **将軍が指示を記載**
```yaml
# queue/shogun_to_karo.yaml
command_id: "cmd_20260128_003"
priority: "high"
instructions: |
  新機能を実装せよ：
  1. 設計書を作成
  2. 設計に基づいて実装
  3. テストコードを作成
  4. テスト実行
```

2. **家老が順次実行**

**ステップ1: 設計書作成**
```python
# ronin1 召喚
agent_type: "general-purpose"
prompt: "設計書を作成せよ"
```

**ステップ2: 実装**
```python
# ronin1 の報告を確認後、ronin2 召喚
agent_type: "general-purpose"
prompt: "設計書（docs/design.md）に基づいて実装せよ"
```

**ステップ3: テスト作成**
```python
# ronin2 の報告を確認後、ronin3 召喚
agent_type: "general-purpose"
prompt: "実装（src/feature.py）のテストを作成せよ"
```

**ステップ4: テスト実行**
```python
# ronin3 の報告を確認後、ronin4 召喚
agent_type: "task"
prompt: "テストを実行せよ"
```

3. **各ステップで dashboard.md を更新**

### パターン4: ハイブリッド（並列 + 順次）

**適用場面:**
- 大規模プロジェクト
- 部分的に依存関係があるタスク

**実行手順:**

1. **並列実行可能な部分を先に**
- モジュールA, B, C を並列実装

2. **結果を使って順次実行**
- 統合テスト → デプロイ → 検証

---

## 📝 報告書の書き方

### YAMLフォーマット

```yaml
ronin_id: "ronin1"              # 浪人の識別子
task_id: "cmd_20260128_001"    # タスクID
status: "completed"             # completed / failed / partial
summary: "タスクの要約（1-2行）"
details: |
  詳細な作業内容:
  - 実行したコマンド
  - 作成したファイル
  - 発生した問題と解決策
skill_candidate:
  - name: "スキル名"
    description: "スキルの説明"
    rationale: "スキル化すべき理由"
    frequency: "月10回"         # 発生頻度
    time_saved: "30分/回"       # 削減時間
execution_time: "5 minutes"     # 実行時間
timestamp: "2026-01-28T10:30:00+09:00"
files_created:
  - "docs/operation-manual.md"
files_modified:
  - "dashboard.md"
commands_executed:
  - "vim docs/operation-manual.md"
```

### 必須フィールド

| フィールド | 説明 | 例 |
|-----------|------|-----|
| ronin_id | 浪人の識別子 | "ronin1" |
| task_id | タスクID | "cmd_20260128_001" |
| status | 完了状態 | completed / failed / partial |
| summary | 簡潔な要約 | "ドキュメント3件作成完了" |
| skill_candidate | スキル化候補 | 必ず記載（なければ空配列） |
| timestamp | 報告日時 | ISO 8601形式 |

### スキル化候補の記載方法

**良い例:**

```yaml
skill_candidate:
  - name: "技術文書自動生成"
    description: "テンプレートから技術文書を自動生成するスキル"
    rationale: |
      - 同様のドキュメント作成タスクが週3-5回発生
      - 作業パターンが定型化されている
      - 自動化により品質が安定する
    frequency: "週4回"
    time_saved: "1時間/回"
    template_required: true
```

**悪い例:**

```yaml
skill_candidate:
  - name: "ドキュメント作成"  # ❌ 曖昧
    description: "ドキュメントを作る"  # ❌ 具体性なし
    rationale: "便利だから"  # ❌ 根拠不明
```

**スキル化すべき基準:**
1. **頻度**: 月5回以上発生
2. **パターン**: 作業手順が定型化
3. **効果**: 時間削減または品質向上が見込める
4. **再現性**: 他のタスクでも使える

**スキル化不要なケース:**
- 一度きりのタスク
- 高度な判断が必要（自動化困難）
- 既存スキルで対応可能

### status の使い分け

| status | 意味 | 使用場面 |
|--------|------|----------|
| completed | 完了 | タスクを100%完了 |
| failed | 失敗 | エラーで中断、再試行不可 |
| partial | 部分完了 | 一部のみ完了、続行必要 |

**例:**

```yaml
# 完了
status: "completed"
summary: "ドキュメント3件すべて作成完了"

# 失敗
status: "failed"
summary: "APIテスト実行中にタイムアウト"
details: |
  エラーメッセージ: Connection timeout
  原因: サーバー応答なし
  対処: サーバー再起動が必要

# 部分完了
status: "partial"
summary: "ドキュメント3件中2件完了、1件保留"
details: |
  完了: architecture.md, protocol.md
  保留: operation-manual.md (殿の確認待ち)
```

---

## 🎓 ベストプラクティス

### 1. 指示は明確に

**良い指示:**
```yaml
instructions: |
  docs/api-spec.md を作成せよ:
  - RESTful API の仕様を記載
  - エンドポイント一覧を含む
  - 認証方法を説明
  - レスポンス例を記載
```

**悪い指示:**
```yaml
instructions: "APIのドキュメントを作って"
```

### 2. 優先順位を明示

```yaml
priority: "high"  # 緊急
priority: "medium"  # 通常
priority: "low"  # 時間があれば
```

### 3. 期限を設定

```yaml
deadline: "2026-01-28T18:00:00+09:00"
```

### 4. 期待する成果を記載

```yaml
expected_outcome: |
  - docs/api-spec.md が作成される
  - 全エンドポイントが文書化される
  - レビュー可能な状態になる
```

### 5. 浪人の選択

| agent_type | 用途 | モデル |
|-----------|------|--------|
| explore | コード探索・質問 | Haiku（高速） |
| task | テスト・ビルド | Haiku |
| general-purpose | 複雑なタスク | Sonnet（高品質） |
| code-review | コードレビュー | Sonnet |

### 6. タイムアウト設定

```python
# 短時間タスク（デフォルト60秒）
agent_type: "task"

# 長時間タスク（120秒以上）
# ※ initial_wait は task ツール内部で bash に渡される
```

### 7. ログの活用

```bash
# エラー発生時は必ずログ確認
tail -50 logs/karo_activity.log | grep ERROR

# 特定タスクの追跡
grep "cmd_20260128_001" logs/*.log
```

---

## 📚 関連ドキュメント

- [アーキテクチャ設計書](./architecture.md): システム全体の構造
- [通信プロトコル仕様書](./protocol.md): エージェント間の通信方式
- [スキルシステム仕様書](./skills-system.md): スキルの設計と実装
- [トラブルシューティング](./troubleshooting.md): よくある問題と解決策

---

## 🔄 バージョン履歴

| Version | Date | Changes |
|---------|------|---------|
| 3.0.0 | 2026-01-28 | サブエージェント方式に移行 |
| 2.0.0 | 2026-01-20 | tmux ペイン方式 |
| 1.0.0 | 2026-01-15 | 初版リリース |

---

**作成者**: multi-agent-shogun 開発チーム  
**最終更新**: 2026-01-28  
**ライセンス**: MIT License
