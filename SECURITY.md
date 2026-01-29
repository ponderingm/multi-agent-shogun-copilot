# Security Policy / セキュリティポリシー

## English | 日本語

This document is provided in both English and Japanese.
この文書は英語と日本語の両方で提供されています。

---

## 🛡️ Security Policy

### Supported Versions / サポート対象バージョン

We provide security updates for the following versions:

| Version | Supported          |
| ------- | ------------------ |
| 4.x     | :white_check_mark: |
| 3.x     | :white_check_mark: |
| < 3.0   | :x:                |

以下のバージョンに対してセキュリティアップデートを提供します：

| バージョン | サポート状況       |
| ---------- | ------------------ |
| 4.x        | :white_check_mark: |
| 3.x        | :white_check_mark: |
| < 3.0      | :x:                |

---

## 🚨 Reporting a Vulnerability / 脆弱性の報告

### English

If you discover a security vulnerability in multi-agent-shogun, please report it responsibly:

**DO NOT create a public GitHub issue for security vulnerabilities.**

#### Preferred Reporting Methods

1. **GitHub Security Advisories** (Recommended)
   - Go to the [Security tab](https://github.com/YOUR_GITHUB_USERNAME/multi-agent-shogun/security/advisories)
   - Click "Report a vulnerability"
   - Fill in the details

2. **Email**
   - Send an email to: `security@example.com` (Replace with your actual contact)
   - Subject: `[SECURITY] multi-agent-shogun vulnerability report`
   - Include:
     - Description of the vulnerability
     - Steps to reproduce
     - Potential impact
     - Any suggested fixes (optional)

#### What to Expect

- **Initial Response**: Within 48 hours
- **Status Update**: Within 7 days
- **Fix Timeline**: Depends on severity
  - Critical: 1-7 days
  - High: 7-30 days
  - Medium: 30-90 days
  - Low: Best effort

### 日本語

multi-agent-shogun にセキュリティ脆弱性を発見した場合は、責任を持って報告してください：

**セキュリティ脆弱性について公開のGitHub issueを作成しないでください。**

#### 推奨される報告方法

1. **GitHub Security Advisories**（推奨）
   - [Security タブ](https://github.com/YOUR_GITHUB_USERNAME/multi-agent-shogun/security/advisories)にアクセス
   - "Report a vulnerability" をクリック
   - 詳細を記入

2. **メール**
   - メール送信先: `security@example.com`（実際の連絡先に置き換えてください）
   - 件名: `[SECURITY] multi-agent-shogun 脆弱性報告`
   - 含めるべき内容:
     - 脆弱性の説明
     - 再現手順
     - 潜在的な影響
     - 修正案（任意）

#### 期待される対応

- **初期応答**: 48時間以内
- **状況更新**: 7日以内
- **修正スケジュール**: 深刻度による
  - クリティカル: 1-7日
  - 高: 7-30日
  - 中: 30-90日
  - 低: ベストエフォート

---

## 🔒 Security Considerations / セキュリティ上の考慮事項

### English

#### Sensitive Data in Configuration Files

**YAML Files and Logs May Contain Sensitive Information**

This system uses YAML files for inter-agent communication and generates logs during operation. Be cautious about:

1. **Configuration Files** (`config/*.yaml`)
   - May contain project-specific settings
   - Review before committing to public repositories

2. **Queue Files** (`queue/**/*.yaml`)
   - Contain task instructions and reports
   - May include file paths, code snippets, or commands
   - **Should NOT be committed to version control**
   - Added to `.gitignore` by default

3. **Log Files** (`logs/*.log`, `debug.log`)
   - Contain execution history and debug information
   - May include sensitive data from AI responses
   - **Should NOT be committed to version control**
   - Added to `.gitignore` by default

4. **Report Files** (`queue/reports/*.yaml`)
   - Contain agent execution results
   - May include code, error messages, or system information
   - **Should NOT be committed to version control**

#### What to Keep Private

- API keys or tokens (if any are added to config files)
- Personal or proprietary code snippets in logs
- Internal file paths or system information
- Task instructions containing sensitive business logic

#### Safe Practices

```bash
# Check what will be committed
git status
git diff --staged

# Review .gitignore
cat .gitignore

# If sensitive data was committed by mistake:
git filter-repo --path <sensitive_file> --invert-paths
# or use GitHub's guide: https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository
```

### 日本語

#### 設定ファイルの機密データ

**YAMLファイルとログには機密情報が含まれる可能性があります**

このシステムはエージェント間通信にYAMLファイルを使用し、動作中にログを生成します。以下に注意してください：

1. **設定ファイル** (`config/*.yaml`)
   - プロジェクト固有の設定が含まれる可能性
   - 公開リポジトリにコミットする前に確認

2. **キューファイル** (`queue/**/*.yaml`)
   - タスク指示と報告が含まれる
   - ファイルパス、コードスニペット、コマンドが含まれる可能性
   - **バージョン管理にコミットすべきではない**
   - デフォルトで `.gitignore` に追加済み

3. **ログファイル** (`logs/*.log`, `debug.log`)
   - 実行履歴とデバッグ情報が含まれる
   - AIレスポンスからの機密データが含まれる可能性
   - **バージョン管理にコミットすべきではない**
   - デフォルトで `.gitignore` に追加済み

4. **報告ファイル** (`queue/reports/*.yaml`)
   - エージェントの実行結果が含まれる
   - コード、エラーメッセージ、システム情報が含まれる可能性
   - **バージョン管理にコミットすべきではない**

#### 非公開にすべきもの

- APIキーやトークン（設定ファイルに追加された場合）
- ログ内の個人的または独自のコードスニペット
- 内部ファイルパスやシステム情報
- 機密性の高いビジネスロジックを含むタスク指示

#### 安全な慣行

```bash
# コミット予定の内容を確認
git status
git diff --staged

# .gitignore を確認
cat .gitignore

# 誤って機密データをコミットした場合：
git filter-repo --path <機密ファイル> --invert-paths
# または GitHub のガイドを使用: https://docs.github.com/ja/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository
```

---

## 🔐 Known Security Limitations / 既知のセキュリティ制限

### English

1. **AI-Generated Content**
   - This system uses GitHub Copilot CLI / Claude CLI
   - AI-generated code should be reviewed before production use
   - Do not blindly trust AI suggestions for security-critical code

2. **Local Execution**
   - Agents execute commands on your local machine
   - Be cautious with instructions from untrusted sources
   - Review task assignments before execution

3. **YAML File Security**
   - YAML files are used for inter-agent communication
   - Maliciously crafted YAML could be executed
   - Only use this system with trusted input

4. **tmux Session Access**
   - Agents run in tmux sessions
   - Anyone with access to your tmux sessions can view agent activity
   - Secure your development environment appropriately

### 日本語

1. **AI生成コンテンツ**
   - このシステムは GitHub Copilot CLI / Claude CLI を使用
   - AI生成コードは本番使用前にレビューが必要
   - セキュリティクリティカルなコードでAI提案を盲目的に信頼しない

2. **ローカル実行**
   - エージェントはローカルマシン上でコマンドを実行
   - 信頼できないソースからの指示には注意
   - 実行前にタスク割当をレビュー

3. **YAMLファイルのセキュリティ**
   - YAMLファイルはエージェント間通信に使用
   - 悪意のあるYAMLが実行される可能性
   - 信頼できる入力でのみこのシステムを使用

4. **tmuxセッションアクセス**
   - エージェントはtmuxセッション内で動作
   - tmuxセッションにアクセスできる人はエージェント活動を閲覧可能
   - 開発環境を適切に保護

---

## 🛠️ Security Response Process / セキュリティ対応プロセス

### English

1. **Report Reception**
   - Acknowledge receipt within 48 hours
   - Assign severity level (Critical/High/Medium/Low)

2. **Investigation**
   - Reproduce the vulnerability
   - Assess impact and affected versions
   - Develop a fix

3. **Fix Development**
   - Create patch for supported versions
   - Test thoroughly
   - Prepare security advisory

4. **Disclosure**
   - Notify affected users (if applicable)
   - Publish security advisory
   - Release patched versions
   - Update SECURITY.md if needed

5. **Post-Incident**
   - Document lessons learned
   - Improve security practices
   - Thank the reporter (with permission)

### 日本語

1. **報告受領**
   - 48時間以内に受領確認
   - 深刻度レベルを割り当て（クリティカル/高/中/低）

2. **調査**
   - 脆弱性を再現
   - 影響範囲と影響を受けるバージョンを評価
   - 修正を開発

3. **修正開発**
   - サポート対象バージョンのパッチ作成
   - 徹底的にテスト
   - セキュリティアドバイザリを準備

4. **開示**
   - 影響を受けるユーザーに通知（該当する場合）
   - セキュリティアドバイザリを公開
   - パッチ適用版をリリース
   - 必要に応じて SECURITY.md を更新

5. **事後対応**
   - 学んだ教訓を文書化
   - セキュリティ慣行を改善
   - 報告者に感謝（許可を得て）

---

## 📚 Additional Resources / 追加リソース

### English

- [GitHub Security Best Practices](https://docs.github.com/en/code-security)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [CWE (Common Weakness Enumeration)](https://cwe.mitre.org/)

### 日本語

- [GitHub セキュリティベストプラクティス](https://docs.github.com/ja/code-security)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [CWE (共通脆弱性タイプ)](https://cwe.mitre.org/)

---

## 📝 Document History / 文書履歴

| Date       | Version | Changes                     |
| ---------- | ------- | --------------------------- |
| 2026-01-28 | 1.0.0   | Initial security policy     |

| 日付       | バージョン | 変更内容                    |
| ---------- | ---------- | --------------------------- |
| 2026-01-28 | 1.0.0      | 初版セキュリティポリシー    |

---

**Thank you for helping keep multi-agent-shogun secure!**

**multi-agent-shogun のセキュリティ維持にご協力いただきありがとうございます！**
