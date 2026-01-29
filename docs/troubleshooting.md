# トラブルシューティングガイド

よくある問題と解決方法

---

## 1. 🚨 通信トラブル

### 問題: メッセージが入力欄に残って送信されない

**原因**: sleep 時間不足

**解決**: cmd_006 で修正済み（sleep 1.0秒）

**確認**:
```bash
grep "sleep" scripts/notify_*.sh
```

---

### 問題: 足軽が応答しない

**原因**: send-keys では自動実行されない（仕様）

**解決**: 浪人（task ツール）にフォールバック

**タイムアウト**: 60秒

**対処手順**:
1. 足軽の応答を60秒待機
2. タイムアウトした場合、task ツールで浪人を召喚
3. タスクを浪人に割り当て

---

### 問題: ペイン番号が合わない

**原因**: 古いドキュメント参照

**解決**: cmd_002 で修正済み（multiagent:1.1-9 → 1-8）

**確認**:
```bash
tmux list-panes -t multiagent
```

**正しいペイン番号**:
- Pane 0: karo（家老）
- Pane 1-8: ashigaru1-8（足軽）

---

## 2. 🔧 tmux トラブル

### セッションが見つからない

**確認**:
```bash
# セッション一覧
tmux list-sessions

# 特定セッション確認
tmux has-session -t shogun 2>/dev/null && echo "OK" || echo "NG"
tmux has-session -t multiagent 2>/dev/null && echo "OK" || echo "NG"
```

**再作成**:
```bash
bash shutsujin_departure.sh
```

---

### ペインが存在しない

**確認**:
```bash
# 全ペイン確認
tmux list-panes -t multiagent -a

# 特定ペイン確認
tmux list-panes -t multiagent:0.0 2>/dev/null && echo "OK" || echo "NG"
```

**手動作成**:
```bash
# multiagentセッションにペイン追加
tmux split-window -t multiagent

# 特定のペイン番号にする場合は手動で調整
```

**注意**: 自動起動スクリプト（shutsujin_departure.sh）の使用を推奨

---

### ペインのプロンプトが表示されない

**原因**: 初期化処理中 or フリーズ

**確認**:
```bash
# ペインの内容をキャプチャ
tmux capture-pane -t multiagent:0.0 -p | tail -20
```

**対処**:
1. Enter キーを送信: `tmux send-keys -t multiagent:0.0 Enter`
2. それでも反応しない場合、ペインを再起動

---

## 3. 📋 ファイルトラブル

### queue/*.yaml が読めない

**チェックリスト**:
```bash
# 1. ファイル存在確認
ls -la queue/shogun_to_karo.yaml

# 2. パーミッション確認
ls -l queue/*.yaml

# 3. YAML構文チェック
python3 -c "import yaml; yaml.safe_load(open('queue/shogun_to_karo.yaml'))"
```

**解決**:
```bash
# パーミッション修正
chmod 644 queue/*.yaml

# ファイル再作成（空の場合）
echo "tasks: []" > queue/shogun_to_karo.yaml
```

---

### 報告書が空

**原因**:
- 足軽のタスク実行中
- タイムアウト
- 実行エラー

**確認**:
```bash
# 報告書の存在と内容確認
ls -la queue/reports/
cat queue/reports/ashigaru1_report.yaml
```

**対処**:
1. タスク実行状況確認
2. タイムアウト時間を延長
3. エラーログ確認（logs/karo_activity.log）

---

### YAMLパースエラー

**エラー例**:
```
yaml.scanner.ScannerError: while scanning a simple key
```

**原因**:
- インデント不正
- 特殊文字のエスケープ漏れ
- コロン（:）の後にスペースがない

**解決**:
```bash
# YAML検証ツール使用
python3 -c "import yaml; yaml.safe_load(open('問題のファイル'))"

# 手動修正
# - インデントは2スペース
# - コロンの後は必ずスペース
# - 特殊文字は引用符で囲む
```

---

## 4. 🎯 タスク実行トラブル

### 浪人（task ツール）が召喚できない

**原因**:
- task ツールの利用不可
- セッション数制限
- パラメータエラー

**確認**:
```bash
# エラーメッセージ確認
tail -20 logs/karo_activity.log | grep -i error
```

