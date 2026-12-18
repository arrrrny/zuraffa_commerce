# Tasks: ZC-007 pub.dev Release, Ecosystem Guide & Live Vendure Endpoint Swap Validation

**Input**: Design documents from `specs/007-release-packaging/`

**Prerequisites**: plan.md, spec.md, research.md

**Tests**: MANDATORY for this repo (constitution: 100% TDD). Test tasks precede their implementations; `speckit-tdd-plan` mirrors them into `tdd/test-list.md`.

**Organization**: grouped by user story; paths are relative to the repo root.

## Phase 1: Setup

- [ ] T001 Verify branch `007-release-packaging` and that the umbrella resolves (`flutter pub get`)
- [ ] T002 Pin the preflight commands and their current output on this checkout (`dart pub publish --dry-run`, `zci publish-check`, `zci manifest-check`)

## Phase 2: Foundational

- [x] T003 [U1] [U2] Implement `scripts/release_checklist.sh` with injectable steps, JSONL recording and stop-on-first-red (mirroring `scripts/gates.sh`)

---

## Phase 3: User Story 1 - Publishable package (Priority: P1) 🎯 MVP

**Goal**: the preflight passes and its checks are proven non-vacuous.

**Independent Test**: `bash scripts/release_checklist.sh && dart test test/release/`

- [x] T004 [P] [US1] [A2] [U8] Failing test: the manifest check fails when a `dependency_overrides` entry is injected, passes when clean, in `example/test/release/preflight_test.dart`
- [ ] T005 [P] [US1] [U1] Failing test: the checklist records one line per step with name, command, exit and outcome
- [x] T006 [US1] [A1] [A3] Run the dry-run and the two package checks, record results in `release-checklist.jsonl`

---

## Phase 4: User Story 2 - Ecosystem guide (Priority: P1)

**Goal**: every barrel and walkthrough documented, every documented command run.

**Independent Test**: `bash scripts/release_checklist.sh --docs-only`

- [x] T007 [P] [US2] [A4] README: one section per barrel with a usage snippet in `README.md`
- [x] T008 [P] [US2] [A5] [A6] [A7] README: the X-Ray E2E, TUI, Vendure-swap and demo walkthroughs in `README.md`
- [x] T009 [P] [US2] [A12] ARCHITECTURE.md: bundle, ports, sub-barrels, first-owner rule in `ARCHITECTURE.md`
- [ ] T010 [P] [US2] example README: the demo scenarios in `example/README.md`
- [x] T011 [US2] [U3] [U11] `--docs-only` mode: run every command shown in the docs and fail on a mismatch

---

## Phase 5: User Story 3 - Live Vendure swap validated (Priority: P2)

**Goal**: the configured endpoint is used; an unreachable one fails typed; the mock stays deterministic.

**Independent Test**: `cd example && flutter test test/acceptance/vendure_swap_acceptance_test.dart`

- [x] T012 [P] [US3] [A8] [U5] Failing test: `ZuraffaCommerceConfig(vendureEndpoint: <stub>)` makes the transport target the stub (local `HttpServer`) in `example/test/acceptance/vendure_swap_acceptance_test.dart`
- [x] T013 [P] [US3] [A9] [U6] Failing test: an unreachable endpoint yields a typed failure naming it
- [x] T014 [P] [US3] [A10] [U7] Failing test: the default mock config stays deterministic and makes no network call
- [x] T015 [US3] [A8] [A9] [A10] Implement the swap harness wiring in `example/test/acceptance/vendure_swap_acceptance_test.dart`

---

## Phase 6: User Story 4 - Publish and tag (Priority: P2)

**Goal**: the human-gated release is documented and its preconditions verified.

**Independent Test**: `bash scripts/release_checklist.sh --release-preconditions`

- [x] T016 [P] [US4] [U4] [A11] Failing test: the tag check refuses a version that does not match `pubspec.yaml` in `example/test/release/tag_test.dart`
- [x] T017 [US4] [U4] Implement the release preconditions (version match, clean tree, tag absent) in `scripts/release_checklist.sh`
- [ ] T018 [US4] [A11] Record the publish/tag runbook in `RELEASING.md`

---

## Phase 7: Polish & Cross-Cutting

- [ ] T019 Run the full example suite and the root suite - both green
- [ ] T020 Run `zfa tdd verify --feature specs/007-release-packaging` and resolve findings
- [ ] T021 Final `dart analyze --fatal-infos` - zero issues

---

## Dependencies & Execution Order

- Setup -> Foundational -> stories.
- US1 and US3 are independent; US2 depends on US1's checklist script; US4 depends on US1.
- The actual publish and tag are human-gated and happen after every gate is green.

### MVP Scope

US1 (T004-T006): a passing, provably non-vacuous preflight.

---

## Phase 8: TDD remediation

Findings from `tdd/verification.md` (verdict FAIL). The feature is not done until finding 1 is cleared.

- [ ] T022 [HIGH] Finding 1: record red-first evidence or an explicit waiver for the 007 behaviors (console, swap, preflight, docs)
- [x] T023 [MED] Finding 2: replace the 50ms delay in `example/test/acceptance/vendure_swap_acceptance_test.dart:36` with a completer the stub server completes
- [x] T024 [MED] Finding 3: extract the repo-root resolver into `example/test/support/`
- [ ] T025 [LOW] Finding 4: commit the recorded preflight lines (or quote them in the cycle log) so A1/A3 evidence is durable
- [ ] T026 A11 stays open until the maintainer authorizes the publish and the tag; record them when they happen

## Notes

- No task adds a dependency.
- [P] = different files, no dependency on an incomplete task.
- Publishing is irreversible: T018 is a runbook, and the upload waits for maintainer authorization.
