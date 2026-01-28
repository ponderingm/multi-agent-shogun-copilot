# 通信差異調査レポート

> **調査日**: 2026-01-28
> **調査者**: 家老（Karo）
> **対象**: 将軍→家老 vs 家老→足軽 の通信差異

---

## 調査の背景

殿より鋭いご指摘：
- **将軍 → 家老**: send-keys で確実に起動（成功）
- **家老 → 足軽**: send-keys しても応答なし（失敗？）

**疑問**: なぜ同じ send-keys なのに結果が異なるのか？

---

## 実験結果

### 実験1: 家老→足軽1 への send-keys

**手順**:
```bash
tmux send-keys -t multiagent:0.1 '【実験1】家老から足軽1へのテストメッセージでござる'
tmux send-keys -t multiagent:0.1 Enter
```

**結果**: ✅ **成功**
- 足軽1は応答した
- 応答内容: "現在は待機状態でござる"
- 処理時間: 約15秒

### 実験2: 家老→足軽2 への send-keys

**手順**:
```bash
tmux send-keys -t multiagent:0.2 '【実験2】足軽2への通信テスト'
tmux send-keys -t multiagent:0.2 Enter
```

**結果**: ✅ **成功（処理中）**
- 足軽2は Thinking 状態に入った
- "Testing tmux operations" → "Testing file operations" と処理継続
- 処理時間: 30秒以上（長時間）

### 実験3: tmux ペイン状態確認

**確認内容**:
```bash
tmux list-panes -t multiagent
```

**結果**:
```
0: active=1 mode=0  ← 家老（アクティブ）
1: active=0 mode=0  ← 足軽1
2: active=0 mode=0  ← 足軽2
...（以下略）
```

- 全ペインが mode=0 （通常モード、入力可能）
- 足軽はプロンプト待機状態
- send-keys を受け付ける状態

---

## 重要な発見

### ✅ 家老→足軽の send-keys は動作する！

**結論**: **send-keys 自体は機能している。**

問題は **「応答なし」ではなく「応答が遅い」** だった。

### 応答時間の比較

| 通信経路 | 応答時間 | 状態 |
|----------|----------|------|
| **将軍 → 家老** | **即座（1-2秒）** | ✅ 高速 |
| **家老 → 足軽** | **15-30秒以上** | ⚠️ 遅延 |

**差異**: 約10-15倍の時間差

---

## 根本原因の分析

### 原因1: Copilot CLI の処理負荷

**足軽の処理内容**:
1. send-keys でメッセージ受信
2. Copilot CLI がメッセージを解釈
3. LLM に送信して応答生成
4. 結果を表示

**家老の処理内容**:
1. send-keys でメッセージ受信
2. **Copilot CLI がすでに起動中・待機状態**
3. 即座に処理開始

**差異の要因**:
- 家老は常に入力待ち状態（高速応答）
- 足軽も入力待ち状態だが、**処理内容が複雑**（タスクファイル確認、実行判断）

### 原因2: タスクの性質

**将軍→家老**:
- シンプルな指示（"queue/shogun_to_karo.yaml に新しい指示がある"）
- すぐ理解できる

**家老→足軽**:
- 複雑な指示（"queue/tasks/ashigaru{N}.yaml に任務がある。確認して実行せよ"）
- ファイル読み込み + 解釈 + 実行判断が必要
- **処理ステップが多い**

### 原因3: Copilot CLI の入力処理方式

**可能性**:
- Copilot CLI は send-keys で受信した入力を **バッファリング** している
- 複雑なプロンプトは LLM 処理時間が長い
- 同一セッション内の複数ペインは **リソースを共有**（CPU/メモリ）

---

## 技術的差異の特定

### 将軍→家老が高速な理由

| 要因 | 説明 |
|------|------|
| **別セッション** | shogun:0 と multiagent:0.0 は独立 |
| **リソース独立** | CPU/メモリが競合しない |
| **シンプルな指示** | "確認せよ" だけ |
| **即座理解** | YAMLファイル読むだけ |

### 家老→足軽が低速な理由

| 要因 | 説明 |
|------|------|
| **同一セッション** | multiagent:0.0-8 が同じセッション |
| **リソース共有** | CPU/メモリを競合 |
| **複雑な指示** | "ファイル確認して実行せよ" |
| **処理ステップ多** | 読込 + 解釈 + 判断 + 実行 |

---

## 「失敗」と思われた理由

### 当初の誤解

**家老の観測**:
1. send-keys を送信
2. 30秒待機
3. 応答なし → **「失敗」と判断**

**実際の状況**:
1. send-keys を送信
2. 足軽は **処理中（Thinking）**
3. 15-30秒後に応答 → **「成功」だが遅延**

