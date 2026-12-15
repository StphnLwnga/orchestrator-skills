---
name: reviews-and-gates
description: "Which reviews and test gates a PR gets, and when: merge on the writer's gate, one read-only review for risky PRs, fast gate vs full suite, when the orchestrator reruns, PR size, security passes. Use when handing out, reviewing, gating or merging a PR in any orchestrated project, when deciding if a PR is risky, or when a worker asks which tests to run."
---

# Reviews and gates

Reviews and full suites cost tokens and time. Spend them where bugs live. A count of one worker's 169 reports found about 44 real bugs, nearly all in risky areas. The cost came from volume and reruns, not from the model.

## Merge on the writer's gate
The writer runs the gate once on a head that contains current main. The report gives the head SHA the gate ran on, the main SHA it contained, and the numbers. The PR body carries the numbers. The orchestrator merges on that, after the merge checklist in the `pr-style` skill. No second review for ordinary PRs.
- One gate per round of work. While building and fixing, run only the tests the change touches.
- If a review asks for fixes and main has moved, merge main in the same round as the fixes, then gate once. Never gate, merge main, then gate again.
- A fix that changes only the body, docs or screenshots needs no new gate.
- The reviewer checks that the gate SHA equals the head it passes.
- Why: on one past project a single PR could take four gate runs: before review, after the fix, after merging main, and the orchestrator's rerun. Each run held the shared heavy-job slot, so the other workers waited.

## Risky PRs get one review
Risky means: sign-in, money, deleting data, privacy, schema migrations, roles and access, secrets, security or connection settings.
- ONE review, by a worker who did not write the PR.
- Read-only. The reviewer reads the diff, runs mutation checks on the new rules in a throwaway copy, and reports to the orchestrator. It never edits the writer's branch and never reruns the gate.
- First, the reviewer restates in one or two lines what the change is meant to do, from the issue, the commits and the PR body. A review that misreads the goal can pass a wrong change.
- A finding counts only when a command or test shows it. The report lists each finding with its proof, then a "Dropped" line: how many suspicions were checked and dropped, and why. When a change is safe only because of one fact, use the `blast-radius` skill to prove that fact by running real code.
- The orchestrator sends the fixes to the writer.
- A fix check reads only the fix commits.
- UI, tests-only, docs and tooling PRs get no review. Before merging a UI PR, the orchestrator checks its shots for wordiness: a state shown as a word, a repeated line, or long helper text.
- Use a fresh context per review. Never route reviews to one long-lived worker, because its context grows and its cost with it.

## Gates
- **Fast gate** (lint, format, typecheck, unit, integration, access matrix): on every subslice PR.
- **Full suite** (adds build, browser tests, secrets scan, audit, licences, drift): on the last PR of a slice, before staging, and on main by the orchestrator after every 3 to 4 merges.
- A failure on main goes to the owner of the PR that broke it.
- Why: browser tests are the slowest step. Running them per subslice cost hours. The trade-off is that a break shows later and is harder to pin to one PR. The every 3 to 4 merges run limits that.
- One browser (Chromium) unless the project truly needs more. New browser tests only for what unit tests cannot check: page wiring, accessibility, layout.
- A worker may run one browser spec it changed, under the lock (`shared-machine` skill).
- No repeat runs on unchanged code.

## Orchestrator reruns
Skip the rerun when the live head equals the reviewed SHA and the writer's gate ran on that head with current main in it. A merge commit then changes no files, so a rerun tests the same tree. Rerun only when:
- main moved after the writer's gate. Gate the trial merge once yourself. Do not send the PR back for a main merge, a new gate and a fix check, which costs three steps for one;
- a report does not match its log;
- the PR is risky.
Otherwise trust the writer's numbers and check them against the log file.

## PR size
About 400 hand-written lines, tests included, is a guide. Generated files do not count. Split only for two separate purposes, or at about 600 lines.
- Why a guide: small PRs review fast and revert clean. But each split adds a gate run and a merge round, which cost time and tokens, so splitting a single purpose into parts wastes both.
- Why 600: past it, review quality falls and the writer's context bloats.
- Overlapping PRs from one writer stack in a line, not as siblings (see the `pr-style` skill, Stacked PRs).

## Security passes
Run the `security-audit` skill: a quick pass before copying a template's patterns, a standard pass at the end of each back-office milestone, a deep pass twice before launch.
