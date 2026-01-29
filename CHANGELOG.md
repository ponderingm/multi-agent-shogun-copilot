# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [4.1.0] - 2026-01-29

### Added
- Ronin (task tool) support for fallback mechanism
- Hybrid architecture combining persistent workers (Ashigaru) and temporary workers (Ronin)
- `scripts/notify_karo.sh` for reliable send-keys notification

### Changed
- Ashigaru to persistent workers in tmux panes (multiagent:1.2-9)
- Communication method: YAML + send-keys for Ashigaru, task tool for Ronin
- send-keys mechanism now requires two C-m with 0.2s delay for Copilot CLI compatibility

### Fixed
- tmux pane numbering standardization (multiagent:1.1 for Karo, 1.2-9 for Ashigaru)
- send-keys timing issue with Copilot CLI (double C-m requirement)
- Ashigaru unresponsiveness handling via Ronin fallback (60s timeout)

## [3.0.0] - 2026-01-28

### Changed
- Complete architecture overhaul: switched from tmux-based to subagent approach
- Ashigaru now invoked as GitHub Copilot CLI subagents via task tool
- Communication method: YAML files + tmux send-keys notifications

### Removed
- Direct tmux pane management for Ashigaru

## [2.0.0] - 2026-01-XX

### Added
- Initial tmux-based multi-agent system
- Hierarchical structure: Shogun (General) → Karo (Manager) → Ashigaru (Workers)
- YAML-based task distribution and reporting
- Warring States period (Sengoku) themed command structure

### Features
- Parallel task execution across multiple tmux panes
- Project management via `config/projects.yaml`
- Dashboard (`dashboard.md`) for status monitoring

[Unreleased]: https://github.com/yourusername/multi-agent-shogun/compare/v4.1.0...HEAD
[4.1.0]: https://github.com/yourusername/multi-agent-shogun/compare/v3.0.0...v4.1.0
[3.0.0]: https://github.com/yourusername/multi-agent-shogun/compare/v2.0.0...v3.0.0
[2.0.0]: https://github.com/yourusername/multi-agent-shogun/releases/tag/v2.0.0
