# SemanticModel2Fabric Template

Convert any Power BI semantic model into a production-ready Microsoft Fabric Data Agent.

## What This Does

Takes a Power BI semantic model and produces:
- **model-prep-data-for-ai.md** — paste into Power BI "Prep Data for AI" (≤10K chars)
- **agent-instructions.md** — paste into Fabric Data Agent instructions field
- **model-profile.md** — structural reference document
- **readiness-report.md** — audit of model gaps

## Prerequisites

- **VS Code** with GitHub Copilot (agent mode)
- **Power BI MCP Server** ([pbi-model2](https://github.com/nicholasgasior/powerbi-mcp)) connected to your model
- A Power BI semantic model (Desktop or Fabric)
- A Fabric workspace with Data Agent enabled

## Quick Start

1. **Fork this repo** and open in VS Code
2. **Connect your model** via Power BI MCP server
3. **Invoke the pipeline agent:** `@pbi-pipeline` in Copilot chat
4. Answer the intake questions (one prompt, all upfront)
5. Pipeline runs autonomously — only pauses for write approval
6. Copy outputs to Fabric

## Pipeline Steps

| Step | Name | Action | Autonomous? |
|------|------|--------|-------------|
| 1 | Connect | MCP connection to model | ✅ |
| 2 | Intake | Collect audience, scope, caveats | ⏸️ User answers once |
| 3 | Profile | Extract all tables/columns/measures/relationships | ✅ |
| 4 | Audit | Score readiness, rank issues | ✅ |
| 5 | Remediate | Write descriptions to model | ⏸️ Approval required |
| 6 | Generate | Produce instruction files | ✅ |
| 7 | Validate | Cross-reference all field names | ✅ |
| 8 | Deliver | Final package + deployment checklist | ✅ |

## File Structure

```
├── pbi-pipeline.agent.md          # The pipeline agent (invoke this)
├── output/
│   └── pipeline-state-TEMPLATE.json   # State tracking (auto-created per model)
├── instructions.md                # Reference guide for manual steps
└── README.md                      # This file
```

## How It Works

The pipeline agent:
1. Connects to your live model via MCP
2. Extracts the full structure (tables, columns, measures, relationships)
3. Audits for NL2DAX readiness gaps (missing descriptions, cryptic names)
4. Writes descriptions back to the model (with your approval)
5. Generates both instruction files using your intake answers
6. Validates all field references against the actual model
7. Delivers a deployment checklist

### Key Design Decisions

- **Single agent, not multi-agent.** Multi-agent orchestration doesn't execute deterministically in VS Code. One agent with sequential steps does.
- **Intake upfront.** All user context collected in Step 2. No mid-pipeline questions.
- **State file for resume.** If context resets, the pipeline picks up where it left off.
- **Auto-proceed unless writing.** Only model modifications require explicit approval.

## Deployment (after pipeline completes)

1. Open Power BI Desktop → Model view → "Prep Data for AI"
2. Paste `model-prep-data-for-ai.md` content
3. Publish model to Fabric workspace
4. Open Fabric portal → Data Agent → Instructions
5. Paste `agent-instructions.md` content
6. Test with smoke prompts from the delivery step

## Lessons Learned

These patterns emerged from production deployment:

- **TY/LY measures using SELECTEDVALUE:** The Data Agent must filter to a single fiscal year for time-intelligence measures to work. Document this in the instructions.
- **Scope filtering:** Tell the agent to filter but present aggregate totals. Don't split by dimension unless asked.
- **Gap Plan / curated item lists:** If stakeholders use curated product lists (static tables), document the categories in agent instructions so the agent knows what "Gap Plan" or "strategic items" means.
- **Character limit:** The "Prep Data for AI" field has a hard 10,000 character limit. Prioritize measure summaries and time filtering rules over exhaustive column lists.

## Contributing

PRs welcome. Key areas for improvement:
- Additional measure pattern templates (time intelligence, cumulative totals)
- Intake question presets for common model types (finance, operations, sales)
- Automated smoke-test generation
