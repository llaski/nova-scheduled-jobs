#!/usr/bin/env bash
# Run the tag-release skill via Cursor or Grok CLI (CI).
set -euo pipefail

AGENT="${RELEASE_AGENT:-cursor}"
MODEL="${RELEASE_MODEL:-}"
VERSION="${RELEASE_VERSION:?RELEASE_VERSION is required}"
DRAFT="${RELEASE_DRAFT:-false}"
PRERELEASE="${RELEASE_PRERELEASE:-false}"
SKILL_PATH="${SKILL_PATH:-.agents/skills/tag-release/SKILL.md}"
REPO="${GITHUB_REPOSITORY:-llaski/nova-scheduled-jobs}"

if [[ ! -f "$SKILL_PATH" ]]; then
  echo "Skill file not found: $SKILL_PATH" >&2
  exit 1
fi

read -r -d '' PROMPT <<EOF || true
You are running in GitHub Actions (CI mode) for repository ${REPO}.

Read and follow the skill at ${SKILL_PATH}, including its "GitHub Actions (CI mode)" section.

Workflow inputs (treat as step 1 confirmation):
- Version: ${VERSION}
- Draft: ${DRAFT}
- Prerelease: ${PRERELEASE}
- Target branch: master

Your job:
1. Re-run step 2 gates for version ${VERSION} and report pass/fail for each gate.
2. Align with step 3: the workflow already logged a generate-notes preview in the job summary; briefly note that it is the publish preview.
3. Do NOT run step 4 (publish) or step 5 — a human approves the release environment, then CI runs gh release create.

End with a short markdown checklist: gates passed, preview acknowledged, ready for maintainer approval.

Do not create tags, releases, or git commits. You may use read-only shell commands (gh, git, grep) as needed for verification.
EOF

case "$AGENT" in
  cursor)
    if [[ -z "${CURSOR_API_KEY:-}" ]]; then
      echo "CURSOR_API_KEY is required when RELEASE_AGENT=cursor" >&2
      exit 1
    fi
    curl -fsSL https://cursor.com/install | bash
    export PATH="${HOME}/.cursor/bin:${PATH}"
    ARGS=(agent -p "$PROMPT" --trust --force --output-format text)
    if [[ -n "$MODEL" ]]; then
      ARGS+=(--model "$MODEL")
    fi
  ;;
  grok)
    if [[ -z "${XAI_API_KEY:-}" ]]; then
      echo "XAI_API_KEY is required when RELEASE_AGENT=grok" >&2
      exit 1
    fi
    ARGS=(grok --no-auto-update -p "$PROMPT" --always-approve --output-format plain)
    if [[ -n "$MODEL" ]]; then
      ARGS+=(-m "$MODEL")
    fi
  ;;
  *)
    echo "Unknown RELEASE_AGENT: $AGENT (use cursor or grok)" >&2
    exit 1
  ;;
esac

if [[ "$AGENT" == "cursor" ]]; then
  timeout 900 "${ARGS[@]}"
else
  "${ARGS[@]}"
fi