# Feature request: keep ChatGPT chat off the Codex/work allowance — decouple ChatGPT and Codex sign-in in the unified desktop app

## Main goal

**ChatGPT chat must not use the work/Codex allowance, and Codex work must not use the primary account's ChatGPT allowance.**

## Problem

In the unified ChatGPT/Codex desktop app, ChatGPT and Codex share one login:
logging out of Codex also logs out of ChatGPT, and signing back in switches
both surfaces together. Chat and agentic work therefore draw on the same
signed-in account's allowance.

Before the unified app, the two could be signed into different accounts. That
enabled a real workflow on Business plans: keep ChatGPT on the primary
account holding long-lived history and Projects, and run Codex on another
authorized user account — switching Codex only, e.g. when one user's Codex
allowance is exhausted (accounts on the same plan can have separate per-user
Codex allowances).

## Requested behavior

Support concurrent, independent sessions with separate allowances per surface:

- ChatGPT stays signed into Account A; chat draws only on Account A's
  ChatGPT allowance — never the work/Codex allowance.
- Codex can be signed into Account B; work draws only on Account B's
  Codex allowance — never Account A's ChatGPT allowance.
- Switching/logging out of Codex does not affect the ChatGPT session.
- The UI shows which account is active for each surface.

No separate organizations, plans, or workspaces are required — both accounts
may be on the same Business plan. This is only about decoupling the two login
sessions (and their allowances).

## Why #34111 doesn't cover this

[#34111](https://github.com/openai/codex/issues/34111) asks for a whole-app
account switcher and history separation. A switcher that moves the entire app
still forces both surfaces onto the same account — and the same allowance —
at any moment, which is exactly the constraint this request asks to remove.
