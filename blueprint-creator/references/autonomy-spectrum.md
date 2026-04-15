# Autonomy Spectrum

How to declare the level of AI autonomy at each step of an Blueprint. This is what makes Blueprints different from both traditional code (fully explicit) and raw prompting (fully autonomous).

Read this during Phase 3 (Write Sub-Skills) when declaring autonomy levels per step.

---

## The three levels

### Explicit

"Do exactly this."

The instructions are a precise algorithm. The AI is an executor — it follows the steps without exercising judgment on what to do (though it still uses intelligence for how to do each step).

**Markers in the Blueprint:**
```markdown
**Autonomy: explicit**
```

**When to use:**
- File I/O operations (write to this path, read from that path)
- Data formatting (produce JSON conforming to this contract)
- Dispatch logic (if user says X, route to Y)
- Cleanup operations (delete temp files)
- Structural validation (check that required fields exist)

**Example:**
```markdown
### Step 3: Write Output

**Autonomy: explicit**

Write the following files:
1. `.shadowrepo/features.json` — the feature array, conforming to `contracts/feature.md`
2. `.shadowrepo/specs.json` — the spec array, conforming to `contracts/spec.md`
3. `.shadowrepo/meta.json` — repo metadata with these fields: repo_name, repo_path, built_at (ISO8601), stats (total_files, total_features, total_specs, coverage_percent)
```

The AI knows exactly what to do. No judgment needed.

### Guided

"Achieve this goal within these constraints."

The AI has tactical freedom — it can choose how to accomplish the step. But the goal is specific, and the constraints bound the solution space.

**Markers in the Blueprint:**
```markdown
**Autonomy: guided**

Goal: {what to achieve}
Constraints:
- {constraint 1}
- {constraint 2}
Methodology: {reference to stdlib module with detailed rules}
```

**When to use:**
- Extraction tasks (extract specs from code — the methodology defines what to look for, but the AI decides what's relevant in each specific file)
- Classification tasks (categorize this into one of N types — the types are defined, but applying them requires judgment)
- Quality assessment (is this output good enough? — the criteria are defined, but evaluation is fuzzy)
- Decomposition (split this scope into sub-scopes — the constraints are defined, but the grouping requires understanding the content)

**Example:**
```markdown
### Step 3: Extract

**Autonomy: guided**

Goal: Extract semantic specs from the source files in this scope.
Constraints:
- Each spec must conform to `contracts/spec.md`
- Follow the spec type triggers and quality standards in `stdlib/methodology.md`
- Target density: 150-200 specs per 200-500 files (scale linearly)
- Every spec needs at least one file anchor
- Confidence must be >= 0.5 — when unsure, skip

The AI decides which specs to extract from each file, how to phrase them, and what confidence level to assign. The methodology provides the framework; the AI applies it to the specific code.
```

### Autonomous

"Achieve this goal. Here are the values and constraints."

The AI chooses its own approach. The Blueprint provides the goal and the guardrails, but does not prescribe a method. This is the highest leverage and the highest risk level.

**Markers in the Blueprint:**
```markdown
**Autonomy: autonomous**

Goal: {what to achieve}
Values: {what matters — prioritized}
Guardrails: {what must NOT happen}
```

**When to use:**
- Creative or generative tasks (propose a feature tree for this codebase)
- Strategy decisions (determine the best approach for this specific input)
- Recovery from unexpected situations (the expected data format is wrong — figure out how to proceed)
- Tasks where the best method depends entirely on the specific input

**Example:**
```markdown
### Step 2: Understand

**Autonomy: autonomous**

Goal: Propose a feature tree for this codebase that captures its functional architecture.
Values (in priority order):
1. Accuracy — the tree should reflect how the code actually works
2. Usefulness — a new engineer should be able to navigate the codebase using this tree
3. Completeness — every source file should belong to exactly one feature
Guardrails:
- The tree must have 2-3 levels, 10-25 root features
- Every feature must have a clear, specific name (not "utils" or "misc")
- Cross-cutting features describe patterns, they don't own files
```

---

## Choosing the right level

A useful heuristic:

| Question | If yes → |
|---|---|
| Could a script do this step? | Explicit |
| Does this step need domain knowledge but has clear criteria? | Guided |
| Does this step require understanding the specific input to choose an approach? | Autonomous |

Another heuristic — look at the **variance** you want:

- **Explicit:** Zero variance. Every execution produces the same result.
- **Guided:** Low variance. Results are consistent in structure and quality, but differ in content.
- **Autonomous:** High variance. The AI might take a completely different approach each time, within guardrails.

---

## Mixing levels within a step

A single step can combine levels. This is common and natural:

```markdown
### Step 4: Split

**Autonomy: mixed**

1. Check file count (explicit):
   - If > 50 source files → SPLIT
   - If <= 50 → DO NOT SPLIT
   - If depth >= 3 → DO NOT SPLIT

2. If splitting, determine sub-scope boundaries (guided):
   Goal: Group files into sub-scopes of 15-25 files each
   Constraints:
   - Files in the same directory stay together when possible
   - Files belonging to the same feature stay together
   - Each sub-scope should be a coherent unit of work
```

The split *decision* is explicit (crisp thresholds). The split *implementation* is guided (requires understanding the code to group files well).

---

## Declaring autonomy in practice

You don't need to label every single line. Label the step or the section. If a step is obviously explicit (write a file, check a condition), the label can be omitted — explicit is the default.

Label guided and autonomous steps explicitly, because:
1. The executing AI needs to know it has latitude
2. The human reading the Blueprint needs to know where judgment is exercised
3. When debugging, these are the steps most likely to produce unexpected results
