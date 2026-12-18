#!/usr/bin/env bash
# hooksman pre-commit source: format + analyze the staged Dart files, then the
# manifest contract for the ecosystem-flutter profile.
# Install with `bash scripts/install_hooks.sh`; bypass with HOOKSMAN=0 or SKIP=1.
set -euo pipefail

staged="$(git diff --cached --name-only --diff-filter=ACM -- '*.dart')"
if [ -n "$staged" ]; then
  # A staged path may contain spaces, so never feed the list to bare xargs.
  while IFS= read -r file; do
    dart format --output=none --set-exit-if-changed "$file"
    dart analyze --fatal-infos "$file"
  done <<< "$staged"
fi
dart run zuraffa_ci:zci manifest-check --profile ecosystem-flutter
