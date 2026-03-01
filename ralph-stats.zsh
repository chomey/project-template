#!/usr/bin/env zsh
set -euo pipefail

# Ralph Stats — Analyze .ralph-log.jsonl for performance insights
# Usage: ./ralph-stats.zsh

LOG=".ralph-log.jsonl"

if [[ ! -f "$LOG" ]]; then
  echo "No log file found. Run ralph.zsh first."
  exit 0
fi

total=$(wc -l < "$LOG" | tr -d ' ')
successes=$(grep -c '"exit":0' "$LOG" || echo 0)
failures=$((total - successes))

# Elapsed times
times=($(grep -o '"elapsed":[0-9]*' "$LOG" | cut -d: -f2))
if [[ ${#times[@]} -gt 0 ]]; then
  sum=0; min=${times[1]}; max=${times[1]}
  for t in "${times[@]}"; do
    sum=$((sum + t))
    [[ $t -lt $min ]] && min=$t
    [[ $t -gt $max ]] && max=$t
  done
  avg=$((sum / ${#times[@]}))
fi

echo "Ralph Loop Stats"
echo "════════════════════════════"
echo "Iterations:  $total"
echo "Successes:   $successes"
echo "Failures:    $failures"
if [[ ${#times[@]} -gt 0 ]]; then
  echo "Avg time:    ${avg}s"
  echo "Min time:    ${min}s"
  echo "Max time:    ${max}s"
  echo "Total time:  $((sum / 60))m $((sum % 60))s"
fi

# Latest completion count
latest=$(tail -1 "$LOG")
completed=$(echo "$latest" | grep -o '"completed":[0-9]*' | cut -d: -f2)
task_total=$(echo "$latest" | grep -o '"total":[0-9]*' | cut -d: -f2)
echo "Progress:    ${completed}/${task_total} tasks"
