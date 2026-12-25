# Mutation leg: measured status

`verification.md` is auditor output and is never hand-edited. This page records
what the mutation leg can and cannot certify, and why.

## What is green

- **Coverage (the `zci coverage` leg).** `sh scripts/check_coverage.sh root`
  prints `zuraffa_commerce 225 / 225 executable lines covered (100.00%)` and
  passes (measured 2026-12-21 on master `39f1b91`). The example app's committed
  floor (`example/coverage-floor.txt`, 100) is enforced by the example CI job.
- **The feature's pinned scope** (`mutation-scope.xml`, the exactly-once
  checkout WAL): `zmutation_gate --config
  specs/004-identity-merchant-dashboard/mutation-scope.xml` reports
  `mutants: 2 (2 killed, 0 excluded by proof, 0 survived)` and passes (43s).

## Why the audit's mutation leg is `measured`

`zfa tdd verify` runs the `mutation:` command from
`.specify/memory/tdd-profile.md` and counts the leg as measured when the run
prints a killed/survived tally. Local automation may not sweep the full scope:
the gate refuses without a per-invocation `--allow-local-full`, and a standing
consent in a config file is exactly what that flag forbids. The profile command
therefore proves the changed slice with `--changed-since origin/master` (the
gate's sanctioned local-automation form). On a spec/evidence-only branch the
slice touches no scoped source: the gate answers
`SKIPPED: diff touches no scoped files` and still prints the zero-mutant tally
`mutants: 0 (0 killed, 0 excluded by proof, 0 survived)` (fixed by
`arrrrny/zuraffa_mutation_gate#80`, closed 2026-12-21 and shipped in
`zuraffa_mutation_gate 0.18.8`, which `^0.18.7` resolves), so the auditor
records `mutation_score: measured` and the verdict is `PASS`.

## What is not certified

- A 100% full-repo mutation score. The root auto-scope is 60 mutants over 9
  files; a full local sweep needs explicit consent and runs at roughly
  5 min/mutant (~5h), longer than one task lives. The partial sweep graded
  42/60 with 2 survivors, both in `mock_vendure_commerce.dart` (string-literal
  `-` mutants on the channel id/token); the branch's test now pins both and
  that file scores `11 (11 killed, 0 survived)`. The example app's full scope
  is the long-running item tracked by #6/#52; its `lib/app.dart` floor was
  settled in #91 (121 killed / 4 excused proofs, closed #88).
