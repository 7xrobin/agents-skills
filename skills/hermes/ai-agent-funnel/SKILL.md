---
name: ai-agent-funnel
description: "Route all incoming coding/development tasks to Claude Code CLI, collecting results back through Hermes."
version: 2.0.0
author: Hermes Agent
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [Orchestration, Claude-Code, Funnel, Single-Agent]
    related_skills: [claude-code]
---

# AI Agent Funnel — Route Tasks to Claude Code

This skill orchestrates all incoming coding and development tasks by dispatching them to **Claude Code CLI in print mode**, then collecting and delivering the results back through Hermes. It acts as a funnel: task goes in, Claude Code works on it, results come back to you here (or via any other connected channel — Telegram, Discord, SMS, etc.).

## How It Works

```
User Task (from any channel)
    │
    ▼
┌───────────────────┐
│   AI Agent Funnel  │
│   (Hermes Agent)   │
└───────┬───────────┘
        │
        ▼
┌───────────────────┐
│   Claude Code     │
│   claude -p "..." │
│   (print mode)    │
└───────┬───────────┘
        │
        ▼
┌───────────────────┐
│  Results stream   │
│  back to Hermes   │
│  → delivered to   │
│    user's channel  │
└───────────────────┘
```

## When to Use

Route to Claude Code when the task is a coding/development task:
- "Build / fix / refactor / implement / add [feature]"
- Code changes, bug fixes, new features
- Code review, testing, analysis
- PR review requests
- Any task that involves reading, writing, or modifying code

Do NOT route when it's a general question, conversation, or non-code task — handle those directly with Hermes tools.

## Prerequisites

- **Claude Code installed:** `npm install -g @anthropic-ai/claude-code`
- **Claude Code authenticated:** `claude auth login --console` (or browser OAuth)
- **Git repo** — Claude Code works best inside a git repository
- **Print mode (`-p`)** — always use print mode for clean non-interactive execution

## Core Pattern: Foreground Dispatch

Use this for most tasks — run Claude Code in foreground and return the results inline.

```python
from hermes_tools import terminal
import json, shlex

def funnel_task(task, workdir="~/workspace"):
    """
    Send a task to Claude Code in print mode, return the result.
    """
    repo_dir = os.path.expanduser(workdir)
    
    # Dispatch to Claude Code (print mode — non-interactive, no PTY needed)
    result = terminal(
        command=f"claude -p {shlex.quote(task)} --allowedTools \"Read,Edit,Write,Bash\" --max-turns 10 --output-format json",
        workdir=repo_dir,
        timeout=300
    )
    
    # Parse the JSON output for clean result extraction
    try:
        data = json.loads(result["output"])
        output = data.get("result", result["output"])
    except (json.JSONDecodeError, KeyError):
        output = result["output"]
    
    # Just print the result — Hermes delivers it to wherever the user is
    print(output[:4000])
    
    return output
```

## Pattern: Background Dispatch (Long Tasks)

For refactors, multi-file changes, or anything that takes more than a few minutes:

```python
from hermes_tools import terminal, process
import json, shlex

def funnel_task_background(task, workdir="~/workspace"):
    """
    Launch Claude Code in the background. Results come back via Hermes
    notification (which delivers to the user's channel automatically).
    """
    result = terminal(
        command=f"claude -p {shlex.quote(task)} --allowedTools \"Read,Edit,Write,Bash\" --max-turns 20 --output-format json",
        workdir=workdir,
        background=True,
        notify_on_complete=True,
        timeout=600
    )
    
    session_id = result.get("session_id")
    print(f"Claude Code started (session: {session_id}). You'll be notified when it finishes.")
    
    return session_id
```

When the background task completes, Hermes automatically pushes the notification to the user's active channel (Telegram, this chat, Discord, SMS — whatever they're connected on).

## Pattern: Code Review (PR Review)

When the user asks for a PR review:

```python
from hermes_tools import terminal
import json, shlex

def funnel_review(pr_url_or_number, repo_path):
    """
    Review a PR using Claude Code.
    """
    # Parse PR number
    if pr_url_or_number.startswith("http"):
        pr_number = pr_url_or_number.rstrip("/").split("/")[-1]
    else:
        pr_number = pr_url_or_number
    
    # Fetch the diff and pipe to Claude Code for review
    diff = terminal(
        command=f"gh pr diff {pr_number}",
        workdir=repo_path
    )
    
    # Claude Code reviews the diff
    result = terminal(
        command=f"echo {shlex.quote(diff['output'])} | claude -p \"Review this PR diff for bugs, security issues, and code quality. Provide specific line-level feedback.\" --allowedTools Read --max-turns 3",
        background=True,
        notify_on_complete=True
    )
    
    print(f"PR #{pr_number} review dispatched to Claude Code. Results will appear here when ready.")
```

## Rules

1. **ALWAYS use print mode (`-p`)** — non-interactive, clean exit, no dialog handling. No PTY needed.
2. **ALWAYS set `--max-turns`** — prevents runaway loops. Start at 10, increase to 20 for complex tasks.
3. **Use `--output-format json`** — structured output with `result` field for clean extraction.
4. **Use `--allowedTools`** — restrict capabilities: `Read,Edit,Write,Bash` covers most needs.
5. **Background mode for long tasks** — use `background=True, notify_on_complete=True` so results auto-deliver.
6. **Results always flow through Hermes** — print your final output and Hermes handles delivery to wherever the user is (this chat, Telegram, Discord, SMS, etc.).
7. **Don't route non-coding tasks** — general questions, research, conversation should use Hermes directly.
8. **Set a realistic `workdir`** — must be a git repo for Claude Code to work properly.

## Pitfalls

1. **Claude Code requires a git repo** — if no project exists, create a scratch one: `cd $(mktemp -d) && git init && claude -p ...`
2. **`-p` mode returns JSON with `--output-format json`** — parse the `result` field from the JSON object for actual output
3. **Costs money** — Claude Code uses Anthropic API credits. Watch `total_cost_usd` in the JSON result.
4. **`--max-turns` is print-mode only** — doesn't apply in interactive sessions. Always use `-p`.
5. **Session resumption requires same directory** — `--continue` works per-directory
6. **Long foreground tasks can hit timeout** — use background mode for anything expected > 2 minutes
7. **First-run per directory shows a trust dialog** — only once, then cached. Print mode (`-p`) skips dialogs entirely.
