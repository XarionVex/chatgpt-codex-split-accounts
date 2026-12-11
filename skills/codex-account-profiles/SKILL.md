---
name: codex-account-profiles
description: Use when the user's main goal is that ChatGPT chat must not use the work/Codex allowance (and Codex work must not use the primary account's ChatGPT allowance); when they want ChatGPT and Codex signed into different accounts, Codex switched to a second account without logging out of ChatGPT, Codex usage balanced across accounts on the same plan, ask to log out of Codex / log in with another account while keeping ChatGPT history and Projects intact, or complain about wrong/missing memory between the two account Gmails and need the shared memory vault synced.
---

# Codex account profiles (split ChatGPT/Codex logins)

**Main goal: ChatGPT chat must not use the work/Codex allowance — and Codex
work must not use the primary account's ChatGPT allowance.** Keep each
surface on its own account so each draws only on its own allowance:

| Surface | Account | Allowance it draws on |
| --- | --- | --- |
| ChatGPT chat (history, Projects) | Account A — primary | Account A's ChatGPT allowance only |
| Codex (CLI / work) | Account B — work profile | Account B's Codex/work allowance only |

The unified ChatGPT/Codex desktop app shares one login between ChatGPT and
Codex: logging out of Codex logs out of ChatGPT too, coupling both surfaces
to one account's allowance. **Never** tell the user to log out of, or switch
accounts inside, the unified app to change the Codex account — that disrupts
their ChatGPT session, history, and Projects.

Instead, keep the desktop app signed into the primary account (Account A) and
run the **Codex CLI** with one `CODEX_HOME` profile per account. The CLI
keeps its login (`auth.json`) under `CODEX_HOME`, so each profile folder is an
independent login. ChatGPT is never touched: chat in the app draws only on
Account A's ChatGPT allowance, and every `run` invocation draws only on the
selected profile account's Codex allowance.

## Procedure

1. **Confirm prerequisites.** `codex --version` must work (Codex CLI
   installed). Only proceed with accounts the user is authorized to use
   (theirs, or seats assigned by their org admin). If authorization is
   unclear, ask before logging any profile in.

2. **Create profiles** (folders only, no login yet). Default root:
   `%USERPROFILE%\.codex-profiles\` on Windows, `~/.codex-profiles/` on
   macOS/Linux; override with `CODEX_PROFILES_ROOT`.

   Windows:
   ```powershell
   .\scripts\codex-profile.ps1 add primary
   .\scripts\codex-profile.ps1 add secondary
   ```
   macOS/Linux:
   ```sh
   ./scripts/codex-profile.sh add primary
   ./scripts/codex-profile.sh add secondary
   ```
   (If the scripts aren't present, do it manually: create
   `$root\<name>` and run code with `CODEX_HOME` set to it.)

3. **Log each profile in as its own account.** This is interactive (browser
   OAuth) — hand it to the user, one profile at a time, signing in as the
   right account each time:
   ```powershell
   .\scripts\codex-profile.ps1 login primary    # user signs in as Account A
   .\scripts\codex-profile.ps1 login secondary  # user signs in as Account B
   ```

4. **Run Codex under the desired profile:**
   ```powershell
   .\scripts\codex-profile.ps1 run secondary            # interactive
   .\scripts\codex-profile.ps1 run secondary exec "…"   # non-interactive
   ```
   Switching accounts later = running with a different profile. No logout
   anywhere; the desktop app stays on Account A throughout, so ChatGPT chat
   never touches the Codex profile's work allowance and Codex work never
   touches Account A's ChatGPT allowance.

5. **Verify before claiming success:** `list` should show each profile and
   whether an auth file is present, and `run <profile> --version` should
   succeed under that profile's `CODEX_HOME`.

6. **Bridge the memories with the shared vault.** Server-side ChatGPT/Codex
   memory is per-account (per Gmail) and can never be merged — say so
   plainly. Instead maintain one local vault both sides reference:
   canonical `%USERPROFILE%\.codex-profiles\shared\memory.md`, repo copy
   `shared-memory/MEMORY.md`, read via `AGENTS.md` (repo root and each
   profile folder). Seed/sync with `scripts/sync-memory.ps1|.sh`
   (`repo-to-local` first run, `local-to-repo` after Codex adds facts,
   `auto` = newer wins). To move facts out of ChatGPT-on-A, give the user
   the export prompt in `docs/memory-sync.md`, paste the result into the
   vault, then sync. Never promise merged server memory.

## Safety rules (non-negotiable)

- Never read, print, copy, back up, or commit `auth.json` or any token. The
  scripts only check that the file *exists*. Each profile must complete its
  own `codex login` on this machine.
- Never log the user out of the unified desktop app, and never instruct them
  to, as a way to switch Codex accounts.
- Don't modify the user's default `~/.codex` — profiles live outside it, so
  the default remains a fallback.
- Only use accounts the user is authorized to use; respect the plan's terms.
  Don't help share accounts or credentials with unauthorized people.
- If the user specifically needs both surfaces split *inside the unified
  app*, say plainly that no external workaround can do that (the app is
  closed-source) and point them to the upstream feature request in
  `docs/upstream-issue.md` of this repo — whose main goal is exactly this
  allowance separation: ChatGPT chat off the work/Codex allowance, Codex
  work off the primary account's ChatGPT allowance.
- Never advise running Codex work inside the unified app under the primary
  account when the user's goal is to preserve that account's ChatGPT
  allowance — route Codex work through the CLI profiles instead.
- The shared memory vault holds facts only — never tokens, passwords, or
  `auth.json` contents; run `sync-memory` after edits so repo and canonical
  copies don't drift.

## Troubleshooting

- **`codex` says not logged in:** the profile being run hasn't logged in, or
  `CODEX_HOME` points somewhere else. Run `list`, then `login <profile>`.
- **IDE extension still on the old account:** it reads the `CODEX_HOME` of
  its launch environment. Launch the IDE with `CODEX_HOME` set to the profile
  folder, or use the CLI.
- **ChatGPT got logged out:** something acted inside the unified app (the
  profiles never touch it). Have the user sign ChatGPT back into Account A in
  the app, then keep all Codex switching in the CLI profiles.
- **"Wrong memory" / Codex doesn't know what ChatGPT knows:** expected —
  server memory is per-Gmail and cannot merge. Use the shared vault:
  export from ChatGPT-on-A (prompt in `docs/memory-sync.md`), paste into
  `shared-memory/MEMORY.md`, run `sync-memory.ps1 repo-to-local`; Codex
  reads it via `AGENTS.md`. Reverse with `local-to-repo` after Codex work.
