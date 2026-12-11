# Keep ChatGPT chat off the Codex/work allowance: allow the unified ChatGPT/Codex app to keep ChatGPT signed into one account while Codex is signed into another

## Main goal

**ChatGPT chat must not use the work/Codex allowance, and Codex work must not use the primary account's ChatGPT allowance.**

The unified app should let ChatGPT stay signed into Account A (primary account, long-lived history and Projects) while Codex is signed into Account B (the work/secondary account), so each surface draws only on its own account's allowance.

## Problem

Before the unified app, ChatGPT and Codex could be used under different logins. That made it possible to keep ChatGPT on the primary account containing long-lived history and Projects, while switching only Codex to another user account when needed.

In the unified app, logging out of Codex also logs out of ChatGPT, and signing back in changes both surfaces together. The two surfaces are therefore coupled to a single signed-in account and a single allowance pool: everyday ChatGPT chatting and agentic Codex work draw on the same account.

The practical reason for separate Codex login is allowance separation and usage balancing. Multiple user accounts may belong to the same Business plan or organization, but each user may have its own Codex allowance. When one user's Codex usage is exhausted, the user needs to switch Codex to another authorized account without also moving ChatGPT away from the primary account that contains the relevant history and Projects — and without ChatGPT chat consuming the work/Codex allowance in the first place.

## Requested behavior

Support concurrent account sessions inside the unified app:

* ChatGPT remains signed into Account A, drawing only on Account A's ChatGPT allowance.
* Codex can be signed into Account B, drawing only on Account B's Codex/work allowance.
* ChatGPT chat does not consume the work/Codex allowance; Codex work does not consume Account A's ChatGPT allowance.
* Logging out of or switching Codex does not log out of or switch ChatGPT.
* The UI clearly shows which account is active for each surface.

This does not require separate organizations, billing plans, or workspaces. Both accounts may belong to the same Business plan. The request is simply to decouple the two login sessions so Codex usage can be balanced across authorized users without disrupting ChatGPT continuity — and so chat and work stop sharing one allowance.

## Example workflow

A user has:

* a primary ChatGPT account containing years of conversations and Projects;
* another authorized user account under the same Business plan with available Codex usage.

The desired state is:

* ChatGPT stays on the primary account and its chat usage draws only on that account's ChatGPT allowance;
* Codex runs on the second account, so its work usage draws on that account's Codex allowance — never on the primary account's chat allowance, and chat never draws on the Codex allowance;
* when the second account's Codex allowance is exhausted, Codex switches to the next authorized account;
* ChatGPT history, Projects, and active conversations remain untouched throughout.

## Relationship to #34111

Issue [#34111](https://github.com/openai/codex/issues/34111) asks for an account switcher and separation of Codex history from ChatGPT history. This request is narrower: a conventional switcher that changes the whole app does not solve the need for ChatGPT and Codex to remain signed into different accounts at the same time, with separate allowances per surface.
