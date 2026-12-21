# Mutation leg: deferred

The mutation leg for this feature is **deferred** until a genuine sweep can run
against a green root baseline. `verification.md` is auditor output and is never
hand-edited.

The current report records `mutation_score: measured` with
`mutants_survived: 1`, while its only mutant row reports
`mutants: 0 (0 killed, 0 excluded by proof, 0 survived)` and is marked
`Survived: Yes | needs triage`. No survivor was ever observed - the sweep
measured zero mutants because the diff scope contains no root production
source. Do not read that row as a real triaged survivor.

Upstream: [arrrrny/zuraffa#2537](https://github.com/arrrrny/zuraffa/issues/2537)
- a zero-mutant run is recorded as a surviving mutant. Re-run the audit once
that is fixed and the root suite baseline is green (the pre-existing `api.txt`
golden failure blocks trustworthy mutation evidence).
