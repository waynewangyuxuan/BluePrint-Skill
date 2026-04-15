---
name: blueprint-creator
description: >
  Create Blueprints — structured, repo-like programs written in natural
  language for AI runtimes like Claude Code. Blueprints have entrypoints, contracts (typed data flow),
  stdlib (shared methodology), orchestration logic (subagent lifecycle, branching), and per-step
  autonomy declarations. Use when: "build a blueprint", "create a blueprint", "build
  a long-running workflow", "make a skill suite", "build something like ShadowRepo", "create a
  multi-command skill", "I need a program not just a skill", "scaffold a complex skill with
  subagents", or when a task involves multiple commands, agent coordination, pipelines,
  contracts/types, recursive processing, or scheduled execution.
---

# Blueprint Creator

Build Blueprints — structured programs written in natural language that execute on AI runtimes.

## What is a Blueprint?

A skill is a function: call it, get a result. A Blueprint is a **program**: it has state, control flow, typed data interfaces, orchestration logic, and can coordinate multiple agents over long-running tasks.

The relationship between a skill and a Blueprint is like the relationship between a script and a codebase. Both are valid. But when the task demands coordination, persistence, or modularity, you need the structure of a codebase.

### The analogy

| Codebase concept | Blueprint equivalent | Purpose |
|---|---|---|
| `main()` / entrypoint | Root `SKILL.md` with command sections or routing | Handle user intent directly or route to command modules |
| Type definitions / interfaces | `contracts/` directory (medium+) or inline schemas | Define the shape of data flowing between modules |
| Standard library | `stdlib/` directory | Reusable methodology shared across modules |
| Modules / packages | Command `.md` files (small/medium) or sub-skill directories (large) | Self-contained units of functionality |
| Control flow / orchestration | Orchestration specs in stdlib | When to branch, spawn agents, merge results |
| Config / environment | Context & precondition checks | Runtime state detection and adaptation |
| Error handling | Error handling module in stdlib | Graceful degradation, fallback strategies |

---

## When to create a Blueprint vs. a simple skill

Create a simple skill when:
- The task is a single operation with clear input → output
- No coordination between agents is needed
- The instructions fit comfortably in one file (<300 lines)

Create a Blueprint when:
- The task has multiple commands or modes (build/check/update/render)
- Multiple agents need to coordinate (split work, merge results)
- Data flows between stages with specific shapes that need to be defined
- Shared methodology or rules apply across multiple operations
- The task is long-running or can be scheduled
- The complexity would make a single SKILL.md unwieldy or fragile

If in doubt, start with a skill. You can always grow it into a Blueprint later.

---

## Right-Sizing: Not Every Blueprint Needs Everything

Before diving into the creation process, assess complexity. Blueprints exist on a spectrum:

**Small Blueprint** (1-2 commands, no agent coordination): Everything lives in one SKILL.md. Command logic is inline. Maybe one stdlib file for shared methodology. No sub-directories, no contracts, no dispatch table.

**Medium Blueprint** (3-5 commands, shared state, some coordination): SKILL.md is the entrypoint. Each command is a flat `.md` file in the same directory (e.g., `scan.md`, `build.md`). SKILL.md reads the relevant command file on demand. Stdlib for shared methodology. Contracts only if data shapes are non-trivial.

**Large Blueprint** (5+ commands, parallel agents, recursive processing): Sub-skill directories (`command/SKILL.md`) are justified here because context budget genuinely requires lazy loading. Full contracts, stdlib, orchestration modules.

**The principle: match structure to runtime.** Claude Code loads one SKILL.md and can Read other files. Every sub-directory and dispatch table adds overhead. Don't create structure the runtime doesn't natively support unless the complexity demands it.

Start small. Promote a section to a `.md` file when SKILL.md gets unwieldy. Promote a `.md` file to a sub-directory only when it needs its own supporting files.

---

## Worked Example: What a Small Blueprint Looks Like

Before reading the full creation process, here's a concrete minimal Blueprint — a codebase onboarding tool with two commands:

```
onboard/
├── SKILL.md                # Entrypoint: contains scan + quiz logic inline
└── stdlib/
    └── extraction-rules.md # Shared: what makes a "key fact" (used by both scan and quiz)
```

