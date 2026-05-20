# Data Agent Config Package Template

## Purpose

Consolidated handoff file for configuring the agent in Fabric after instruction generation.

**Model:** (to be filled in)  
**Status:** Ready for deployment  

---

## Deployment Order (Recommended)

1. Load semantic model AI instructions → `output/<model-name>/ai-instructions.md`
   - Destination: Fabric > Semantic Model > Prep Data for AI > AI Instructions
2. Load agent runtime instructions → `output/<model-name>/agent-instructions.md`
   - Destination: Fabric Data Agent > Agent Instructions
3. Configure verified answers (optional) → `output/<model-name>/verified-answers.md`
   - Destination: Fabric Data Agent > Verified Answers
4. Add conversation starters (below)
   - Destination: Fabric Data Agent > Conversation Starters
5. Run validation prompts → `checklists/agent-testing-checklist.md`

---

## Conversation Starters (Paste into Fabric Agent)

1. (Baseline revenue question)
2. (Variance or decomposition)
3. (Geographic or categorical ranking)
4. (Trend or time-series)
5. (Source-sensitive or caveat-heavy question)

---

## Runtime Guardrails to Confirm

1. Agent behavior on measure families (TY/LY/Var) — preferred approach
2. Source-split or caveat behavior on cross-source questions
3. Scope limitations (which tables/dimensions are in/out of scope)
4. Default time frame or period handling
5. Any known calculation group or DAX pattern to avoid

---

## Verification Prompts (Smoke Test)

| # | Prompt | Expected Behavior |
|---|---|---|
| 1 | Baseline question | Returns correct value matching report |
| 2 | Decomposition | Breaks down drivers correctly |
| 3 | Ranking | Ranks by correct dimension |
| 4 | Trend | Applies correct time filtering |
| 5 | Cross-source | Returns caveat or source-split result |

---

## Artifacts Included

- `output/<model-name>/ai-instructions.md` (NL2DAX layer, <10K chars)
- `output/<model-name>/agent-instructions.md` (orchestration layer)
- `output/<model-name>/verified-answers.md` (optional)
- `output/<model-name>/readiness-report.md` (gap audit for reference)
- `output/<model-name>/simplification-hide-candidates.md` (hide audit)
