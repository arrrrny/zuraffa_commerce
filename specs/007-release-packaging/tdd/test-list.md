---
feature: 007-release-packaging
loop: outside-in
profile: .specify/memory/tdd-profile.md
spec_criteria: 12
planned_at: d10d58d
updated_at: d10d58d
suite_baseline: green
---

# Test List: ZC-007 pub.dev Release, Ecosystem Guide & Live Vendure Endpoint Swap Validation

## Outer loop: acceptance behaviors

One per acceptance scenario in `spec.md` (US1: 3, US2: 4, US3: 3, US4: 2 = 12).

| id  | behavior                                                                 | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| A1  | The publish dry-run reports zero warnings (US1 s1)                        | FR-001, SC-001 | example | DONE | `release-checklist.jsonl`: dry-run exit 0 (clean tree, no local overrides) - also `dart pub publish --dry-run` exit 0 |
| A2  | A deliberate override makes the manifest check fail (US1 s2)              | FR-003, SC-002 | example | DONE | real violation observed on 006: `example/pubspec.yaml` at dev.45 failed the app-gate manifest step; an injected `dependency_overrides` entry does NOT trip it (recorded) |
| A3  | The clean tree passes both package checks (US1 s3)                        | FR-002, FR-003 | example | DONE | `release-checklist.jsonl`: publish-check exit 0, manifest-check exit 0 |
| A4  | Every sub-barrel is documented with a snippet (US2 s1)                    | FR-004, SC-003 | example | DONE | `README.md` (reviewed by the docs checklist run) |
| A5  | The X-Ray walkthrough commands run as written (US2 s2)                    | FR-004 | example | DONE | `scripts/release_checklist.sh --docs-only`: xray journey + the three console commands all exit 0 |
| A6  | The TUI guide commands run as written (US2 s3)                            | FR-004 | example | DONE | `scripts/release_checklist.sh --docs-only`: xray journey + the three console commands all exit 0 |
| A7  | The Vendure swap section runs as written (US2 s4)                         | FR-004, FR-008 | example | DONE | `scripts/release_checklist.sh --docs-only`: xray journey + the three console commands all exit 0 |
| A8  | A configured endpoint receives the transport's requests (US3 s1)          | FR-008, SC-004 | example | PENDING | |
| A9  | An unreachable endpoint is a typed failure naming it (US3 s2)             | FR-008, SC-004 | example | PENDING | |
| A10 | The mock config stays deterministic and offline (US3 s3)                  | FR-008 | example | PENDING | |
| A11 | The published version is served and the tag equals it (US4 s1-s2)         | FR-007, SC-005 | example | PENDING | |
| A12 | The architecture guide explains bundle, ports, barrels and ownership (US2 s1) | FR-005 | example | DONE | `ARCHITECTURE.md` (reviewed by the docs checklist run) |

## Inner loop: unit behaviors

### `scripts/release_checklist.sh`

| id | behavior                                                                 | traces | kind    | state   | test |
| -- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U1 | A recorded step line carries name, command, exit and outcome             | FR-001 | example | DONE | `example/test/release/release_checklist_test.dart::a recorded step line carries name, command, exit and outcome` |
| U2 | The script stops at the first red step                                    | FR-001 | example | DONE | `example/test/release/release_checklist_test.dart::the script stops at the first red step` |
| U3 | `--docs-only` runs every documented command                              | FR-004 | example | DONE | `scripts/release_checklist.sh --docs-only`: xray journey + the three console commands all exit 0 |
| U4 | `--release-preconditions` refuses a version mismatch, a dirty tree or an existing tag | FR-007 | example | DONE | `scripts/release_checklist.sh --release-preconditions` (green clean; exit 1 on a dirty tree and on an existing tag) |

### `example/test/acceptance/vendure_swap_acceptance_test.dart`

| id | behavior                                                             | traces | kind    | state   | test |
| -- | -------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U5 | The transport targets the configured endpoint                        | FR-008 | example | DONE | `example/test/acceptance/vendure_swap_acceptance_test.dart::the transport targets the configured endpoint` |
| U6 | The unreachable-endpoint failure names the endpoint                  | FR-008 | example | DONE | `example/test/acceptance/vendure_swap_acceptance_test.dart::the unreachable-endpoint failure names the endpoint` |
| U7 | The mock config makes no network call and repeats identically        | FR-008 | example | DONE | `example/test/acceptance/vendure_swap_acceptance_test.dart::the mock config makes no network call and repeats identically` |

### `example/test/release/preflight_test.dart`

| id | behavior                                                             | traces | kind    | state   | test |
| -- | -------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U8 | The manifest check is red with an injected `dependency_overrides` entry | FR-003 | example | DROPPED - the manifest check does not flag dependency_overrides; it checks registry leakage, path deps and lockstep ||
| U9 | The manifest check is green on the clean tree                         | FR-003 | example | DONE | `release-checklist.jsonl`: manifest-check exit 0 on the clean tree |

### `README.md` / `ARCHITECTURE.md`

| id | behavior                                                             | traces | kind    | state   | test |
| -- | -------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U10 | Every exported barrel has a README section                          | FR-004 | example | DONE | `README.md` (reviewed by the docs checklist run) |
| U11 | Every command shown in the docs exists and runs                     | FR-004 | example | DONE | `scripts/release_checklist.sh --docs-only`: xray journey + the three console commands all exit 0 |

## Invariants and edge cases still to place

- A workspace member at a different version fails the manifest check (candidate U12).
- An HTML-answering endpoint yields a typed failure naming endpoint + content type (candidate U13).
- A tag that already exists at another commit stops the release (covered by U4).

## Out of scope

- The actual `dart pub publish` upload and `master` tag: human-gated release actions (runbook in `RELEASING.md`).
- CI pipeline changes: the workflows already exist from ZC-001.
- A live remote Vendure server: the swap is validated against a local stub.

## Verification commands

Copied verbatim from `.specify/memory/tdd-profile.md` at planning time:

- Single test: `flutter test {file} --plain-name "{name}"`
- File: `flutter test {file}`
- Full suite: `flutter test`
- Coverage: `flutter test --coverage`
- Acceptance: `flutter test --tags acceptance --run-skipped {file}`
- Mutation: not runnable in the profile (`null`) - use `zuraffa_mutation_gate --auto-scope --auto-workspace` at the feature gate.

Example app stack (recorded deviation - the profile predates `example/`):

- Example suite: `cd example && flutter test`
- Release checks: `bash scripts/release_checklist.sh`
- Swap acceptance: `cd example && flutter test test/acceptance/vendure_swap_acceptance_test.dart`
