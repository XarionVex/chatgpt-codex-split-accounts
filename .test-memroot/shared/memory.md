# Shared memory vault (canonical copy — synced to ~/.codex-profiles/shared/memory.md)

> This file is the local bridge between two accounts. Server-side ChatGPT
> memory is per-account and **cannot** be merged; this vault is how facts
> travel. Keep it factual and current. Never paste tokens, passwords, or
> `auth.json` contents here.

## Accounts (labels only — never put credentials here)

- **Account A (primary Gmail):** browser/desktop ChatGPT only. Holds long-lived
  chat history, Projects, and ChatGPT memory. Never log this out to switch Codex.
- **Account B (work Gmail):** Codex `work` profile only
  (`%USERPROFILE%\.codex-profiles\work`), via
  `.\scripts\codex-profile.ps1 run work ...`. Its Codex/work allowance pays
  for all agentic work. Never do Codex work under Account A in the unified app.

## Routing rule (always)

- **Chat** (conversation, Q&A, planning, summaries, Projects) → browser/app on Account A.
- **Codex/Work** (repo edits, builds, tests, long-running agentic tasks) → CLI `work` profile.
- **Never unified:** Chat must never spend the Codex/Work allowance; Codex/Work
  must never spend Account A's ChatGPT allowance. Label each task Chat / Codex / Work.

## User preferences

- _(Add durable preferences ChatGPT/Class should carry across accounts — e.g.
  tone, tools, project conventions. Keep short.)_

## Active projects & facts

- Split-account repo: `github.com/XarionVex/chatgpt-codex-split-accounts`
  (upstream request: openai/codex#67274). Local clone lives in this machine's
  session folder.
- _(Project: goal, repo path, key decisions, current status.)_

## Decisions & lessons

- 2026-12: Work profile created and logged in separately
  (`run work login status` → "Logged in using ChatGPT"); default `~/.codex`
  untouched. Server memories stay per-account — this vault is the bridge.

## ChatGPT memory exports

_(Paste dated summaries exported from Account A ChatGPT here — see
`docs/memory-sync.md`. Keep each entry dated and brief.)_

- _(none yet)_
