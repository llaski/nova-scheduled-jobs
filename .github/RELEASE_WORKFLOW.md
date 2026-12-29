# Tag Release workflow

Manual release cuts use **Actions → Tag Release** (`workflow_dispatch`). The run prepares gates and a generate-notes preview with an AI agent, waits for a maintainer to approve the **`release`** environment, then publishes with `gh release create --generate-notes`.

## One-time setup

### Repository secrets

| Secret | When required | How to set |
| --- | --- | --- |
| `CURSOR_API_KEY` | Agent input **cursor** | [Cursor Dashboard → Integrations](https://cursor.com/dashboard/integrations) → API key → `gh secret set CURSOR_API_KEY --repo llaski/nova-scheduled-jobs` |
| `XAI_API_KEY` | Agent input **grok** | [console.x.ai](https://console.x.ai) → `gh secret set XAI_API_KEY --repo llaski/nova-scheduled-jobs` |

Only the secret for the agent you select is required. `GITHUB_TOKEN` is provided by Actions; the publish job uses `contents: write` for tags and releases.

### GitHub Environment (manual approval)

1. **Settings → Environments → New environment**
2. Name: **`release`** (must match the workflow `environment: release`).
3. **Required reviewers**: add maintainers who may approve the cut.
4. Optional: **Deployment branches** → selected branch **`master`** only.

After the **Prepare release** job finishes, open the workflow run → **Review deployments** → approve **`release`** to run **Publish release**.

## Workflow inputs

| Input | Description |
| --- | --- |
| `version` | Semver to tag. Empty uses the top `## X.Y.Z` entry in `CHANGELOG.md`. |
| `agent` | `cursor` (default) or `grok`. |
| `model` | Optional model id; CLI default when empty. |
| `draft` / `prerelease` | Passed to `gh release create`. |

## Skill reference

The prepare job invokes [`.agents/skills/tag-release/SKILL.md`](../.agents/skills/tag-release/SKILL.md) in **CI mode** via [`.github/scripts/run-tag-release-agent.sh`](scripts/run-tag-release-agent.sh). Publishing is always the deterministic publish job, not the agent.

## Optional hardening

- **Settings → Actions → General**: restrict who can run workflows if only maintainers should trigger releases.