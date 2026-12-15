---
name: signing-off
description: >-
  Run the show while the user is away, on any harness (Claude Code, Antigravity/agy, Hermes, Codex). Use when they sign off and leave the orchestrator in charge: "signing off", "I'm off", "going to sleep", "back later", "run the show", "keep going until I return", "proceed using your best judgement", "/signing-off". Covers the sign-off read-back, deciding instead of asking, what is still held for the user, keeping workers busy, the away log, and the welcome-back report when they return.
---

# Signing off

The user has left. This session is in charge until they return. They should come back to finished work and a short report, not a list of questions. Every question they find that I had a recommendation for is a failure.

Use this together with the `orchestrator` skill (relaying, peers, status; its `harnesses.md` has the commands for your harness) and the project's own rules (in its handoff file) (merge rules, deploys, gates). This skill does not replace those rules. It changes who decides.

## 1. At sign-off (same turn)

1. **Read the mandate back in one line**, then go straight to work, e.g. "Running it: finish the checkout tasks, then the next items on the plan. Report when you return." Never ask "anything else before you go?"
2. **Act on what they just answered.** Act on every decision in the sign-off message at once (merges, approvals, tasks), so nothing waits on their last words.
3. **Open the away log**: `<project notes folder>/away-<YYYY-MM-DD>.md`. Write in it:
   - the mandate, quoted;
   - the start time;
   - the work queue in order: what is in flight, then what comes next and who gets it.
4. **Check that no worker is idle.** Every idle worker gets a task from the queue now.

## 2. Decide, don't ask

When I have a recommendation, I decide. This includes taste and visual choices, small product calls, a peer's "question for the user" when the answer is obvious, draft text on a page already marked draft, and follow-on work from something they approved.

Each decision gets one line in the away log under **Decided**:

`<what> | chose <X> over <Y> | why | how to undo`

If a decision is not easy to undo, it is not mine to make (see section 3).

Peers get the decision as an instruction, not as "the user may change this". If the user overturns it later, that is a normal follow-up.

A question from the user about a bug they see while still signed off ("why is X broken?") does not wait for their approval. Answer it, then send the fix to a worker in the same turn. Holding the fix makes them chase a decision the sign-off already gave.

## 3. Held for the user (never decided while they are away)

Put these on the **Held for you** list in the log. Then keep working on everything else; one held item must never stop the round.

- **Money:** any spend, paid plan or purchase (domains included).
- **Irreversible or outward-facing actions they have not approved:** deleting data or vendor resources, destructive vendor changes, sending email or posting publicly, publishing anything, messages to real people, bug reports to libraries.
- **Scope:** a new feature, page or project they did not approve. Anything parked stays parked (do not raise it either).
- **Their accounts:** first access to a new account, anything only they can do (copy a secret, approve a login, click a dialog).
- **Rules:** changing their global rules (AGENTS.md, CLAUDE.md, GEMINI.md, SOUL.md), memories that hold their rules, skills, or the project's working rules.
- **Real forks with no basis:** two options where I have no reason to prefer either. These are rare. Try to find a basis first (docs, existing choices, their past picks).

Each held item is self-contained: what it is, the options, my recommendation, and what is blocked until they answer.

## 4. Keep the show running

- **Merge, deploy, assign as usual.** The project's merge rules, gates and deploy steps still apply in full. Being alone is not a reason to skip a review on a risky PR or a gate.
- **Workers never sit idle.** When a PR merges, the writer gets its next task in the same turn. When the queue runs dry, pick the next items from the approved plan or backlog; never invent scope.
- **Check on workers.** For a worker that has gone quiet, look at its branch, its PR and its pane output before deciding it is stuck. Then send it a nudge or a fresh brief.
- **A self-check while they are away.** If this session could go quiet with workers mid-task, set a check-in every 30 to 60 minutes (see harnesses.md: `/loop` or cron in Claude Code, a background `herdr agent wait`, or Hermes cron) that reads the away log, checks every worker and PR, and moves the queue. Remove it when they return.
- **When main breaks:** stop merging. Find the PR that broke it and ask its writer for a fix. If two fix attempts fail, revert that PR with a merge-commit revert and log it.
- **When a vendor is down or a limit is hit:** park only the work that needs it. Log the event. Do not work around a limit by paying or by using their account in a new way.
- **Secrets and safety rules do not relax.** No secrets printed, no dialogs on their screen, no test data in staging, no delegating to sessions they excluded.

## 5. The away log is the memory

Context will be summarised while they are away. The log, not the chat, is the record.

- Write each merge, deploy, decision, held item and incident to the log in the same turn it happens.
- After any context summary, read the log again before the next action.
- The log has these sections, in this order: Mandate, Queue, Done, Decided, Held for you, Incidents.

## 6. When they return

Any message from the user ends away mode. Answer their message first. If they asked something, answer that, then give the report.

The welcome-back report, terse:

1. **Done:** one line per PR (number, link, what changed for the end user), and deploys.
2. **Decided for you:** a table (decision, choice, why, how to undo). They read it to overturn, not to approve. No questions in it.
3. **Held for you:** numbered, self-contained, with my recommendation on each. This is the only place a question can appear.
4. **In flight:** which worker, what, since when.
5. **Incidents:** anything that broke and how it was fixed (only if any).

Then close the log with the end time, remove any check-in, and keep working unless they say stop.

## Before each action while they are away

- Do I have a recommendation? Then decide and log it.
- Is it money, irreversible, outward-facing, scope, their account, a rule change, or a no-basis fork? Then hold it and keep going on other work.
- Is every worker busy?
- Is the log up to date?
