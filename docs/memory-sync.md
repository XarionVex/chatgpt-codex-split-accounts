# Memory sync between two accounts — fixing the "wrong memory" problem

## The problem (real, and unavoidable server-side)

ChatGPT and Codex memory is stored **per account** on OpenAI's servers:

- Browser/desktop ChatGPT on **Account A (primary Gmail)** remembers A's
  chats, Projects, training/memory settings.
- Codex CLI under the **`work` profile (Account B / work Gmail)** remembers
  B's sessions under `~/.codex-profiles/work`.

There is no setting that merges two accounts' server memories, and prompts
cannot do it either. If you expect Codex-on-B to automatically "know" what
ChatGPT-on-A remembers, it won't — that gap is the "wrong memory" issue.

## The fix: a shared local memory vault (the bridge)

One local file both sides reference, kept factual and current:

| Copy | Location |
| --- | --- |
| Canonical (local) | `%USERPROFILE%\.codex-profiles\shared\memory.md` |
| Repo copy | `shared-memory/MEMORY.md` (versioned with this repo) |
| How Codex reads it | `AGENTS.md` in this repo (and in your project folders) tells Codex to read the vault every session |
| How it stays in sync | `scripts/sync-memory.ps1` / `.sh` (`repo-to-local`, `local-to-repo`, `auto`) |

Workflow:

1. Facts learned in ChatGPT-on-A → export with Prompt 1 below → paste into
   the vault's "ChatGPT memory exports" section → `sync-memory.ps1 repo-to-local`.
2. Facts learned by Codex-on-B → Codex appends to the canonical vault →
   `sync-memory.ps1 local-to-repo` → commit the repo copy.
3. Facts needed in ChatGPT-on-A → Prompt 2 below, or paste the vault section
   into a chat / Custom Instructions.

**Never** put tokens, passwords, or `auth.json` contents in the vault — only
facts, preferences, decisions, and account *labels* (A/B), never credentials.

### Seed / sync commands

```powershell
.\scripts\sync-memory.ps1                 # repo -> local (first run / restore)
.\scripts\sync-memory.ps1 local-to-repo   # after Codex sessions added facts
.\scripts\sync-memory.ps1 auto            # whichever copy is newer
```

macOS/Linux: `./scripts/sync-memory.sh [repo-to-local|local-to-repo|auto]`

Overrides: `CODEX_SHARED_MEMORY` (explicit vault path) or
`CODEX_PROFILES_ROOT` (profiles root; vault = `$CODEX_PROFILES_ROOT/shared/memory.md`).

## Prompt 1 — export memory FROM ChatGPT (paste in browser ChatGPT on Account A)

```
Export a portable memory summary of everything you remember about me, so I can carry it to my separate work account without merging accounts. Output ONLY a compact, factual summary I can paste into a local notes file — no preamble, no reassurance. Include these sections (omit any with nothing stored, say "none stored" instead of inventing):
1. USER PROFILE + PREFERENCES: name as you know it, role, timezone/language, tone/format preferences, tools.
2. SAVED MEMORIES: every saved memory/training fact you hold about me, verbatim where possible.
3. CUSTOM INSTRUCTIONS in effect (the text of my custom instructions for this account, if any).
4. PROJECTS & ONGOING WORK: each Project/workspace name + its purpose, key facts, decisions, dates.
5. RECENT CONTEXT: the 10 most recent conversation topics (title + one-line outcome each).
6. PEOPLE, ORGS, ACCOUNTS: names/roles mentioned (labels only — never passwords, tokens, or API keys; redact anything credential-like as [redacted]).
End with: "Vault-ready: paste the sections above into shared-memory/MEMORY.md, then run sync-memory." Do not claim you can merge accounts or move server memory — this is a text export only.
```

## Prompt 2 — import memory INTO ChatGPT (paste in any ChatGPT / Codex chat)

```
Import this memory context as background for this conversation only. Treat it as my stated facts/preferences (not verified account data), keep using it for this and future chats in this workspace unless I correct it, and do not claim you saved it to server-side account memory unless you actually can. Bucket rules still apply: Chat here on Account A; Codex/Work via my work profile; never unify allowances.

--- BEGIN MEMORY VAULT ---
<paste the relevant sections of shared-memory/MEMORY.md here>
--- END MEMORY VAULT ---

First reply: one line confirming which sections you picked up (preferences / projects / decisions), then continue with my next request.
```

## Prompt 3 — one-line daily sync reminder (paste in ChatGPT-on-A when you learn something durable)

```
Save-worthy fact to carry to my work profile vault: "<fact>". Reply with a one-line vault entry (dated, factual) I can paste into shared-memory/MEMORY.md under the right section — nothing else.
```

## What this does and doesn't do

- ✅ Codex-on-B reads the same local facts ChatGPT-on-A exported.
- ✅ Facts survive sign-outs and are versioned in git.
- ❌ Does **not** merge server-side ChatGPT memories, Projects, or chat
  histories between Gmails — OpenAI provides no such merge.
- ❌ Does **not** move any allowance or billing — routing stays as in the
  README; upstream request: openai/codex#67274.
