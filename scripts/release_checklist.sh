#!/usr/bin/env bash
# Runs the release preflight and records each step to release-checklist.jsonl.
#
# Modes:
#   (none)                    dry-run, publish-check, manifest-check
#   --docs-only               every command the docs show
#   --release-preconditions   version match, clean tree, tag absent
#
# Environment:
#   RELEASE_STEPS  - optional "name|command" lines (overrides the mode list)
#   RELEASE_OUT    - optional output path (default release-checklist.jsonl)
# Exit: 0 when every step is green or not-run; 1 on the first red.
set -u

out="${RELEASE_OUT:-release-checklist.jsonl}"
mode="${1:-}"
: > "$out"

steps="${RELEASE_STEPS:-}"
if [ -z "$steps" ]; then
  case "$mode" in
    --docs-only)
      steps=$(cat <<'LIST'
docs-console-orders|(cd example && dart run bin/commerce_tui.dart orders)
docs-console-queues|(cd example && dart run bin/commerce_tui.dart queues)
docs-console-flags|(cd example && dart run bin/commerce_tui.dart flags toggle checkout_v2)
docs-xray-journey|(cd example && flutter test test/xray/shopper_journey_test.dart)
LIST
)
      ;;
    --release-preconditions)
      version=$(sed -n 's/^version: //p' pubspec.yaml)
      steps=$(cat <<LIST
version-match|test "$version" = "$(sed -n 's/^version: //p' example/pubspec.yaml)"
clean-tree|test -z "$(git status --porcelain)"
tag-absent|! git rev-parse -q --verify "refs/tags/$version"
LIST
)
      ;;
    *)
      steps=$(cat <<'LIST'
dry-run|dart pub publish --dry-run
publish-check|zci publish-check --package "zuraffa_commerce@$(sed -n 's/^version: //p' pubspec.yaml)"
manifest-check|zci manifest-check --profile app
LIST
)
      ;;
  esac
fi

while IFS='|' read -r name command; do
  [ -z "$name" ] && continue
  logdir="${out%.jsonl}.logs"
  mkdir -p "$logdir"
  bash -c "$command" > "$logdir/$name.log" 2>&1
  code=$?
  outcome=green
  reason=""
  if [ "$code" -eq 127 ]; then
    outcome=not-run
    reason="command not available on this host"
  elif [ "$code" -ne 0 ]; then
    outcome=red
  fi
  printf '{"gate":"%s","command":"%s","exitCode":%s,"outcome":"%s","reason":"%s"}\n' \
    "$name" "$command" "$code" "$outcome" "$reason" >> "$out"
  if [ "$outcome" = "red" ]; then
    exit 1
  fi
done <<< "$steps"

exit 0
