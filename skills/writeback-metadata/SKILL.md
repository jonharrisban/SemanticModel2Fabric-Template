# Writeback Metadata Skill

Guides safe write-back of approved metadata (descriptions, display names) to a Power BI semantic model.

## When to Use

Invoke this skill before pbi-metadata-writer executes any writes. It is a pre-write checklist and post-write validation protocol, not a standalone execution step.

## Pre-Write Checklist

Before any write call, confirm all of the following:
1. The write plan was produced by pbi-simplifier or the orchestrator — not inferred
2. The user explicitly approved the plan (visible in conversation context)
3. pbi-fact-checker validated the plan and returned PASS
4. The model connection is active (pbi-connect was run this session)

If any item above is not confirmed, halt and return to the orchestrator.

## Write Order

Execute writes in this sequence to minimize risk:
1. Table descriptions (lowest risk — display-only metadata)
2. Column descriptions
3. Measure descriptions (highest NL2DAX impact — apply carefully)
4. Display names (only if explicitly listed in the approved plan)

## Post-Write Validation

After all writes complete:
1. Re-read each updated object to confirm the write was applied
2. Compare written value against the approved plan value
3. Report any discrepancies as failures back to the orchestrator

## Rollback Guidance

There is no built-in rollback in the MCP layer. If a write produces unexpected results:
- Document the original value and the written value immediately
- Flag to the orchestrator so the user can manually revert in Power BI Desktop or Tabular Editor
- Do not proceed with remaining writes if a critical field fails
