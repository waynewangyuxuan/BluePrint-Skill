# Orchestration Patterns

How to design agent coordination in Blueprints. Read this during Phase 6 (Write Orchestration Logic).

---

## The three orchestration models

### Sequential

One agent does everything, step by step.

**When to use:** The task is inherently sequential, or each step depends on the previous step's complete output.

**Orchestration complexity:** Low. The sub-skill just says "do step 1, then step 2, then step 3."

**Communication:** No inter-agent communication. All data stays in one agent's context.

### Parallel fan-out / fan-in

A parent agent spawns multiple child agents, each handling an independent chunk of work. The parent collects all results and merges them.

**When to use:** The work can be decomposed into independent pieces. Processing time scales with the number of pieces.

**Orchestration spec:**

```markdown
## Agent Spawning

### When to spawn
{Condition — e.g., "When scope contains >50 files"}

### What each agent receives
- The recursion engine definition (stdlib/recursion-engine.md)
- Its assigned scope (a Scope contract instance)
- Relevant methodology (stdlib/methodology.md)
- No cross-references to other agents' scopes

### Where each agent writes
{Path convention — e.g., ".tmp/{scope_id}.json"}
{Contract reference — e.g., "conforming to contracts/merge-result.md"}

### Independence rule
Agents do not read each other's output. They do not share state.
Each agent's output is complete and self-contained.

### Completion protocol
The parent waits for ALL child agents to complete before reading any output.
Partial results are not processed.

### Failure handling
If an agent fails:
- The parent falls back to processing that scope sequentially
- The failed agent's scope is NOT abandoned
- Other agents' results are still valid
```

### Recursive

Like parallel fan-out/fan-in, but each child agent can itself become a parent and spawn further children. The recursion depth is bounded.

**When to use:** The decomposition structure is fractal — the same pattern applies at every level. Typical for processing large codebases, document collections, or hierarchical data.

**Additional orchestration spec (on top of parallel):**

```markdown
## Recursion Control

### Depth tracking
Each scope carries a `depth` field. Root scope starts at 0.
Child scopes increment depth by 1.

### Termination conditions
Stop recursing when ANY of:
- Scope size is below threshold ({N} files)
- Depth reaches maximum ({M})

### Context passing
Each child receives:
- Its parent's understanding (summary, not full data)
- Its assigned subset of work
- The same stdlib modules as the parent

Each child does NOT receive:
- Other children's scopes
- The parent's full accumulated data
- Information about how many siblings exist
```

---

## Communication via files

In Claude Code and similar runtimes, agents communicate through the filesystem. This is the "message passing" of Blueprints.

### Temp file conventions

```
.tmp/                           # Root temp directory
├── {scope-id-1}.json           # Child agent 1's output
├── {scope-id-2}.json           # Child agent 2's output
└── {scope-id-3}.json           # Child agent 3's output
```

Or for pipelines:

```
.pipeline/
├── stage-1-output.json         # Stage 1 writes here
├── stage-2-output.json         # Stage 2 reads stage-1, writes here
└── stage-3-output.json         # Stage 3 reads stage-2, writes here
```

### Rules

1. **Naming must be deterministic.** The parent must be able to predict the filename without seeing the child's output. Use the scope ID or stage name, not random identifiers.

2. **One writer per file.** If two agents might write to the same path, the design is broken.

3. **Contracts govern format.** Every temp file conforms to a contract. The contract is the API.

4. **Cleanup is explicit.** State who deletes temp files and when. Usually: the parent deletes after merge, or the root entrypoint deletes at the end.

---

## Branching logic

Blueprints need to make decisions: which path to take, whether to recurse, how to handle edge cases. There are two kinds of conditions:

### Crisp conditions

The condition can be evaluated deterministically. Use numeric thresholds or boolean checks.

```markdown
### Split decision

- If scope has **> 50 source files** → SPLIT into sub-scopes
- If scope has **<= 50 source files** → process directly (leaf node)
- If depth >= 3 → DO NOT SPLIT regardless of file count
```

The AI doesn't need to exercise judgment. It just checks the condition.

### Fuzzy conditions

The condition requires AI judgment. Be explicit that judgment is needed, and provide the factors to consider.

```markdown
### Feature boundary decision

**Autonomy: guided**

Determine whether these files belong to the same feature or should be split into separate features.

Factors to consider:
- Do the files import from each other frequently? (suggests same feature)
- Do the files serve different user-facing capabilities? (suggests different features)
- Would a new engineer understand why these files are grouped together?

When in doubt, keep files together. Over-splitting creates noise.
```

### Mixing crisp and fuzzy

Most Blueprints use both. The pattern: crisp conditions for structural decisions (split/don't split, proceed/abort), fuzzy conditions for semantic decisions (classification, quality assessment, relevance judgment).

```markdown
### Stage gate

1. Check file count: if < 10 specs extracted → FLAG (crisp)
2. Check coverage: if < 60% of files have specs → FLAG (crisp)  
3. If flagged: assess whether the low count is because the code is genuinely simple
   or because extraction missed important patterns (fuzzy, guided autonomy)
4. If genuinely simple → proceed with warning
5. If extraction seems incomplete → re-run extraction with broader triggers
```

---

## Scheduling and long-running execution

For Blueprints that run periodically or as background jobs:

### Invocation via `claude -p`

```bash
# One-shot execution
claude -p "Run /my-blueprint check on the current repo"

# Scheduled via cron
0 9 * * * cd /path/to/repo && claude -p "Run /my-blueprint check" >> /var/log/my-blueprint.log 2>&1
```

### State across runs

The Blueprint must manage its own state on disk. Between runs, the AI has no memory. Everything must be in files.

```markdown
## State management

### Persistent state
Written to `.my-blueprint/` directory:
- `baseline.json` — the expected state (survives across runs)
- `meta.json` — last run timestamp, stats

### Ephemeral state  
Written to `.my-blueprint/.tmp/`:
- Agent outputs, intermediate results
- Deleted at the end of each run

### First-run detection
If `.my-blueprint/` does not exist:
- This is the first run
- Create baseline instead of comparing against it
- Inform the user that the first run establishes the baseline
```
