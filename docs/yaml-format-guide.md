# YAML形式ガイド

## 目的
multi-agent-shogun システムで使用するYAMLファイルの記述ルールとテンプレートを定義する。

## 基本原則

### 1. 一貫性
- フィールド名は全てスネークケース（例: `task_id`, `created_files`）
- タイムスタンプはISO8601形式（例: `2026-01-29T14:11:21`）
- ステータスは小文字（例: `done`, `in_progress`, `failed`）
- 優先度は4段階（`critical` | `high` | `normal` | `low`）

### 2. 必須フィールドと任意フィールド
- 必須フィールドは `null` で初期化してもエラーにならない
- 任意フィールドは省略可能
- コメントで「必須」「任意」を明記

### 3. 複数行テキスト
- 長文は `|` を使った複数行記法を推奨
- インデントを統一（スペース2個）

### 4. 配列とオブジェクト
- 空配列は `[]` で表記
- 空オブジェクトは `{}` または `null`

## テンプレート一覧

### 1. タスク割当テンプレート（task_template.yaml）
家老が足軽/浪人にタスクを割り当てる際のフォーマット。

**保存先**: `queue/tasks/ashigaru{N}.yaml` または `queue/tasks/ronin{N}.yaml`

**必須フィールド**:
- `task_id`: タスク識別子（例: `subtask_001`, `ronin_001`）
- `assigned_to`: 割当先（例: `ashigaru1`, `ronin1`）
- `timestamp`: 割当時刻（ISO8601形式）
- `status`: ステータス（`assigned` | `in_progress` | `completed` | `failed`）
- `priority`: 優先度（`critical` | `high` | `normal` | `low`）
- `mission`: 任務内容

**任意フィールド**:
- `parent_task`: 親タスクのID
- `target_path`: 対象ファイル/ディレクトリのパス
- `constraints`: 制約事項
- `deadline`: 期限
- `notes`: 補足情報

**使用例**:
```yaml
task_id: subtask_003
parent_task: cmd_007
assigned_to: ashigaru2
timestamp: "2026-01-29T15:30:00"
status: assigned
priority: high

mission: |
  docs/USER_GUIDE.md を作成せよ。
  
  【作成内容】
  - 初回セットアップ手順
  - 日常的な起動・終了方法
  - 基本的な指示の出し方
  
  【注意事項】
  - 初心者にも分かりやすく
  - スクリーンショットは不要
  - 通常の技術文書として（戦国風不要）
  
  結果は queue/reports/ashigaru2_report.yaml に報告せよ。

target_path: docs/USER_GUIDE.md
constraints: 既存ドキュメント（README, COPILOT.md）との整合性を保つこと
```

### 2. 報告書テンプレート（report_template.yaml）
足軽/浪人が家老に作業結果を報告する際のフォーマット。

**保存先**: `queue/reports/ashigaru{N}_report.yaml` または `queue/reports/ronin{N}_report.yaml`

**必須フィールド**:
- `worker_id`: 作業者ID（例: `ashigaru1`, `ronin1`）
- `task_id`: タスクID
- `timestamp`: 報告時刻（ISO8601形式）
- `status`: 作業状態（`done` | `in_progress` | `blocked` | `failed`）
- `result.summary`: 結果要約（1行で簡潔に）
- `skill_candidate`: スキル化候補情報（必須）
  - `found`: スキル化候補があるか（true | false）
  - `reason`: 理由

**任意フィールド**:
- `result.details`: 詳細説明
- `result.created_files`: 作成したファイルのリスト
- `result.modified_files`: 修正したファイルのリスト
- `result.deleted_files`: 削除したファイルのリスト
- `result.error_message`: エラーメッセージ（失敗時）
- `result.verification`: 検証結果
- `next_action`: 次のアクションが必要な場合

