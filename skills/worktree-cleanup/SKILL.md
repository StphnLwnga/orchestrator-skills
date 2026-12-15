---
name: worktree-cleanup
description: "Remove git worktrees whose work is already in main, safely: survey first, keep standing checkouts and live sessions, archive notes, never touch unmerged work or shots/* branches. Use when the user says clean up worktrees, hanging or stale worktrees, after a slice ends, as a weekly check, or when a repo's worktree list has grown long."
---

# Worktree cleanup

A worktree whose work is in main can go. "In main" is not enough alone: a live session may work inside it, a deploy may build from it, or it may hold notes that exist nowhere else. So: survey, sort, then remove only what is proven safe.

Scope: each project's orchestrator cleans only its own repo. It knows which checkouts are standing and which work is abandoned. Never clean another project's repo.

## 1. Survey (read-only)

```bash
<skill folder>/scripts/survey.sh <repo> \
  --keep <standing checkout>... \
  --emit <temp folder>/rm-<repo>.sh \
  --archive <archive folder>
```

Standing checkouts go in `--keep`: for example a main checkout that a deploy script builds from, or a long-lived review checkout. List them in the project's values file.

The script fetches, then sorts each extra worktree:

| Class | Meaning | Action |
|---|---|---|
| GONE | folder missing | `git worktree prune` |
| SAFE | merged, no edits, no untracked files, no live process or container, not kept | remove worktree, delete branch |
| ARCHIVE | merged, only untracked files (often `notes/`) | copy them to the archive, then remove |
| HOLD-EDITS | merged, but tracked edits | you decide (section 2) |
| HOLD-LIVE | a process has its working folder inside, or a container from it runs | leave; ask the owner |
| KEEP | locked, or named with `--keep` | leave |
| NOT-MERGED | work not in main | never removed by the script |

"Merged" means the worktree's commit is in `origin/main`, or (squash and rebase repos) a merged PR has exactly that head commit.

## 2. Decide the held ones

- **HOLD-EDITS:** check whether main already has the same change (look up the files on `origin/main` and search merged PRs). If a merged PR replaced it, save the work, then remove:
  ```bash
  A=<archive folder>/<repo>/<worktree>
  mkdir -p $A && git -C <wt> diff --binary HEAD > $A/tracked-edits.patch
  (cd <wt> && git ls-files -o --exclude-standard -z | xargs -0 tar -czf $A/untracked.tgz)
  ```
  Write a README.txt with the branch, head and reason. Then `git worktree remove --force`. If nothing replaced it, it is live work: ask the writer or the user.
- **NOT-MERGED:** one line each with age and PR state. A closed PR or no PR, older than 14 days, goes to the user as keep or drop. Never decide it alone.

## 3. Remove

Read the emitted script, then run it. It uses:
- `git worktree remove <path>` without `--force` for SAFE (git refuses a worktree with changes);
- `--force` only after the untracked files are copied (ARCHIVE);
- branch delete only after `git merge-base --is-ancestor <branch> origin/main` passes. Plain `git branch -d` compares with the local HEAD, which is often behind, and refuses a merged branch.

Never:
- delete `shots/*` branches: PR screenshots live there;
- delete remote branches (GitHub's "Automatically delete head branches" setting handles them);
- delete a worktree folder by hand: git keeps stale metadata for it. Use `git worktree remove`.
- stop another session's process or container to make a worktree removable.

## 4. Report

One table: class counts before and after, and one line per held item. Update the handoff file in the same turn.

## Prevention

New worktrees go under one scratch folder outside the projects folder, so cleanup and delete guards have one place to look. After every merge, remove that PR's worktree and local branch in the same turn.
