# Allow the unified ChatGPT/Codex desktop app to keep ChatGPT signed into one account while Codex is signed into another

## Problem

Before the unified app, ChatGPT and Codex could be used under different logins. That made it possible to keep ChatGPT on the primary account containing long-lived history and Projects, while switching only Codex to another user account when needed.

In the unified app, logging out of Codex also logs out of ChatGPT, and signing back in changes both surfaces together.

The practical reason for separate Codex login is usage balancing. Multiple user accounts may belong to the same Business plan or organization, but each user may have its own Codex allowance. When one user's Codex usage is exhausted, the user needs to switch Codex to another authorized account without also moving ChatGPT away from the primary account that contains the relevant history and Projects.

## Requested behavior

Support concurrent account sessions inside the unified app:

* ChatGPT remains signed into Account A.
* Codex can be signed into Account B.
* Logging out of or switching Codex does not log out of or switch ChatGPT.
* The UI clearly shows which account is active for each surface.

This does not require separate organizations, billing plans, or workspaces. Both accounts may belong to the same Business plan. The request is simply to decouple the two login sessions so Codex usage can be balanced across authorized users without disrupting ChatGPT continuity.

## Example workflow

A user has:

* a primary ChatGPT account containing years of conversations and Projects;
* another authorized user account under the same Business plan with available Codex usage.

The desired state is:

* ChatGPT stays on the primary account;
* Codex switches to the second account when the first account's Codex allowance is exhausted;
* ChatGPT history, Projects, and active conversations remain untouched.

## Relationship to #34111

Issue [#34111](https://github.com/openai/codex/issues/34111) asks for an account switcher and separation of Codex history from ChatGPT history. This request is narrower: a conventional switcher that changes the whole app does not solve the need for ChatGPT and Codex to remain signed into different accounts at the same time.
