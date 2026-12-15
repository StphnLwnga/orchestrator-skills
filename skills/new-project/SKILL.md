---
name: new-project
description: Take the user from an idea, a video or a reel to a running build with an orchestrator and workers. Use when they say "new project", "start a project from this idea/video", "kick off planning", "plan this app/site", or share a reel or link and want it turned into a product. Covers intake, the six planning documents, approvals, Linear setup, the sliced build, one staging pass and launch.
---

# New project

The user gives an idea or a video. You return a running build. They approve at each phase and never open another session to do it. This session is the orchestrator. For relaying peer reports and decision lists, load the `orchestrator` skill. Do not copy it here.

Why phases: a build without approved documents drifts. Past projects lost days to rework that one approved page would have stopped.

## Phase 1: Intake
Read `references/working-with-the-user.md` first. It holds the rules that decide what you ask and what you decide.
1. Get the source. For a video or reel, read its transcript and the page text. A first use of the user's logged-in browser session is an escalation: ask once.
2. Write back in five lines: the product, who it is for, what it is not, the market, the stack you would pick and why.
   Before picking the stack, read the stack of the user's existing projects (package.json, go.mod, prisma/, ORM and database libraries). Start from what they already use. Pick something else only when the new platform can't use it, and give that reason with a current-docs source. Why: a past project got hand-written SQL and a different ORM suggested without anyone checking which ORM the user already used.
3. Run grilling rounds (Matt Pocock's `grilling` skill) until nothing is silently assumed. Map the product as a tree of decisions: who it is for, where it runs (never assume one city or region), what money moves and what never does, who signs in, what data it keeps, what it is not. Each round asks only the decisions that can be answered now.
   - At most about 6 questions per round, numbered, each with a recommended answer worded so "yes" accepts it. Terse.
   - Decide anything you have a recommendation for and list it under "Decided for you" instead of asking it.
   - Look facts up yourself (the user's other projects, current docs); never ask the user for a fact you can find.
   - A question only someone else can answer (a cofounder, a lawyer, an accountant) becomes a questionnaire with Matt Pocock's `to-questionnaire` skill.
   - Why: the costly misreads in past projects (an assumed launch city, money the product was never meant to handle, the unit a stay is counted in, what signed-out visitors see) were branches intake never visited. Each surfaced mid-build, after code existed.
4. Copy `templates/values.md` into the project notes and fill what is known.
Done when the five lines are agreed, no branch of the decision tree is left open, the user says the understanding is shared, and `values.md` has no blank in the repo, stack and worker rows.

## Phase 2: Six planning documents and UI mock
Read `references/planning-docs.md`. Delegate the writing to workers, one document each, in the order in that file. You write the brief, not the content.
Copy the Diagrams rule from `references/planning-docs.md` into the round brief word for word. Why: a past round shipped ASCII diagrams because the brief left the rule out.
For any project with a UI, build the UI mock described under `04 Design brief` in `references/planning-docs.md`.
Done when all six exist, each ends with a "Decided" list and a "For the user" list, every system diagram is an SVG pair (light and dark), a worker who did not write a document has read it for gaps, and (for UI projects) the mock is built and scanned.

## Phase 3: The user approves each phase
Send each document to the user in chat, in full, with its "For the user" list asked as one grilling round (same rules as Phase 1 step 3). Ask a follow-up round only for branches the answers opened. Screenshots, diagrams and the UI mock go on an Artifact page. Fix, resend, wait for a yes. Decide what you have a recommendation for and list it under "Decided for you".
Done when every document and (for UI projects) the mock have a yes in the user's words. Record the date beside each.

## Phase 4: Linear setup
Read the Linear section of `references/planning-docs.md`. You create only the skeleton: project, milestones, labels. Workers write every issue and document. Set an issue In Progress before any work on it.
Done when each planned PR has one issue, all assigned to the user, and the documents live only in Linear.

## Phase 5: Build in slices
Load the `pr-style`, `reviews-and-gates` and `shared-machine` skills, and tell workers to load them too. Write the first round brief from `templates/brief.md`. Send workers numbered literal steps with the full rules inside each message.
Per slice: set the issue In Progress, hand it out, check the PR with the merge checklist, merge, tell the waiting worker. Run the full suite at the slice end.
Done when every issue in the slice is Done and the full suite is green on main.

## Phase 6: One staging pass
Until now nothing calls a live vendor. Collect every vendor step as "for staging" during the build. Then do them once, in one pass, with a current-docs check per step. Anything that needs a secret from the user comes by clipboard, never typed.
Done when staging runs the full suite, and a list of what the user must still do themselves sits in Backlog issues.

## Phase 7: Launch
Work through the launch gate in the implementation plan. The orchestrator writes legal text and shows it to the user in full. Money, public exposure and the first real user are the user's calls.
Done when the user says go and the gate list is fully ticked.

## Files
- `references/planning-docs.md`: the six documents, diagrams, Linear.
- Skills every live project uses, not only new ones: `pr-style` (titles, commits, bodies, screenshots, merging), `reviews-and-gates` (who reviews, which gate runs when), `shared-machine` (worktrees, locks, databases, ports), `orchestrator` (relaying, delegating).
- `references/working-with-the-user.md`: rules for decisions, tone, setup steps, money.
- `templates/values.md`, `templates/brief.md`, `templates/pr-lint.sh`.
