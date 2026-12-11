# ChatGPT + Codex split accounts

**Main goal: ChatGPT chat must not use the work/Codex allowance — and Codex
work must not use Account A's ChatGPT allowance.**

Keep ChatGPT signed into **Account A** (primary account, long-lived history
and Projects) while Codex runs as **Account B** (the work/secondary account
whose allowance pays for Codex). The two surfaces draw on separate accounts,
so ordinary ChatGPT chatting never burns Codex/work usage, and agentic Codex
work never burns the primary account's ChatGPT allowance.

## What this repo is — and is not

The unified desktop app is **closed-source**, so no external repo or skill can
patch its login so that ChatGPT and Codex genuinely hold two different sessions
inside that one app. Anyone promising that is overselling.

What *can* be done today, and what this repo contains:

1. **A ready-to-file upstream feature request** asking OpenAI to decouple the
   two login sessions in the unified app
   ([`docs/upstream-issue.md`](docs/upstream-issue.md), plus a shorter version
   at [`docs/upstream-issue-short.md`](docs/upstream-issue-short.md)).
2. **A working workaround for the Codex CLI**: one `CODEX_HOME` profile per
   account. The CLI stores its login under `CODEX_HOME`, so pointing
   `CODEX_HOME` at a profile folder gives Codex its own independent login —
   while the desktop app (and therefore ChatGPT) stays exactly as it is,
   signed into your primary account, untouched. In this setup ChatGPT chat
   draws only on Account A's ChatGPT allowance, and all Codex/work usage
   draws only on the Codex profile's account (Account B) allowance.
3. **A paste-in default prompt for ChatGPT**
   ([`docs/default-prompt.md`](docs/default-prompt.md)): lock
   **Chat / Codex / Work as three separate allowances — never unified** —
   via Custom Instructions (applies to every chat) as the persistent
   default.

## Why this is needed

Before the unified app, ChatGPT and Codex could be used under different
logins. That made it possible to keep ChatGPT on the primary account holding
long-lived history and Projects, while switching only Codex to another user
account when needed — e.g. to balance Codex usage across authorized users on
the same Business plan, each with their own Codex allowance.

In the unified app, logging out of Codex also logs out of ChatGPT, and signing
back in changes both surfaces together. That couples the allowances: using
the app for ChatGPT chat and for Codex work draws on the *same* signed-in
account. The main goal here is the opposite separation:

| Surface | Account | Allowance it draws on |
| --- | --- | --- |
| ChatGPT chat (history, Projects) | Account A — primary | Account A's ChatGPT allowance only |
| Codex (CLI / work) | Account B — secondary/work | Account B's Codex/work allowance only |

ChatGPT chatting on Account A must not consume the work/Codex allowance, and
Codex work on Account B must not consume Account A's ChatGPT allowance. When
Account B's Codex allowance runs out, Codex switches to the next authorized
profile — ChatGPT on Account A is never logged out or moved.

## Quick start (workaround)

