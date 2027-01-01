#!/usr/bin/env sh
# gate-timeout: 5400
# The local gate: zci reproduces this repository's pull_request workflows.
# Run it as `sh scripts/local_ci.sh` (or `./scripts/local_ci.sh` once
# scripts/install_hooks.sh has made it executable).
#
# Declared budget: this repo was UNDECLARED, so external gate runners fell back
# to a guessed cap and the merge lane's 1800s cap killed the example coverage
# step while it was aliveQuiet. The example coverage step (check_coverage.sh
# example, 112 test files) alone ran ~1175s and the full gate ~1776s on the
# merge lane; 3600 was the fleet floor with headroom on a loaded shared host.
#
# RAISED 3600 -> 5400 (2026-12-28, issue #117): the overall budget is the
# caller-side cap forklift's gate-run.sh reads (repo policy -> bounded-command).
# It was NOT the binding cap in the #114 merge-gate kill — the per-step cap was.
# NOTE the per-step analyze cap (job 1/7 ci__analyze) is the `analyze` job's
# timeout-minutes:30 in arrrrny/zuraffa_ci reusable-flutter.yml (upstream; the
# engine min()s each step against the job budget and --step-timeout can only
# lower it, so a consumer repo cannot raise it). That per-step fix is filed
# upstream; this header raise is the overall cap this repo owns. 5400 gives the
# whole gate 90 min of headroom for host load once the per-step cap is raised.
set -eu

# The pin this repository's CI contract holds: the engine must satisfy ^1.5.7.
ZURAFFA_CI_VERSION="${ZURAFFA_CI_VERSION:-^1.5.7}"
export ZURAFFA_CI_VERSION

# Resolve an engine satisfying the pin before invoking the gate; fail with the
# engine's remedy (exit 2) instead of running a stranger.
. "$(dirname "$0")/zci_engine.sh"
zci_engine_guard || exit 2

exec dart run zuraffa_ci:local_ci "$@"
