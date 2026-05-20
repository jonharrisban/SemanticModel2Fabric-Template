# Validate Against Model Skill

Step-by-step protocol for cross-referencing any generated artifact against the actual model structure in model-profile.md.

## When to Use

Invoke this skill inside pbi-fact-checker to structure the validation pass after any HIGH-RISK step.

## Validation Protocol

### Step 1: Load Ground Truth

Read `output/<model-name>/model-profile.md`.

Extract three reference lists (exact case, no trimming):
- **TABLE_NAMES**: all visible table names
- **COLUMN_NAMES**: all visible column names with their parent table, formatted as `Table[Column]`
- **MEASURE_NAMES**: all visible measure names

If model-profile.md does not exist, halt with:
> FAIL — model-profile.md not found. Run pbi-profile-extractor first.

### Step 2: Scan the Artifact

For each field reference in the artifact — field names in backticks, `Table[Column]` syntax, DAX expressions, or plaintext citations:

1. Identify the reference type: Table / Column / Measure
2. Check against the appropriate reference list for an **exact match** (case-sensitive)
3. Record: pass or fail, reference location in artifact (section heading or surrounding text)

### Step 3: Flag Mismatches

For each mismatch:
- Record the cited name as it appears in the artifact
- Record the closest match from the reference list (reasoning by edit distance — do not hallucinate a match)
- Note the location in the artifact (section or sentence)

Do not auto-correct — flag only.

### Step 4: Check Constraints

Run these additional checks after field validation:

| Constraint | Check |
|---|---|
| ai-instructions.md character limit | `(Get-Content -Raw file).Length` < 10,000 |
| Simplification plan: no duplicate proposed names | Within same object type, proposed names must be unique |
| Simplification plan: no name collisions | Proposed names must not match any existing field name |
| Write plan: no hidden field writes | All write targets must be visible in model-profile.md |

### Step 5: Produce Result

```
VALIDATION RESULT: [PASS / FAIL / WARN]
Artifact: <file name or description>
Total references checked: <n>
Exact matches: <n>
Mismatches: <n>
Constraint issues: <n>

[FAIL/WARN items:]
- [ERROR/WARN] "<cited name>" — not found in model-profile.md
  Closest match: <suggestion or "none found">
  Location: <section or surrounding text>
```

- **ERROR** = blocks pipeline progress (mismatched field name, constraint violation)
- **WARN** = flag to user but allow proceeding (e.g., missing description on a low-priority field)
