#!/usr/bin/env bash
# Ralph Once - Run a single iteration for testing
# Usage: ./ralph-once.sh
#        MODEL=claude-sonnet-4 ./ralph-once.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Just run ralph.sh with max 1 iteration
"$SCRIPT_DIR/ralph.sh" 1