**対処**:
1. task ツールのパラメータ確認
2. 既存セッション数確認
3. 代替手段（手動実行）検討

---

### タスクが完了しない

**原因**:
- タスクが大きすぎる
- 無限ループ
- 依存関係の問題

**対処**:

**1. タイムアウト延長**:
```yaml
# queue/tasks/ashigaru1.yaml
timeout: 300  # 5分に延長
```

**2. タスク分割**:
```yaml
tasks:
  - id: cmd_xxx_part1
    description: "タスクの前半"
  - id: cmd_xxx_part2
    description: "タスクの後半"
```

**3. 手動実行**:
```bash
# タスク内容を確認して手動で実行
cat queue/tasks/ashigaru1.yaml
# → 手動でコマンド実行
```

---

### エージェントが応答しない

**症状**: task ツール呼び出し後、長時間待機

**確認**:
```bash
# プロセス確認
ps aux | grep copilot

# タイムアウト設定確認
grep timeout queue/tasks/*.yaml
```

**対処**:
1. デフォルトタイムアウト: 60秒
2. 長時間タスクは事前にタイムアウト延長
3. タイムアウト後は浪人にフォールバック

---

## 5. 📊 ログ確認

### 家老の活動ログ

```bash
# リアルタイム監視
tail -f logs/karo_activity.log

# 最新100行
tail -100 logs/karo_activity.log

# 特定のコマンド検索
grep "cmd_008" logs/karo_activity.log

# エラー検索
grep -i "error" logs/karo_activity.log
grep -i "fail" logs/karo_activity.log
```

---

### タイムスタンプで絞り込み

```bash
# 今日のログ
grep "$(date +%Y-%m-%d)" logs/karo_activity.log

# 最近1時間
find logs/ -name "*.log" -mmin -60 -exec tail -50 {} \;
```

---

### ログファイル一覧

- `logs/karo_activity.log` - 家老の全活動
- `debug.log` - デバッグ情報（ルートディレクトリ）
- 各ペインのtmux履歴: `tmux capture-pane -t [target] -p -S -1000`

---

## 6. 🔄 リカバリ手順

### 完全リセット

**手順**:
```bash
# 1. tmux セッション停止
tmux kill-session -t shogun
tmux kill-session -t multiagent

# 2. ログクリア（オプション）
rm -f logs/*.log
rm -f debug.log

# 3. queue/ クリア（オプション）
rm -f queue/*.yaml
rm -f queue/reports/*.yaml

# 4. 再起動
bash shutsujin_departure.sh
```

**注意**: ログやキューをクリアすると履歴が失われる。必要に応じてバックアップ。

---

### 部分リカバリ

**特定ペインの再起動**:
```bash
# ペインを強制終了
tmux kill-pane -t multiagent:0.1

# 新しいペインを作成
tmux split-window -t multiagent

# エージェント再起動（手動）
# → ペイン内でghを起動
```

---

**報告書の手動作成**:
```bash
# テンプレート
cat > queue/reports/ashigaru1_report.yaml << 'EOF'
ashigaru_id: 1
task_id: cmd_xxx
status: completed
result: "手動で作成した報告"
timestamp: "$(date -Iseconds)"
skill_candidate: "なし"
EOF
```

---

**タスクの再実行**:
```bash
# 1. 失敗したタスクを確認
cat queue/tasks/ashigaru1.yaml

# 2. 報告書を削除
rm -f queue/reports/ashigaru1_report.yaml

# 3. 家老に再実行を指示（YAMLを再配置）
# または手動で実行
```

---

## 7. ⚠️ 既知の問題と回避策

### 問題1: send-keys で自動実行されない

**現象**: `tmux send-keys -t multiagent:0.1 "コマンド" Enter` を実行しても、ペインでコマンドが実行されない。

**原因**: GitHub Copilot CLI の入力バッファ処理が即座に反応しない仕様。

**回避策**: 
- v3.0で task ツール（浪人）に移行済み
- 足軽が応答しない場合、自動的に浪人にフォールバック

**参考**: cmd_003, cmd_006 での検証結果

---

### 問題2: Copilot CLI の入力処理が遅い

**現象**: メッセージがペインの入力欄に残ったまま送信されない。

**原因**: send-keys 後の sleep 時間が不足。

