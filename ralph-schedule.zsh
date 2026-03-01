#!/usr/bin/env zsh
set -euo pipefail

# Ralph Scheduler — Parse task dependencies, toposort, show parallel batches
# Usage: ./ralph-schedule.zsh [--json]
#
# Reads TASKS.md, builds a dependency DAG, and outputs execution levels.
# Tasks in the same level have no mutual dependencies and can run in parallel.

SCRIPT_DIR="$(cd "$(dirname "${0}")" && pwd)"
TASKS_FILE="$SCRIPT_DIR/TASKS.md"
JSON_OUTPUT=false
[[ "${1:-}" == "--json" ]] && JSON_OUTPUT=true

BOLD='\033[1m' GREEN='\033[0;32m' YELLOW='\033[1;33m'
BLUE='\033[0;34m' RED='\033[0;31m' CYAN='\033[0;36m' NC='\033[0m'

# ── Parse tasks ─────────────────────────────────────────────
typeset -A task_title task_tag task_deps task_status
typeset -a all_tasks

while IFS= read -r line; do
  # Match: - [ ] Task N: or - [x] Task N:
  if [[ "$line" =~ '^\- \[([ x])\] Task ([0-9]+):(.*)$' ]]; then
    status="${match[1]}"
    num="${match[2]}"
    rest="${match[3]}"
    all_tasks+=("$num")

    [[ "$status" == "x" ]] && task_status[$num]="done" || task_status[$num]="pending"

    # Extract (needs: N, M, ...)
    if [[ "$rest" =~ '\(needs: *([0-9, ]+)\)' ]]; then
      task_deps[$num]="${match[1]}"
    else
      task_deps[$num]=""
    fi

    # Extract [@tag]
    if [[ "$rest" =~ '\[@([a-z]+)\]' ]]; then
      task_tag[$num]="${match[1]}"
    else
      task_tag[$num]="untagged"
    fi

    # Extract title (before — or (needs:))
    title="${rest%%(*}"
    title="${title%% —*}"
    title="${title## }"
    title="${title%% }"
    task_title[$num]="$title"
  fi
done < "$TASKS_FILE"

