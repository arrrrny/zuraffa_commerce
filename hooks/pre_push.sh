#!/usr/bin/env bash
# hooksman pre-push source: stacked-PR integrity, then the local gate.
# A force-push that drops commits already on the upstream branch orphans every
# PR merged into the old tip - GitHub still reports MERGED - so it is refused.
#
# Gate-failure policy (issue #151): a red gate must never fail SILENTLY. The old
# behavior made every push fail until the root was green, which forced
# `git push --no-verify`. Now, when the gate is red, the hook:
#   1. runs the gate on HEAD;
#   2. when it is red, runs a fast analyze baseline on the merge-base and diffs
#      the analyze issue sets against HEAD:
#        - no NEW analyze failures (HEAD set is a subset of BASE) -> ALLOW the
#          push with a prominent "pre-existing on <base>, not worsened" report
#          (a diff that does not worsen the baseline can be pushed, no bypass);
#        - NEW analyze failures -> BLOCK, listing them;
#        - the red is not an analyze regression (e.g. coverage/mutation) or the
#          baseline cannot be produced -> BLOCK with a clear, non-silent
#          message and a pointer to the documented bypass.
#   3. supports a documented explicit bypass: PRE_PUSH_GATE_BYPASS=1 skips the
#      gate with a loud warning (escape hatch for known base-red periods).
# The merge/CI gate still applies to every push; this hook only decides whether
# the LOCAL pre-push gate blocks, and it never blocks on failures that pre-exist
# on the base and are not worsened by the diff.
set -euo pipefail

GATE_CMD="${PRE_PUSH_GATE_CMD:-sh scripts/local_ci.sh}"

HEAD_LOG=""
BASE_WT=""
HEAD_ANALYZE_LOG=""
BASE_ANALYZE_LOG=""

cleanup() {
  [ -n "$BASE_WT" ] && git worktree remove --force "$BASE_WT" >/dev/null 2>&1 || true
  [ -n "$HEAD_LOG" ] && rm -f "$HEAD_LOG" >/dev/null 2>&1 || true
  [ -n "$HEAD_ANALYZE_LOG" ] && rm -f "$HEAD_ANALYZE_LOG" >/dev/null 2>&1 || true
  [ -n "$BASE_ANALYZE_LOG" ] && rm -f "$BASE_ANALYZE_LOG" >/dev/null 2>&1 || true
  return 0
}
trap cleanup EXIT

# --- stacked-PR integrity (unchanged) ---
upstream="$(git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>/dev/null || true)"
if [ -n "$upstream" ] && ! git merge-base --is-ancestor "$upstream" HEAD; then
  echo "pre-push: HEAD does not contain $upstream - a force-push would drop" >&2
  echo "  already-pushed work (stacked-PR integrity). Rebase the whole stack," >&2
  echo "  or push with --force-with-lease after checking every merged PR." >&2
  exit 1
fi

# --- documented explicit bypass (issue #151) ---
if [ "${PRE_PUSH_GATE_BYPASS:-0}" = "1" ]; then
  echo "pre-push: WARNING PRE_PUSH_GATE_BYPASS=1 - skipping the local gate." >&2
  echo "pre-push:   known base-red escape hatch. The merge/CI gate still applies." >&2
  exit 0
fi

# --- run the gate on HEAD ---
HEAD_LOG="$(mktemp "${TMPDIR:-/tmp}/pre_push_head.XXXXXX.log")"
set +e
"$GATE_CMD" "$@" >"$HEAD_LOG" 2>&1
HEAD_RC=$?
set -e
if [ "$HEAD_RC" -eq 0 ]; then
  echo "pre-push: local gate green."
  exit 0
fi

echo "pre-push: local gate FAILED (exit $HEAD_RC)." >&2
echo "pre-push:   log: $HEAD_LOG" >&2
grep -E 'job [0-9]+/[0-9]+:' "$HEAD_LOG" 2>/dev/null | grep -E 'exit [1-9]' | sed 's/^/pre-push:   /' >&2 || true

# --- baseline: analyze on the merge-base, diff the issue sets ---
issueset() { # $1 = analyze log -> sorted unique "file code" lines (line/col stripped)
  grep '•' "$1" 2>/dev/null \
    | sed -E 's/.*• (.+:[0-9]+:[0-9]+) • ([a-z_]+).*/\1 \2/' \
    | sed -E 's/:[0-9]+:[0-9]+$//' \
    | sort -u
}

