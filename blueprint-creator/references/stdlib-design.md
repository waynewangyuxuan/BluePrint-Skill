# Stdlib Design

How to build the standard library for an Blueprint. The stdlib contains methodology and logic shared across multiple sub-skills.

Read this during Phase 3 (Build the Stdlib).

---

## The extraction principle

Don't preemptively design a stdlib. Instead:

1. Write your first sub-skill
2. Write your second sub-skill
3. Notice what they share
4. Extract the shared parts into stdlib

This is the same principle as DRY in code — but applied to natural language instructions. Premature abstraction in natural language is even worse than in code, because it creates instructions that are generic to the point of being useless.

---

## Common stdlib modules

These recur across many Blueprints. Not all Blueprints need all of them.

### Methodology

The core "how to do the thing" rules. This is usually the most important and most domain-specific module.

Contains:
- Classification rules (what types of things exist, how to categorize)
- Quality standards (what makes output good vs. bad, with examples)
- Granularity guidance (when to split, when to merge, how detailed to be)

Example: ShadowRepo's `methodology.md` defines spec types (intent, decision, constraint...), good vs. bad examples for each, and confidence calibration.

**Design tip:** Include concrete good/bad examples. Abstract rules are hard for AI to apply consistently. Examples anchor the rules in reality.

### Orchestration Engine

The control flow pattern for coordinating work. Most relevant for Recursive Processor and Pipeline architectures.

Contains:
- The step sequence (sense → understand → extract → split → recurse → merge)
- Decision points (when to split, when to stop recursing)
- Agent spawning protocol (what context to give each agent)
- Merge protocol (how to combine results)

**Design tip:** Make decision points crisp. Use numeric thresholds or enumerable conditions, not vibes. "If the scope has >50 files" is good. "If the scope feels too large" invites inconsistency.

### Quality Gates

Validation checks applied at stage boundaries. A quality gate sits between two stages and asks: "Is this output good enough to pass to the next stage?"

Contains:
- Check definitions (what to validate)
- Pass/fail criteria
- What to do on failure (retry, warn, block, degrade)

**Design tip:** Quality gates should be cheap to evaluate. If a quality gate requires re-running the entire previous stage, it's too expensive. Check structural properties (field presence, count ranges, format validity), not semantic quality.

### Error Handling

Shared failure modes and recovery strategies. Referenced by all sub-skills.

Contains:
- Common failure modes (file not readable, agent timeout, malformed data)
- Recovery strategy for each (skip, retry, fall back, abort)
- The core principle (usually: "degrade gracefully, never hallucinate")

**Design tip:** Organize by failure mode, not by sub-skill. Each sub-skill references the relevant failure modes, but the definitions live centrally.

### Data Model

Type definitions used across the Blueprint. Can overlap with contracts — the difference is that contracts define the handoff format between modules, while the data model defines the conceptual types that the Blueprint works with.

In practice, for simpler Blueprints, contracts and data model can be the same thing. For larger Blueprints, the data model is a higher-level overview while contracts are the precise wire format.

### File Discovery

Rules for finding and classifying input files. Relevant for Blueprints that operate on codebases or filesystems.

Contains:
- Include/exclude patterns (which files to process, which to skip)
- Classification rules (source vs. config vs. doc vs. test)
- Priority ordering (which files to read first)

---

## Module design rules

### Each module should be self-contained

A sub-skill should be able to load one stdlib module and understand it without needing to load all the others. Cross-references between modules are fine ("See also: `error-handling.md`"), but each module should make sense on its own.

### Declare consumers

At the top of each stdlib module, state which sub-skills use it:

```markdown
# Methodology

Used by: build, update, check
```

This helps when modifying a module — you know which sub-skills to check for compatibility.

### Keep modules focused

One module, one concern. If `methodology.md` is growing past 200 lines, it probably contains multiple concerns that should be split.

Rough size targets:
- 50-150 lines: ideal
- 150-300 lines: acceptable if the domain is genuinely complex
- 300+ lines: consider splitting

### Use the imperative

Write stdlib modules as instructions, not descriptions. "Read the manifest files first" not "The manifest files should be read first." The AI is the executor — speak to it directly.
