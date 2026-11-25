# Round brief: <round name>, <date>

Parent issue: <ID>. Slice list: <issue IDs>.

## Rules in force (every message repeats the ones that bite)
1. Set the issue In Progress (orchestrator does it before handing out).
2. Branch starts with the issue ID. One issue, one PR. About 400 lines.
3. Conventional commits. No trailers, no Co-Authored-By, no footer.
4. PR title is a plain outcome sentence. Body copies the template: Summary, Test plan, Docs, Checklist (Screenshots on UI PRs). Write in ASD-STE100, no file or function names in prose. Run the lint file.
5. Gate: fast on subslices, full on the last PR of a slice. Run through the heavy wrapper, once per round of work, on a head that contains main. If fixes are asked and main has moved, merge main with the fixes, then gate once. Log to a file, check the EXIT line, push separately.
6. One worktree. No git stash. Kill only your own ports. Never start a database outside the lock.
7. UI PRs: light and dark screenshots from an orphan shots branch.
8. Local only. No live vendor calls. Write vendor steps as "for staging".
9. Workers never merge. The orchestrator merges.
10. Risky PRs (sign-in, money, deleting data, privacy, migrations) get one read-only review by another worker.
11. A PR that changes how pages connect states what state it keeps, who owns it, and what survives a page change, and adds one test that leaves the page and comes back.
12. UI: visuals over text (see references/working-with-the-user.md, "Apps: visuals over text").

## Sources of truth
- Linear project <name>: documents 01 to 06 (and 07 if present).
- Repo fixtures: <paths, e.g. the access grid test fixture>. Change the fixture first.
- This brief wins over memory of earlier rounds.

## Order of work
| Step | Issue | Worker | Depends on |
|---|---|---|---|
| 1 | | | |

## Report format (one file plus one line to the orchestrator)
- PR link and head SHA.
- What changed, in three lines.
- Gate: fast or full, the head SHA it ran on, the main SHA it contained, the numbers, the log file path.
- Screenshots: embedded, light and dark (UI PRs).
- Risky: yes or no, and why.
- Questions for the user: each with options and a recommendation.
- What is next.
