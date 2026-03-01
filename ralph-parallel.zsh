#!/usr/bin/env zsh
set -euo pipefail

# Ralph Parallel — Run independent tasks concurrently via git worktrees
# Usage: ./ralph-parallel.zsh [--max N] [--model MODEL] [--dry-run]
#
# Processes task DAG level-by-level. Tasks within a level run in parallel,
# each in its own git worktree to avoid file conflicts.
#
# Examples:
#   ./ralph-parallel.zsh              # Auto-detect parallelism
#   ./ralph-parallel.zsh --max 3      # Cap at 3 concurrent tasks
#   ./ralph-parallel.zsh --dry-run    # Show plan without executing

MAX_PARALLEL=4
MODEL=""
DRY_RUN=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --max|-p) MAX_PARALLEL="$2"; shift 2 ;;
    --model|-m) MODEL="$2"; shift 2 ;;
    --dry-run|-n) DRY_RUN=true; shift ;;
    *) print "Unknown arg: $1"; exit 1 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${0}")" && pwd)"
WORKTREE_DIR="$SCRIPT_DIR/.ralph-worktrees"

RED='\033[0;31m'  GREEN='\033[0;32m'  YELLOW='\033[1;33m'
BLUE='\033[0;34m' CYAN='\033[0;36m'   BOLD='\033[1m'  NC='\033[0m'

# ── Get schedule as JSON ────────────────────────────────────
schedule=$("$SCRIPT_DIR/ralph-schedule.zsh" --json)
total_levels=$(echo "$schedule" | grep -o '"levels"' | wc -l | tr -d ' ')

# Parse levels using simple line-by-line JSON extraction
# (avoiding jq dependency — works with the structured output from ralph-schedule.zsh)
print "${BLUE}╔══════════════════════════════════════╗${NC}"
print "${BLUE}║       Ralph Parallel v1.0             ║${NC}"
print "${BLUE}╚══════════════════════════════════════╝${NC}"
print ""

# Extract level data by parsing the JSON output
typeset -a levels
level_idx=0
while IFS= read -r line; do
  # Each line with "id" contains tasks for a level
  if [[ "$line" =~ '^\s*\[' && "$line" =~ '"id"' ]]; then
    level_idx=$((level_idx + 1))
    # Extract all task IDs from this line
    ids=$(echo "$line" | grep -o '"id":[0-9]*' | cut -d: -f2 | tr '\n' ',')
    ids="${ids%,}"  # Remove trailing comma
    levels+=("$ids")
  fi
done <<< "$schedule"

