# multi-agent-shogun

<div align="center">

**GitHub Copilot CLI Multi-Agent Framework**

*Hybrid approach: Persistent workers (Ashigaru) + On-demand mercenaries (Ronin)*

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub Copilot](https://img.shields.io/badge/GitHub-Copilot-blue)](https://github.com/features/copilot)
[![tmux](https://img.shields.io/badge/tmux-required-green)](https://github.com/tmux/tmux)

[English](README.md) | [Japanese / 日本語](README_ja.md)

</div>

---

## What is this?

**multi-agent-shogun** is a GitHub Copilot CLI-based multi-agent development framework, organized like a feudal Japanese military hierarchy.

**Hybrid Approach (v4.1):**
- **Ashigaru (足軽)**: 8 persistent tmux workers - API cost-effective, always ready
- **Ronin (浪人)**: On-demand task tool agents - reliable fallback for critical tasks

**Why use this?**
- Give one command, get parallel execution by multiple AI agents
- No waiting - delegates immediately, you can continue giving commands
- AI remembers your preferences across sessions (Memory MCP)
- Real-time progress tracking via dashboard
- Cost-efficient: Prioritizes persistent workers, summons mercenaries when needed

```
        You (The Lord)
             │
             ▼ Give orders
      ┌─────────────┐
      │   SHOGUN    │  ← Receives your command, delegates immediately
      └──────┬──────┘
             │ YAML files + tmux
      ┌──────▼──────┐
      │    KARO     │  ← Distributes tasks to workers
      └──────┬──────┘
             │
    ┌─┬─┬─┬─┴─┬─┬─┬─┐
    │1│2│3│4│5│6│7│8│  ← 8 workers execute in parallel
    └─┴─┴─┴─┴─┴─┴─┴─┘
        ASHIGARU
```

---

## 🚀 Quick Start

### 🪟 Windows Users (Most Common)

<table>
<tr>
<td width="60">

**Step 1**

</td>
<td>

📥 **Download this repository**

[Download ZIP](https://github.com/yohey-w/multi-agent-shogun/archive/refs/heads/main.zip) and extract to `C:\tools\multi-agent-shogun`

*Or use git:* `git clone https://github.com/yohey-w/multi-agent-shogun.git C:\tools\multi-agent-shogun`

</td>
</tr>
<tr>
<td>

**Step 2**

</td>
<td>

🖱️ **Double-click `install.bat`**

That's it! The installer handles everything automatically.

</td>
</tr>
<tr>
<td>

**Step 3**

</td>
<td>

✅ **Done!** 10 AI agents are now running.

</td>
</tr>
</table>

#### 📅 Daily Startup (After First Install)

Open **Ubuntu terminal** (WSL) and run:

```bash
cd /mnt/c/tools/multi-agent-shogun
./shutsujin_departure.sh
```

---

<details>
<summary>🐧 <b>Linux / Mac Users</b> (Click to expand)</summary>

### First-Time Setup

```bash
# 1. Clone the repository
git clone https://github.com/yohey-w/multi-agent-shogun.git ~/multi-agent-shogun
cd ~/multi-agent-shogun

# 2. Make scripts executable
chmod +x *.sh

# 3. Run first-time setup
./first_setup.sh
```

### Daily Startup

```bash
cd ~/multi-agent-shogun
./shutsujin_departure.sh
```

</details>

---

<details>
<summary>❓ <b>What is WSL2? Why do I need it?</b> (Click to expand)</summary>

### About WSL2

**WSL2 (Windows Subsystem for Linux)** lets you run Linux inside Windows. This system uses `tmux` (a Linux tool) to manage multiple AI agents, so WSL2 is required on Windows.

### Don't have WSL2 yet?

No problem! When you run `install.bat`, it will:
1. Check if WSL2 is installed
2. If not, show you exactly how to install it
3. Guide you through the entire process

**Quick install command** (run in PowerShell as Administrator):
```powershell
wsl --install
```

Then restart your computer and run `install.bat` again.

</details>

---

<details>
<summary>📋 <b>Script Reference</b> (Click to expand)</summary>

| Script | Purpose | When to Run |
|--------|---------|-------------|
| `install.bat` | Windows: First-time setup (runs install_gh.sh via WSL) | First time only |
| `install_gh.sh` | Installs tmux, GitHub CLI, Copilot CLI extension | First time only |
| `shutsujin_departure.sh` | Creates tmux sessions + starts Copilot CLI + loads instructions | Every day |

### What `install.bat` does automatically:
- ✅ Checks if WSL2 is installed
- ✅ Opens Ubuntu and runs `install_gh.sh`
- ✅ Installs tmux, GitHub CLI, and Copilot CLI extension
- ✅ Creates necessary directories
- ✅ Configures MCP servers for Copilot

### What `shutsujin_departure.sh` does:
- ✅ Creates tmux sessions (shogun + multiagent)
- ✅ Launches GitHub Copilot CLI on all 10 agents (v4.1: dual send-keys for reliability)
- ✅ Automatically loads instruction files for each agent
- ✅ Resets queue files for a fresh start

**After running, all agents are ready to receive commands immediately!**

</details>

---

<details>
<summary>🔧 <b>Prerequisites (for manual setup)</b> (Click to expand)</summary>

If you prefer to install dependencies manually:

| Requirement | How to install | Notes |
|-------------|----------------|-------|
| WSL2 + Ubuntu | `wsl --install` in PowerShell | Windows only |
| tmux | `sudo apt install tmux` | Terminal multiplexer |
| GitHub CLI | `sudo apt install gh` | GitHub official CLI |
| GitHub Copilot CLI | `gh extension install github/gh-copilot` | Copilot CLI extension |

</details>

---

### ✅ What Happens After Setup

After running either option, **10 AI agents** will start automatically:

| Agent | Role | Quantity | Type |
|-------|------|----------|------|
| 🏯 Shogun | Commander - receives your orders | 1 | Persistent (tmux) |
| 📋 Karo | Manager - distributes tasks | 1 | Persistent (tmux) |
| ⚔️ Ashigaru | Workers - execute tasks in parallel | 8 | Persistent (tmux) |
| 🥷 Ronin | On-demand mercenaries - task tool agents | As needed | Temporary (subprocess) |

You'll see tmux sessions created:
- `shogun` - Connect here to give commands
- `multiagent` - 9 panes (Karo + 8 Ashigaru) running in background

**v4.1 Improvements:**
- Dual send-keys transmission (2 times with delay) for reliable command delivery
- Hybrid approach: Ashigaru-first for cost savings, Ronin backup for reliability

---

## 📖 Basic Usage

### Step 1: Connect to Shogun

After running `shutsujin_departure.sh`, all agents automatically load their instructions and are ready to work.

Open a new terminal and connect to the Shogun:

```bash
tmux attach-session -t shogun
```

### Step 2: Give Your First Order

The Shogun is already initialized! Just give your command:

```
Investigate the top 5 JavaScript frameworks and create a comparison table.
```

The Shogun will:
1. Write the task to a YAML file
2. Notify the Karo (manager)
3. Return control to you immediately (you don't have to wait!)

Meanwhile, the Karo distributes the work to Ashigaru workers who execute in parallel.

### Step 3: Check Progress

Open `dashboard.md` in your editor to see real-time status:

```markdown
## In Progress
| Worker | Task | Status |
|--------|------|--------|
| Ashigaru 1 | React research | Running |
| Ashigaru 2 | Vue research | Running |
| Ashigaru 3 | Angular research | Done |
```

---

## ✨ Key Features

### ⚡ 1. Hybrid Parallel Execution (v4.1)

**Ashigaru (足軽)** - Persistent tmux workers:
- Always running in background (no startup cost)
- API cost-efficient (prioritized for routine tasks)
- Handle most workload (80-90%)

**Ronin (浪人)** - On-demand task tool agents:
- Summoned via task tool when Ashigaru are busy or task needs high reliability
- Fresh context, guaranteed completion
- Auto-cleanup after mission complete

```
You: "Research 5 MCP servers"
→ Karo assigns to 5 Ashigaru (cost-effective)
→ If Ashigaru stall, summons Ronin as backup (reliable)
→ Results ready in minutes, not hours
```

### 🔄 2. Non-Blocking Workflow

The Shogun delegates immediately and returns control to you:

```
You: Give order → Shogun: Delegates → You: Can give next order immediately
                                           ↓
                         Workers: Execute in background
                                           ↓
                         Dashboard: Shows results
```

You never have to wait for long tasks to complete.

### 🧠 3. Memory Across Sessions (Memory MCP)

The AI remembers your preferences:

```
Session 1: You say "I prefer simple solutions"
           → Saved to Memory MCP

Session 2: AI reads memory at startup
           → Won't suggest over-engineered solutions
```

### 📡 4. Event-Driven (No Polling)

Agents communicate via YAML files and wake each other with tmux send-keys.
**No API calls are wasted on polling loops.**

**v4.1: Dual Send-Keys:**
- Commands sent twice with 0.5s delay
- Prevents missed wakeups in high-load scenarios
- Ashigaru detects duplicate commands and ignores

### 📸 5. Screenshot Support

VSCode's Claude Code extension lets you paste screenshots to explain issues. This CLI system brings the same capability:

```
# Configure your screenshot folder in config/settings.yaml
screenshot:
  path: "/mnt/c/Users/YourName/Pictures/Screenshots"

# Then just tell the Shogun:
You: "Check the latest screenshot"
You: "Look at the last 2 screenshots"
→ AI reads and analyzes your screenshots instantly
```

**💡 Windows Tip:** Press `Win + Shift + S` to take a screenshot. Configure the save location to match your `settings.yaml` path for seamless integration.

Perfect for:
- Explaining UI bugs visually
- Showing error messages
- Comparing before/after states

### 🧠 Model Configuration

| Agent | Default Model | Notes |
|-------|---------------|-------|
| Shogun | claude-sonnet-4.5 | High-level judgment, delegation |
| Karo | claude-sonnet-4.5 | Task distribution, coordination |
| Ashigaru | claude-haiku-4.5 | Cost-efficient for routine tasks |
| Ronin | Configurable | Can override via task tool model parameter |

**Cost Optimization:**
- Ashigaru use Haiku by default (cost-effective)
- Ronin can use Sonnet/Opus for complex tasks (override via model parameter)
- Shogun/Karo use Sonnet for strategic decisions

### 📁 Context Management

The system uses a three-layer context structure for efficient knowledge sharing:

| Layer | Location | Purpose |
|-------|----------|---------|
| Memory MCP | `memory/shogun_memory.jsonl` | Persistent memory across sessions (preferences, decisions) |
| Global | `memory/global_context.md` | System-wide settings, user preferences |
| Project | `context/{project}.md` | Project-specific knowledge and state |

This design allows:
- Any Ashigaru to pick up work on any project
- Consistent context across agent switches
- Clear separation of concerns
- Knowledge persistence across sessions

### Universal Context Template

All projects use the same 7-section template:

| Section | Purpose |
|---------|---------|
| What | Brief description of the project |
| Why | Goals and success criteria |
| Who | Stakeholders and responsibilities |
| Constraints | Deadlines, budget, limitations |
| Current State | Progress, next actions, blockers |
| Decisions | Decision log with rationale |
| Notes | Free-form notes and insights |

This standardized structure ensures:
- Quick onboarding for any agent
- Consistent information across all projects
- Easy handoffs between Ashigaru workers

### 🛠️ Skills

Skills are not included in this repository by default.
As you use the system, skill candidates will appear in `dashboard.md`.
Review and approve them to grow your personal skill library.

---

## 🏛️ Design Philosophy

### Why Hierarchical Structure?

The Shogun → Karo → Ashigaru hierarchy exists for:

1. **Immediate Response**: Shogun delegates instantly and returns control to you
2. **Parallel Execution**: Karo distributes to multiple Ashigaru simultaneously
3. **Separation of Concerns**: Shogun decides "what", Karo decides "who"

### Why YAML + send-keys?

- **YAML files**: Structured communication that survives agent restarts
- **send-keys**: Event-driven wakeups (no polling = no wasted API calls)
- **No direct calls**: Agents can't interrupt each other or your input
- **v4.1 dual transmission**: Sends command twice (0.5s delay) for reliability in high-load scenarios

### Why Only Karo Updates Dashboard?

- **Single responsibility**: One writer = no conflicts
- **Information hub**: Karo receives all reports, knows the full picture
- **Consistency**: All updates go through one quality gate

### How Skills Work

Skills (`.claude/commands/`) are **not committed to this repository** by design.

**Why?**
- Each user's workflow is different
- Skills should grow organically based on your needs
- No one-size-fits-all solution

**How to create new skills:**
1. Ashigaru report "skill candidates" when they notice repeatable patterns
2. Candidates appear in `dashboard.md` under "Skill Candidates"
3. You review and approve (or reject)
4. Approved skills are created by Karo

This keeps skills **user-driven** — only what you find useful gets added.

---

## 🔌 MCP Setup Guide

MCP (Model Context Protocol) servers extend GitHub Copilot's capabilities. Here's how to set them up:

### What is MCP?

MCP servers give Copilot access to external tools:
- **Notion MCP** → Read/write Notion pages
- **GitHub MCP** → Create PRs, manage issues
- **Memory MCP** → Remember things across sessions
- **Playwright MCP** → Browser automation
- **Sequential Thinking** → Step-by-step reasoning

### Installing MCP Servers

GitHub Copilot CLI uses `~/.copilot/mcp-config.json` for MCP configuration.

If you ran `install_gh.sh`, the config file is already created. Edit it manually:

```json
{
  "mcpServers": {
    "memory": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-memory"],
      "env": {
        "MEMORY_FILE_PATH": "/absolute/path/to/multi-agent-shogun/memory/shogun_memory.jsonl"
      }
    },
    "notion": {
      "command": "npx",
      "args": ["-y", "@notionhq/notion-mcp-server"],
      "env": {
        "NOTION_TOKEN": "your_token_here"
      }
    },
    "github": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-github"],
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "your_pat_here"
      }
    },
    "playwright": {
      "command": "npx",
      "args": ["-y", "@playwright/mcp@latest"]
    },
    "sequential-thinking": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-sequential-thinking"]
    }
  }
}
```

**Important:** Use absolute paths for file paths like `MEMORY_FILE_PATH`.

### Verify Installation

After editing the config, restart Copilot CLI (`exit` and restart). Then use:

```bash
# In Copilot CLI session
# MCP tools are deferred-load. Use ToolSearch to load them first:
ToolSearch("memory")
```

You should see MCP tools available.

---

## 🌍 Real-World Use Cases

### Example 1: Research Task

```
You: "Research the top 5 AI coding assistants and compare them"

What happens:
1. Shogun delegates to Karo
2. Karo assigns:
   - Ashigaru 1: Research GitHub Copilot
   - Ashigaru 2: Research Cursor
   - Ashigaru 3: Research Claude Code
   - Ashigaru 4: Research Codeium
   - Ashigaru 5: Research Amazon CodeWhisperer
3. All 5 research simultaneously
4. Results compiled in dashboard.md
```

### Example 2: PoC Preparation

```
You: "Prepare a PoC for the project in this Notion page: [URL]"

What happens:
1. Karo fetches Notion content via MCP
2. Ashigaru 2: Lists items to clarify
3. Ashigaru 3: Researches technical feasibility
4. Ashigaru 4: Creates PoC plan document
5. All results in dashboard.md, ready for your meeting
```

---

## ⚙️ Configuration

### Language Setting

Edit `config/settings.yaml`:

```yaml
language: ja   # Japanese only
language: en   # Japanese + English translation
```

---

## 🛠️ Advanced Usage

<details>
<summary><b>Script Architecture</b> (Click to expand)</summary>

```
┌─────────────────────────────────────────────────────────────────────┐
│                      FIRST-TIME SETUP (Run Once)                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  install.bat (Windows)                                              │
│      │                                                              │
│      └──▶ first_setup.sh (via WSL)                                  │
│                │                                                    │
│                ├── Check/Install tmux                               │
│                ├── Check/Install Node.js v20+ (via nvm)             │
│                └── Check/Install Claude Code CLI                    │
│                                                                     │
├─────────────────────────────────────────────────────────────────────┤
│                      DAILY STARTUP (Run Every Day)                  │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  shutsujin_departure.sh                                             │
│      │                                                              │
│      ├──▶ Create tmux sessions                                      │
│      │         • "shogun" session (1 pane)                          │
│      │         • "multiagent" session (9 panes, 3x3 grid)           │
│      │                                                              │
│      ├──▶ Reset queue files and dashboard                           │
│      │                                                              │
│      └──▶ Launch Claude Code on all agents                          │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

</details>

<details>
<summary><b>shutsujin_departure.sh Options</b> (Click to expand)</summary>

```bash
# Default: Full startup (tmux sessions + Claude Code launch)
./shutsujin_departure.sh

# Session setup only (without launching Claude Code)
./shutsujin_departure.sh -s
./shutsujin_departure.sh --setup-only

# Full startup + open Windows Terminal tabs
./shutsujin_departure.sh -t
./shutsujin_departure.sh --terminal

# Show help
./shutsujin_departure.sh -h
./shutsujin_departure.sh --help
```

</details>

<details>
<summary><b>Common Workflows</b> (Click to expand)</summary>

**Normal Daily Usage:**
```bash
./shutsujin_departure.sh          # Start everything
tmux attach-session -t shogun     # Connect to give commands
```

**Debug Mode (manual control):**
```bash
./shutsujin_departure.sh -s       # Create sessions only

# Manually start Copilot CLI on specific agents
tmux send-keys -t shogun:0 'gh copilot' Enter
tmux send-keys -t multiagent:0.0 'gh copilot' Enter
```

**Restart After Crash:**
```bash
# Kill existing sessions
tmux kill-session -t shogun
tmux kill-session -t multiagent

# Start fresh
./shutsujin_departure.sh
```

</details>

---

## 📁 File Structure

<details>
<summary><b>Click to expand file structure</b></summary>

```
multi-agent-shogun/
│
│  ┌─────────────────── SETUP SCRIPTS ───────────────────┐
├── install.bat               # Windows: First-time setup
├── first_setup.sh            # Ubuntu/Mac: First-time setup
├── shutsujin_departure.sh    # Daily startup (auto-loads instructions)
│  └────────────────────────────────────────────────────┘
│
├── instructions/             # Agent instruction files
│   ├── shogun.md             # Commander instructions
│   ├── karo.md               # Manager instructions
│   └── ashigaru.md           # Worker instructions
│
├── config/
│   └── settings.yaml         # Language and other settings
│
├── queue/                    # Communication files
│   ├── shogun_to_karo.yaml   # Commands from Shogun to Karo
│   ├── tasks/                # Individual worker task files
│   └── reports/              # Worker reports
│
├── memory/                   # Memory MCP storage
├── dashboard.md              # Real-time status overview
└── CLAUDE.md                 # Project context for Claude
```

</details>

---

## 🔧 Troubleshooting

<details>
<summary><b>MCP tools not working?</b></summary>

GitHub Copilot CLI uses deferred-load for MCP tools. Load them first:

```
# Wrong - tool not loaded
mcp__memory__read_graph()  ← Error!

# Correct - load first with ToolSearch
ToolSearch("select:mcp__memory__read_graph")
mcp__memory__read_graph()  ← Works!
```

Also ensure `~/.copilot/mcp-config.json` is properly configured with absolute paths.

</details>

<details>
<summary><b>Agents not responding?</b></summary>

Check if Copilot CLI is authenticated:

```bash
gh auth status
gh extension list
```

If not authenticated:
```bash
gh auth login
```

</details>

<details>
<summary><b>Workers stuck?</b></summary>

Check the worker's pane:
```bash
tmux attach-session -t multiagent
# Use Ctrl+B then number to switch panes
```

</details>

---

## 📚 tmux Quick Reference

| Command | Description |
|---------|-------------|
| `tmux attach -t shogun` | Connect to Shogun |
| `tmux attach -t multiagent` | Connect to workers |
| `Ctrl+B` then `0-8` | Switch between panes |
| `Ctrl+B` then `d` | Detach (leave running) |
| `tmux kill-session -t shogun` | Stop Shogun session |
| `tmux kill-session -t multiagent` | Stop worker sessions |

---

## 🙏 Credits

Based on [Claude-Code-Communication](https://github.com/Akira-Papa/Claude-Code-Communication) by Akira-Papa.

---

## 📄 License

MIT License - See [LICENSE](LICENSE) for details.

---

<div align="center">

**Command your AI army. Build faster.**

</div>
