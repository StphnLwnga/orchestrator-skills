# Harness adapter

The orchestrator, handoff and signing-off skills name actions, not tools.
This file maps each action to the commands of the harness you run in.
Find your harness, use its column. If an action has no command for you,
follow the "If missing" line.

## Who you are

- In herdr: `$HERDR_PANE_ID` is your pane. Your name is the herdr agent
  name on that pane (`herdr agent get "$HERDR_PANE_ID"`).
- At start or pick up, set your name if it is not set:
  `herdr agent rename "$HERDR_PANE_ID" <name>`. Names are lowercase,
  `[a-z][a-z0-9_-]`, unique, and herdr clears them when the agent exits,
  so set them again after any restart.
- Claude Code also has a session name (`/rename`). Keep it the same as the
  herdr name.

## Actions

| Action | herdr (any harness, any model) | orca | Claude Code only |
|---|---|---|---|
| List peers | `herdr agent list` (name, `agent` = harness, `agent_status`) | `orca terminal list` | ListAgents |
| Send | `herdr agent prompt <name> "FROM <me>: <text>"` | `orca orchestration send` | SendMessage |
| Read output | `herdr agent read <name> --lines 120` | `orca terminal read` | transcript file |
| Wait for idle | `herdr agent wait <name> --timeout 600000` (idle, done or blocked) | `orca terminal wait` | `notify_when_idle` |
| Start a worker | `herdr agent start <name> --kind <claude\|agy\|hermes\|codex...> --pane <id>` | `orca terminal create` | none |

Rules for every harness:

- **herdr is the default transport.** It reaches every agent in a pane,
  whatever its harness or model. Claude to Claude may use SendMessage;
  anything that involves another harness uses herdr.
- **Address by name, not pane id.** Pane ids change when a pane is
  closed or moved; names follow the agent.
- **Every message starts with `FROM <your name>:`** so the receiver knows
  who sent it and where to answer.
- **Never ask a worker to reply only to confirm.** Some models stop and
  wait after an acknowledgement request. Send "work through, report when
  pushed", then check it is working with `agent read` or `agent wait`.
- **`blocked` means a dialog or question in that pane.** Read it; answer
  it if it is yours to answer, else put it on the user's list.
- **Workers report by prompting the orchestrator's pane** with `FROM <name>:`
  and end the report with exactly one last line:
  - `DONE <PR or file URL>`
  - `BLOCKED <reason>`
  - `QUESTION <the question, self-contained>`

## Capabilities that only some harnesses have

| Need | Claude Code | If missing |
|---|---|---|
| Show the user screenshots or a page | Artifact page, then open it | Ask a Claude worker to publish it; or commit the images to the PR's shots branch and give the link |
| Push alert to the user's phone | PushNotification | Hermes gateway message if set up; else note it in the status |
| Linear, Render, Neon, Netlify, Sentry, Cloudflare | MCP connectors | Their CLI if logged in (`gh`, `netlify`, `render`); else ask a Claude worker |
| Recurring check-in while the user is away | `/loop`, cron | `herdr agent wait` in a background shell, or Hermes cron |

Never use a worker to do what your own harness was denied. That is
permission laundering, the same rule as in the orchestrator skill.

## Where shared state lives

| What | Path | Read by |
|---|---|---|
| Skills | each agent's own folder (`npx skills add` puts them there), or one shared copy in `~/.agents/skills/<name>/SKILL.md` | shared copy: agy reads it, Hermes via `skills.external_dirs`, Claude via a symlink in `~/.claude/skills` |
| Global rules | `~/.agents/AGENTS.md` | Claude (`@` import in `~/.claude/CLAUDE.md`), agy (`~/.gemini/GEMINI.md` link), Hermes (one pointer line in `~/.hermes/SOUL.md`) |
| Handoff files | `~/.agents/handoffs/<project>.md` | every orchestrator |
| Project rules | the project's notes folder, named in its handoff file | every orchestrator and worker |

Claude memory (`~/.claude/projects/.../memory`) is Claude-only. A rule an
orchestrator on another harness must follow belongs in the handoff file or
the project rules file, not only in Claude memory.