SKILL.md contains both commands inline — `scan` reads the codebase and writes `onboard-facts.json`, `quiz` reads that JSON and generates questions. The stdlib module defines what counts as a "key fact" so both commands agree. No sub-directories, no dispatch table, no contracts directory — the JSON shape is simple enough to define inline.

When a Blueprint grows to 3-5 commands, promote commands to flat files:

```
onboard/
├── SKILL.md                # Entrypoint: parse intent, Read the right command file
├── scan.md                 # Scan repo, extract key facts
├── quiz.md                 # Generate onboarding questions from facts
├── report.md               # Generate onboarding report
└── stdlib/
    └── extraction-rules.md # Shared methodology
```

SKILL.md reads the relevant command file (`scan.md`, `quiz.md`, etc.) based on user intent. Each command file is self-contained with its own steps, autonomy declarations, and error handling.

Don't add structure you don't need.

---

## The Creation Process

### Phase 1: Intent & Architecture

Before writing anything, understand what the Blueprint needs to do and how it decomposes.

#### Step 1: Capture intent

Ask the user (or extract from conversation):

1. **What does this program do?** — One sentence. This becomes the north star.
2. **What are its commands/modes?** — List the distinct operations. These become command sections (small), command files (medium), or sub-skill directories (large).
3. **What data does it produce and consume?** — These become contracts.
4. **Does it need to coordinate multiple agents?** — This determines orchestration complexity.
5. **Is it long-running or scheduled?** — This affects state management design.
6. **What's the runtime?** — Claude Code, Claude.ai, Cowork, or cron + `claude -p`?

#### Step 2: Decompose into architecture

Read `references/architecture-patterns.md` for common Blueprint shapes. Most Blueprints follow one of these patterns:

