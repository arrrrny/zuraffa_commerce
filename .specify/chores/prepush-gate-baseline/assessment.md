# Chore Assessment: pre-push local_ci gate red on clean master blocks pushes

- **Slug**: prepush-gate-baseline
- **Created**: 2027-01-02T10:00:00Z
- **Source**: https://github.com/arrrrny/zuraffa_commerce/issues/151
- **Verdict**: in scope
- **Size**: small

## Report

Issue #151 (chore, v8.0.0): `hooks/pre_push.sh` unconditionally runs
`sh scripts/local_ci.sh`, and the root `ci__analyze` job is red on a clean
`master` baseline, so every `git push` is refused until the root analyze
failures are fixed (or the hook is bypassed with `--no-verify`). Evidence was
filed on dev.69 (46 analyze issues: 2 ambiguous_export, 4 ambiguous_import,
40 unnecessary_import, plus `export_conflicts_test.dart` compile failure).
Re-measured on the current dev.72 master: `export_conflicts_test.dart` compiles
and passes (6/6), but `--fatal-infos` still reports **2 residual infos** that
fail the gate: one `unnecessary_import` and one
`prefer_function_declarations_over_variables`. Those 2 are the live root-analyze
blocker.

## Summary

Fix the residual root analyze infos on the current master so the `ci__analyze`
job is green on clean master, and harden `hooks/pre_push.sh` so a gate failure
reports/diffs against the base baseline instead of silently blocking, with a
documented explicit bypass. A chore (CI/tooling maintenance), not a bug or a
feature. No behavior change, no new dependencies, no generated-code edits.

## Constitution Check

Honors the `zuraffa_commerce` constitution: zero legacy deps (no new
dependencies added), 100% TDD (the analyze gate is the fail-then-pass evidence;
no behavior added, so no new behavior test is required), default branch
`master` (work on `feat/issue-151` → PR to `master`), zero hand-written
generated-code edits (the `*.zorphy.dart` part is untouched — only a redundant
import in the hand-written library file is removed), committed lockfile rules
respected (pubspec untouched). The hook keeps the stacked-PR integrity check
and still blocks NEW failures — it does not widen the gate to pass, it only
stops blocking on pre-existing base failures.

## Affected Paths

- `lib/src/bundle/zuraffa_commerce_config/zuraffa_commerce_config.dart:1` —
  remove the redundant `zorphy_annotation` import (all used symbols are
  re-exported by `zuraffa_core`, including the generated part's needs).
- `example/test/proofs/zfa_runtime_proofs_test.dart:57` — replace the closure
  variable with a function declaration (`Future<void> pressure() async {}`;
  `ZfaCollectionPressure = Future<void> Function()`), behavior unchanged.
- `hooks/pre_push.sh` — on gate failure, diff against the merge-base baseline
  and report; add a documented bypass env var; keep the stacked-PR guard.
- `.specify/chores/prepush-gate-baseline/assessment.md` — this plan.

## Proposed Approach

**Preferred**:
1. Fix the 2 residual analyze infos (fail-then-pass: `analyze --fatal-infos`
   red → green).
2. Harden `hooks/pre_push.sh`: run the gate; on failure, compare against the
   merge-base baseline and report whether the pushed diff worsens it; provide a
   documented bypass env var; keep the stacked-PR integrity check.
3. Verify: full `flutter analyze --fatal-infos` → 0; `export_conflicts` green;
   the proof test green; full `./scripts/local_ci.sh` green; hook behavior
   (green gate pushes, simulated base-red reports, bypass works).

**Alternatives**:
- (a) Fix only the infos and leave the hook plain — weaker: does not satisfy
  the durable "distinguish pre-existing/base failures / documented bypass"
  ask in the issue's Expected behavior.
- (b) Re-run the full gate against the base on every push — far too slow for a
  pre-push hook (the full gate is ~30 min).

## Verification to run

- `flutter analyze --fatal-infos` → 0 issues (the ci__analyze job).
- `flutter test test/export_conflicts_test.dart` → green (umbrella resolution
  intact after the lib import removal).
- `dart test example/test/proofs/zfa_runtime_proofs_test.dart` → green
  (behavior unchanged by the lint refactor).
- `./scripts/local_ci.sh` (full 7-job gate) → green.
- Hook: a green gate allows the push; a simulated base-red reports the baseline
  diff and does not silently block; the bypass env var skips loudly.

## Risks & Considerations

- Low. The hook change must keep the stacked-PR integrity check and still block
  genuinely new failures (the baseline comparison allows only pushes whose diff
  does not worsen the base). The `example/` dependency-train incoherence
  (#152) is a separate pre-existing chore, out of scope unless the full gate
  flags it as the root-analyze blocker.

## Open Questions

- none
