# Entrypoint Template

Choose the template that matches your Blueprint size.

---

## Small Blueprint (1-2 commands, all inline)

```markdown
---
name: {blueprint-name}
description: >
  {What this Blueprint does. Include trigger phrases.
  Be specific and slightly "pushy" to ensure Claude activates the skill.}
---

# {Blueprint Name}

{One sentence: the purpose of this Blueprint.}

## First-Run Detection

Check if `{state-directory}/` exists:
- If NOT exists and user requested a command that needs state:
  - "{State} not found. I'll initialize it first."
- If NOT exists and user requested the init command:
  - Proceed normally

## Command: {command-1}

{Full command logic inline — prerequisites, steps, output, error handling.}

### Step 1: {step}
**Autonomy: {level}**
{instructions}

### Step 2: {step}
{...}

## Command: {command-2}

{Full command logic inline.}

## Shared Methodology

{If methodology is short enough, include it inline. Otherwise:}
Load `stdlib/{methodology}.md` before executing commands that need it.
```

---

## Medium Blueprint (3-5 commands, flat command files)

```markdown
---
name: {blueprint-name}
description: >
  {What this Blueprint does. Include trigger phrases.}
---

# {Blueprint Name}

{One sentence: the purpose of this Blueprint.}

## Commands

| User says | Action |
|-----------|--------|
| `/{blueprint-name} {command-1}` or "{trigger}" | Read `{command-1}.md` and follow it |
| `/{blueprint-name} {command-2}` or "{trigger}" | Read `{command-2}.md` and follow it |
| `/{blueprint-name}` (no subcommand) | Show help below |

## Intent Handling

1. Determine which command the user wants
2. Read the corresponding `.md` file from this directory
3. Follow that file's instructions completely

## First-Run Detection

Before executing, check if `{state-directory}/` exists:
- If NOT exists and user requested a command that needs state:
  - "{State} not found. Run `/{blueprint-name} {init-command}` first."
  - Offer to run the init command instead
- If NOT exists and user requested the init command:
  - Proceed normally

## Shared Resources

Commands may reference:
- `stdlib/` — {brief description}
- `contracts/` — {brief description}

Each command file declares which stdlib/contract files it needs in its Prerequisites section.
Load only what's needed.

## Help

{Quick help text showing available commands and what they do.}
```

---

## Large Blueprint (5+ commands, sub-skill directories)

```markdown
---
name: {blueprint-name}
description: >
  {What this Blueprint does. Include trigger phrases.}
---

# {Blueprint Name}

{One sentence: the purpose of this Blueprint.}

## Dispatch

Parse the user's command and route to the appropriate sub-skill.

| User says | Route to |
|-----------|----------|
| `/{blueprint-name} {command-1}` or "{trigger}" | `{command-1}/SKILL.md` |
| `/{blueprint-name} {command-2}` or "{trigger}" | `{command-2}/SKILL.md` |
| `/{blueprint-name}` (no subcommand) | Show help |

## Routing Logic

1. Read the user's message to determine which command they want
2. Read the target sub-skill's SKILL.md
3. Follow that skill's instructions completely

## First-Run Detection

Before routing, check if `{state-directory}/` exists:
- If NOT exists and user requested a command that needs state:
  - "{State} not found. Run `/{blueprint-name} {init-command}` first."
- If NOT exists and user requested the init command:
  - Proceed normally

## Shared Resources

All sub-skills may reference:
- `stdlib/` — {brief description}
- `contracts/` — {brief description}

Sub-skills declare which files they need in their Prerequisites section.
Load only what's needed.
```
