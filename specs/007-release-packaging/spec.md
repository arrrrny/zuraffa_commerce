# Feature Specification: ZC-007 pub.dev Release, Ecosystem Guide & Live Vendure Endpoint Swap Validation

**Feature Branch**: `007-release-packaging`

**Created**: 2026-12-18

**Status**: Draft

**Input**: User description: "ZC-007 pub.dev Release, Ecosystem Guide & Live Vendure Endpoint Swap Validation for zuraffa_commerce (IMPLEMENTATION_PLAN.md Phase 7, GitHub issue #7)"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - The package is publishable (Priority: P1)

A maintainer runs the publish preflight and sees zero warnings: no path overrides, no private-registry leakage, a clean manifest, and a dry-run that would publish.

**Why this priority**: Nothing else in this phase matters if the package cannot be published cleanly, and the preflight is the only mechanical proof.

**Independent Test**: Run the dry-run and the two checks on a clean checkout; introduce a path override deliberately and confirm the manifest check turns red.

**Acceptance Scenarios**:

1. **Given** the release branch, **When** the publish dry-run runs, **Then** it reports zero warnings.
2. **Given** a deliberate `dependency_overrides` entry, **When** the manifest check runs, **Then** it fails.
3. **Given** the clean tree, **When** the publish and manifest checks run, **Then** both pass.

---

### User Story 2 - The ecosystem guide is complete (Priority: P1)

A new consumer reads the docs and can import any barrel, run the example, drive the X-Ray E2E suite, launch the TUI, and switch to a live Vendure endpoint - without reading source.

**Why this priority**: The package's value is the whole ecosystem; the docs are the product for a fat umbrella.

**Independent Test**: A checklist walks every documented command on a fresh checkout; each command in the docs runs as written.

**Acceptance Scenarios**:

1. **Given** the README, **When** a reader looks up a sub-barrel, **Then** its contents and one usage snippet are documented.
2. **Given** the X-Ray walkthrough, **When** the reader runs its commands, **Then** the suite runs as described.
3. **Given** the TUI guide, **When** the reader runs it, **Then** the console starts with the documented commands.
4. **Given** the Vendure swap section, **When** the reader follows it, **Then** the app runs against a configured endpoint.

---

### User Story 3 - Live Vendure endpoint swap is validated (Priority: P2)

A maintainer flips the commerce configuration from the deterministic mock to a live endpoint and sees the same flows work (or a typed failure that names the endpoint problem).

**Why this priority**: The swap is the plan's promise for the mock-first architecture; validating it proves the seam rather than assuming it.

**Independent Test**: Point the config at a stub HTTP endpoint and assert the transport uses it; point it at an unreachable one and assert a typed failure.

**Acceptance Scenarios**:

1. **Given** `ZuraffaCommerceConfig(vendureEndpoint: <stub>)`, **When** the bundle starts, **Then** requests go to that endpoint.
2. **Given** an unreachable endpoint, **When** a query runs, **Then** the failure is typed and names the endpoint.
3. **Given** the mock config, **When** the same query runs, **Then** it stays deterministic and offline.

---

### User Story 4 - The release is published and tagged (Priority: P2)

A maintainer publishes the package to pub.dev and tags `master`, and the tag matches the published version.

**Why this priority**: It is the terminal action; it is gated on the maintainer's decision and on the earlier stories passing.

**Independent Test**: After publishing, the tag exists and its version equals `pubspec.yaml`'s.

**Acceptance Scenarios**:

1. **Given** a green preflight, **When** the maintainer publishes, **Then** pub.dev serves the version.
2. **Given** the published version, **When** `master` is tagged, **Then** the tag equals the version and points at the release commit.

### Edge Cases

- A workspace member at a different version: the manifest check fails (lockstep is enforced).
- A dependency that only exists on the private registry: the publish check fails before upload.
- A tag that already exists at another commit: the release stops rather than moving it.
- An endpoint that answers HTML instead of GraphQL: the failure names the endpoint and the content type.
- Docs that reference a command removed by a later change: the docs checklist run catches it.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: `dart pub publish --dry-run` MUST pass with zero warnings on a clean checkout.
- **FR-002**: `zci publish-check` MUST pass.
- **FR-003**: `zci manifest-check` MUST pass with zero path overrides and zero private-registry leakage, and MUST fail when an override is introduced.
- **FR-004**: The README MUST document every barrel with a usage snippet, the X-Ray E2E walkthrough, the TUI launch and the live Vendure swap.
- **FR-005**: `ARCHITECTURE.md` MUST explain the bundle, the ports, the sub-barrels and the first-owner conflict rule.
- **FR-006**: `example/README.md` MUST cover the demo scenarios.
- **FR-007**: The package MUST be published to pub.dev and `master` tagged with the release version (a human-gated release action).
- **FR-008**: The live Vendure swap MUST be validated: a configured endpoint is used by the transport, an unreachable one yields a typed failure naming it, and the mock stays deterministic.
- **FR-009**: The published dependency set MUST contain no private-registry package.

### Key Entities

- **ReleaseChecklist**: the ordered gates (dry-run, publish-check, manifest-check) with their recorded results.
- **EndpointSwap**: the config value, the transport's observed target, and the outcome.
- **ReleaseTag**: version, commit and whether it was pushed.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The publish dry-run reports 0 warnings.
- **SC-002**: Both package checks pass, and the manifest check fails when a path override is injected (non-vacuous).
- **SC-003**: The docs cover 100% of the exported barrels and all four walkthroughs (X-Ray, TUI, Vendure swap, demo).
- **SC-004**: The live-endpoint swap is validated with one success and one typed failure scenario.
- **SC-005**: The release is published and the tag equals the published version.
- **SC-006**: The TDD audit verdict for this feature is PASS or PASS_WITH_GAPS with no blocking finding.

## Assumptions

- Publishing to pub.dev is a human-gated action: the spec requires the preflight, docs and validation to be done by the agent, and the actual upload and tag are executed only when the maintainer authorizes the release.
- A live Vendure demo endpoint may be unavailable; the swap is then validated against a local stub transport plus a recorded cassette, and that is recorded.
- No new dependency is added; the preflight and checks come from the already-installed tooling.
- Earlier phases (ZC-001..006) are merged or stacked beneath this branch.
- The repo constitution applies: no banned dependencies, typed failures, English-only output.
