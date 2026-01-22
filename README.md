# Ralph for GitHub Copilot CLI

An autonomous AI agent loop that runs GitHub Copilot CLI repeatedly until all PRD items are complete.

Inspired by [snarktank/ralph](https://github.com/snarktank/ralph) (for Amp/Claude Code), adapted for GitHub Copilot CLI.

## How It Works

```
┌─────────────────────────────────────────────────────────────┐
│  1. You create prd.json with user stories                   │
│  2. Ralph reads PRD, picks first incomplete story           │
│  3. Ralph implements ONE story                              │
│  4. Ralph updates prd.json (passes: true) and progress.txt  │
│  5. Ralph commits changes                                   │
│  6. Loop repeats until all stories complete                 │
└─────────────────────────────────────────────────────────────┘
```

Memory persists through files, not context window:
- `prd.json` - tracks which stories are done
- `progress.txt` - captures learnings for future iterations
- Git history - shows what code was written

## Prerequisites

```bash
# GitHub Copilot CLI
npm i -g @github/copilot

# jq (for JSON parsing)
brew install jq  # macOS
apt install jq   # Ubuntu
```

## Quick Start

```bash
# 1. Copy ralph files to your project
mkdir -p scripts/ralph
cp ralph.sh ralph-once.sh ralph-status.sh PROMPT.md progress.txt scripts/ralph/
chmod +x scripts/ralph/*.sh

# 2. Create your prd.json (see prd.json.example)
cp prd.json.example scripts/ralph/prd.json
# Edit prd.json with YOUR user stories

# 3. Initialize git
git init

# 4. Test with single iteration
./scripts/ralph/ralph-once.sh

# 5. Run the full loop
./scripts/ralph/ralph.sh 15
```

## File Structure

```
scripts/ralph/
├── ralph.sh          # Main loop script
├── ralph-once.sh     # Single iteration (for testing)
├── ralph-status.sh   # Check current progress
├── PROMPT.md         # Instructions for the AI
├── prd.json          # Your user stories (YOU CREATE THIS)
├── prd.json.example  # Example PRD format
└── progress.txt      # Learning log (auto-updated)
```

## PRD Format (prd.json)

```json
{
  "branchName": "feature/my-feature",
  "description": "What this feature does",
  "userStories": [
    {
      "id": "US-001",
      "title": "Short title",
      "description": "As a [user], I want [feature] so that [benefit].",
      "acceptanceCriteria": [
        "Criterion 1",
        "Criterion 2"
      ],
      "priority": 1,
      "passes": false,
      "notes": ""
    }
  ]
}
```

**Important:**
- `priority`: 1 is highest (done first)
- `passes`: starts `false`, Ralph sets to `true` when done
- Keep stories small - each should fit in one context window

## Usage

```bash
# Run with default model (gpt-4o)
./ralph.sh 10

# Use different model
MODEL=claude-sonnet-4 ./ralph.sh 10

# Check status
./ralph-status.sh

# See which stories are done
cat prd.json | jq '.userStories[] | {id, title, passes}'

# See learnings
cat progress.txt

# See git history
git log --oneline
```

## Creating Your PRD

### Option 1: Ask Claude/ChatGPT to convert your requirements

> "Convert this PRD to JSON format with userStories. Each story needs: id, title, description, acceptanceCriteria (array), priority (1=highest), passes (false), notes (empty string). Keep stories atomic - one small task each."

### Option 2: Write it directly

Copy `prd.json.example` and modify with your tasks.

### Story Size Guidelines

**Good (small, atomic):**
- "Add login button to header"
- "Create user database schema"
- "Add form validation for email field"

**Bad (too big):**
- "Build entire authentication system"
- "Create the dashboard"
- "Refactor the API"

## Tips

1. **Watch early iterations** - Observe the first few runs to tune your PRD
2. **Set iteration limits** - Always cap iterations to control costs
3. **Keep stories small** - If it can't be done in one iteration, split it
4. **Use progress.txt** - Add patterns you discover for future iterations
5. **Review commits** - Check git log to see what Ralph actually did

## Credits

- Original Ralph: [snarktank/ralph](https://github.com/snarktank/ralph) by Ryan Carson
- Ralph Pattern: [Geoffrey Huntley](https://ghuntley.com/ralph/)
