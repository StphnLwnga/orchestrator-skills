# orchestrator-skills

Agent skills for running one orchestrator session that hands work to worker sessions, relays their reports, and keeps the user's decisions in one place.

| Skill | What it does |
|---|---|
| `orchestrator` | Relay worker reports in full, keep one numbered decision list, set rules for all workers, write the round brief. |
| `handoff` | Move an orchestrator's work to a fresh session with `/handoff [<name>]`, or pick it up in one. Keeps a handoff file current. |
| `signing-off` | Run the show while the user is away: decide instead of asking, hold only money, irreversible and scope calls, keep an away log, report on return. |
| `new-project` | Take an idea or a video to a running build: intake, six planning documents, approvals, tracker setup, sliced build, one staging pass, launch. |
| `pr-style` | One style for every PR: plain-sentence titles, a four-heading body in Simplified Technical English checked by a lint script, lean screenshots, stacked PRs, one PR on CI at a time, and the merge checklist. |

The examples use one made-up online shop with two workers, `w1` and `w2`.

## Install

```bash
git clone https://github.com/StphnLwnga/orchestrator-skills.git
mkdir -p ~/.claude/skills
cp -R orchestrator-skills/{orchestrator,handoff,signing-off,new-project,pr-style} ~/.claude/skills/
```

Start a new Claude Code session. The skills load by name, for example `/handoff shop`.

### Other harnesses

`orchestrator`, `handoff` and `signing-off` work on any harness: the orchestrator and the workers can each be Claude Code, Antigravity (agy), Hermes or Codex, talking through herdr or Orca. `orchestrator/harnesses.md` maps each action (list peers, send, read, wait) to the commands of each one.

Keep one copy of the skills and link it where each harness looks:

```bash
mkdir -p ~/.agents/skills ~/.agents/handoffs
for s in orchestrator handoff signing-off pr-style; do ln -s ~/.claude/skills/$s ~/.agents/skills/$s; done
```

- **agy** reads `~/.agents/skills` as is.
- **Hermes**: add `~/.agents/skills` under `skills.external_dirs` in `~/.hermes/config.yaml`, then check with `hermes skills list`.
- Handoff files go in `~/.agents/handoffs/`, so every harness finds them.

## Adapt

- Fill `new-project/templates/values.md` per project: repo, workers, ports, gate commands, font rules.
- The rules assume a shared machine with several sessions, a Linear-style tracker and GitHub. Change what does not fit.

## Licence

MIT. See `LICENSE`.
