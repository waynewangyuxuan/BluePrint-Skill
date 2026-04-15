# Error Handling Stdlib Template

Use this as a starting point for the error handling stdlib module in a Blueprint.

---

```markdown
# Error Handling

Shared failure modes and recovery strategies for all sub-skills in this Blueprint.

Used by: {list all sub-skills}

---

## Core Principle

Degrade gracefully, never hallucinate. If a step cannot produce reliable output, say so — do not fill gaps with invented data.

---

## AI-Specific Failure Modes

These failures are inherent to AI runtimes and should be anticipated in every Blueprint.

| Failure mode | Detection | Recovery |
|---|---|---|
| Malformed JSON output | JSON parse error when reading agent output | Re-attempt once with explicit "produce valid JSON" instruction. If still invalid, log the raw output and skip this unit. |
| Hallucinated file path | `Glob` or `Read` returns file-not-found | Remove the reference. Never assume a file exists without checking. |
| Contract violation | Output missing required fields or values out of range | Log which fields failed. Re-attempt with the contract pasted into the prompt. If still failing, skip with warning. |
| Context overflow | Agent output is truncated or incoherent mid-sentence | The scope was too large. Split the work into smaller units and retry. |
| Stale state reference | Agent references data from a previous run that no longer exists | Re-read current state from disk. Never trust in-memory assumptions across steps. |

---

## Domain-Specific Failure Modes

{Add failure modes specific to this Blueprint's domain.}

| Failure mode | Detection | Recovery |
|---|---|---|
| {failure 1} | {how to detect} | {what to do} |
| {failure 2} | {how to detect} | {what to do} |

---

## Retry Policy

- Maximum **1 retry** per step. If a step fails twice, skip it and continue.
- Never retry the entire pipeline — retry only the failing unit of work.
- Log every retry with: what failed, why, what was retried, whether the retry succeeded.

## Escalation

When recovery is not possible:
1. Collect all errors into a summary
2. Report to the user with: what succeeded, what failed, what was skipped
3. Do NOT present partial results as complete — always flag gaps
```
