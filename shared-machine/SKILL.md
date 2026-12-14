---
name: shared-machine
description: "Rules for many agent sessions sharing one machine: one worktree per worker, no git stash, the heavy-job lock, databases and test ports, killing only your own processes by port, logging gates so a failure never pushes. Use before running a gate, a database, a browser suite or a dev server, before squashing or stashing, before killing a process, or when a gate or push fails oddly on a shared machine."
---

# Shared machine

Several sessions run on one machine. Each rule below comes from a real clash.

## Worktrees and git
- One worktree per worker. Never run a worker's code from another session's worktree: it would run that session's uncommitted edits.
- Never `git stash` or `git stash pop`. The stash list belongs to the repo, so a pop can apply another session's stash. To compare with main use `git show origin/main:<path>` or a scratch worktree.
- To squash or reorder, `git reset --soft $(git merge-base HEAD origin/main)`, never `origin/main`. Then run `git diff --stat origin/main HEAD` and check only your files appear before pushing.
- Commit hook scripts with the executable bit (mode 100755). Without it git on macOS skips the hook with no error.
- File watchers can hang on an external drive and stall test runners. Turn them off for the test run.

## Heavy jobs and the lock
Heavy jobs are: integration database, full suite, builds, emulators, browser suites.
- Run one at a time, under an owner-recorded lock, through a wrapper script (`<package-manager> heavy <cmd>` in the repo root). The lock path is in `values.md`.
- Never `mkdir` or `rmdir` the lock by hand. A lock with no owner record cannot be told from a stale one, so the gate either deletes it mid-run or waits forever.
- Every script that starts a database ends with the database down, in the same command. Test ports are shared by every worktree, so a database left up blocks every other gate and push.
- Never start a database outside the lock. Incident: a per-spec script waited for a free port but did not take the lock, started its own database, and broke another worker's gate. Waiting for a port is not holding the lock.
- Stopping a heavy job (Ctrl+C, a task stop) skips its cleanup. Afterwards bring your own worktree's containers down before anything else takes the lock. Never stop another session's container: ask its owner.
- Single browser specs run under the lock too. Fixed test ports (a fixed app port) cause "address in use" failures when two runs overlap.
- Do not pass a filter argument through a script that ends with `exit $status`. The filter lands after the exit and the run fails with "too many arguments" even when tests pass. Run the whole script, or call the test runner directly with the database steps around it.

## Ports and processes
- Each session owns its ports (see `values.md`). Stop a server only by port: `kill $(lsof -tiTCP:<port> -sTCP:LISTEN)`. Never `pkill -f` a framework name.
- Before killing even your port, check the process's working directory is your checkout: `lsof -a -p <pid> -d cwd -Fn`. A reused server on a shared port may belong to another session, and an end-to-end run against it tests the wrong build.
- Never open a GUI dialog (Keychain prompt, window) on the user's screen without warning them. Browsers stay headless.

## Logging gates
- Run every gate as `set -o pipefail; cmd > "$LOG" 2>&1; echo "EXIT $?"`, then read the EXIT line, then push in a separate step.
- Never write `gate | tail && git push`. The pipe returns the exit code of `tail`, so a failed gate still pushes.
- When a hook fails, save the failing step's output before retrying, and report the failing step even if the retry passes.
- Join dependent steps with `&&`, not `;`.
