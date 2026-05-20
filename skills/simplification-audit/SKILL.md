# Simplification Audit Skill

Structured approach for auditing a model profile and generating a simplification plan optimized for Fabric Data Agent NL2DAX accuracy.

## Prioritization Framework

| Priority | Object | Condition |
|---|---|---|
| P1 | Measure | No description OR cryptic/abbreviated name |
| P2 | Column used in relationships | Cryptic name OR no description |
| P3 | High-cardinality slicer column | No description |
| P4 | Table | No description |
| P5 | All other visible columns | No description |

## Naming Patterns That Hurt NL2DAX

Flag any of the following for simplification:

| Pattern | Example | Action |
|---|---|---|
| `snake_case` in user-visible names | `sales_amount_ty` | Propose Title Case: `Sales Amount TY` |
| ALL_CAPS | `HOSPITAL_ID` | Propose Title Case |
| Internal table prefixes | `f_transactions`, `d_hospital` | Propose removal in display name |
| Short abbreviations | `qty`, `rev`, `cnt`, `appt` | Propose full word |
| TY/LY/Var/% measure families | `RPP TY`, `RPP LY`, `RPP Var %` | Ensure each has a distinct, non-generic description |
| Same column name in multiple tables | `hospital_id` in 3 tables | Ensure each has a table-scoped description |

## Description Templates

**For measures:**
> "[Measure Name] calculates [what it computes] for [scope or filter context]. Use this to answer questions about [business question it addresses]."

**For columns:**
> "[Column name] contains [what the value represents]. [Optional: example values, typical range, or cardinality note.]"

**For tables:**
> "[Table name] contains [grain — one row per what?]. Primary use: [main business purpose]."

## NL2DAX Highest-Risk Patterns

Prioritize these above all others — they most frequently cause hallucination or wrong field binding:

1. Measures sharing a root word with different suffixes (`TY`, `LY`, `Var`, `%`) — each needs a description that makes the suffix unambiguous
2. Column names duplicated across visible tables — NL2DAX may bind to the wrong table
3. Calculation group items with no description — NL2DAX cannot distinguish time intelligence items
4. Measures with no description and a complex DAX body — NL2DAX infers purpose from name only, leading to misuse