**解決**: cmd_006 で修正済み（sleep 0.5秒 → 1.0秒）

**確認**:
```bash
grep "sleep" scripts/notify_*.sh
# → sleep 1 が設定されていること
```

---

### 問題3: 大量のメッセージで遅延

**現象**: 連続してメッセージを送信すると、処理が遅延する。

**原因**: Copilot CLI の処理速度限界。

**回避策**:
- メッセージをバッチ処理
- 送信間隔を1秒以上空ける
- 緊急度の低いメッセージはまとめて送信

---

### 問題4: ペイン番号のズレ

**現象**: 古いドキュメントに `multiagent:0.0` から `multiagent:0.9` と書かれている。

**正しい番号**: `multiagent:0.0`（家老）、`multiagent:0.1` から `multiagent:0.8`（足軽1-8）

**修正**: cmd_002 で全ドキュメント修正済み

---

### 問題5: 浪人の召喚失敗

**現象**: task ツールが利用できない環境。

**回避策**:
- 手動でタスク実行
- 別の足軽に割り当て
- タスクを簡略化

---

## 8. 📞 サポート情報

### GitHub Issues

問題を報告する際は以下を含めてください：

1. **環境情報**:
```bash
# OS
uname -a

# tmux バージョン
tmux -V

# GitHub Copilot CLI バージョン
gh copilot --version

# セッション状態
tmux list-sessions
tmux list-panes -t multiagent -a
```

2. **ログファイル**:
```bash
# 最新ログを収集
tar czf debug_logs.tar.gz logs/ debug.log queue/
```

3. **再現手順**:
- 何をしたか
- 何が起きたか
- 期待していた動作

---

### ログファイルの提出方法

```bash
# 1. ログ収集
mkdir -p /tmp/shogun_debug
cp -r logs/ /tmp/shogun_debug/
cp debug.log /tmp/shogun_debug/
cp -r queue/ /tmp/shogun_debug/
cp -r config/ /tmp/shogun_debug/

# 2. アーカイブ作成
cd /tmp
tar czf shogun_debug_$(date +%Y%m%d_%H%M%S).tar.gz shogun_debug/

# 3. GitHub Issuesに添付
```

---

### 環境情報の収集方法

```bash
# 診断スクリプト（作成例）
cat > /tmp/collect_info.sh << 'EOF'
#!/bin/bash
echo "=== System Info ==="
uname -a
echo ""

echo "=== tmux Version ==="
tmux -V
echo ""

echo "=== GitHub CLI Version ==="
gh --version
echo ""

echo "=== tmux Sessions ==="
tmux list-sessions
echo ""

echo "=== tmux Panes (multiagent) ==="
tmux list-panes -t multiagent -a
echo ""

echo "=== Queue Files ==="
ls -la queue/
ls -la queue/reports/
echo ""

echo "=== Recent Logs ==="
tail -50 logs/karo_activity.log
EOF

chmod +x /tmp/collect_info.sh
/tmp/collect_info.sh > /tmp/shogun_diagnostic.txt
```

---

### よくある質問（FAQ）

**Q: 足軽は何体まで増やせますか？**

A: 現在は8体まで。`shutsujin_departure.sh` で設定変更可能。

**Q: task ツールとは何ですか？**

A: GitHub Copilot CLI のサブエージェント機能。別プロセスでエージェントを起動できる。

**Q: 浪人とは何ですか？**

A: task ツールで召喚される臨時エージェント。足軽が応答しない場合に使用。

**Q: なぜ send-keys を使わないのですか？**

A: cmd_003, cmd_006 での検証で、自動実行されないことが判明。v3.0で task ツール方式に移行。

**Q: ログはどこに保存されますか？**

A: `logs/karo_activity.log`、`debug.log` など。tmux のペイン履歴は `tmux capture-pane` で取得。

---

## 参考資料

- [cmd_003 通信検証結果](../queue/reports/) - send-keys問題の検証
- [cmd_006 バグ修正内容](../queue/reports/) - sleep時間の修正
- [実運用記録](../logs/karo_activity.log) - 実際の問題と解決策

---

**最終更新**: 2026-01-28  
**バージョン**: 3.0.0  
**作成者**: 浪人（task ツール）