BASE_REF=""
if [ -n "$upstream" ]; then
  BASE_REF="$upstream"
else
  BASE_REF="$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||' || true)"
fi
BASE_SHA=""
if [ -n "$BASE_REF" ]; then
  BASE_SHA="$(git merge-base HEAD "$BASE_REF" 2>/dev/null || true)"
fi

BLOCK_REASON=""
if [ -z "$BASE_SHA" ]; then
  BLOCK_REASON="could not determine a base baseline (no upstream/default merge-base); refusing to fail silently - fix the cause, or set PRE_PUSH_GATE_BYPASS=1 if this is a known base-red."
else
  HEAD_ANALYZE_LOG="$(mktemp "${TMPDIR:-/tmp}/pre_push_head_analyze.XXXXXX.log")"
  BASE_ANALYZE_LOG="$(mktemp "${TMPDIR:-/tmp}/pre_push_base_analyze.XXXXXX.log")"
  set +e
  flutter analyze --fatal-infos >"$HEAD_ANALYZE_LOG" 2>&1
  HEAD_ANALYZE_RC=$?
  set -e

  BASE_WT="$(mktemp -d "${TMPDIR:-/tmp}/pre_push_base.XXXXXX")"
  set +e
  git worktree add --detach "$BASE_WT" "$BASE_SHA" >/dev/null 2>&1
  WT_ADD_RC=$?
  if [ "$WT_ADD_RC" -eq 0 ]; then
    ( cd "$BASE_WT" && flutter pub get >/dev/null 2>&1 && flutter analyze --fatal-infos >"$BASE_ANALYZE_LOG" 2>&1 )
    BASE_ANALYZE_RC=$?
  else
    BASE_ANALYZE_RC=127
  fi
  set -e

  if [ "$WT_ADD_RC" -ne 0 ]; then
    BLOCK_REASON="could not create the base worktree (baseline unavailable); refusing to fail silently - fix the cause, or set PRE_PUSH_GATE_BYPASS=1 if this is a known base-red."
  else
    HEAD_ISSUES="$(issueset "$HEAD_ANALYZE_LOG")"
    BASE_ISSUES="$(issueset "$BASE_ANALYZE_LOG")"
    if [ "$BASE_ANALYZE_RC" -ne 0 ] && [ -z "$BASE_ISSUES" ]; then
      BLOCK_REASON="base analyze failed with no parseable issues (inconclusive baseline); refusing to fail silently - fix the cause, or set PRE_PUSH_GATE_BYPASS=1 if this is a known base-red."
    else
      NEW_ISSUES="$(comm -23 <(printf '%s\n' "$HEAD_ISSUES") <(printf '%s\n' "$BASE_ISSUES") | sed '/^$/d')"
      if [ "$HEAD_ANALYZE_RC" -eq 0 ]; then
        BLOCK_REASON="the full gate is red but the analyze baseline is clean, so the red is in a job this hook did not baseline (coverage/mutation/etc.); refusing to fail silently - fix it, or set PRE_PUSH_GATE_BYPASS=1 if it is a known base-red."
      elif [ -n "$NEW_ISSUES" ]; then
        BLOCK_REASON="this diff introduces NEW analyze failures not present on $BASE_REF:"$'\n'"$NEW_ISSUES"
      else
        echo "pre-push: gate is red, but the analyze failures are PRE-EXISTING on $BASE_REF ($BASE_SHA) and this diff adds none." >&2
        echo "pre-push:   pushing per issue #151 (the diff does not worsen the baseline)." >&2
        echo "pre-push:   the merge/CI gate still applies." >&2
        exit 0
      fi
    fi
  fi
  rm -f "$HEAD_ANALYZE_LOG"
fi

echo "pre-push: BLOCKED - $BLOCK_REASON" >&2
echo "pre-push:   full gate log: $HEAD_LOG" >&2
echo "pre-push:   fix the new failures, or if they are a known base-red use:" >&2
echo "pre-push:     PRE_PUSH_GATE_BYPASS=1 git push ...   (documented escape hatch, issue #151)" >&2
exit 1