- **Command Suite** — multiple commands sharing methodology (like ShadowRepo: build/check/update/render)
- **Pipeline** — stages that feed into each other (ingest → filter → analyze → output)
- **Recursive Processor** — decompose a large task, process in parallel, merge (like ShadowRepo's recursion engine)
- **Monitor / Daemon** — periodic execution, state tracking, alerting
- **Hybrid** — combinations of the above

Sketch the architecture before writing any files. Identify:

- The **entrypoint** and how it handles commands (inline for small, Read command files for medium, dispatch to sub-directories for large)
- The **commands** and their complexity (do they need their own file, or can they be inline?)
- The **contracts** (if data flows between modules with non-trivial shapes)
- The **stdlib modules** (only if 2+ commands share methodology or logic)
- The **orchestration model** (sequential, parallel agents, recursive, or mixed)

Present the architecture sketch to the user for validation before proceeding.

#### Step 3: Assess what's needed

Based on the architecture, decide which Blueprint components are actually necessary:

| Component | Include when... | Skip when... |
|---|---|---|
| Command files (`.md`) | 3+ commands, or any single command exceeds ~80 lines | 1-2 commands that fit inline in SKILL.md |
| Sub-skill directories | 5+ commands, or commands need their own supporting files | Commands are self-contained in a single file |
| `contracts/` | Data shapes between modules are non-trivial (3+ fields, validation rules) | Data is simple enough to describe inline |
| `stdlib/` | 2+ commands need the same methodology or rules | Each command's logic is self-contained |
| Orchestration module | Agents run in parallel, or complex branching exists | Everything runs sequentially in one agent |
| `scripts/` | Deterministic work (aggregation, validation) that's better in code | All work is judgment-based natural language processing |

### Phase 2: Define Contracts (if needed)

Contracts define what data looks like as it moves between modules. Without them, modules make incompatible assumptions and the program breaks silently.

Read `references/contract-design.md` for detailed guidance. Key principles:

**Start from the data, not the logic.** Ask: what does each module produce? What does the next module expect? The contract is the agreement between them.

**Every contract needs:** a name, one-sentence purpose, JSON schema with field descriptions, validation rules, and a concrete example.

**Common contract types:** input contracts (what the user provides), intermediate contracts (between pipeline stages or agents), output contracts (final result), communication contracts (agent-to-orchestrator file format).

Write contracts as markdown files in `contracts/`, one per data type. Use JSON with natural language type annotations — the consumer is an AI, not a JSON Schema validator.

### Phase 3: Write Commands and Extract Stdlib

These happen together, not sequentially. Write the most important command first. Then write the second. When you notice shared logic, extract it into a stdlib module. Continue until all commands are written.

**Choose the right structure for each command:**

- **Inline in SKILL.md** (small Blueprint): Write the command logic directly as a section in the entrypoint. Use `## Command: {name}` headers.
- **Flat command file** (medium Blueprint): Write a `{command}.md` file in the same directory. SKILL.md reads it on demand. See `templates/command-module.md` for the template.
- **Sub-skill directory** (large Blueprint): Write a `{command}/SKILL.md` with its own supporting files. Only when a command is complex enough to need its own sub-structure.

**Command structure:** Each command has prerequisites (what to load), precondition checks (what must be true), step-by-step execution with autonomy declarations, output specification, and error handling. See `templates/command-module.md` for the full template.

**Autonomy declarations:** Each step should declare its level — this is what distinguishes Blueprints from both traditional programs and raw prompting:

- **explicit** — "Do exactly this." A precise algorithm. The AI executes.
  Example: "Write the JSON to `.output/result.json` conforming to `contracts/result.md`"

- **guided** — "Achieve this goal within these constraints." Tactical freedom, strategic direction.
  Example: "Extract specs from this code. Follow `stdlib/methodology.md`. Target 150-200 specs."

- **autonomous** — "Achieve this goal. Here are the values." The AI chooses its approach.
  Example: "Propose a feature tree. 2-3 levels, 10-25 root features, every file assigned once."

Most Blueprints use a mix. Orchestration tends to be explicit. Domain methodology tends to be guided. Creative or judgment-heavy steps tend to be autonomous.

**Stdlib extraction:** When you notice the same rules, methodology, or logic appearing in two commands, extract it. Read `references/stdlib-design.md` for detailed guidance. Each stdlib module should have a one-sentence purpose, a "Used by" list, and be self-contained enough to read without loading other modules.

### Phase 4: Write the Entrypoint

The root `SKILL.md` is the entrypoint. Its role depends on Blueprint size:

**Small Blueprint:** SKILL.md IS the entire Blueprint. It contains command logic inline, first-run detection, and references to stdlib files.

**Medium Blueprint:** SKILL.md handles intent parsing and reads the right command `.md` file. It contains:
1. **Intent handling** — determine which command the user wants, Read the relevant `.md` file
2. **First-run detection** — check preconditions (does state exist? is the environment set up?)
3. **Shared resources index** — point to stdlib and contracts

**Large Blueprint:** SKILL.md is a lean dispatcher that routes to sub-skill directories.

See `templates/entrypoint.md` for starting templates at each size.

### Phase 5: Write Orchestration Logic (if needed)

Only needed if the Blueprint coordinates multiple agents. Read `references/orchestration-patterns.md` for detailed guidance.

Key decisions to make explicit in the orchestration module:

**Agent lifecycle:** when to spawn (the condition), what context to give each agent (which stdlib modules, what scope of work), where it writes output (temp file path convention), what happens on completion (merge, validate), what happens on failure (retry, skip, fallback).

**Communication model:** Agents communicate through **files**, not conversation. Define the file format (usually JSON conforming to a contract), path convention (e.g., `.tmp/{agent_id}.json`), and lifecycle (who creates, who reads, who deletes).

**Branching logic:** For crisp conditions, use concrete thresholds ("if >50 files, split"). For fuzzy conditions, declare it: "Use your judgment — factors to consider: ..."

---

## Context Budget Management

An AI executing a Blueprint cannot load everything at once. Design for progressive disclosure:

**The entrypoint (~50-80 lines):** Always loaded. Contains only dispatch logic, first-run detection, and pointers to shared resources. No methodology, no detailed instructions.

**Command files (~50-150 lines each):** Loaded when needed. Each command file declares its prerequisites — which stdlib modules and contracts to load. Load only what's listed.

**Stdlib modules (~50-150 lines each):** Loaded on demand by sub-skills. Never load all stdlib modules at once. Each module should be independently useful.

**Contracts (~30-60 lines each):** Loaded when a sub-skill needs to produce or consume that data type. Small enough that loading 2-3 simultaneously is fine.

**Reference files (in `references/`):** These are for the Blueprint CREATOR (you), not for the Blueprint at runtime. They are not part of the Blueprint itself and should not be loaded during execution.

The total context loaded for any single command execution should be: entrypoint + one command file + 2-4 stdlib modules + 2-3 contracts. Target under 500 lines total loaded at once.

---

## Blueprint Folder Structure

Choose the structure that matches your Blueprint's size:

### Small (1-2 commands)
```
{blueprint-name}/
├── SKILL.md                    # Everything: commands inline + shared resource refs
└── stdlib/                     # (optional) Shared methodology
    └── {methodology}.md
```

### Medium (3-5 commands)
```
{blueprint-name}/
├── SKILL.md                    # Entrypoint: intent parsing + Read command files
├── {command-a}.md              # Command module
├── {command-b}.md              # Command module
├── {command-c}.md              # Command module
├── stdlib/                     # Shared methodology and logic
│   ├── {methodology}.md
│   └── {error-handling}.md
└── contracts/                  # (if needed) Data type definitions
    └── {type-a}.md
```

### Large (5+ commands, agent coordination)
```
{blueprint-name}/
├── SKILL.md                    # Entrypoint: dispatch to sub-skill directories
├── contracts/                  # Data type definitions
│   ├── {type-a}.md
│   └── {type-b}.md
├── stdlib/                     # Shared methodology and logic
│   ├── {methodology}.md
│   ├── {orchestration}.md
│   └── {error-handling}.md
├── {command-a}/                # Sub-skill directory (when command needs own support files)
│   └── SKILL.md
├── {command-b}/
│   └── SKILL.md
└── scripts/                    # (optional) Deterministic code
    └── {helper}.py
```

Rules:
- **Default to flat.** Use command `.md` files unless a command genuinely needs its own sub-directory
- `contracts/` and `stdlib/` are loaded on demand, not all at once
- Commands declare which contracts and stdlib modules they need in their Prerequisites section
- The `scripts/` directory is for deterministic work that's better done in code (aggregation, file manipulation, validation)
- Promote structure only when complexity demands it: inline → flat file → sub-directory

---

## Output Location

**The created Blueprint MUST be written to the current working project's `.claude/skills/` directory** — i.e., `{project_root}/.claude/skills/{blueprint-name}/`. This ensures the Blueprint is installed as a project-level skill in the repo where the user invoked `/blueprint-creator`.

Do NOT write to the BluePrint-Skill repo or to `~/.claude/skills/`. The output always goes to the caller's project.

If `.claude/skills/` does not exist in the current project, create it.

---

## After Scaffolding

Once the Blueprint is created:

1. **Walk through each command** with the user. Does the flow make sense? Are the contracts right?
2. **Test with a real input.** Pick one command, run it on real data, see what breaks.
3. **Iterate.** Blueprints are programs — they need debugging. The first version will have gaps in contracts, missing error handling, and orchestration edge cases.
4. **Consider packaging.** If the Blueprint should be distributable, use the skill packaging tools.

---

## Reference Files

Read these as needed during the creation process:

| File | When to read |
|------|-------------|
| `references/architecture-patterns.md` | Phase 1 — choosing the right shape |
| `references/contract-design.md` | Phase 2 — designing data contracts |
| `references/stdlib-design.md` | Phase 3 — extracting shared methodology |
| `references/orchestration-patterns.md` | Phase 5 — designing agent coordination |
| `references/autonomy-spectrum.md` | Phase 3 — declaring autonomy levels per step |
| `templates/entrypoint.md` | Phase 4 — starting the root SKILL.md |
| `templates/command-module.md` | Phase 3 — starting a command module (flat .md file) |
| `templates/contract.md` | Phase 2 — starting a contract definition |
| `templates/stdlib-module.md` | Phase 3 — starting a stdlib module |
| `templates/stdlib-error-handling.md` | Phase 3 — starting an error handling stdlib module |