Prerequisites: the [Codex CLI](https://github.com/openai/codex) installed
(`codex --version` works) and accounts you are **authorized** to use.

Windows (PowerShell):

```powershell
# 1. Create two Codex profiles (folders only — no login yet)
.\scripts\codex-profile.ps1 add primary
.\scripts\codex-profile.ps1 add secondary

# 2. Log each profile into its own account as that account
.\scripts\codex-profile.ps1 login primary    # sign in as Account A
.\scripts\codex-profile.ps1 login secondary  # sign in as Account B

# 3. Use Codex as the secondary account — ChatGPT app is never touched
.\scripts\codex-profile.ps1 run secondary --version
.\scripts\codex-profile.ps1 run secondary    # interactive Codex as B
.\scripts\codex-profile.ps1 run secondary exec "fix the failing tests"
```

macOS/Linux (bash):

```sh
./scripts/codex-profile.sh add primary
./scripts/codex-profile.sh add secondary
./scripts/codex-profile.sh login primary
./scripts/codex-profile.sh login secondary
./scripts/codex-profile.sh run secondary --version
./scripts/codex-profile.sh list
```

Leave the unified desktop app alone throughout. ChatGPT stays on Account A
because nothing in this workflow touches it — the profiles only affect the
`codex` CLI process you launch with them. That is exactly what protects the
allowances: ChatGPT chat in the app draws on Account A's ChatGPT allowance
only (never the work/Codex allowance), and every `run` invocation draws on
the selected profile account's Codex allowance only.

### Or set it once per shell

```powershell
$env:CODEX_HOME = "$env:USERPROFILE\.codex-profiles\secondary"
codex login   # as Account B
codex         # runs as B; your ChatGPT app session is unaffected
```

To go back to the default profile, unset it: `Remove-Item Env:CODEX_HOME`
(default Codex home is `~/.codex`, which these scripts never modify).

## Using the skill

[`skills/codex-account-profiles/`](skills/codex-account-profiles/SKILL.md)
packages this workflow as a Claude skill: ask Claude to "keep ChatGPT chat
off my Codex/work allowance" or "switch Codex to my second account without
logging out of ChatGPT" and it will follow the profile procedure below
instead of logging you out of the unified app.

Install it into your skills directory:

```powershell
.\scripts\install-skill.ps1   # Windows -> %USERPROFILE%\.claude\skills\
```

macOS/Linux: `./scripts/install-skill.sh`

## Upstream request

Filed as [openai/codex#67274](https://github.com/openai/codex/issues/67274) —
"Keep ChatGPT chat off the Codex/work allowance: allow ChatGPT and Codex on
different accounts in the unified app". The filed text is preserved at
[`docs/upstream-issue.md`](docs/upstream-issue.md) (shorter version:
[`docs/upstream-issue-short.md`](docs/upstream-issue-short.md)) so you can
re-file or adapt it via ChatGPT support / in-app feedback if needed. It keeps
the link to [#34111](https://github.com/openai/codex/issues/34111) — that
issue asks for a whole-app switcher, which does **not** satisfy the need for
the two surfaces to be signed into different accounts at the same time.

## Rules that keep this safe

- **Only use accounts you're authorized to use** (your own accounts, or seats
  your organization's admin has assigned for this). Respect your plan's terms.
- **Never share or copy `auth.json`** between people or machines. Each profile
  logs in itself, on this machine, through the normal `codex login` flow.
- **Never commit profile folders.** They contain live credentials. This repo's
  `.gitignore` excludes them; keep it that way wherever you keep profiles.
- The scripts only check whether an `auth.json` file *exists* to report
  "logged in (auth file present)". They never read, print, or copy tokens.

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| `codex` says not logged in | You logged in under a different `CODEX_HOME`. Run `.\scripts\codex-profile.ps1 list` and `login` the profile you're about to run. |
| IDE extension still uses the old account | The extension uses the `CODEX_HOME` of its launching environment (usually `~/.codex`). Launch your IDE with `CODEX_HOME` set to the profile folder, or keep using the CLI. |
| ChatGPT app got logged out | Something logged out in the unified app itself — the workaround never touches it. Sign ChatGPT back into Account A in the app, then do all Codex switching via the CLI profiles. |
| Profile folder elsewhere? | Set `CODEX_PROFILES_ROOT` (both scripts) to choose where profiles live. Default: `%USERPROFILE%\.codex-profiles\` / `~/.codex-profiles/`. |
| "Wrong memory": Codex doesn't know what ChatGPT knows | Expected — server memory is per-Gmail and can't merge. Use the shared vault: see below. |

## Memory between the two accounts (the bridge)

With two Gmails, server-side memories stay separate (A's ChatGPT memory does
not flow into B's Codex). The fix is one local vault both sides read:

- Canonical: `%USERPROFILE%\.codex-profiles\shared\memory.md`
- Repo copy: [`shared-memory/MEMORY.md`](shared-memory/MEMORY.md)
- Codex reads it via [`AGENTS.md`](AGENTS.md) (repo root + each profile folder)
- Sync: `.\scripts\sync-memory.ps1` (`repo-to-local` / `local-to-repo` / `auto`)

Full guide + copy-paste export/import prompts for ChatGPT:
[`docs/memory-sync.md`](docs/memory-sync.md). Never store tokens or
credentials in the vault — facts, preferences, and decisions only.

## Repo layout

```
README.md                  this file
AGENTS.md                  tells local agents to read the shared memory vault
shared-memory/
  MEMORY.md                shared memory vault (repo copy)
docs/
  default-prompt.md        paste-in ChatGPT prompt: Chat/Codex/Work never unified
  memory-sync.md           cross-account memory bridge + export/import prompts
  upstream-issue.md        full feature request filed as openai/codex#67274
  upstream-issue-short.md  condensed version of the same request
skills/
  codex-account-profiles/
    SKILL.md               Claude skill: split-account Codex workflow
scripts/
  codex-profile.ps1        Windows profile manager (add/list/login/run)
  codex-profile.sh         macOS/Linux profile manager
  sync-memory.ps1          sync shared memory vault (repo <-> local)
  sync-memory.sh           macOS/Linux equivalent
  install-skill.ps1        install the skill into ~/.claude/skills
  install-skill.sh         macOS/Linux equivalent
```

## Relationship to openai/codex#34111

[#34111](https://github.com/openai/codex/issues/34111) asks for an account
switcher and separation of Codex history from ChatGPT history. This request is
narrower and different: a switcher that changes the *whole* app still forces
ChatGPT and Codex onto one account at a time — and still couples their
allowances. What's needed is two independent, concurrent sessions, one per
surface, so ChatGPT chat draws only on the primary account's ChatGPT allowance
and Codex work draws only on the work account's Codex allowance.