**使用例**:
```yaml
worker_id: ashigaru2
task_id: subtask_003
parent_task: cmd_007
timestamp: "2026-01-29T16:15:00"
status: done

result:
  summary: "docs/USER_GUIDE.md を作成完了"
  details: |
    初心者向け操作マニュアルを作成。
    README.md と整合性を保ち、具体的なコマンド例を含めた。
  
  created_files:
    - docs/USER_GUIDE.md
  
  modified_files: []
  deleted_files: []
  
  verification: |
    - マークダウンの文法チェック完了
    - README.md との整合性確認済み
    - 既存ドキュメントとの重複なし

skill_candidate:
  found: true
  name: "User documentation generator"
  description: "プロジェクト構造を分析し、初心者向けマニュアルを自動生成"
  reason: "READMEと既存ドキュメントを統合して初心者向け説明を生成する処理は汎用化可能"
  score: 15
  requirements:
    - プロジェクト構造の分析
    - README.md のパース
    - マークダウン生成

next_action:
  required: false
```

### 3. プロジェクト設定テンプレート（project_template.yaml）
新しいプロジェクトを `config/projects.yaml` に追加する際のフォーマット。

**保存先**: `config/projects.yaml`

**必須フィールド**:
- `id`: プロジェクト識別子（英数字とアンダースコア、ハイフンのみ）
- `name`: プロジェクト名（日本語可）
- `path`: プロジェクトのパス（絶対パス推奨）
- `priority`: 優先度（`critical` | `high` | `normal` | `low`）
- `status`: ステータス（`active` | `inactive` | `archived` | `planning`）

**任意フィールド**:
- `notion_url`: Notion連携URL
- `github_url`: GitHubリポジトリURL
- `description`: プロジェクト説明
- `team`: チームメンバー
- `dependencies`: 依存プロジェクト
- `tags`: タグ
- `deadline`: 期限
- `notes`: 補足情報

**使用例**:
```yaml
projects:
  - id: new_project
    name: "新プロジェクト"
    path: "/mnt/c/Projects/NewProject"
    priority: high
    status: active
    
    notion_url: "https://www.notion.so/project-xxx"
    github_url: "https://github.com/user/new-project"
    
    description: |
      新しいWebアプリケーション開発プロジェクト。
      
      【主要機能】
      - ユーザー認証
      - データ管理
      - レポート生成
      
      【技術スタック】
      - Next.js 14
      - PostgreSQL
      - Prisma
    
    team:
      - "開発者A"
      - "開発者B"
    
    tags: ["frontend", "backend", "nextjs"]
    
    deadline: "2026-03-31T23:59:59"
```

## 将軍→家老の指示（shogun_to_karo.yaml）

**特徴**:
- 複数の指示が配列形式で格納される
- `status` で管理される（`pending` | `in_progress` | `completed` | `failed`）
- `details` に詳細が記載される（複数行可）

**構造**:
```yaml
queue:
  - id: cmd_XXX
    timestamp: "2026-01-29T15:00:00"
    command: "簡潔な指示内容"
    project: プロジェクトID
    priority: 優先度
    status: ステータス
    details: |
      詳細な指示内容（複数行可）
```

## 家老→足軽の割当（karo_to_ashigaru.yaml）

**特徴**:
- 各足軽の現在の割当状況を管理
- `null` で空き状態を表現

**構造**:
```yaml
assignments:
  ashigaru1:
    task_id: subtask_001
    description: "簡潔なタスク説明"
    target_path: "/path/to/target"
    status: in_progress
  
  ashigaru2:
    task_id: null
    description: null
    target_path: null
    status: idle
```

## 全体進捗管理（status/master_status.yaml）

**特徴**:
- システム全体の状態を一元管理
- 各エージェントの状態を追跡

**構造**:
```yaml
last_updated: "2026-01-29T15:00:00"
current_task: cmd_XXX
task_status: in_progress
task_description: "現在のタスク概要"

agents:
  shogun:
    status: idle
    last_action: "最後の行動"
  
  karo:
    status: working
    current_subtasks: 3
    last_action: "タスクを足軽に割当"
  
  ashigaru1:
    status: working
    current_task: subtask_001
    progress: 75
    last_completed: "2026-01-29T14:30:00"
```

## スキル化候補の記述ルール

全ての報告書に `skill_candidate` セクションは必須。

