# orchestrator-skills

Claude Code skills for running one orchestrator session that hands work to worker sessions, relays their reports, and keeps the user's decisions in one place.

| Skill | What it does |
|---|---|
| `orchestrator` | Relay worker reports in full, keep one numbered decision list, set rules for all workers, write the round brief. |
| `handoff` | Move an orchestrator's work to a fresh session with `/handoff [<name>]`, or pick it up in one. Keeps a handoff file current. |
| `signing-off` | Run the show while the user is away: decide instead of asking, hold only money, irreversible and scope calls, keep an away log, report on return. |
| `new-project` | Take an idea or a video to a running build: intake, six planning documents, approvals, tracker setup, sliced build, one staging pass, launch. |

The examples use one made-up online shop with two workers, `w1` and `w2`.

## Install

```bash
git clone https://github.com/StphnLwnga/orchestrator-skills.git
mkdir -p ~/.claude/skills
cp -R orchestrator-skills/{orchestrator,handoff,signing-off,new-project} ~/.claude/skills/
```

Start a new Claude Code session. The skills load by name, for example `/handoff shop`.

## Adapt

- Fill `new-project/templates/values.md` per project: repo, workers, ports, gate commands, font rules.
- The rules assume a shared machine with several sessions, a Linear-style tracker and GitHub. Change what does not fit.

## Licence

MIT. See `LICENSE`.
