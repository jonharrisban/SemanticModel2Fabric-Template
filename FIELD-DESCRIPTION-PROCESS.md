# Field Description Update Process

Systematic, repeatable process to populate field descriptions using data source discovery.

**Timeline:** 8-12 hours per model (discovery + documentation + updates + validation)

---

## Phase 1: Extract Discovery Findings (1-2 hours)

### Step 1.1: Run Discovery Queries Against Your Data Source

Run queries against your underlying data source (Databricks, SQL Server, Synapse, etc.) to understand actual data values, cardinality, nulls, and grain.

Key questions to answer for each table:
- What is the date/period range in the data?
- What are the distinct values for key dimension columns?
- What is the row count and grain?
- Are there nulls, and in which columns?
- What joins exist and which columns are the join keys?

**Output:** A discovery findings document (`discovery-findings.md`) per model.

### Step 1.2: Populate Discovery Findings

For each table, document:

```markdown
### Query: [Query Name]
**Finding:** [What the query revealed]
- [Specific fact 1]: [value]
- [Specific fact 2]: [value]

**Description Implications:**
- [Field name]: [what this finding tells us about the field's meaning]
```

### Step 1.3: Map Findings to Field Contexts

For each field note:
- **Data type and range:** numeric range, distinct values, NULL frequency
- **Grain:** day/month/transaction/aggregate
- **Join keys:** which other tables it connects to
- **Business caveats:** source system mixing, known data quality issues, business rules

---

## Phase 2: Write Field Descriptions (2-3 hours)

### Step 2.1: Description Template

Use this pattern for all fields:

```
[Measure/Field Name]:
Returns/Indicates [1-sentence business definition].
Grain: [day/month/transaction/aggregate].
Sources: [source table].[column] → Power BI [table name].
Caveats: [Joins, NULLs, source system notes, known limitations].
```

### Step 2.2: Measure Description Pattern

```
[Measure Name] calculates [what it computes] for [scope or filter context].
Use this to answer questions about [business question it addresses].
[Any time intelligence note, e.g., "Requires a single fiscal year in filter context."]
```

### Step 2.3: Prioritize by NL2DAX Impact

**HIGH Priority — complete before deployment:**
- Date/calendar dimension: period keys, fiscal year, period number, period name
- Org/location dimension: hierarchy fields (region, market, location, status)
- Fact table: join keys, primary revenue/volume columns, category fields
- All TY/LY/Var measure families: each measure must have a distinct, non-generic description

**MEDIUM Priority — complete if time allows:**
- Additional slicer/grouping fields in dimensions
- Supporting measures used in driver analysis
- Calculation group items

**LOW Priority — post-deployment optimization:**
- Detail/drill-through fields with no agent-facing use
- Internal technical fields

### Step 2.4: Naming Patterns to Fix

| Pattern | Example | Recommended Fix |
|---------|---------|-----------------|
| snake_case | `sales_amount_ty` | Add description; keep field name |
| ALL_CAPS | `HOSPITAL_ID` | Add description; keep field name |
| Short abbreviations | `qty`, `rev`, `cnt` | Expand in description |
| Ambiguous suffixes | `RPP TY`, `RPP LY` | Each needs distinct description |
| Duplicate name across tables | `date_key` in 3 tables | Each needs table-scoped description |

---

## Phase 3: Build MCP Update Commands (1-2 hours)

### Step 3.1: MCP Column Update Structure

For each column description, use `mcp_powerbi-model2_column_operations` with `Update`:

```json
{
  "operation": "Update",
  "connectionName": "<your-connection-name>",
  "references": [
    {"tableName": "<table-name>"},
    {"columnName": "<column-name>"}
  ],
  "definitions": [
    {
      "name": "<column-name>",
      "description": "<your description here>",
      "displayFolder": "<optional folder>"
    }
  ],
  "options": {
    "useTransaction": true,
    "continueOnError": false
  }
}
```

### Step 3.2: MCP Measure Update Structure

For measures, use `mcp_powerbi-model2_measure_operations` with `Update`:

```json
{
  "operation": "Update",
  "connectionName": "<your-connection-name>",
  "references": [
    {"tableName": "<table-name>"},
    {"measureName": "<measure-name>"}
  ],
  "definitions": [
    {
      "name": "<measure-name>",
      "description": "<your description here>",
      "displayFolder": "<optional folder>"
    }
  ]
}
```

### Step 3.3: Batching Strategy

Group updates by table and priority level. After each batch:
- Re-read a sample of updated fields with `Get` operation to verify writes succeeded
- Log any failures before proceeding to the next batch

---

## Phase 4: Execute Updates (1-2 hours)

**Pre-flight checklist:**
- [ ] Model is open in Power BI Desktop (or Fabric with write access)
- [ ] MCP server is running (`http://localhost:65323`)
- [ ] Connection name is confirmed (use `connection_operations → List` to get exact name)
- [ ] Write plan reviewed and approved

**Execution order:**
1. Table descriptions (lowest risk)
2. Column descriptions
3. Measure descriptions (highest NL2DAX impact)

**After each batch:**
- Verify with `Get` operation that descriptions were applied
- Log success/failure count

---

## Phase 5: Validation (1 hour)

### Step 5.1: Re-run Readiness Audit

After all writes, re-run the pipeline audit step (or `@pbi-pipeline` Step 4) to confirm:
- Description count increased from baseline to target
- No syntax errors in descriptions
- All HIGH priority fields now documented
- Relationships and measures still function correctly

### Step 5.2: Test NL2DAX

Run 3-5 smoke prompts against the Data Agent to confirm descriptions improved query accuracy:
- A baseline revenue/metric question
- A time-period question (tests TY/LY descriptions)
- A geographic or category breakdown question
- An out-of-scope guardrail test

### Step 5.3: Document Results

Update `readiness-report.md` with:
- Before/after description counts
- Any fields skipped and why
- Known remaining gaps and planned remediation date

---

## Tips from Production Experience

- **TY/LY/Var families are the highest-risk gap.** If NL2DAX can't distinguish "TR TY" from "TR LY" it will return wrong values. Each needs a description that makes the suffix unambiguous.
- **SELECTEDVALUE patterns require documentation.** If any measure uses `SELECTEDVALUE(dim[column])`, note in the description that a single filter value is required. The Data Agent must know to apply a single-period filter.
- **Don't over-describe.** 1-2 sentences per field is enough. NL2DAX doesn't benefit from prose; it benefits from clarity about what the field represents and any filter constraints.
- **Hidden fields can still support measures.** You can hide a join key column and it will still work in relationships. Only description-writing requires the field to be visible.
