#!/usr/bin/env zsh
set -euo pipefail

# Ralph Loop — Automated Claude iteration driver
# Usage: ./ralph.zsh [count] [--yes] [--model MODEL] [--task N]
#
# Examples:
#   ./ralph.zsh 20              # Run next 20 ready tasks sequentially
#   ./ralph.zsh 5 --yes         # Run 5 tasks, skip confirmation
#   ./ralph.zsh --model sonnet  # Use a specific model
#   ./ralph.zsh --task 7        # Run only task 7 (for parallel use)

# ── Parse args ──────────────────────────────────────────────
TASK_COUNT=10
AUTO_YES=false
MODEL=""
SPECIFIC_TASK=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --yes|-y) AUTO_YES=true; shift ;;
    --model|-m) MODEL="$2"; shift 2 ;;
    --task|-t) SPECIFIC_TASK="$2"; shift 2 ;;
    [0-9]*) TASK_COUNT="$1"; shift ;;
    *) print "Unknown arg: $1"; exit 1 ;;
  esac
done

# ── Paths ───────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${0}")" && pwd)"
TASKS_FILE="$SCRIPT_DIR/TASKS.md"
PROGRESS_FILE="$SCRIPT_DIR/PROGRESS.md"
PROMPT_FILE="$SCRIPT_DIR/PROMPT.md"
CLAUDE_FILE="$SCRIPT_DIR/CLAUDE.md"
LOG_FILE="$SCRIPT_DIR/.ralph-log.jsonl"

# ── Colors ──────────────────────────────────────────────────
RED='\033[0;31m'  GREEN='\033[0;32m'  YELLOW='\033[1;33m'
BLUE='\033[0;34m' CYAN='\033[0;36m'   BOLD='\033[1m'  NC='\033[0m'

# ── Validate ────────────────────────────────────────────────
for f in "$TASKS_FILE" "$PROMPT_FILE" "$PROGRESS_FILE"; do
  [[ -f "$f" ]] || { print "${RED}Missing: $f${NC}"; exit 1; }
done

# ── Check for placeholders ──────────────────────────────────
if grep -q '{{.*}}' "$CLAUDE_FILE" 2>/dev/null; then
  print "${RED}ERROR: CLAUDE.md still has {{PLACEHOLDER}} values.${NC}"
  print "Run the setup wizard first: ./setup.zsh"
  exit 1
fi

# ── Task counts ─────────────────────────────────────────────
total_tasks=$(grep -c '^\- \[' "$TASKS_FILE" 2>/dev/null || echo 0)
completed_tasks=$(grep -c '^\- \[x\]' "$TASKS_FILE" 2>/dev/null || echo 0)
remaining_tasks=$((total_tasks - completed_tasks))

START_TIME=$(date +%s)

# ── Build Claude args ───────────────────────────────────────
CLAUDE_ARGS=(--print --dangerously-skip-permissions --verbose)
[[ -n "$MODEL" ]] && CLAUDE_ARGS+=(--model "$MODEL")

# ── Specific task mode ──────────────────────────────────────
if [[ -n "$SPECIFIC_TASK" ]]; then
  print "${BLUE}━━━ Ralph: Task ${SPECIFIC_TASK} ━━━${NC}"
  prompt="You are Ralph. Read PROMPT.md for your full instructions, but implement specifically Task ${SPECIFIC_TASK} from TASKS.md (not the first unchecked — Task ${SPECIFIC_TASK} specifically)."

  set +e
  claude "${CLAUDE_ARGS[@]}" "$prompt"
  exit_code=$?
  set -e

  elapsed=$(($(date +%s) - START_TIME))
  completed_now=$(grep -c '^\- \[x\]' "$TASKS_FILE" 2>/dev/null || echo 0)
  print "{\"task\":${SPECIFIC_TASK},\"exit\":${exit_code},\"elapsed\":${elapsed},\"completed\":${completed_now},\"total\":${total_tasks},\"ts\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}" >> "$LOG_FILE"

  [[ $exit_code -ne 0 ]] && { print "${RED}Failed on Task ${SPECIFIC_TASK}.${NC}"; exit 1; }
  print "${GREEN}Task ${SPECIFIC_TASK} complete (${elapsed}s)${NC}"
  exit 0
