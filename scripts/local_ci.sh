#!/usr/bin/env sh
# The local gate: zci reproduces this repository's pull_request workflows.
# Run it as `sh scripts/local_ci.sh` (or `./scripts/local_ci.sh` once
# scripts/install_hooks.sh has made it executable).
set -eu

# The pin this repository's CI contract holds: the engine must satisfy ^1.5.7.
ZURAFFA_CI_VERSION="${ZURAFFA_CI_VERSION:-^1.5.7}"
export ZURAFFA_CI_VERSION

# Resolve an engine satisfying the pin before invoking the gate; fail with the
# engine's remedy (exit 2) instead of running a stranger.
. "$(dirname "$0")/zci_engine.sh"
zci_engine_guard || exit 2

exec dart run zuraffa_ci:local_ci "$@"
