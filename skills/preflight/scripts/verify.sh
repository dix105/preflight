#!/usr/bin/env bash
# verify.sh — Build/test runner with 3-strike escalation logic
# Usage: bash verify.sh /path/to/repo [strike-file]
# 
# Runs build + lint. Tracks consecutive failures.
# Exit codes:
#   0 = pass
#   1 = fail (retry allowed)
#   3 = 3 strikes — STOP and escalate to human

set -uo pipefail

REPO_DIR="${1:-.}"
STRIKE_FILE="${2:-.preflight-strikes}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if [ ! -d "$REPO_DIR" ]; then
  echo "ERROR: Directory not found: $REPO_DIR" >&2
  exit 1
fi

cd "$REPO_DIR"

# --- Load stack info ---
STACK_INFO=$("$SCRIPT_DIR/detect-stack.sh" "$REPO_DIR" 2>/dev/null || echo "BUILD_CMD=unknown")
eval "$STACK_INFO"

# --- Strike counter ---
if [ -f "$STRIKE_FILE" ]; then
  STRIKES=$(cat "$STRIKE_FILE" 2>/dev/null || echo "0")
else
  STRIKES=0
fi

# --- Check if already at 3 strikes ---
if [ "$STRIKES" -ge 3 ]; then
  echo ""
  echo "🛑 PREFLIGHT: 3 STRIKES — ESCALATE TO HUMAN"
  echo ""
  echo "The build/test has failed 3 consecutive times."
  echo "Do NOT attempt another fix. Report to the human with:"
  echo "  1. The exact error message"
  echo "  2. What fixes were attempted"
  echo "  3. Your suspected root cause"
  echo ""
  exit 3
fi

# --- Run build ---
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔨 PREFLIGHT VERIFY (Strike $STRIKES/3)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

BUILD_PASS=true
LINT_PASS=true
TEST_PASS=true
FIRST_ERROR=""

# --- Build ---
if [ "$BUILD_CMD" != "unknown" ]; then
  echo ""
  echo "▶ Build: $BUILD_CMD"
  echo "─────────────────────────────"
  
  BUILD_OUTPUT=$(eval "$BUILD_CMD" 2>&1) || {
    BUILD_PASS=false
    # Capture first error (first line with 'error' or 'Error')
    FIRST_ERROR=$(echo "$BUILD_OUTPUT" | grep -i -m1 "error" || echo "$BUILD_OUTPUT" | tail -5)
  }
  
  if $BUILD_PASS; then
    echo "✅ Build passed"
  else
    echo "❌ Build FAILED"
    echo ""
    echo "First error:"
    echo "$FIRST_ERROR"
    echo ""
    echo "Full output (last 30 lines):"
    echo "$BUILD_OUTPUT" | tail -30
  fi
else
  echo ""
  echo "⚠️ No build command detected — skipping build check"
fi

# --- Lint ---
if [ "$LINT_CMD" != "unknown" ] && $BUILD_PASS; then
  echo ""
  echo "▶ Lint: $LINT_CMD"
  echo "─────────────────────────────"
  
  LINT_OUTPUT=$(eval "$LINT_CMD" 2>&1) || {
    LINT_PASS=false
    FIRST_ERROR=$(echo "$LINT_OUTPUT" | grep -i -m1 "error\|warning" || echo "$LINT_OUTPUT" | tail -5)
  }
  
  if $LINT_PASS; then
    echo "✅ Lint passed"
  else
    echo "⚠️ Lint issues found"
    echo ""
    echo "First issue:"
    echo "$FIRST_ERROR"
    echo ""
    echo "Full output (last 20 lines):"
    echo "$LINT_OUTPUT" | tail -20
  fi
else
  [ "$LINT_CMD" = "unknown" ] && echo "" && echo "⚠️ No lint command detected — skipping lint check"
fi

# --- Summary ---
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if $BUILD_PASS; then
  # Reset strikes on success
  echo "0" > "$STRIKE_FILE"
  echo "✅ PREFLIGHT VERIFY: ALL CLEAR"
  echo ""
  echo "Build: ✅"
  echo "Lint: $(if $LINT_PASS; then echo '✅'; else echo '⚠️ (warnings)'; fi)"
  echo "Strikes: reset to 0"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  exit 0
else
  # Increment strikes
  STRIKES=$((STRIKES + 1))
  echo "$STRIKES" > "$STRIKE_FILE"
  
  echo "❌ PREFLIGHT VERIFY: FAILED (Strike $STRIKES/3)"
  echo ""
  echo "Build: ❌"
  
  if [ "$STRIKES" -ge 3 ]; then
    echo ""
    echo "🛑 3 STRIKES REACHED — STOP CODING"
    echo ""
    echo "Do NOT attempt another fix. Report to the human:"
    echo ""
    echo "  🛑 PREFLIGHT: Stuck after 3 attempts"
    echo ""
    echo "  Error: $FIRST_ERROR"
    echo "  Attempted fixes: [list your 3 attempts]"
    echo "  Suspected root cause: [your analysis]"
    echo "  Suggested next step: [what the human should check]"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    exit 3
  else
    echo ""
    echo "Fix the ROOT CAUSE of this error (not symptoms):"
    echo "  $FIRST_ERROR"
    echo ""
    echo "Then run verify again. ($((3 - STRIKES)) strikes remaining)"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    exit 1
  fi
fi
