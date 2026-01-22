#!/usr/bin/env bash
# Ralph - Autonomous AI Agent Loop for GitHub Copilot CLI
# Inspired by snarktank/ralph (for Amp/Claude Code)
# Adapted for GitHub Copilot CLI
#
# Usage: ./ralph.sh [max_iterations]
# Example: ./ralph.sh 10
#          MODEL=claude-sonnet-4 ./ralph.sh 15

set -e

# ============================================================================
# CONFIGURATION
# ============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PRD_FILE="$SCRIPT_DIR/prd.json"
PROGRESS_FILE="$SCRIPT_DIR/progress.txt"
PROMPT_FILE="$SCRIPT_DIR/PROMPT.md"

MAX_ITERATIONS="${1:-10}"
MODEL="${MODEL:-claude-sonnet-4}"

# ============================================================================
# VALIDATION
# ============================================================================

if [[ ! -f "$PRD_FILE" ]]; then
    echo "Error: prd.json not found at $PRD_FILE"
    echo "Create it first. See prd.json.example for format."
    exit 1
fi

if [[ ! -f "$PROMPT_FILE" ]]; then
    echo "Error: PROMPT.md not found at $PROMPT_FILE"
    exit 1
fi

# Create progress.txt if it doesn't exist
touch "$PROGRESS_FILE"

# Check for jq
if ! command -v jq &> /dev/null; then
    echo "Error: jq is required. Install with: brew install jq"
    exit 1
fi

# Check for copilot
if ! command -v copilot &> /dev/null; then
    echo "Error: GitHub Copilot CLI not found."
    echo "Install with: npm i -g @github/copilot"
    exit 1
fi

# ============================================================================
# FUNCTIONS
# ============================================================================

get_branch_name() {
    jq -r '.branchName // empty' "$PRD_FILE"
}

count_pending_stories() {
    jq '[.userStories[] | select(.passes == false)] | length' "$PRD_FILE"
}

count_total_stories() {
    jq '.userStories | length' "$PRD_FILE"
}

# ============================================================================
# SETUP
# ============================================================================

BRANCH_NAME=$(get_branch_name)
TOTAL_STORIES=$(count_total_stories)

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  RALPH - Autonomous AI Agent Loop"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Model:       $MODEL"
echo "  Iterations:  $MAX_ITERATIONS (max)"
echo "  Stories:     $TOTAL_STORIES total"
echo "  Branch:      ${BRANCH_NAME:-'(not specified)'}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Checkout or create branch if specified
if [[ -n "$BRANCH_NAME" ]]; then
    if git show-ref --verify --quiet "refs/heads/$BRANCH_NAME" 2>/dev/null; then
        git checkout "$BRANCH_NAME" 2>/dev/null || true
    else
        git checkout -b "$BRANCH_NAME" 2>/dev/null || true
    fi
fi

# ============================================================================
# MAIN LOOP
# ============================================================================

for ((i=1; i<=MAX_ITERATIONS; i++)); do
    PENDING=$(count_pending_stories)
    COMPLETED=$((TOTAL_STORIES - PENDING))
    
    echo ""
    echo "┌─────────────────────────────────────────────────────────────┐"
    echo "│  Iteration $i / $MAX_ITERATIONS                                          │"
    echo "│  Progress: $COMPLETED / $TOTAL_STORIES stories complete                        │"
    echo "└─────────────────────────────────────────────────────────────┘"
    
    # Check if all stories are complete
    if [[ "$PENDING" -eq 0 ]]; then
        echo ""
        echo "✅ All stories complete!"
        exit 0
    fi
    
    # Build context file
    CONTEXT_FILE=$(mktemp .ralph-context.XXXXXX.md)
    
    cat << EOF > "$CONTEXT_FILE"
# Ralph Context

## PRD (prd.json)
\`\`\`json
$(cat "$PRD_FILE")
\`\`\`

## Progress Log (progress.txt)
\`\`\`
$(cat "$PROGRESS_FILE")
\`\`\`

## Instructions
$(cat "$PROMPT_FILE")
EOF

    # Run Copilot
    set +e
    OUTPUT=$(copilot \
        --model "$MODEL" \
        --allow-all-tools \
        --deny-tool 'shell(rm -rf)' \
        --deny-tool 'shell(git push)' \
        -p "@$CONTEXT_FILE Follow the instructions in the attached context file. Implement ONE user story, then stop." \
        2>&1 | tee /dev/stderr) || true
    set -e
    
    # Cleanup
    rm -f "$CONTEXT_FILE"
    
    # Check for completion signal
    if echo "$OUTPUT" | grep -q "<promise>COMPLETE</promise>"; then
        echo ""
        echo "✅ Ralph signaled completion!"
        echo ""
        echo "Final status:"
        jq '.userStories[] | {id, title, passes}' "$PRD_FILE"
        exit 0
    fi
    
    # Small delay between iterations
    sleep 2
done

echo ""
echo "⚠️  Max iterations ($MAX_ITERATIONS) reached"
echo ""
echo "Current status:"
jq '.userStories[] | {id, title, passes}' "$PRD_FILE"
