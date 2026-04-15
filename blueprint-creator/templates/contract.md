# Contract Template

Use this as a starting point for each data contract in an Blueprint.

---

```markdown
# {Contract Name}

{One sentence: what this data represents and when it's used.}

## Schema

```json
{
  "field_1": "string — {description}",
  "field_2": "number — {description, range if applicable}",
  "field_3": "'option_a' | 'option_b' | 'option_c' — {description}",
  "nested": {
    "sub_field": "string — {description}"
  },
  "array_field": [
    {
      "item_field": "string — {description}"
    }
  ]
}
```

## Validation Rules

- {Rule 1 — e.g., "field_1 must not be empty"}
- {Rule 2 — e.g., "field_2 must be between 0 and 1.0"}
- {Rule 3 — e.g., "array_field must have at least one entry"}
- {Conditional rule — e.g., "If field_3 is 'option_a', then nested.sub_field is required"}

## File Format

`{path where instances of this contract are stored}` is {an array of / a single} {Contract Name} object(s).

## Example

```json
{
  "field_1": "realistic-example-value",
  "field_2": 0.85,
  "field_3": "option_b",
  "nested": {
    "sub_field": "realistic nested value"
  },
  "array_field": [
    { "item_field": "realistic item" }
  ]
}
```
```
