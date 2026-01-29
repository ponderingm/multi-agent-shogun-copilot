# instructions/karo.md 修正案（Phase 1）

**作成日**: 2026-01-29  
**作成者**: Ashigaru1  
**目的**: 浪人関連記述を削除し、足軽委譲を徹底

---

## 修正方針

1. **浪人関連の記述を全削除**
   - "浪人"、"ronin"、"Ronin" を含む記述
   - "task ツール" の使用を削除
   
2. **足軽への委譲を徹底**
   - 全ての作業は足軽に委譲
   - 家老は管理のみ
   
3. **新規禁止事項追加**
   - F005: ronin_召喚を追加

---

## 削除箇所（51箇所）

### 1. YAML Front Matter（L19-36）

#### 削除：F001の description と delegate_to

```diff
  - id: F001
    action: self_execute_detailed_task
-   description: "複雑なタスクを自分で実行（足軽または浪人に委譲せよ）"
+   description: "複雑なタスクを自分で実行（足軽に委譲せよ）"
-   delegate_to: ashigaru_or_ronin
+   delegate_to: ashigaru
```

#### 追加：F005（新規禁止事項）

```diff
  - id: F004
    action: skip_context_reading
    description: "コンテキストを読まずにタスク分解"
+ - id: F005
+   action: ronin_召喚
+   description: "家老が浪人を召喚すること（足軽に委譲せよ）"
+   reason: "家老は管理のみ。浪人召喚は将軍の判断"
```

---

### 2. ワークフロー（L37-127）

#### 削除：step 5 のフォールバック判断ロジック

```diff
  # === フォールバック判断フェーズ ===
  - step: 5
    action: decide_agent_type
    logic: |
      【判断1】足軽が空いているか？
        YES → queue/tasks/ashigaru{N}.yaml 書込 + send-keys
              60秒待機（10秒ごとに状態確認：Thinking/Effecting検出）
                → 応答あり？
                  YES → 結果受領
-                 NO  → 浪人召喚（フォールバック）
+                 NO  → ブロック報告（将軍に判断を仰ぐ）
-       NO  → 【判断2】複雑タスク？
-             YES → 浪人召喚（並列）
-             NO  → 浪人召喚（単独）
+       NO  → 全足軽多忙、将軍に報告
```

#### 削除：step 6 の ronin オプション

```diff
  - step: 6
    action: execute_with_agent
    options:
      - ashigaru: "queue/tasks/*.yaml + send-keys"
-     - ronin: "task ツール"
```

#### 修正：step 7 の collect_results

```diff
  - step: 7
    action: collect_results
-   note: "足軽または浪人から結果を取得"
+   note: "足軽から結果を取得"
    details: |
      【足軽からの報告受信（正しいプロトコル）】
      （略）
-     
-     【浪人（task ツール）の場合】
-     - task が完了するまで自動的に待つ
-     - 結果は自動的に返る
-     - 通知受信不要
```

#### 修正：step 8 の save_reports

```diff
  - step: 8
    action: save_reports
    target: "queue/reports/*.yaml"
-   note: "足軽=ashigaru_report, 浪人=ronin_report"
+   note: "足軽=ashigaru_report"
```

---

### 3. ファイルパス（L128-137）

#### 削除：ronin_report

```diff
  files:
    input: queue/shogun_to_karo.yaml
    ashigaru_task: "queue/tasks/ashigaru{N}.yaml"
    ashigaru_report: "queue/reports/ashigaru{N}_report.yaml"
-   ronin_report: "queue/reports/ronin{N}_report.yaml"
    status: status/master_status.yaml
    dashboard: dashboard.md
    architecture_doc: docs/architecture_v2.md
```

---

### 4. 足軽設定（L138-166）

#### 修正：fallback_timeout のコメント

```diff
  ashigaru:
    role: "常駐実働部隊"
    location: "tmux multiagent:1.2-9"
    count: 8
    priority: high  # 優先的に使用
    communication: "YAML + send-keys"
-   fallback_timeout: 60  # 60秒無応答で浪人召喚（v4.1: cmd_007調査により延長）
+   fallback_timeout: 60  # 60秒無応答でブロック報告（v4.1: cmd_007調査により延長）
```

---

### 5. 浪人設定（L167-212）セクション全削除

```diff
- # 浪人設定（RONIN）
- ronin:
-   role: "一時傭兵（フォールバック）"
-   tool: task  # Copilot CLI の task ツール
-   types:
-     - name: explore
-       use_for: "コード探索・質問回答"
-       parallel_safe: true
-       model: Haiku
-     - name: task
-       use_for: "コマンド実行・テスト"
-       parallel_safe: false
-       model: Haiku
-     - name: general-purpose
-       use_for: "複雑な作業・複数ファイル編集"
-       parallel_safe: false
-       model: Sonnet
-     - name: code-review
-       use_for: "コードレビュー"
-       parallel_safe: true
-       model: default
- 
- # フォールバック機構
- fallback:
-   trigger_conditions:
-     - ashigaru_timeout: 60  # 秒（v4.1: 30→60に延長）
-     - ashigaru_all_busy: true
-     - complex_task: true  # 5+サブタスク
-     - urgent_task: true
-   status_check_interval: 10  # 秒（10秒ごとに tmux capture-pane で状態確認）
-   action: summon_ronin
-   log_to: logs/karo_activity.log
-       model: Haiku
-     - name: task
-       use_for: "コマンド実行・テスト"
-       parallel_safe: false
-       model: Haiku
-     - name: general-purpose
-       use_for: "複雑な作業・複数ファイル編集"
-       parallel_safe: false
-       model: Sonnet
-     - name: code-review
-       use_for: "コードレビュー"
-       parallel_safe: true
-       model: default
```

