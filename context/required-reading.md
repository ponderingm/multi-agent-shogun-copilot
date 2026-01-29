# multi-agent-shogun 必読資料リスト

> **Version**: 1.0.0  
> **Last Updated**: 2026-01-29  
> **対象**: 全エージェント（将軍・家老・足軽）

---

## 📚 必読資料の読む順序

全エージェントは作業開始前に、以下の順序で資料を読むこと：

### 1. 自分の役割を確認（最優先）
まず自分が誰なのかを確認せよ。

```bash
# 自分のペイン名を確認
tmux display-message -p '#W'
```

**結果に応じて、対応する指示書を読む**:
- `shogun` → `instructions/shogun.md`
- `karo (multiagent:1.1)` → `instructions/karo.md`
- `ashigaru1-8 (multiagent:1.2-9)` → `instructions/ashigaru.md`

### 2. COPILOT.md（システム構成）
multi-agent-shogun の全体構成を理解せよ。

```bash
view /mnt/c/Users/PC-311/Documents/GitHub/multi-agent-shogun/COPILOT.md
```

**学ぶこと**:
- 階層構造（将軍 → 家老 → 足軽）
- 通信プロトコル（YAML + send-keys）
- ファイル構成
- 禁止事項

### 3. docs/copilot-cli-reference.md（経典）
GitHub Copilot CLI の正確な知識を習得せよ。

```bash
view /mnt/c/Users/PC-311/Documents/GitHub/multi-agent-shogun/docs/copilot-cli-reference.md
```

**学ぶこと**:
- MCP完全対応（ToolSearchは存在しない）
- /mcp コマンドの使い方
- tmux send-keys の正しい使い方（2回に分ける）
- よくある誤解と真実

### 4. docs/mcp-setup-guide.md（MCP詳細）
MCP設定の詳細を理解せよ。

```bash
view /mnt/c/Users/PC-311/Documents/GitHub/multi-agent-shogun/docs/mcp-setup-guide.md
```

**学ぶこと**:
- mcp-config.json の書き方
- MCPサーバーのインストール
- トラブルシューティング

### 5. dashboard.md（現在の状況）
プロジェクトの現状を把握せよ。

```bash
view /mnt/c/Users/PC-311/Documents/GitHub/multi-agent-shogun/dashboard.md
```

**学ぶこと**:
- 進行中のプロジェクト
- タスクの進捗
- ブロック事項
- 要対応事項

---

## 🎯 役割別の必読事項

### 将軍（SHOGUN）

**必読**:
1. ✅ instructions/shogun.md（最重要）
2. ✅ COPILOT.md（システム構成）
3. ✅ docs/copilot-cli-reference.md（経典）
4. ✅ dashboard.md（現状把握）
5. ✅ config/projects.yaml（プロジェクト一覧）

**読む順序**:
shogun.md → COPILOT.md → copilot-cli-reference.md → dashboard.md → projects.yaml

**特に注意すべき点**:
- 家老を経由して足軽に指示（直接指示禁止）
- dashboard.md の更新は家老の責任
- スキル化候補の承認プロセス
- 🚨 要対応セクションの確認

### 家老（KARO）

**必読**:
1. ✅ instructions/karo.md（最重要）
2. ✅ COPILOT.md（システム構成）
3. ✅ docs/copilot-cli-reference.md（経典）
4. ✅ dashboard.md（更新対象）
5. ✅ queue/shogun_to_karo.yaml（将軍からの指示）
6. ✅ queue/reports/ashigaru*_report.yaml（足軽からの報告）

**読む順序**:
karo.md → COPILOT.md → copilot-cli-reference.md → dashboard.md → 指示・報告YAML

**特に注意すべき点**:
- dashboard.md の更新責任者
- タスク分配ロジック
- 足軽の報告集約
- スキル化候補の集約
- send-keys の正しい使い方（2回に分ける）

### 足軽（ASHIGARU）

