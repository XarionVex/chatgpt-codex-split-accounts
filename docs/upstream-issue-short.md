# Feature request: decouple ChatGPT and Codex sign-in in the unified desktop app

## Problem

In the unified ChatGPT/Codex desktop app, ChatGPT and Codex share one login:
logging out of Codex also logs out of ChatGPT, and signing back in switches
both surfaces together.

Before the unified app, the two could be signed into different accounts. That
enabled a real workflow on Business plans: keep ChatGPT on the primary
account holding long-lived history and Projects, and switch only Codex to
another authorized user account when one user's Codex allowance is exhausted
(accounts on the same plan can have separate per-user Codex allowances).

## Requested behavior

Support concurrent, independent sessions:

- ChatGPT stays signed into Account A.
- Codex can be signed into Account B.
- Switching/logging out of Codex does not affect the ChatGPT session.
- The UI shows which account is active for each surface.

No separate organizations, plans, or workspaces are required — both accounts
may be on the same Business plan. This is only about decoupling the two login
sessions.

## Why #34111 doesn't cover this

[#34111](https://github.com/openai/codex/issues/34111) asks for a whole-app
account switcher and history separation. A switcher that moves the entire app
still forces both surfaces onto the same account at any moment, which is
exactly the constraint this request asks to remove.
