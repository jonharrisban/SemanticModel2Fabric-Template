# Plugin Setup Issues & Troubleshooting

**Purpose:** Track known issues during local plugin registration and development, solutions, and preventive improvements for future users.

---

## Issue 1: `copilot plugins install` command syntax ❌ → ✅ RESOLVED

**Status:** RESOLVED

### Problem
```powershell
copilot plugins install "file:///<path-to-repo>"
```
Returns: `Did you mean: copilot -i "plugins install file:///..."?` and the `-i` variant hangs.

### Root Cause
- Copilot CLI uses `plugin` (singular), not `plugins`
- Local plugin registration uses `--plugin-dir` flag, not `plugin install`
- The `plugin install` command is for marketplace/GitHub sources only

### Solution ✅
For local plugin development, **do NOT** use `copilot plugin install`. Use `--plugin-dir`:

```powershell
# Verify agents are available:
copilot --plugin-dir "C:\path\to\SemanticModel2Fabric-Template" agents list

# Invoke the pipeline agent:
copilot --plugin-dir "C:\path\to\SemanticModel2Fabric-Template" --agent pbi-pipeline --prompt "Convert '<Model Name>' from '<Workspace>'"
```

---

## Issue 2: Local agent discovery fails with `--plugin-dir` ⚠️ WORKAROUND

**Status:** WORKAROUND AVAILABLE

### Problem
```powershell
copilot --plugin-dir . --agent pbi-pipeline --prompt "Convert 'Model' from 'Workspace'"
```
Returns: `No such agent: pbi-pipeline, available:`

### Root Cause
Local custom agent invocation may not be fully supported in the current Copilot CLI version for this shell integration.

### Workaround ✅
**Use VS Code Chat instead of terminal CLI:**
1. Open VS Code
2. Open Chat panel (Ctrl+Shift+I)
3. Invoke the pipeline agent directly:
   ```
   @pbi-pipeline Convert '<Model Name>' from '<Workspace>' workspace
   ```

This bypasses the CLI agent loading issue and works reliably.

---

## Issue 3: Model/workspace name mismatch ✅ RESOLVED

**Status:** RESOLVED

### Problem
NL2DAX connection fails with `PowerBIEntityNotFound` or similar.

### Root Cause
Model and workspace names are **case-sensitive and character-sensitive**. Any typo, abbreviation, or extra space breaks connection.

### Resolution ✅
- Copy model and workspace names **directly** from the Fabric workspace list or Power BI Desktop title bar
- Never infer or abbreviate — exact match required

---

## Issue 4: `ConnectFabric` fails with `PowerBIEntityNotFound` ⚠️ WORKAROUND

**Status:** WORKAROUND AVAILABLE

### Problem
`ConnectFabric` MCP call returns `PowerBIEntityNotFound` even with correct model name.

### Root Cause
Fabric XML/A endpoint auth requires Entra ID token that may not be present in the local Copilot session.

### Workaround ✅
**Use Power BI Desktop (local) instead of Fabric:**
1. Open the model in Power BI Desktop
2. Use `ConnectLocal` instead of `ConnectFabric` in the pipeline agent
3. The MCP server discovers open Desktop instances automatically

---

## Issue 5: MCP server not running ❌

**Status:** Known startup dependency

### Problem
All MCP calls fail with connection refused or timeout.

### Resolution
The Power BI MCP server (pbi-model2) must be running before invoking the pipeline:
- Check: `http://localhost:65323` should respond
- Start: follow [pbi-model2 setup instructions](https://github.com/nicholasgasior/powerbi-mcp)
- The port is configurable in `.mcp.json`

---

## Known Gotchas Summary

| Issue | Impact | Resolution |
|-------|--------|------------|
| `plugins` vs `plugin` CLI syntax | Cannot install via CLI | Use `--plugin-dir` flag |
| CLI agent discovery unreliable | Cannot invoke from terminal | Use VS Code Chat |
| Model name case sensitivity | Connection fails | Copy exact name from UI |
| ConnectFabric auth | Fabric connection fails | Use local PBIDesktop |
| MCP server not running | All calls fail | Start server first |
| Spaces in path (OneDrive) | Script errors | Quote all paths |

---

## Recommended Setup for New Users

1. Clone this repo to a **local path without spaces** (avoid OneDrive paths if possible, or always quote)
2. Open the model in **Power BI Desktop** (not Fabric) for development iteration
3. Start the **Power BI MCP server** — verify `http://localhost:65323` responds
4. Open VS Code in this repo folder
5. Invoke the pipeline: `@pbi-pipeline` in VS Code Chat
6. Use exact model/workspace names copied from the Desktop title bar

---

## Future Improvements

- [ ] Auto-detect open Power BI Desktop models
- [ ] Wrap pipeline in a VS Code command for one-click invocation
- [ ] Document Fabric XML/A auth requirements end-to-end
- [ ] Add pre-flight connectivity check to pipeline Step 1