if [[ ${#all_tasks[@]} -eq 0 ]]; then
  print "No tasks found in TASKS.md"
  exit 0
fi

# ── Validate deps (cycle detection + missing refs) ──────────
for num in "${all_tasks[@]}"; do
  if [[ -n "${task_deps[$num]}" ]]; then
    deps=(${(s:,:)task_deps[$num]})
    for dep in "${deps[@]}"; do
      dep="${dep## }"
      dep="${dep%% }"
      if [[ -z "${task_status[$dep]:-}" ]]; then
        print "${RED}Error: Task $num depends on non-existent Task $dep${NC}"
        exit 1
      fi
    done
  fi
done

# ── Build execution levels (Kahn's algorithm) ──────────────
# Only consider pending tasks
typeset -A in_degree
typeset -a pending_tasks

for num in "${all_tasks[@]}"; do
  [[ "${task_status[$num]}" == "done" ]] && continue
  pending_tasks+=("$num")
  in_degree[$num]=0
done

# Calculate in-degrees (only counting pending deps)
for num in "${pending_tasks[@]}"; do
  if [[ -n "${task_deps[$num]}" ]]; then
    deps=(${(s:,:)task_deps[$num]})
    count=0
    for dep in "${deps[@]}"; do
      dep="${dep## }"; dep="${dep%% }"
      # Only count if the dep is also pending (not done)
      if [[ "${task_status[$dep]:-done}" == "pending" ]]; then
        count=$((count + 1))
      fi
    done
    in_degree[$num]=$count
  fi
done

# Kahn's toposort into levels
typeset -a levels
level_num=0
remaining=${#pending_tasks[@]}

while [[ $remaining -gt 0 ]]; do
  # Find all tasks with in_degree 0
  typeset -a current_level=()
  for num in "${pending_tasks[@]}"; do
    [[ -z "${in_degree[$num]:-}" ]] && continue
    [[ "${in_degree[$num]}" -eq 0 ]] && current_level+=("$num")
  done

  if [[ ${#current_level[@]} -eq 0 ]]; then
    print "${RED}Error: Circular dependency detected among remaining tasks${NC}"
    for num in "${pending_tasks[@]}"; do
      [[ -n "${in_degree[$num]:-}" ]] && [[ "${in_degree[$num]}" -gt 0 ]] && \
        print "  Task $num (in_degree=${in_degree[$num]})"
    done
    exit 1
  fi

  level_num=$((level_num + 1))
  levels+=("${(j:,:)current_level}")

  # Remove current level from graph
  for num in "${current_level[@]}"; do
    unset "in_degree[$num]"
    remaining=$((remaining - 1))

    # Decrease in_degree for dependents
    for other in "${pending_tasks[@]}"; do
      [[ -z "${in_degree[$other]:-}" ]] && continue
      if [[ -n "${task_deps[$other]}" ]]; then
        deps=(${(s:,:)task_deps[$other]})
        for dep in "${deps[@]}"; do
          dep="${dep## }"; dep="${dep%% }"
          if [[ "$dep" == "$num" ]]; then
            in_degree[$other]=$((in_degree[$other] - 1))
          fi
        done
      fi
    done
  done
done

# ── Output ──────────────────────────────────────────────────
done_count=0
for num in "${all_tasks[@]}"; do
  [[ "${task_status[$num]}" == "done" ]] && done_count=$((done_count + 1))
done

if [[ "$JSON_OUTPUT" == true ]]; then
  # JSON output for programmatic consumption
  print "{"
  print "  \"total\": ${#all_tasks[@]},"
  print "  \"completed\": ${done_count},"
  print "  \"levels\": ["
  for ((l = 1; l <= ${#levels[@]}; l++)); do
    tasks_in_level=(${(s:,:)levels[$l]})
    comma=""
    [[ $l -lt ${#levels[@]} ]] && comma=","
    print -n "    ["
    for ((t = 1; t <= ${#tasks_in_level[@]}; t++)); do
      num="${tasks_in_level[$t]}"
      tc=""
      [[ $t -lt ${#tasks_in_level[@]} ]] && tc=","
      print -n "{\"id\":${num},\"title\":\"${task_title[$num]}\",\"tag\":\"${task_tag[$num]}\"}${tc}"
    done
    print "]${comma}"
  done
  print "  ]"
  print "}"
else
  # Human-readable output
  print "${BOLD}Task Schedule${NC} (${done_count}/${#all_tasks[@]} complete)"
  print ""

  if [[ $done_count -gt 0 ]]; then
    print "${GREEN}Completed:${NC}"
    for num in "${all_tasks[@]}"; do
      [[ "${task_status[$num]}" == "done" ]] && print "  ${GREEN}✓${NC} Task ${num}: ${task_title[$num]} [${task_tag[$num]}]"
    done
    print ""
  fi

  for ((l = 1; l <= ${#levels[@]}; l++)); do
    tasks_in_level=(${(s:,:)levels[$l]})
    parallel_label=""
    [[ ${#tasks_in_level[@]} -gt 1 ]] && parallel_label=" ${CYAN}(${#tasks_in_level[@]} parallelizable)${NC}"
    print "${BLUE}Level ${l}${parallel_label}${NC}"
    for num in "${tasks_in_level[@]}"; do
      needs_str=""
      [[ -n "${task_deps[$num]}" ]] && needs_str=" ${YELLOW}(needs: ${task_deps[$num]})${NC}"
      print "  Task ${num}: ${task_title[$num]} [${task_tag[$num]}]${needs_str}"
    done
  done

  # Summary
  max_parallel=0
  for level in "${levels[@]}"; do
    count=${#${(s:,:)level}[@]}
    [[ $count -gt $max_parallel ]] && max_parallel=$count
  done
  print ""
  print "${BOLD}Levels:${NC}          ${#levels[@]} (sequential steps)"
  print "${BOLD}Max parallel:${NC}    ${max_parallel} tasks at once"
  print "${BOLD}Speedup:${NC}         ${#pending_tasks[@]} tasks in ${#levels[@]} steps"
fi
