# Complete Guide: Building a Data AI Agent for Your Semantic Model in Microsoft Fabric

---

## Overview

```
User → Data Agent (Orchestrator) → NL2DAX → Semantic Model → Results → Formatted Answer → User
```

**Key insight:** The intelligence lives in the semantic model, not the agent. The agent is the orchestrator; the semantic model needs proper preparation so NL2DAX generates accurate queries.

---

## Phase 1: Prepare the Semantic Model for AI

### Step 1.1: Simplify & Scope the Model

1. **Hide irrelevant tables and columns** — only expose what users would ask about
   - Hide staging tables, intermediate calculations, surrogate keys, internal flags
   - Keep visible only the items relevant to the agent's scope:
     - Fact table(s): core transactional data
     - Key dimensions: Date, Region, Category, Hospital, etc.
     - Key measures: Revenue, Counts, YOY comparisons, Variance decomposition, etc.

2. **Run a simplification audit before deployment:**
   - Build or review a model-specific hide-candidate list before hiding fields
   - Hide auto-generated date tables, internal helper tables, technical keys, internal sort fields
   - **Important:** Hidden fields can still support measures, relationships, and calculation logic — hidden ≠ unused
   - Reference: `output/<model-name>/simplification-hide-candidates.md`

> Why: The Data Agent performs better with contained scope. NL2DAX has fewer ambiguous paths.

### Step 1.2: Add Descriptions to All Measures

Use Tabular Object Model (TOM) or Power BI's metadata API:

```python
# Parameters
workspace_name = "YourWorkspaceName"
dataset_name = "YourModelName"
```

Each measure description should:
- Start with "Calculates" or "Returns"
- Be 1-2 sentences
- Explain what the measure means to the business
- Mention any time intelligence or filtering behavior
- For measures with suffixes (TY, LY, Var %), ensure **each has a distinct description** — don't use generic suffixes

### Step 1.3: Add Descriptions to Tables and Key Columns

Especially critical for:
- Tables: grain and primary use (one row per what?)
- Columns used in relationships or key filters
- Columns with ambiguous names across multiple tables

---

## Phase 2: Generate Agent Configuration

Use the `pbi-orchestrator` agent to walk the pipeline:

```bash
copilot --agent pbi-orchestrator --prompt "Convert '<model-name>' from '<workspace>' into a Fabric Data Agent."
```

### Pipeline Steps

1. **Connect** — verify model access
2. **Extract Profile** → `model-profile.md`
3. **Assess Readiness** → `readiness-report.md` (gaps ranked by severity)
4. **[Optional] Simplify Metadata** → propose field name improvements
5. **[Optional] Write Metadata** → apply simplifications to the model (with approval + fact-checking)
6. **Generate Instructions** → `ai-instructions.md` + `agent-instructions.md`
7. **Fact-Check** → validate all field references
8. **Deliver** → ready for Fabric

### Critical Template Sections in Generated Files

#### ai-instructions.md (10K char limit for Fabric NL2DAX)
- Model overview and purpose
- Key table/measure descriptions
- Common query patterns
- Known limitations and caveats
- **Bundle/source caveat guidance** — if your model has cross-source comparability issues, document them here

#### agent-instructions.md (no limit)
- Response tone and format
- How to decompose complex questions
- Driver bridge framing (price / volume / mix / discount effects if applicable)
- **Runtime caveat behavior** — when to source-split or warn on comparability risk
- Escalation guidance for out-of-scope questions

#### verified-answers.md (optional)
- **Quality check:** validate mappings do not point to wrong metric family
- Trigger phrases mapped to specific DAX patterns
- Example: "Top hospitals" should reliably hit the correct hospital dimension, not a sorting field

---

## Phase 2.5: Data Source Validation (Databricks)

Before deployment, validate underlying data sources by running discovery queries in Databricks SQL.

### Databricks Source Table Mapping

The semantic model queries map to the following Databricks sources:

| Power BI Table | Databricks Source | Full Path | Schema |
|---|---|---|---|
| `d_calendar` | `rpt_weekly_summary_d_calendar_v` | `banfield_catalog.opsfinance.rpt_weekly_summary_d_calendar_v` | View |
| `d_current_hospital` | `rpt_weekly_summary_d_hospital_v` | `banfield_catalog.opsfinance.rpt_weekly_summary_d_hospital_v` | View |
| `F_SalesMix_Data` | `temp_sales_mix_data_dump_pps` | `banfield_catalog.opsfinance_staging.temp_sales_mix_data_dump_pps` | Table |
| `f_hospital_daily_metrics` | `salesmix_weekly_summary_f_hosp_daily_metrics_v` | `banfield_catalog.opsfinance.salesmix_weekly_summary_f_hosp_daily_metrics_v` | View |

### Running Discovery Queries

See `field-discovery-and-queries-DATABRICKS.md` for 15 copy-paste-ready SQL queries to validate:
1. Date key ranges and fiscal period structure
2. Hospital dimension completeness
3. Fact table grain and coverage
4. Revenue category hierarchies
5. New pet and coupon classifications
6. Data freshness and refresh schedules
7. Daily metrics completeness and join compatibility

**Estimated time:** 60-80 minutes for comprehensive validation

---

## Phase 3: Deploy to Fabric

1. Load `ai-instructions.md` → Fabric semantic model > Prep Data for AI > AI Instructions
2. Load `agent-instructions.md` → Fabric Data Agent > Agent Instructions
3. Add conversation starters from `data-agent-config.md`
4. Run smoke-test prompts from `agent-testing-checklist.md`

---

## Backport Improvements (This Template)

This guide incorporates lessons from the Sales Mix project:

- ✅ Explicit simplification-audit step (Step 1.1)
- ✅ Bundle/source caveat guidance pattern (ai-instructions.md section)
- ✅ Runtime caveat behavior pattern (agent-instructions.md section)
- ✅ Verified-answer quality-check note
- ✅ Standard deployment package (`data-agent-config.md` template)
