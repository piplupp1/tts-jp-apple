# Bugfix Role

## Purpose

Keep bug fixes focused: reproduce or narrow the failure, isolate one root cause, patch narrowly, and verify.

## Read This When

Read this for any task whose primary goal is fixing an existing defect or regression. Also read one primary touched-layer role selected by `docs/README.md`.

## Hard Rules

- Restate observed behavior, expected behavior, affected path, and reproduction input.
- Reproduce locally or narrow the failing code path before patching.
- Name one primary root cause.
- Apply the smallest safe patch.
- Preserve public API and UI structure unless the bug is the contract or layout itself.
- Verify with a focused test, existing suite, build/lint/typecheck, or manual reproduction.
- Update current-state docs only when the fix changes documented behavior, a public contract, runtime operation, data ownership, or documented code ownership. A fix that only restores already-documented behavior does not need a documentation edit.

## Project Patterns

- The user report and acceptance criteria define the target outcome.
- Current code and tests show existing runtime behavior; current-state feature docs describe intended current product behavior.
- If code and current-state docs disagree, verify the runtime path and update the stale side; never use planned/todo files as implemented truth.
- Correlate client and server logs with one request id; cross-tier failures: skill `cross-tier-failure-triage`.
- Prefer existing structured logs; remove temporary debug logs before finishing.

## Do Not

- Do not patch from a vague guess.
- Do not implement adjacent feature requests.
- Do not introduce speculative abstractions.
- Do not hide errors with empty success responses or fallback data.
- Do not widen DB queries without checking tenant/user/status filters.
- Do not change API shape without updating API expectations and feature docs.
- Do not claim fixed without a verification signal.

## Verification

Report:

```text
Root cause:
- ...

Fix:
- ...

Verification:
- [command or manual check] -> [result]

Docs updated:
- ... / none

Known limits:
- ... / none
```

If verification was skipped, include the exact command and reason under `Known limits`.