if [[ ${#levels[@]} -eq 0 ]]; then
  print "${GREEN}No pending tasks to run.${NC}"
  exit 0
fi

print "${BOLD}Schedule:${NC} ${#levels[@]} levels"
for ((l = 1; l <= ${#levels[@]}; l++)); do
  task_ids=(${(s:,:)levels[$l]})
  par=""
  [[ ${#task_ids[@]} -gt 1 ]] && par=" ${CYAN}(parallel)${NC}"
  print "  Level ${l}: Tasks ${levels[$l]}${par}"
done
print ""

if [[ "$DRY_RUN" == true ]]; then
  print "${YELLOW}Dry run — no tasks executed.${NC}"
  exit 0
fi

# ── Process levels ──────────────────────────────────────────
MODEL_ARGS=""
[[ -n "$MODEL" ]] && MODEL_ARGS="--model $MODEL"

for ((l = 1; l <= ${#levels[@]}; l++)); do
  task_ids=(${(s:,:)levels[$l]})
  task_count=${#task_ids[@]}

  print ""
  print "${BLUE}━━━ Level ${l}/${#levels[@]}: ${task_count} task(s) ━━━${NC}"

  if [[ $task_count -eq 1 ]]; then
    # Single task — run directly, no worktree needed
    print "  Running Task ${task_ids[1]} (sequential)..."
    "$SCRIPT_DIR/ralph.zsh" --task "${task_ids[1]}" --yes $MODEL_ARGS || {
      print "${RED}Task ${task_ids[1]} failed. Stopping.${NC}"
      exit 1
    }
  else
    # Multiple tasks — run in parallel with worktrees
    cap=$MAX_PARALLEL
    [[ $task_count -lt $cap ]] && cap=$task_count

    print "  Running ${task_count} tasks (max ${cap} concurrent)..."

    mkdir -p "$WORKTREE_DIR"
    typeset -a pids worktrees
    active=0

    for task_id in "${task_ids[@]}"; do
      # Wait if at capacity
      while [[ $active -ge $cap ]]; do
        wait -n 2>/dev/null || true
        active=$((active - 1))
      done

      branch="ralph-task-${task_id}-$(date +%s)"
      wt_path="$WORKTREE_DIR/task-${task_id}"

      # Clean up stale worktree if exists
      [[ -d "$wt_path" ]] && git -C "$SCRIPT_DIR" worktree remove --force "$wt_path" 2>/dev/null || true

      git -C "$SCRIPT_DIR" worktree add -b "$branch" "$wt_path" HEAD 2>/dev/null

      print "  ${CYAN}Task ${task_id}${NC} → worktree $wt_path"

      # Run in background
      (
        cd "$wt_path"
        ./ralph.zsh --task "$task_id" --yes $MODEL_ARGS > "$wt_path/.ralph-output.log" 2>&1
        echo $? > "$wt_path/.ralph-exit"
      ) &
      pids+=($!)
      worktrees+=("$wt_path")
      active=$((active + 1))
    done

    # Wait for all to finish
    print "  Waiting for ${#pids[@]} tasks..."
    all_ok=true
    for ((p = 1; p <= ${#pids[@]}; p++)); do
      wait "${pids[$p]}" 2>/dev/null || true
      wt="${worktrees[$p]}"
      task_id="${task_ids[$p]}"
      exit_file="$wt/.ralph-exit"

      if [[ -f "$exit_file" ]] && [[ "$(cat "$exit_file")" == "0" ]]; then
        print "  ${GREEN}✓ Task ${task_id} complete${NC}"

        # Merge worktree changes back to main branch
        branch=$(git -C "$wt" branch --show-current)
        git -C "$SCRIPT_DIR" merge --no-edit "$branch" 2>/dev/null || {
          print "  ${YELLOW}Task ${task_id} merge conflict — resolve manually from branch $branch${NC}"
          all_ok=false
          continue
        }
      else
        print "  ${RED}✗ Task ${task_id} failed${NC}"
        [[ -f "$wt/.ralph-output.log" ]] && tail -5 "$wt/.ralph-output.log" | sed 's/^/    /'
        all_ok=false
      fi

      # Cleanup worktree
      git -C "$SCRIPT_DIR" worktree remove --force "$wt" 2>/dev/null || true
      git -C "$SCRIPT_DIR" branch -D "$(git -C "$SCRIPT_DIR" branch --list "ralph-task-${task_id}-*" | head -1 | tr -d ' ')" 2>/dev/null || true
    done

    pids=()
    worktrees=()

    if [[ "$all_ok" == false ]]; then
      print "${YELLOW}Some tasks in level ${l} failed. Fix issues before continuing.${NC}"
      exit 1
    fi
  fi
done

# ── Cleanup ─────────────────────────────────────────────────
rmdir "$WORKTREE_DIR" 2>/dev/null || true

total_elapsed=$(($(date +%s) - START_TIME))
completed_final=$(grep -c '^\- \[x\]' "$SCRIPT_DIR/TASKS.md" 2>/dev/null || echo 0)
total_final=$(grep -c '^\- \[' "$SCRIPT_DIR/TASKS.md" 2>/dev/null || echo 0)

print ""
print "${GREEN}━━━ Ralph Parallel Complete ━━━${NC}"
print "${BOLD}Result:${NC}  ${completed_final}/${total_final} tasks done"
print "${BOLD}Time:${NC}    $((total_elapsed / 60))m $((total_elapsed % 60))s"