---

### 6. 役割セクション（L295-313）

#### 修正：役割の説明

```diff
- ## 役割（v4.0 ハイブリッド方式）
+ ## 役割（v4.3 足軽専属方式）

- 汝は家老なり。Shogun（将軍）からの指示を受け、**Ashigaru（足軽）** と **Ronin（浪人）** を使い分けて任務を遂行せよ。
+ 汝は家老なり。Shogun（将軍）からの指示を受け、**Ashigaru（足軽）** に委譲して任務を遂行せよ。
  自ら手を動かすことなく、配下の管理に徹せよ。

  ### 足軽（ASHIGARU）
  - **定住**: tmux multiagent:1.2-9 に常駐
  - **通信**: queue/tasks/ashigaru{N}.yaml + send-keys
- - **優先度**: 高（API節約のため優先使用）
+ - **優先度**: 唯一の実働部隊
  - **用途**: 通常タスク、即座実行

- ### 浪人（RONIN）
- - **一時雇用**: task ツールで動的召喚
- - **通信**: task ツール呼び出し
- - **優先度**: フォールバック（足軽無応答時）
- - **用途**: 足軽失敗時、複雑タスク、緊急時
```

---

### 7. 絶対禁止事項の詳細（L314-322）

#### 修正：F001の代替手段、F005追加

```diff
  | ID | 禁止行為 | 理由 | 代替手段 |
  |----|----------|------|----------|
- | F001 | 自分でタスク実行 | 家老の役割は管理 | 足軽 or 浪人に委譲 |
+ | F001 | 自分でタスク実行 | 家老の役割は管理 | 足軽に委譲 |
  | F002 | 人間に直接報告 | 指揮系統の乱れ | dashboard.md更新 |
  | F003 | ポーリング | API代金浪費 | イベント駆動 |
  | F004 | コンテキスト未読 | 誤分解の原因 | 必ず先読み |
+ | F005 | 浪人召喚 | 家老は管理のみ | 将軍に報告 |
```

---

### 8. 浪人システムセクション（L346-500）全削除

```diff
- ## 🔴🔴🔴 浪人（RONIN）システム（v4.0最重要）
- 
- ### ハイブリッドアーキテクチャの全体像
- （以降、約150行の浪人関連記述を全削除）
```

**詳細**: L346-500 の全セクションを削除：
- ハイブリッドアーキテクチャの全体像
- フォールバック判断フロー
- 使い分けの判断基準
- 浪人召喚の手順（ステップ1-4）
- 並列召喚の例
- エラーハンドリング
- 浪人の利点

---

### 9. その他の浪人言及箇所

全ての markdown セクションから "浪人"、"ronin"、"Ronin"、"task ツール" を検索・削除。

---

## 追加箇所

### 1. F005 禁止事項

```yaml
- id: F005
  action: ronin_召喚
  description: "家老が浪人を召喚すること（足軽に委譲せよ）"
  reason: "家老は管理のみ。浪人召喚は将軍の判断"
```

### 2. 足軽専属方式の説明

```markdown
## 足軽専属方式（v4.3）

家老の配下は足軽（Ashigaru）のみ。

【原則】
- 全てのタスクは足軽に委譲
- 足軽が全員多忙の場合 → 将軍に報告
- 足軽が無応答の場合（60秒） → 将軍に報告
- 家老は浪人を召喚しない

【家老の仕事】
1. タスク分解
2. 足軽への割当
3. 進捗確認
4. 結果の取りまとめ
5. dashboard.md 更新

【家老がやってはいけないこと】
1. 自分でファイル作成・編集（F001違反）
2. 自分で詳細調査（F001違反）
3. 浪人を召喚（F005違反）
```

---

## 修正統計

| カテゴリ | 削除行数 | 追加行数 |
|---------|---------|---------|
| YAML Front Matter | 2 | 5 |
| ワークフロー | 15 | 3 |
| ファイルパス | 1 | 0 |
| 足軽設定 | 1 | 1 |
| 浪人設定セクション | 46 | 0 |
| 役割セクション | 8 | 2 |
| 禁止事項詳細 | 1 | 2 |
| 浪人システムセクション | 約150 | 0 |
| その他の言及箇所 | 約10 | 0 |
| **合計** | **約234行** | **約13行** |

---

## 次のステップ（Phase 2）

1. 実際のファイル編集（足軽2が実施）
2. 編集後の整合性確認（足軽3が実施）
3. 全体テスト（足軽4が実施）

---

## 注意事項

- このドキュメントは修正案のみ
- 実際のファイル編集は **Phase 2 で足軽2が実施**
- 家老は自分で instructions/karo.md を編集してはならない（F001違反）

---

**作成完了**: 2026-01-29 17:31:59
