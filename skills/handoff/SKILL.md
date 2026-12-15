---
name: handoff
description: >-
  Move an orchestrator's work to a fresh session, or pick it up in one, on any harness (Claude Code, Antigravity/agy, Hermes, Codex). The new orchestrator may run a different harness or model than the old one. Use when the user types "/handoff", "/handoff <name>", "handoff", "new session", "switch sessions", "pick up", "take over", or starts a fresh session to continue a project. Also use to keep the project's handoff file current after every merge, assignment or decision, and to suggest a switch when a long session degrades.
---

# Handoff

One skill, two directions. The user decides when to switch. The handoff
file is always current, so a switch works at any moment, even after a
crash, and the next orchestrator can be any harness.

Handoff files: `~/.agents/handoffs/<name>.md` (for example `shop.md`,
`blog.md`). Before the first write, create the folder if it is missing:
`mkdir -p ~/.agents/handoffs`. Commands for your harness:
`../orchestrator/harnesses.md` (comes with the `orchestrator` skill).

## Which direction

- **This session has project work in it** (merged, assigned or relayed
  anything): WRITE.
- **This session is fresh**: PICK UP.
- `<name>` names the file. With no name: the project name. `handoff` alone
  in a fresh session lists the files with their "Updated" line and asks
  which one; with exactly one file, take it.
- A name other than the project makes a separate handoff for part of the
  work (for example `shop-staging`).

## Keep it current (every turn, no command needed)

In the same turn as any merge, deploy, assignment, decision, rule from the
user, or new item for them, update the handoff file. Written when it
happens, not at the end.

## Suggest a switch (never switch alone)

After about a day in one session, or after the second context summary, say
once: "This session is long; a handoff moves it to a fresh one." Carry on.

## WRITE (old session)

1. Read the live state by command, not from memory: main SHA, open PRs with
   head SHAs, each worker's branch and last report (read its pane if
   unsure), deploys in flight.
2. Rewrite the handoff file with the template below. Every fact checked
   now.
3. Message each worker: "FROM <name>: Orchestrator switching sessions. Keep
   working; send your next report to <name> as usual." Nothing that needs
   a reply.
4. Give the user exactly this:
   - close this session first, so two sessions never hold one name;
   - the launch line for the harness they pick, from the file's "Launch"
     table;
   - then type: `handoff <name>` (Claude Code: `/handoff <name>`).

## PICK UP (new session, any harness)

1. Read `~/.agents/handoffs/<name>.md`.
2. Check the working folder. If yours differs, stop and give the user the
   launch line.
3. Load the skills the file names (`orchestrator`, `signing-off` if away
   mode is on, the project's own). Read `harnesses.md`.
4. Read the files under "Read first". These carry the project rules; your
   harness may not have the old orchestrator's memory, so they are the
   rules you follow.
5. Check the file against live state: main SHA, open PRs, each worker in
   the peer list. Where they differ, live state wins; fix the file.
6. Set your herdr name to the file's "Orchestrator name"
   (`herdr agent rename "$HERDR_PANE_ID" <name>`). In Claude Code also ask
   the user to type `/rename <name>` if the session name differs.
7. Message each worker one line: "FROM <name>: Orchestrator picked up in a
   fresh session (<harness>). Same name. Carry on; report as usual."
8. Report to the user in one table: in flight, waiting on them, anything
   that differed from the file. Then continue the queue.

## Template

```
# <Project> handoff
Updated: <YYYY-MM-DD HH:MM> by <orchestrator name> (<harness>)
Working folder: <path>        Orchestrator name: <herdr name>
Skills: orchestrator, handoff[, signing-off][, <project skill>]

## Launch (pick one)
| Harness | Line |
| Claude Code | cd <folder> && claude -n <name> |
| agy | cd <folder> && agy |
| Hermes | cd <folder> && hermes |

## Live state
- main <short SHA> (<what it is>). Deploys: <live or in flight>.
- Open PRs: #N <title> (writer, head SHA, review state) | none.

## Workers
| Name | Harness | Role | Doing | Since | Next |

## Waiting on the user
1. <one line each>

## Project rules
<the rules an orchestrator on any harness must follow: writer/reviewer
split, gates per PR type, risky-PR review, merge style, deploy rules,
what is parked. One line each. Or a path to the project rules file.>

## Standing commands
<merge check, merge, deploy, smoke: exact commands, IDs; never secrets.
Mark any step that needs a connector only one harness has.>

## Read first
- <project rules file>, <away log>, <pending issues>, <round brief>

## Open loops
- <messages that await a reply, alerts promised to the user>
```

### Example

```
# Shop handoff
Updated: 2026-01-14 18:05 by shop-orch (Claude Code)
Working folder: ~/work/shop        Orchestrator name: shop-orch
Skills: orchestrator, handoff

## Launch (pick one)
| Harness | Line |
|---|---|
| Claude Code | cd ~/work/shop && claude -n shop-orch |
| agy | cd ~/work/shop && agy |

## Live state
- main 4f2a91c (#212 checkout address form). Web and API live; no deploy in flight.
- Open PRs: #214 Sign-up flow (w1, head 9be03d7, w2 reviewing).

## Workers
| Name | Harness | Role | Doing | Since | Next |
|---|---|---|---|---|---|
| w1 | Claude Code | writer | Sign-up flow, one PR | 01-14 | Fixes from w2's review |
| w2 | agy | reviewer | Review of #214 (read-only) | 01-14 | Next review |

## Waiting on the user
1. Buy the shop's domain.

## Project rules
- w1 writes, w2 reviews. Risky PRs (sign-in, money) get w2's review before merge.
- Merge commits only, and only when the PR head contains main.

## Standing commands
- Merge: gh pr merge N --merge --match-head-commit <full SHA>
- API deploy (needs the hosting connector or CLI): trigger a deploy of <service-id>, wait for live, run the smoke test.

## Read first
- notes/rules.md, notes/away-2026-01-14.md (tail), notes/pending-issues.md

## Open loops
- Alert the user when #214 is merged and live.
```

## Rules

- Never put a secret, token, cookie, connection string or the user's email
  in the file.
- Facts, not history. History stays in the away log.
- One file per handoff name. Overwrite; do not append.
