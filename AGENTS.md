# AGENTS.md

Laravel Nova package: Tool + Card for scheduled commands/jobs. Nova Composer credentials are required to install.

## Commands

- Tests: `vendor/bin/phpunit`
- Frontend: `npm run development` / `npm run production` — commit updated `dist/` when releasing asset changes

## Conventions

Follow [CONTRIBUTING.md](CONTRIBUTING.md). Keep public API changes SemVer-safe.

## CI / Nova credentials

PHP tests and analysis install `laravel/nova` from nova.laravel.com.

- **Actions secrets** — required for normal PRs (`NOVA_USERNAME`, `NOVA_LICENSE_KEY`).
- **Dependabot secrets** — same two names/values under Settings → Secrets and variables → Dependabot. Actions secrets are not available to Dependabot-triggered workflows; without Dependabot secrets, Composer/PHP Dependabot PRs cannot install Nova.
- **Path filters** — Tests / PHP Analysis skip npm-only PRs, but still run when `composer.json` / `composer.lock` (or PHP sources) change. Dependabot already covers PHP via the `composer` ecosystem in `.github/dependabot.yml`.

## Cursor Cloud: Nova screenshots

Before capturing screenshots or recordings of Nova:

- Dismiss Chrome’s “Save password?” (and similar) dialogs so they do not overlay the UI.
- Prefer a clean browser profile / disable password save if launching Chrome for verification.

## Verification skills

- `.agents/skills/create-verification-skill` — generate/refresh a project verify skill (pstack)
- `.agents/skills/maintain-verification-skill` — audit the verify skill + feature map (pstack)
- `.cursor/skills/verify-nova-scheduled-jobs` (also linked from `.agents/skills/`) — drive the demo Nova Tool/Card and Dispatch UI

Package tooling under `.agents/` and `.cursor/` is `export-ignore`d and is not shipped to Composer consumers.

## Packaging

Do not ship agent tooling to Composer consumers — `AGENTS.md` and `.agents/` are `export-ignore`d in `.gitattributes`. Leave those lines in place.

- To ship either: remove its `export-ignore` line and cut a new release.
- To drop either: delete the file/dir and remove its `export-ignore` line.
