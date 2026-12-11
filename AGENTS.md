# AGENTS.md — instructions for local coding agents (Codex / Claude)

## Shared memory (read this every session)

Before starting work, read the shared memory vault and honour it:

- Canonical: `%USERPROFILE%\.codex-profiles\shared\memory.md`
- Repo copy: `shared-memory/MEMORY.md`

It holds cross-account facts (accounts, routing rule, preferences, project
state) that server-side ChatGPT/Codex memory cannot share between the two
signed-in accounts. After completing work that changes durable facts or
decisions, append a dated one-line entry under "Decisions & lessons" there
(and in the repo copy via `scripts/sync-memory.ps1`) — never store tokens,
passwords, emails as secrets beyond account labels, or `auth.json` contents.

## Account routing (always)

- **Chat** → primary account (Account A) browser/app only.
- **Codex/Work** → `work` profile only:
  `.\scripts\codex-profile.ps1 run work ...`
- Never run Codex work under the primary account in the unified app, and
  never unify Chat / Codex / Work allowances. See `docs/memory-sync.md`.