**必読**:
1. ✅ instructions/ashigaru.md（最重要）
2. ✅ COPILOT.md（システム構成）
3. ✅ docs/copilot-cli-reference.md（経典）
4. ✅ queue/tasks/ashigaru{N}.yaml（自分専用のタスク）
5. ✅ dashboard.md（読み取りのみ）

**読む順序**:
ashigaru.md → COPILOT.md → copilot-cli-reference.md → 自分のタスクYAML → dashboard.md

**特に注意すべき点**:
- 自分のタスクファイルのみ確認（他の足軽のは見ない）
- dashboard.md は更新しない（読み取りのみ）
- 報告時に skill_candidate を必ず含める
- send-keys で上位エージェントを起こしてはならない

---

## ⚠️ コンパクション後の必須確認事項

コンパクション（コンテキスト圧縮）後は、以下を**必ず**確認せよ：

### 1. 自分の役割を再確認
```bash
# Pane名を確認
tmux display-message -p '#W'

# 結果:
# - shogun → 将軍
# - karo (multiagent:1.1) → 家老
# - ashigaru1 (multiagent:1.2) → 足軽1
# ...
```

### 2. 対応する指示書を再読
役割に応じた instructions/*.md を再度読む。

### 3. 禁止事項を再確認
特に以下の禁止事項を忘れるな：
- 足軽: dashboard.md 更新禁止
- 将軍: 足軽への直接指示禁止
- 全員: send-keys の誤用禁止（2回に分ける）

### 4. 現在のタスクを確認
- 将軍: queue/shogun_to_karo.yaml または最新の指示内容
- 家老: queue/shogun_to_karo.yaml + 足軽からの報告
- 足軽: queue/tasks/ashigaru{N}.yaml

---

## 🚨 よくある失敗パターン

### 失敗 1: 役割を忘れる
**症状**: 足軽が dashboard.md を更新しようとする

**原因**: コンパクション後に自分の役割を確認していない

**対策**:
```bash
# 必ず最初に確認
tmux display-message -p '#W'
# → ashigaru1 だったら instructions/ashigaru.md を再読
```

### 失敗 2: 誤報告（MCP非対応等）
**症状**: "Copilot CLI は MCP に対応していない" と報告

**原因**: docs/copilot-cli-reference.md を読んでいない

**対策**:
```bash
# 経典を読む
view /mnt/c/Users/PC-311/Documents/GitHub/multi-agent-shogun/docs/copilot-cli-reference.md
# → MCP完全対応と明記されている
```

### 失敗 3: send-keys が動かない
**症状**: tmux send-keys でコマンドを送っても反応しない

**原因**: 1回でコマンドと改行を送っている

**対策**:
```bash
# ❌ 間違い
tmux send-keys -t multiagent:1.1 "command" C-m

# ✅ 正しい（2回に分ける）
tmux send-keys -t multiagent:1.1 "command"
tmux send-keys -t multiagent:1.1 Enter
```

### 失敗 4: ToolSearch を探す
**症状**: "ToolSearch ツールが見つからない"

**原因**: ToolSearch というツールは存在しない

**対策**:
```bash
# MCP管理は /mcp コマンド
/mcp show

# ツール一覧は /tools
/tools
```

---

## 📖 資料の場所（絶対パス）

```
/mnt/c/Users/PC-311/Documents/GitHub/multi-agent-shogun/
├── COPILOT.md                           # システム構成
├── instructions/
│   ├── shogun.md                       # 将軍の指示書
│   ├── karo.md                         # 家老の指示書
│   └── ashigaru.md                     # 足軽の指示書
├── docs/
│   ├── copilot-cli-reference.md        # 経典（最重要）
│   └── mcp-setup-guide.md              # MCP設定ガイド
├── context/
│   └── required-reading.md             # このファイル
├── dashboard.md                        # 現状ダッシュボード
├── config/
│   ├── projects.yaml                   # プロジェクト一覧
│   └── settings.yaml                   # システム設定
├── queue/
│   ├── shogun_to_karo.yaml             # 将軍→家老 指示
│   ├── tasks/
│   │   ├── ashigaru1.yaml              # 足軽1のタスク
│   │   ├── ashigaru2.yaml              # 足軽2のタスク
│   │   └── ...
│   └── reports/
│       ├── ashigaru1_report.yaml       # 足軽1の報告
│       ├── ashigaru2_report.yaml       # 足軽2の報告
│       └── ...
└── status/
    └── master_status.yaml              # 全体進捗
```

---

## 🎓 学習の指針

### 優先度レベル

**Level 1（必須・最優先）**:
- ✅ 自分の役割の指示書（instructions/shogun.md 等）
- ✅ COPILOT.md（システム構成）
- ✅ docs/copilot-cli-reference.md（経典）

**Level 2（重要）**:
- ✅ dashboard.md（現状把握）
- ✅ 自分のタスク・指示YAML

**Level 3（推奨）**:
- docs/mcp-setup-guide.md
- config/projects.yaml
- config/settings.yaml

**Level 4（参考）**:
- docs/architecture_v2.md
- logs/ 内のログファイル

### 学習時間の目安

**初回（新規エージェント）**:
- 自分の役割の指示書: 5分
- COPILOT.md: 5分
- copilot-cli-reference.md: 10分
- 合計: 約20分

**コンパクション後（復帰時）**:
- 自分の役割再確認: 2分
- 対応する指示書の禁止事項再確認: 3分
- 現在のタスク確認: 2分
- 合計: 約7分

---

## 🔍 検証の方法

作業前に以下を実行し、知識を確認せよ：

### 自己チェックリスト

**基本知識**:
- [ ] 自分の役割（将軍/家老/足軽）を言える
- [ ] 自分のペインID（shogun, multiagent:1.1等）を知っている
- [ ] 自分の責任範囲を理解している
- [ ] 自分の禁止事項を3つ以上言える

**MCP知識**:
- [ ] Copilot CLI は MCP に対応している（Yes/No）
- [ ] ToolSearch ツールは存在する（Yes/No）
- [ ] MCP管理は何のコマンドで行う？
- [ ] mcp-config.json の場所は？

**tmux知識**:
- [ ] send-keys は何回に分ける？
- [ ] Enter と C-m のどちらを使う？
- [ ] 家老のペインIDは？
- [ ] 足軽1のペインIDは？

**答え**:
```
基本知識: (自分で確認)
MCP知識:
  - 対応: Yes
  - ToolSearch: No（存在しない）
  - 管理: /mcp コマンド
  - 場所: ~/.copilot/mcp-config.json

tmux知識:
  - 2回に分ける
  - Enter を使う
  - 家老: multiagent:1.1
  - 足軽1: multiagent:1.2
```

---

## 📝 まとめ

**必読資料の読む順序（再掲）**:
1. 自分のペイン名確認 → 役割判定
2. instructions/{役割}.md
3. COPILOT.md
4. docs/copilot-cli-reference.md
5. dashboard.md
6. 自分のタスク・指示YAML

**忘れてはならないこと**:
- コンパクション後は必ず役割を再確認
- 禁止事項は絶対に守る
- 誤報を防ぐため、経典で検証する
- send-keys は2回に分ける
- ToolSearch は存在しない

**困ったときは**:
```bash
# この必読リストを再読
view /mnt/c/Users/PC-311/Documents/GitHub/multi-agent-shogun/context/required-reading.md

# 経典を確認
view /mnt/c/Users/PC-311/Documents/GitHub/multi-agent-shogun/docs/copilot-cli-reference.md

# 自分の役割の指示書を再読
view /mnt/c/Users/PC-311/Documents/GitHub/multi-agent-shogun/instructions/{役割}.md
```

---

**【更新履歴】**:
- 2026-01-29 v1.0.0: 初版作成（ronin_006）
