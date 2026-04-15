# Architecture Patterns

Common shapes for Natural Language Programs. Most Blueprints are one of these, or a hybrid.

Read this during Phase 1 (Architecture Design) to identify which pattern fits.

---

## 1. Command Suite

**Shape:** Multiple commands sharing methodology and state.

**When to use:** The Blueprint is a toolkit around a single domain. Users invoke different commands for different operations on the same underlying data.

**Example:** ShadowRepo (`build`, `check`, `update`, `render`, `preview`, `help`)

**Structure (medium — 3-5 commands):**
```
my-blueprint/
├── SKILL.md              # Intent handling + Read command files
├── build.md              # Command 1
├── check.md              # Command 2
├── update.md             # Command 3
├── render.md             # Command 4
├── contracts/            # Shared data types
└── stdlib/               # Shared methodology
```

**Structure (large — 5+ commands or commands with own support files):**
```
my-blueprint/
├── SKILL.md              # Dispatch table: user intent → sub-skill
├── contracts/            # Shared data types
├── stdlib/               # Shared methodology
├── build/SKILL.md        # Complex command with own support files
├── check/SKILL.md
├── update/SKILL.md
└── render/SKILL.md
```

**Key characteristics:**
- Commands share **state on disk** (e.g., `.shadowrepo/` directory)
- Commands have a **natural ordering** (build before check, check before update) enforced via precondition checks
- Stdlib is heavy — methodology consistency across commands is the main value

**Design tips:**
- Default to flat command files. Only use sub-directories when a command needs its own supporting files
- Each command should work independently once preconditions are met
- First-run detection goes in the entrypoint, not scattered across commands

---

## 2. Pipeline

**Shape:** Stages that feed into each other sequentially.

**When to use:** Data flows through transformations. Each stage has a well-defined input and output. The pipeline may branch or fan out at certain stages.

**Example:** A content processing pipeline (ingest → classify → enrich → synthesize → publish)

**Structure (medium — stages as flat files):**
```
my-blueprint/
├── SKILL.md              # Pipeline definition: stage ordering + global config
├── ingest.md             # Stage 1
├── classify.md           # Stage 2
├── enrich.md             # Stage 3
├── publish.md            # Stage 4
├── contracts/
│   ├── raw-input.md      # What the pipeline receives
│   ├── stage-1-output.md # Output of stage 1 = input of stage 2
│   ├── stage-2-output.md
│   └── final-output.md   # What the pipeline produces
└── stdlib/
    ├── quality-gates.md  # Validation between stages
    └── error-handling.md
```

**Key characteristics:**
- Contracts are **critical** — they define the handoff between every pair of stages
- The entrypoint defines **stage ordering** and may run stages sequentially or skip stages based on conditions
- Quality gates between stages catch problems before they propagate
- Stages are independently testable if you provide mock input conforming to the contract

**Design tips:**
- Design contracts first, stages second. The contracts ARE the architecture.
- Keep stages stateless when possible — each stage reads its input contract and writes its output contract
- Put branching logic (which stage to run next) in the entrypoint or in a stdlib orchestration module, not inside the stages themselves

---

## 3. Recursive Processor

**Shape:** Decompose a large problem, process pieces in parallel, merge results.

**When to use:** The task can be broken into independent sub-tasks of the same shape. The sub-tasks may themselves decompose further.

**Example:** ShadowRepo's recursion engine (sense → understand → extract → split → recurse → merge)

**Structure:**
```
my-blueprint/
├── SKILL.md                    # Kicks off with root scope
├── contracts/
│   ├── scope.md                # What a unit of work looks like
│   ├── merge-result.md         # What each agent returns
│   └── final-output.md
├── stdlib/
│   ├── recursion-engine.md     # The recursive step definition
│   ├── split-strategy.md       # How to decompose
│   └── merge-strategy.md       # How to combine results
└── process/SKILL.md            # The actual processing logic (called recursively)
```

**Key characteristics:**
- A **single processing pattern** is applied at every level of recursion
- The **split decision** is explicit: concrete criteria for when to decompose further vs. process directly
- Agents are **independent** — no cross-agent communication during processing
- The **merge step** is where quality and consistency are enforced
- **Depth limits** prevent unbounded recursion

**Design tips:**
- The scope contract is the most important design decision — it defines what a "unit of work" looks like
- Make the split criteria numeric and unambiguous (">50 files" not "when the scope feels too large")
- The merge step is where most bugs live. Invest in clear merge-result contracts and deduplication logic.
- Always include a depth limit as a safety valve

---

## 4. Monitor / Daemon

**Shape:** Periodic execution, state tracking, change detection, alerting.

**When to use:** The Blueprint runs on a schedule (cron), monitors something, and takes action or alerts when conditions are met.

**Example:** A drift detector that runs daily, compares current state to baseline, and reports changes.

**Structure:**
```
my-blueprint/
├── SKILL.md              # Entrypoint: can be invoked by cron via `claude -p`
├── contracts/
│   ├── baseline.md       # The expected state
│   ├── snapshot.md       # Current state capture
│   └── diff-report.md    # What changed
├── stdlib/
│   ├── snapshot-strategy.md
│   └── diff-logic.md
├── capture/SKILL.md      # Take a snapshot of current state
├── compare/SKILL.md      # Diff snapshot against baseline
└── report/SKILL.md       # Generate report / take action
```

**Key characteristics:**
- The Blueprint must be **idempotent** — running it twice should not produce side effects
- State persistence matters — the baseline must survive between runs
- The entrypoint should be invocable via `claude -p "run my-blueprint"` for scheduling
- Reports should be actionable, not just informational

**Design tips:**
- Design the baseline contract first — it defines what "normal" looks like
- Keep snapshots lightweight. Don't re-analyze the entire world if you can detect what changed.
- Separate capture, compare, and report into distinct sub-skills so each can be tested independently.
- Consider what happens on first run (no baseline exists yet)

---

## 5. Hybrid

Most real Blueprints combine patterns. Common hybrids:

**Command Suite + Recursive Processor:** ShadowRepo. The `build` command uses recursive processing internally, but the overall Blueprint is a command suite.

**Pipeline + Monitor:** A data pipeline that also has a `check` command to verify pipeline health.

**Command Suite + Pipeline:** A toolkit where one command runs a multi-stage pipeline and other commands inspect or modify the pipeline's output.

When building a hybrid, identify which pattern each **sub-skill** follows, and apply that pattern's design principles to that sub-skill. The entrypoint should be a clean dispatcher regardless of what the sub-skills do internally.