### スキル化対象の判断基準
- ✅ **対象**: 他のプロジェクトでも使える汎用的な処理
- ✅ **対象**: 複雑な手順を自動化できる処理
- ✅ **対象**: 繰り返し実行される処理
- ❌ **対象外**: 単発の調査タスク
- ❌ **対象外**: プロジェクト固有の処理
- ❌ **対象外**: 簡単なファイル編集

### スコアリング基準（1-20）
- **1-5**: 低優先度（あると便利）
- **6-10**: 中優先度（効率化に有用）
- **11-15**: 高優先度（大幅な効率化）
- **16-20**: 最高優先度（必須スキル）

### 記述例
```yaml
# スキル化候補あり
skill_candidate:
  found: true
  name: "YAML structure validator"
  description: "YAMLファイルの構造を検証し、必須フィールドの不足や型違反を検出"
  reason: "複数のYAMLファイルに対して構造検証を繰り返す処理は汎用化可能"
  score: 14
  requirements:
    - YAML解析ライブラリ
    - スキーマ定義
    - エラーメッセージ生成

# スキル化候補なし
skill_candidate:
  found: false
  name: null
  description: null
  reason: "単発の調査タスクのため、スキル化対象外"
```

## ベストプラクティス

### 1. タイムスタンプの統一
```yaml
# ✅ 推奨: ISO8601形式
timestamp: "2026-01-29T14:11:21"

# ❌ 非推奨: 他の形式
timestamp: "2026/01/29 14:11:21"
timestamp: 1706513481
```

### 2. ステータスの統一
```yaml
# タスク割当のステータス
status: assigned       # 割当済み
status: in_progress    # 作業中
status: completed      # 完了
status: failed         # 失敗

# 報告書のステータス
status: done           # 完了
status: in_progress    # 作業中
status: blocked        # ブロック中
status: failed         # 失敗

# プロジェクトのステータス
status: active         # アクティブ
status: inactive       # 非アクティブ
status: archived       # アーカイブ
status: planning       # 計画中
```

### 3. 複数行テキストの記述
```yaml
# ✅ 推奨: | を使った複数行記法
mission: |
  【任務概要】
  複数行にわたる
  任務内容を記載。

# ❌ 非推奨: 改行なしの長文
mission: "複数行にわたる任務内容を記載。複数行にわたる任務内容を記載。"
```

### 4. 配列とnullの使い分け
```yaml
# ✅ 推奨: 空配列は []
created_files: []
modified_files: []

# ✅ 推奨: 単一の値はnull
task_id: null
description: null

# ❌ 非推奨: 単一の値に空配列
task_id: []
```

### 5. コメントの活用
```yaml
# ✅ 推奨: フィールドの説明をコメントで記載
task_id: subtask_001    # 必須: タスク識別子
status: assigned        # 必須: ステータス（assigned | in_progress | completed | failed）

# ✅ 推奨: セクション区切りにコメント
# === 基本情報 ===
task_id: subtask_001
assigned_to: ashigaru1

# === 任務内容 ===
mission: |
  任務の詳細
```

## トラブルシューティング

### YAMLパースエラー
- インデントを確認（スペース2個で統一）
- `|` の直後に改行があるか確認
- コロン `:` の後にスペースがあるか確認
- 引用符の対応を確認

### 必須フィールド不足
- テンプレートを参照し、必須フィールドを確認
- `null` でも初期化すればエラーにならない

### タイムスタンプのフォーマットエラー
- ISO8601形式（`YYYY-MM-DDTHH:MM:SS`）を使用
- タイムゾーンが必要な場合は `+09:00` 等を追加

## バリデーション

将来的には以下のバリデーション機能を実装予定:
1. YAMLスキーマバリデータ
2. 必須フィールドチェック
3. 型チェック（文字列/数値/配列等）
4. タイムスタンプ形式チェック
5. ステータス値の妥当性チェック

## 参考資料
- [YAML公式仕様](https://yaml.org/spec/)
- [ISO8601タイムスタンプ](https://en.wikipedia.org/wiki/ISO_8601)
- templates/ ディレクトリ内のテンプレートファイル
