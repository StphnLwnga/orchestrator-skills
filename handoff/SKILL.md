---
name: handoff
description: >-
  Move an orchestrator's work to a fresh session, or pick it up in one. Use when the user types "/handoff", "/handoff <name>", "handoff", "new session", "switch sessions", "pick up", "take over", or starts a fresh session to continue a project. Also use to keep the project's handoff file current after every merge, assignment or decision, and to suggest a switch when a long session degrades.
---

# Handoff

One command, two directions. The user decides when to switch. The handoff file is always current, so a switch works at any moment, even after a crash.

Handoff files live in one folder for all projects: `~/.claude/handoffs/<name>.md` (for example `shop.md`, `blog.md`).

## Which direction

- **This session has project work in it** (it merged, assigned or relayed anything): WRITE.
- **This session is fresh** (no project work yet): PICK UP.
- `/handoff <name>` names the handoff. The file is `~/.claude/handoffs/<name>.md`. With no name, the name is the project (`shop`).
- A name other than the project makes a separate handoff for part of the work (for example `shop-staging`). The file's "Session name" line still says which session takes it.
- `/handoff` alone in a fresh session lists the files in `~/.claude/handoffs/` with their "Updated" line and asks which one; with exactly one file, take it.

## Keep it current (every turn, no command needed)

In the same turn as any merge, deploy, assignment, decision, or new item for the user, update the project's handoff file. Treat it like an away log: written when it happens, not at the end.

## Suggest a switch (never switch alone)

After about a day of work in one session, or after the second history summary, say once in one line: "This session is long; `/handoff` moves it to a fresh one." Then carry on. Do not repeat it in the same day.

## WRITE (old session)

1. Read the live state by command, not from memory: main SHA, open PRs with head SHAs, each worker's branch and last report (read its transcript if unsure), deploys in flight.
2. Rewrite the handoff file with the template below. Every fact checked now; nothing copied from an old summary without a check.
3. Message each worker: "Orchestrator switching sessions. Keep working; send your next report to <session name> as usual." Send nothing that needs a reply.
4. Give the user exactly this, nothing more:
   - close this session first (`/exit`), so two sessions never share one name;
   - then the launch line: `cd <working folder> && claude -n <session name>`;
   - then type: `/handoff <name>`.

## PICK UP (new session)

1. Read `~/.claude/handoffs/<name>.md`.
2. Check the working folder: if `pwd` is not the file's "Working folder", stop and give the user the launch line. Project memory loads only from that folder.
3. Load the skills the file names (orchestrator, signing-off if away mode is on, the project's own).
4. Read the files under "Read first".
5. Check the file against live state: main SHA, open PRs, ListAgents for each worker. Where they differ, live state wins; fix the file.
6. If the session name is not the file's "Session name", ask the user to type `/rename <session name>` (a session cannot rename itself).
7. Message each worker one line: "Orchestrator picked up in a fresh session. Same name. Carry on; report as usual."
8. Report to the user in one table: in flight, waiting on them, anything that differed from the file. Then continue the queue.

## Template

```
# <Project> handoff
Updated: <YYYY-MM-DD HH:MM, user's time zone> by <session name>
Working folder: <path>        Session name: <session name>
Skills: orchestrator[, signing-off][, <project skill>]

## Live state
- main <short SHA> (<what it is>). Deploys: <web/api/admin, live or in flight>.
- Open PRs: #N <title> (writer, head SHA, review state) | none.

## Workers
| Name | Doing | Since | Next |

## Waiting on the user
1. <one line each>

## Standing commands
<merge check, merge, deploy, smoke: exact commands and service IDs; never secrets>

## Read first
- <away log path>, <pending issues path>, <round brief path>

## Open loops
- <messages sent that await a reply, alerts promised to the user>
```

### Example

```
# Shop handoff
Updated: 2026-01-14 18:05 by shop-orch
Working folder: ~/work/shop        Session name: shop-orch
Skills: orchestrator, handoff

## Live state
- main 4f2a91c (#212 checkout address form). Web and API live; no deploy in flight.
- Open PRs: #214 Sign-up flow (w1, head 9be03d7, w2 reviewing).

## Workers
| Name | Doing | Since | Next |
|---|---|---|---|
| w1 | Sign-up flow, one PR | 01-14 | Fixes from w2's review |
| w2 | Review of #214 (read-only) | 01-14 | Next review |

## Waiting on the user
1. Buy the shop's domain.

## Standing commands
- Merge: gh pr merge N --merge --match-head-commit <full SHA>
- API deploy: trigger a deploy of <service-id>, wait for live, run the smoke test.

## Read first
- notes/away-2026-01-14.md (tail), notes/pending-issues.md

## Open loops
- Alert the user when #214 is merged and live.
```

## Rules

- Never put a secret, token, cookie, connection string or the user's email in the file.
- The file states facts, not history. History stays in the away log.
- One file per name. Overwrite it; do not append.
