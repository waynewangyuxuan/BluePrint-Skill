# Command Module Template

Use this as a starting point for each command `.md` file in a medium Blueprint.
This file lives in the same directory as SKILL.md (e.g., `scan.md`, `build.md`).
For small Blueprints, write this content inline in SKILL.md instead.

---

```markdown
# {Command Name}

{One sentence: what this does.}

## Prerequisites

Load before starting:
1. `stdlib/{module-1}.md` — {why}
2. `stdlib/{module-2}.md` — {why}
3. `contracts/{contract}.md` — {why}

**Context budget:** Total loaded context for this command (entrypoint + this file + stdlib + contracts) should stay under ~500 lines. If prerequisites exceed this, split the command or load stdlib modules only at the step that needs them.

## Precondition Check

{What must be true before running. Check each condition and handle failures:}

1. Check that `{state-directory}/` exists
   - If not: inform user, suggest running `{init-command}` first
2. Check that {required input} is available
   - If not: {what to do}

## Execution

### Step 1: {Step name}

**Autonomy: {explicit | guided | autonomous}**

{Instructions for this step. Reference contracts for data shapes.
Reference stdlib for methodology.}

### Step 2: {Step name}

**Autonomy: {explicit | guided | autonomous}**

{Instructions.}

### Step N: {Step name}

{Continue as needed.}

## Output

{What this command produces. Reference the output contract:}

Write results to `{output-path}` conforming to `contracts/{output-contract}.md`.

Report to the user:
```
{Summary template — what the user sees when the command completes}
```

## Error Handling

Follow `stdlib/error-handling.md`. Command-specific failure modes:

| Failure | Recovery |
|---------|----------|
| {failure mode 1} | {what to do} |
| {failure mode 2} | {what to do} |
```
