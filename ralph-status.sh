#!/usr/bin/env bash
# Ralph Status - Check current progress
# Usage: ./ralph-status.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PRD_FILE="$SCRIPT_DIR/prd.json"
PROGRESS_FILE="$SCRIPT_DIR/progress.txt"

if [[ ! -f "$PRD_FILE" ]]; then
    echo "No prd.json found"
    exit 1
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  RALPH STATUS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Count stories
TOTAL=$(jq '.userStories | length' "$PRD_FILE")
PASSED=$(jq '[.userStories[] | select(.passes == true)] | length' "$PRD_FILE")
PENDING=$((TOTAL - PASSED))

echo "Progress: $PASSED / $TOTAL stories complete"
echo ""

# Show story status
echo "Stories:"
echo "--------"
jq -r '.userStories[] | "  " + (if .passes then "✅" else "⬜" end) + " [" + .id + "] " + .title' "$PRD_FILE"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Show recent progress
if [[ -f "$PROGRESS_FILE" ]] && [[ -s "$PROGRESS_FILE" ]]; then
    echo ""
    echo "Recent Progress (last 10 lines):"
    echo "---------------------------------"
    tail -10 "$PROGRESS_FILE"
fi

# Show recent git commits
echo ""
echo "Recent Commits:"
echo "---------------"
git log --oneline -5 2>/dev/null || echo "  (no git history)"
