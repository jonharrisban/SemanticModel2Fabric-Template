# Simplification Hide Candidates Template

## Important Scope Note

This list will be populated with the model's actual structure after extraction.

It is a strong **agent-scope simplification recommendation**, but not a full report-visual dependency audit.

**Interpretation:**
- **Hide from agent scope / business-facing field list:** Recommended
- **Do not delete:** These may still be used by model logic, report visuals, or relationships
- **Hidden fields can still support measures and calculations**

---

## Audit Checklist

As you review the extracted model profile, categorize candidates by risk:

### High-Confidence Hide: Entire Tables

These are helper, internal, or auto-generated structures rather than business-facing Q&A surfaces.

- [ ] Auto-generated date tables (Power BI creates these automatically)
- [ ] Internal/staging tables (prefixed with `internal_`, `stg_`, or similar)
- [ ] Report slicer/helper tables (selection parameters, metric toggles, period selectors)
- [ ] Technical join tables (lookup references that should be accessed via relationships only)

**Decision rule:** "Would a business user ask questions directly against this table?" If no, hide it.

### High-Confidence Hide: Specific Columns

These are not useful as business-facing fields for agent queries.

Examples to screen for:
- Surrogate keys: `<table>_key`, `<table>_id` where the key is not a business identifier
- Technical join fields: `date_key`, `hospital_key` (accessible via relationships)
- Internal sort fields: `sort_order`, `display_order`, `slicer_label`
- PHI-adjacent identifiers: `patient_id`, `employee_id`, `SSN`
- Internal labels: prefixed with `internal_`, `temp_`, `calculation_`
- Deprecated fields: marked as old, legacy, or obsolete

**Decision rule:** "Would a business user filter, slice, or ask about this in a natural question?" If no, hide it.

### Medium-Confidence Hide: Columns

These support specific use cases but may confuse general agent queries.

Examples:
- Helper dimensions used only for sorting or grouping (not for filtering questions)
- Verbose label columns that duplicate a shorter, clearer business column
- Calculation scaffolding columns (intermediate steps that aren't meant as final answers)

**Decision rule:** Propose hiding and validate by asking "do any key agent instructions or conversation starters rely on this?" If no, hide it.

---

## Template: Candidates Identified

### Tables to Hide
| Table Name | Reason | Confidence |
|---|---|---|
| | | |

### Columns to Hide (by Table)
| Table | Column | Reason | Confidence |
|---|---|---|---|
| | | | |

---

## Validation Before Hiding

1. **Check measure dependencies** — hidden columns can still support visible measures ✅
2. **Verify relationships** — hiding one side of a relationship is allowed ✅
3. **Test agent instructions** — re-read instructions to confirm they don't reference hidden fields
4. **Review conversation starters** — confirm none rely on hidden fields

---

## Post-Hide Testing

After hiding:
1. Re-run agent on 3–5 conversation starters
2. Verify results are still accurate (check measure values against reports)
3. Confirm hidden tables don't appear in agent suggestions/autocomplete
