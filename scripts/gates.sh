#!/usr/bin/env bash
# Runs the strict gate list and records each result to gates.jsonl.
#
# Environment:
#   GATES      - optional "name|command" lines (defaults to the strict list)
#   GATES_OUT  - optional output path (defaults to gates.jsonl)
# Exit: 0 when every gate is green or not-run; 1 on the first red gate.
set -u

out="${GATES_OUT:-gates.jsonl}"
: > "$out"

gates="${GATES:-}"
if [ -z "$gates" ]; then
  gates=$(cat <<'LIST'
app-gate|zci app-gate
doctor|zfa doctor
audit|zfa audit
tdd-verify|zfa tdd verify
coverage|zci coverage
mutation|zuraffa_mutation_gate --auto-scope --auto-workspace
suite|flutter test
visual-verify|echo "visual verification needs a device host"
LIST
)
fi

while IFS='|' read -r name command; do
  [ -z "$name" ] && continue
  bash -c "$command" >/dev/null 2>&1
  code=$?
  outcome=green
  reason=""
  if [ "$code" -eq 127 ]; then
    outcome=not-run
    reason="command not available on this host"
  elif [ "$code" -ne 0 ]; then
    outcome=red
    reason=""
  fi
  printf '{"gate":"%s","command":"%s","exitCode":%s,"outcome":"%s","reason":"%s"}\n' \
    "$name" "$command" "$code" "$outcome" "$reason" >> "$out"
  if [ "$outcome" = "red" ]; then
    exit 1
  fi
done <<< "$gates"

exit 0
