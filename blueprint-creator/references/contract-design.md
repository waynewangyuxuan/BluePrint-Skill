# Contract Design

How to define data contracts for Blueprints. Contracts are the type system of natural language programs — they define what data looks like as it moves between modules.

Read this during Phase 2 (Define Contracts).

---

## Why contracts matter

Without contracts, two modules that need to communicate will make incompatible assumptions. Module A writes `{ "score": 0.8 }`, Module B expects `{ "confidence": "high" }`. In code, the type checker catches this. In natural language programs, the contract catches it.

Contracts serve three audiences:
1. **The AI executing a sub-skill** — knows exactly what to produce and what it will receive
2. **The AI executing the orchestrator** — knows how to validate handoffs between stages
3. **The human reading the Blueprint** — understands the data architecture at a glance

---

## Contract structure

Every contract file follows this pattern:

```markdown
# {Contract Name}

{One sentence: what this data represents and when it's used.}

## Schema

{JSON schema with field descriptions. Use JSON with comments for readability.}

## Validation Rules

{What makes an instance valid. Constraints beyond the schema.}

## Example

{One concrete, realistic example instance.}
```

---

## Design principles

### Name contracts by what they represent, not where they're used

Good: `scope.md`, `spec.md`, `merge-result.md`
Bad: `stage-2-input.md`, `agent-output.md`

Names should make sense when read out of context. If you see `scope.md` in a contracts directory, you can guess what it defines. If you see `stage-2-input.md`, you need to know what stage 2 is.

Exception: when a contract genuinely only exists at one pipeline boundary, naming it by its position is fine (`raw-input.md`, `final-output.md`).

### Keep contracts minimal

Include only the fields that the consuming module needs. If a module produces extra information that no downstream module uses, don't put it in the contract. It can go in the module's internal output.

### Use natural language types with JSON structure

The schema should be JSON (because the AI needs to produce valid JSON), but use natural language for type annotations:

```json
{
  "confidence": "number — 0.0 to 1.0, where 1.0 means certain",
  "status": "'active' | 'stale' | 'pending' — lifecycle state",
  "tags": ["string — lowercase kebab-case identifiers"]
}
```

This is more readable than formal JSON Schema and gives the AI enough information to produce valid output.

### Include validation rules as natural language

Validation rules that go beyond the schema. Things like:
- "At least one anchor must be present"
- "If status is 'stale', updated_at must be more recent than created_at"
- "The spec_id must match the pattern: `{feature_slug}/{type}/{short_slug}`"

These rules are enforced by the AI, by quality gate modules, or by validation scripts. They don't need to be in a formal schema language.

### Always include an example

A concrete example is worth more than a page of schema documentation. Make it realistic — use plausible values, not "string1", "string2".

---

## Communication contracts

When agents need to exchange data (e.g., a parent agent spawns child agents and collects their results), the communication contract defines:

1. **File location:** Where the agent writes its output. Use a convention like `.tmp/{agent_id}.json` or `{workspace}/{scope_id}/result.json`.

2. **File format:** The JSON structure of the output file. This is the contract itself.

3. **Lifecycle:**
   - Who creates the file (the child agent)
   - Who reads the file (the parent agent, after all children complete)
   - Who deletes the file (the parent agent, after merge)

4. **Atomicity:** Does the parent wait for all children, or process results as they arrive? Most Blueprints wait for all children (simpler, more predictable).

Example communication contract:

```markdown
# Merge Result

Output of a recursive processing agent. Written to `.tmp/{scope_id}.json` by each child agent.
Read by the parent agent during the Merge step.

## Schema

{
  "scope_id": "string — matches the scope this agent processed",
  "features": [Feature],
  "specs": [Spec],
  "uncovered_files": ["string — files that couldn't be processed"],
  "errors": ["string — non-fatal errors encountered"]
}

## Lifecycle

- Created by: child agent, at the end of its processing
- Read by: parent agent, during Merge step (after ALL children complete)
- Deleted by: parent agent, during cleanup (or by the root entrypoint)
```

---

## Contract evolution

Blueprints evolve. When a contract changes:

1. **Additive changes** (new optional fields) — safe. Existing modules ignore fields they don't know about.
2. **Breaking changes** (removed fields, type changes, new required fields) — update all producing and consuming modules simultaneously.
3. **Version the contract** if backward compatibility matters — add a `version` field and document which modules expect which version.

For most Blueprints, especially personal ones, versioning is overkill. Just update the contract and all modules that reference it.
