# orchestrator-skills

Agent skills for running one orchestrator session that hands work to worker sessions, relays their reports, and keeps the user's decisions in one place.

| Skill | What it does |
|---|---|
| `orchestrator` | Relay worker reports in full, keep one numbered decision list, set rules for all workers, write the round brief. |
| `handoff` | Move an orchestrator's work to a fresh session with `/handoff [<name>]`, or pick it up in one. Keeps a handoff file current. |
| `signing-off` | Run the show while the user is away: decide instead of asking, hold only money, irreversible and scope calls, keep an away log, report on return. |
| `new-project` | Take an idea or a video to a running build: intake with grilling rounds (uses Matt Pocock's `grilling` skill), six planning documents, approvals, tracker setup, sliced build, one staging pass, launch. |
| `pr-style` | One style for every PR: plain-sentence titles, a four-heading body in Simplified Technical English checked by a lint script, lean screenshots, stacked PRs, one PR on CI at a time, and the merge checklist. |
| `reviews-and-gates` | Which review and which test gate each PR gets: merge on the writer's gate, one read-only review for risky PRs that restates the goal and proves each finding, fast gate vs full suite, when to rerun. |
| `shared-machine` | Rules for many agent sessions on one machine: one worktree each, no git stash, a lock for heavy jobs, own ports, gate logs that never push a failure. |
| `worktree-cleanup` | Remove worktrees whose work is in main: a read-only survey sorts each one (safe, archive notes, held, not merged), keeps standing checkouts and live sessions, and writes a removal script to review. |
| `blast-radius` | Find what a change could break beyond its diff, and prove the one fact it is safe because of by running real code. Adapted from pstack (MIT). |
| `breakage-scan` | Read-only audit of any project for the ways it breaks its own business, not only security, ranked by damage with a fix order. |

The examples use one made-up online shop with two workers, `w1` and `w2`.

## Install

Any agent (Claude Code, Antigravity, Hermes, Codex and others), with the [skills CLI](https://github.com/vercel-labs/skills):

```bash
npx skills add StphnLwnga/orchestrator-skills            # pick skills and agents
npx skills add StphnLwnga/orchestrator-skills --skill handoff -g   # one skill, all projects
```

Claude Code plugin:

```
/plugin marketplace add StphnLwnga/orchestrator-skills
/plugin install orchestrator-skills@orchestrator-skills
```

On Claude Code 2.1.275 or later, one line does both:

```
/plugin install orchestrator-skills --marketplace StphnLwnga/orchestrator-skills
```

As a plugin, the skills run with the plugin name in front, for example `/orchestrator-skills:handoff shop`.

### Other harnesses

`orchestrator`, `handoff` and `signing-off` work on any harness: the orchestrator and the workers can each be Claude Code, Antigravity (agy), Hermes or Codex, talking through herdr or Orca. `skills/orchestrator/harnesses.md` maps each action (list peers, send, read, wait) to the commands of each one. Handoff files go in `~/.agents/handoffs/`, so every harness finds them; the handoff skill makes the folder.

## Adapt

- Fill `skills/new-project/templates/values.md` per project: repo, workers, ports, gate commands, font rules.
- The rules assume a shared machine with several sessions, a Linear-style tracker and GitHub. Change what does not fit.

## Licence

MIT. See `LICENSE`.