fi

# ── Sequential mode ─────────────────────────────────────────
print "${BLUE}╔══════════════════════════════════════╗${NC}"
print "${BLUE}║          Ralph Loop v3.0              ║${NC}"
print "${BLUE}╚══════════════════════════════════════╝${NC}"
print ""
print "${BOLD}Progress:${NC} ${completed_tasks}/${total_tasks} done, ${remaining_tasks} remaining"

if [[ "$remaining_tasks" -eq 0 ]]; then
  print "${GREEN}All tasks complete.${NC}"
  exit 0
fi

[[ "$TASK_COUNT" -gt "$remaining_tasks" ]] && TASK_COUNT="$remaining_tasks"
print "${BOLD}Queued:${NC}   ${TASK_COUNT} task(s)"
print ""

grep '^\- \[ \]' "$TASKS_FILE" | head -n "$TASK_COUNT" | while IFS= read -r task; do
  print "  ${YELLOW}${task}${NC}"
done
print ""

if [[ "$AUTO_YES" == false ]]; then
  print -n "Proceed? [y/N] "
  read -r confirm
  [[ "$confirm" =~ ^[yY] ]] || { print "${YELLOW}Aborted.${NC}"; exit 0; }
fi

STALE_COUNT=0
for ((i = 1; i <= TASK_COUNT; i++)); do
  iter_start=$(date +%s)

  print ""
  print "${BLUE}━━━ Iteration ${i}/${TASK_COUNT} ━━━ $(date '+%H:%M:%S') ━━━${NC}"
  print ""

  prompt=$(cat "$PROMPT_FILE")

  MAX_RETRIES=2
  exit_code=1
  for ((retry = 0; retry <= MAX_RETRIES; retry++)); do
    [[ $retry -gt 0 ]] && { print "${YELLOW}Retry ${retry}/${MAX_RETRIES}...${NC}"; sleep $((retry * 3)); }

    set +e
    claude "${CLAUDE_ARGS[@]}" "$prompt"
    exit_code=$?
    set -e

    [[ $exit_code -eq 0 ]] && break
  done

  iter_end=$(date +%s)
  iter_elapsed=$((iter_end - iter_start))

  completed_now=$(grep -c '^\- \[x\]' "$TASKS_FILE" 2>/dev/null || echo 0)
  print "{\"iter\":${i},\"exit\":${exit_code},\"elapsed\":${iter_elapsed},\"completed\":${completed_now},\"total\":${total_tasks},\"retries\":${retry},\"ts\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}" >> "$LOG_FILE"

  if [[ $exit_code -ne 0 ]]; then
    print "${RED}Failed after ${MAX_RETRIES} retries on iteration ${i}. Stopping.${NC}"
    break
  fi

  completed_before=$((completed_tasks + i - 1))
  if [[ "$completed_now" -le "$completed_before" ]]; then
    STALE_COUNT=$((STALE_COUNT + 1))
    print "${YELLOW}Warning: no task completed this iteration (stale x${STALE_COUNT}).${NC}"
    [[ $STALE_COUNT -ge 3 ]] && { print "${RED}3 stale iterations. Stopping.${NC}"; break; }
  else
    STALE_COUNT=0
  fi

  print "${GREEN}Progress: ${completed_now}/${total_tasks} (${iter_elapsed}s)${NC}"
done

total_elapsed=$(($(date +%s) - START_TIME))
completed_final=$(grep -c '^\- \[x\]' "$TASKS_FILE" 2>/dev/null || echo 0)

print ""
print "${GREEN}━━━ Ralph Loop Complete ━━━${NC}"
print "${BOLD}Result:${NC}  ${completed_final}/${total_tasks} tasks done"
print "${BOLD}Time:${NC}    $((total_elapsed / 60))m $((total_elapsed % 60))s"
print "${BOLD}Log:${NC}     .ralph-log.jsonl"