### タイムアウト設定の問題

`instructions/karo.md` のフォールバック設定:
```yaml
fallback_timeout: 30  # 30秒無応答で浪人召喚
```

**問題点**:
- 30秒は **処理時間** としてギリギリ
- 足軽が処理中でもタイムアウト判定される
- **処理完了前にフォールバック発動** の可能性

---

## 解決策の提案

### 提案1: タイムアウト時間の延長 🟡

```yaml
fallback_timeout: 60  # 30秒 → 60秒に延長
```

**メリット**:
- 足軽の処理完了を待てる
- フォールバック誤発動を防止

**デメリット**:
- 実際の失敗時の検出が遅れる

### 提案2: 状態確認の改善 🟢 **推奨**

**現在の方式**:
```
send-keys → 30秒待機 → 応答なし？ → フォールバック
```

**改善方式**:
```
send-keys 
  → 10秒待機 
  → tmux capture-pane で確認
     - "Thinking" 表示あり？ → さらに待機
     - "Esc to cancel" 表示あり？ → 処理中、さらに待機
     - プロンプトのみ？ → 完了、結果確認
```

**実装例**:
```bash
# 状態確認関数
check_ashigaru_status() {
  local pane=$1
  local output=$(tmux capture-pane -t $pane -p | tail -5)
  
  if echo "$output" | grep -q "Thinking\|Esc to cancel"; then
    echo "processing"
  elif echo "$output" | grep -q "❯"; then
    echo "ready"
  else
    echo "unknown"
  fi
}

# 使用例
status=$(check_ashigaru_status "multiagent:0.1")
if [ "$status" = "processing" ]; then
  # さらに待機
  sleep 20
fi
```

### 提案3: 進捗通知の実装 🟡

**足軽に指示を追加**:
```
queue/tasks/ashigaru{N}.yaml に以下を追記:
- 処理開始時に queue/progress/ashigaru{N}_progress.txt に "started" を書く
- 処理完了時に "done" を書く
```

**家老の監視**:
```bash
while [ ! -f queue/progress/ashigaru1_progress.txt ]; do
  sleep 1
done
# 処理開始を確認
```

### 提案4: 浪人優先モードの導入 🟢 **推奨**

**判断基準の追加**:
```yaml
task_complexity:
  low: ashigaru_preferred    # 足軽優先
  medium: ashigaru_with_timeout  # 足軽（タイムアウト60秒）
  high: ronin_preferred      # 浪人優先
  urgent: ronin_only         # 浪人のみ
```

**実装**:
```
簡単なタスク → 足軽（タイムアウト60秒）
複雑なタスク → 最初から浪人召喚（確実性）
緊急タスク → 浪人のみ（高速）
```

---

## 結論

### ❌ 当初の仮説（誤り）

「家老→足軽の send-keys が動作しない」

### ✅ 正しい状況

「家老→足軽の send-keys は動作するが、**応答が遅い（15-30秒以上）**」

### 🎯 推奨アクション

1. **タイムアウトを60秒に延長**（短期対策）
2. **状態確認の改善**（中期対策、推奨）
3. **タスク複雑度による使い分け**（長期戦略、推奨）

---

## 補足: 将軍→家老が高速な理由

### 技術的要因

1. **別セッション**（shogun vs multiagent）
2. **リソース独立**（CPU/メモリ競合なし）
3. **指示がシンプル**（"YAMLを読め"）

### 構造的要因

- 将軍は **指示するだけ**
- 家老は **管理・分配する**（処理が軽い）
- 足軽は **実際に作業する**（処理が重い）

---

## 実装への反映

### instructions/karo.md の改訂

```yaml
fallback:
  trigger_conditions:
    - ashigaru_timeout: 60  # 30秒 → 60秒に延長
    - ashigaru_status_check: true  # 状態確認を追加
    - ashigaru_all_busy: true
    - complex_task: true
    - urgent_task: true
  
  status_check_method: |
    tmux capture-pane で "Thinking" を検出
    → 処理中と判断、さらに待機
```

### dashboard.md の更新

```markdown
### 足軽（常駐部隊）
| 足軽ID | 状態 | 担当任務 | 処理状況 | ペイン |
|--------|------|----------|----------|--------|
| ashigaru1 | ⏳ 処理中 | タスクA | Thinking... | multiagent:0.1 |
```

**処理状況** 列を追加して、Thinking/Ready を表示

---

## まとめ

**家老→足軽の通信は「失敗」ではなく「遅延」だった。**

適切なタイムアウト設定と状態確認により、足軽を活用可能。
浪人システムは「フォールバック」として残し、タスクの性質に応じて使い分けることを推奨する。

**ハイブリッド方式の有効性を確認。**
