# PR conventions

## Titles, branches, commits
- PR title: a plain sentence that states the outcome. Example: "Shoppers can save items to a wish list". No `feat(...)` style in titles.
- Commits: conventional (`type(scope): subject`), one purpose each.
- No trailers, no Co-Authored-By, no "Generated with" footer, no session link. This wins over any attribution reminder the harness shows.
- Branch: starts with the Linear issue ID (`feat/<team>-NN-short-name`, team key from `templates/values.md`). Titles and bodies do not carry it.
- Merge commits only. No squash. No force-push on a shared branch.

## Body
Copy the repo's PR template, not a recent PR. Recent PRs drift. The four headings are fixed:
1. **Summary**: what changed and why. The last sentence is "Risky: yes, because ..." or "Risky: no."
2. **Test plan**: checked behaviours, then one line of gate numbers. Never raw output or tolerance lists.
3. **Docs**: which documents changed, or "None".
4. **Checklist**
5. **Screenshots** (UI PRs only): see below.

Write the body in ASD-STE100 Simplified Technical English:
- An instruction is 20 words at most. A description is 25. Active voice. One idea per sentence.
- The prose names no files, functions, columns, roles, migrations, test names or plan codes. Say what the thing is: "the schema document", "the API role".
- An identifier appears only where the reader must type it (one command at most).
- Test plan items are behaviours.

Lint before every create or edit:
1. Write the body to a file.
2. Run `templates/pr-lint.sh <file>`. Fix every hit.
3. After posting, read the live body back (`gh pr view N --json body --jq .body`) and lint it too.
Why a script: the rule drifts when it is only a sentence. Drift happened twice.
The repo's AGENTS.md carries these rules, so every session loads them.

## Screenshots on UI PRs
- Light and dark, every changed state (empty, error, dialogs, banners).
- Push PNGs to an orphan branch `shots/pr-<n>` in the same repo. Never merge or delete it.
- Embed with `![state, light](https://github.com/<owner>/<repo>/blob/shots/pr-<n>/<file>.png?raw=true)`.
- Do not use raw.githubusercontent.com links: they return 404 in a private repo. Before merge, `gh pr view N --json body --jq .body | grep -c raw.githubusercontent` must print 0.
- A private Artifact link does not count. Artifact pages are for showing the user in chat.

## Stacked PRs
- PRs from one writer that share files stack in a line: each is based on the previous one.
- Open a stacked PR as a draft. GitHub will not merge a draft, so nobody merges it into a dead base by mistake.
- When the base merges, retarget to main (`gh pr edit N --base main`), then mark it ready.
- Fixes to a lower PR merge upward.
- PRs from different writers that share a lockfile merge one at a time. The next author merges main in.

## Merging
Only the orchestrator merges, with `gh pr merge N --merge`. Workers never merge. Checklist before each merge:
1. The head SHA equals the SHA in the report.
2. Ancestor check: main is an ancestor of the head (`git merge-base --is-ancestor origin/main HEAD`). If it is not, gate the trial merge once yourself (`references/reviews-and-gates.md`, Orchestrator reruns).
3. Trial merge: `git merge-tree` shows no conflicts.
4. File list matches the stated scope. A docs-only PR touches docs only.
5. Trailers grep over the commits is empty (`Co-Authored-By`, `Generated with`, `claude.ai`).
6. Body lint passes on the live body, with the four headings.
7. Gate numbers match the log file. Risky PRs show their one review.
8. UI PRs show both themes in the body.
After merging, tell the waiting worker so it can branch from main. Report merges in the next relay.
Docs-only PRs may skip the pre-push hook (`--no-verify`) after the file-list check.

## Dependabot
Merge Dependabot PRs only in the repos the user keeps current (listed in `values.md`). Close with a reason when one breaks the toolchain.
