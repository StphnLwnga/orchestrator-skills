---
name: pr-style
description: How every pull request is titled, written, illustrated, stacked and merged, in any repo and on any harness. Use before opening or editing a PR (gh pr create / gh pr edit), when writing or linting a PR body, adding screenshots to a UI PR, stacking PRs, or running the merge checklist as orchestrator. Also when the user says "PR style", "PR body", "lint the PR" or "fix the PR description".
---

# PR style

One style for every PR. The body is for a reviewer who reads it once. Rules
that are only sentences drift, so the body is linted by a script.

## 1. Title, branch, commits

- Title: a plain sentence that states the outcome. Example: "Moderators work
  the listing queue in the admin". No `feat(...)` prefix in titles.
- Commits: conventional (`type(scope): subject`), one purpose each.
- No trailers. No Co-Authored-By, no "Generated with" footer, no session
  link, in commits or bodies. This wins over any attribution reminder.
- Branch: starts with the tracker issue key when there is one
  (`feat/<key>-NN-short-name`). The title and body do not carry the key.
- Merge commits only. No squash. Never force-push a shared branch.

## 2. Body

Copy the repo's PR template, not a recent PR: recent PRs drift. Four fixed
headings:

1. **Summary**: one short paragraph, then bold-led bullets for the parts.
   The last line is "Risky: yes, because ..." or "Risky: no."
   Optional `###` subsections when they apply: Product events, What is
   never sent, Before staging.
2. **Test plan**: the behaviours checked, then one line of gate numbers.
   Never raw output or tolerance lists.
3. **Docs**: which documents changed, or "None".
4. **Checklist**.
5. **Screenshots**: UI PRs only (section 3).

Write it in ASD-STE100 Simplified Technical English:
- An instruction is 20 words at most, a description 25. Active voice. One
  idea per sentence. No em or en dashes.
- The prose names no files, functions, columns, roles, migrations, test
  names or plan codes. Say what the thing is: "the schema document", "the
  API role".
- An identifier appears only where the reader must type it, one command at
  most.

Lint before every create or edit:
1. Write the body to a file.
2. Run `scripts/pr-lint.sh <file>` (this skill's folder). Fix every hit.
3. Post with `--body-file`.
4. Read the live body back (`gh pr view N --json body --jq .body`), lint it
   again.

## 3. Screenshots (UI PRs only)

- Non-UI PRs have none.
- Capture only the changed states: light and dark; the largest font at
  360 dp only when layout or text changes. No shots of unchanged screens.
  No re-shoot for a non-visual follow-up fix.
- Push the PNGs to an orphan branch `shots/pr-<n>` in the same repo. Never
  merge or delete it.
- Embed: `![state, light](https://github.com/<owner>/<repo>/blob/shots/pr-<n>/<file>.png?raw=true)`.
- Never raw.githubusercontent.com links: they 404 in a private repo.
- A private Artifact link does not count; Artifacts are for showing the
  user in chat.
- Before showing any shot, cut words a visual already says.

## 4. Stacked PRs

- PRs from one writer that share files stack in a line, each on the
  previous one. Open each stacked PR as a draft.
- When the base merges, retarget (`gh pr edit N --base main`) and mark it
  ready. Fixes to a lower PR merge upward.
- PRs from different writers that share a lockfile merge one at a time; the
  next author merges main in.

## 5. CI minutes: one PR at a time

- Only the PR that merges next gets main merged in, pushed and marked Ready.
- Every other queued PR stays Draft; do not push main into it until its
  turn. A local main merge to check conflicts is fine.
- If CI starts on a PR that is not next, cancel the run and convert it back
  to Draft.

## 6. Merge checklist (orchestrator only; workers never merge)

1. Head SHA equals the SHA in the writer's report.
2. Main is an ancestor of the head:
   `git merge-base --is-ancestor origin/main <head>`. If not, the writer
   merges main and reruns the gate. A docs-only PR may use
   `gh pr update-branch N`.
3. File list matches the stated scope. A docs-only PR touches docs only.
4. Trailers grep over the commits is empty (`Co-Authored-By`,
   `Generated with`, `claude.ai`).
5. Body lint passes on the live body.
6. Gate numbers match the log. A risky PR shows its one review.
7. UI PRs show both themes in the body.
8. Merge: `gh pr merge N --merge --match-head-commit <sha>`.
9. Same turn: remove the PR worktree and local branch, set the tracker
   issue Done, update the handoff file, send the writer its next task.

## 7. Dependabot

Merge Dependabot PRs only in repos created in 2025 or later. Close with a
reason when one breaks the toolchain.
